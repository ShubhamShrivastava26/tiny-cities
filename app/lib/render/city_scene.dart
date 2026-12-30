import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/foundation.dart';
import 'package:flutter_scene/scene.dart' hide MeshData;
import 'package:vector_math/vector_math.dart';

import '../core/affine.dart';
import '../core/camera_rig.dart';
import '../core/city.dart';
import '../core/city_model.dart';
import '../core/contact_shadow.dart';
import '../core/mesh_builder.dart';
import '../core/mover.dart';
import '../core/occlusion_map.dart';
import '../core/palette.dart';
import '../core/slab.dart';
import '../core/spot.dart';
import '../core/mover_mesh.dart';
import '../core/studio_light.dart';
import '../core/thread.dart';
import '../core/time_of_day.dart';
import '../core/traffic.dart';
import 'city_sun.dart';
import 'mover_nodes.dart';

extension type const _CityFeature._(String name) implements FmatFeature {
  static const cut = _CityFeature._('cut');
}

const _citySource = FmatSource<_CityFeature>(
  'assets/materials/city_light.fmat',
);
final _still = FmatMaterial.define(_citySource);
final _moving = FmatMaterial.define(
  _citySource,
  features: const {_CityFeature.cut},
);

final _shadowed = SceneFeatures.define(const {SceneFeature.shadows});

/// What one step of the speed test changes.
class RenderOptions {
  const RenderOptions({
    this.shadows = true,
    this.scale = 1,
    this.shadowSize = 2048,
    this.fineEdges = true,
  });

  final bool shadows;

  /// Resolution as a share of the screen's own.
  final double scale;

  /// Width of the shadow map in texels.
  final int shadowSize;

  /// Whether edges are rebuilt with care instead of just softened.
  final bool fineEdges;
}

/// One city, ready to show. Nothing outside this folder touches the 3D
/// package.
class CityScene {
  CityScene._(this._city, this._material, this._cutMaterial, this._ground);

  final Scene scene = Scene();
  final City _city;
  final FmatMaterial _material;
  final FmatMaterial _cutMaterial;
  final FmatMaterial _ground;
  late final CitySun _sun = CitySun(radius: _city.sunRadius);
  late final List<Mover> _movers = _city.movers();
  late final List<double> _reach;

  /// The nodes that show each mover, and its number among them.
  late final List<(MoverNodes, int)> _places;
  MoverNodes? _threadNodes;
  double _time = 0, _size = 1;
  late final int triangleCount;

  static Future<CityScene> load(City city, {DayTime time = DayTime.day}) async {
    // Built away from the UI thread, except on the web, which has only one.
    final built = compute(_prepare, (city.build, city.colors, time));
    await Scene.initializeStaticResources();
    final material = await FmatMaterial.load(_still);
    final cutMaterial = await FmatMaterial.load(_moving);
    final ground = await loadFmatMaterial(
      'assets/materials/ground_shadow.fmat',
    );
    final (model, ambient) = await built;
    return CityScene._(city, material, cutMaterial, ground)
      .._assemble(model)
      .._light(LightSetting.of(city.colors, time), ambient);
  }

  static (CityModel, AmbientLight) _prepare(
    (CityModel Function(), CityColors, DayTime) request,
  ) {
    final (build, colors, time) = request;
    return (build(), LightSetting.of(colors, time).ambient);
  }

  void _assemble(CityModel model) {
    triangleCount = model.triangleCount;
    final heights = Texture2D.fromData(
      model.heights,
      OcclusionMap.defaultSize,
      OcclusionMap.defaultSize,
      format: DataTextureFormat.rgba16Float,
      sampling: TextureSampling.data,
    );
    for (final material in [_material, _cutMaterial]) {
      material.parameters
        ..setTextureSource('occlusion_map', heights)
        ..setColor('occlusion_color', _rgba(_city.colors.occlusion))
        ..setFloat('half_width', cutHalf);
    }
    _ground.parameters.setTextureSource(
      'contact_map',
      Texture2D.fromData(
        // One channel alone reads as black on OpenGL.
        Uint32List.fromList([for (final v in model.contact) v * 0x01010101]),
        ContactShadow.size,
        ContactShadow.size,
        sampling: TextureSampling.data,
      ),
    );
    scene.add(Node(mesh: Mesh(uploadMesh(model.still), _material)));

    _reach = model.reaches;
    final airy = _movers.where((mover) => !mover.shadow).length;
    final solid = MoverNodes(model.movers, _movers.length - airy, _cutMaterial);
    scene.add(solid.root);
    MoverNodes? light;
    if (airy > 0) {
      light = MoverNodes(model.airy, airy, _cutMaterial, shadows: false);
      scene.add(light.root);
    }
    var solids = 0, lights = 0;
    _places = [
      for (final mover in _movers)
        mover.shadow ? (solid, solids++) : (light!, lights++),
    ];
    if (_city.threads.isNotEmpty) {
      final builder = MeshBuilder();
      Thread.draw(builder);
      final band = builder.build().shared();
      // The edge of the slab does not cut them.
      band.sways.fillRange(0, band.sways.length, 1);
      final count = _city.threads.length;
      final nodes = _threadNodes = MoverNodes(
        MoverMesh.join(List.filled(count, band)),
        count,
        _cutMaterial,
        shadows: false,
      );
      scene.add(nodes.root);
    }

    // Catches the slab's shadows and is otherwise invisible, so the backdrop
    // and title behind the scene show through.
    final disc = MeshBuilder()
      ..polygon(
        [
          for (var i = 0; i < 48; i++)
            [
              math.cos(i * math.pi / 24) * shadowReach,
              0,
              math.sin(i * math.pi / 24) * shadowReach,
            ],
        ],
        Palette.white,
        const [0, -1, 0],
      );
    scene.add(
      Node(mesh: Mesh(uploadMesh(disc.build()), _ground))
        ..position = Vector3(0, -slabThickness - 0.01, 0)
        ..shadowCastingMode = ShadowCastingMode.off,
    );

    scene
      ..features = _shadowed
      ..directionalLight = _sun
      // Two frames may wait on the graphics chip. With one, it slows its clock
      // until a frame only just fits, and the odd one misses.
      ..maxGpuFramesInFlight = 2
      // The material has already done it.
      ..toneMapping = ToneMappingMode.linear;
    apply(const RenderOptions());
  }

  void _light(LightSetting light, AmbientLight ambient) {
    final (sx, sy, sz) = CameraRig.sunAt(0);
    final towards = -Vector3(sx, sy, sz).normalized();
    Vector4 scaled(List<double> color, double by, [double w = 0]) =>
        Vector4(color[0] * by, color[1] * by, color[2] * by, w);
    final room = light.room;
    for (final material in [_material, _cutMaterial]) {
      final p = material.parameters
        ..setVec4('sun_direction', Vector4(towards.x, towards.y, towards.z, 0))
        // A matte surface sends back 1 / pi of the light that reaches it.
        ..setVec4(
          'sun_color',
          scaled(linearRgb(light.sun), light.sunStrength / math.pi),
        )
        ..setVec4('room_top', scaled(room.top, light.roomStrength))
        ..setVec4('room_middle', scaled(room.horizon, light.roomStrength))
        ..setVec4('room_low', scaled(room.low, light.roomStrength))
        ..setVec4('glow', scaled(linearRgb(LightSetting.amber), light.glow))
        ..setColor('glass_color', _rgba(light.glass))
        ..setColor('water_color', _rgba(light.water))
        ..setColor('cap_color', _rgba(light.cut))
        ..setFloat('exposure', light.exposure);
      for (final (i, term) in ambient.terms.indexed) {
        p.setVec4('room_$i', scaled(term, 1));
      }
      for (final (i, name) in const ['panel_a', 'panel_b'].indexed) {
        // A city lit by one panel hides the other behind the first.
        final panel = room.panels[math.min(i, room.panels.length - 1)];
        final [x, y, z] = panel.position;
        p
          ..setVec4(name, Vector4(x, y, z, panel.width / 2))
          ..setVec4(
            '${name}_light',
            scaled(
              room.panelColor,
              panel.brightness * light.roomStrength,
              panel.height / 2,
            ),
          );
      }
    }
    _ground.parameters
      ..setColor('shadow_color', _rgba(light.shadow))
      ..setFloat('strength', light.shadowStrength)
      ..setFloat('contact_strength', light.contactStrength);
  }

  void apply(RenderOptions options) {
    _sun
      ..castsShadow = options.shadows
      ..shadowMapResolution = options.shadowSize;
    scene
      ..renderScale = options.scale
      ..antiAliasingMode = options.fineEdges
          ? AntiAliasingMode.smaa
          : AntiAliasingMode.auto;
  }

  /// Shows the city at [time] seconds, turned by [yaw] and [grown] seconds
  /// after it began to grow.
  void update({required double time, required double yaw, double grown = 99}) {
    final t = ((grown - 0.7) / 1).clamp(0.0, 1.0);
    final size = t * t * (3 - 2 * t);
    _time = time;
    _size = size;
    for (final (i, mover) in _movers.indexed) {
      var place = mover.placeAt(time);
      final (x, _, z) = place.point(0, 0, 0);
      if (size == 0 || !mover.free && !isOverSlab(x, z, _reach[i], cutHalf)) {
        place = Affine.nowhere;
      } else if (size < 1) {
        place *= Affine.place(
          0,
          0,
          0,
          scaleX: size,
          scaleY: size,
          scaleZ: size,
        );
      }
      final (nodes, number) = _places[i];
      nodes.place(number, place);
    }
    final (sx, sy, sz) = CameraRig.sunAt(yaw);
    _sun.direction = Vector3(sx, sy, sz);
    final turn = Vector4(math.cos(yaw), math.sin(yaw), 0, 0);
    final clock = Vector4(grown, time, 0, 0);
    for (final material in [_material, _cutMaterial]) {
      material.parameters
        ..setVec4('turn', turn)
        ..setVec4('clock', clock);
    }
  }

  /// Makes the building at [spot] bounce, from [time] on.
  void bounce(Spot spot, double time) {
    for (final material in [_material, _cutMaterial]) {
      material.parameters.setVec4('bounce', Vector4(spot.x, spot.z, time, 0));
    }
  }

  /// The camera for a picture [height] pixels high.
  Camera camera(CameraRig rig, double yaw, double height) {
    _sun.shadowMaxDistance = rig.shadowDistance;
    final (x, y, z) = rig.positionAt(yaw);
    final (tx, ty, tz) = rig.targetAt(yaw);
    for (final (i, thread) in _city.threads.indexed) {
      _threadNodes!.place(
        i,
        _size < 1
            ? Affine.nowhere
            : thread.placeAt(
                _time,
                (x - tx, y - ty, z - tz),
                // Just over one pixel, so it never breaks up.
                rig.sizeOfPoint(height) * 1.2,
              ),
      );
    }
    return PerspectiveCamera(
      fovRadiansY: CameraRig.fieldOfView,
      position: Vector3(x, y, z),
      target: Vector3(tx, ty, tz),
      fovNear: rig.near,
      fovFar: rig.far,
    );
  }

  /// Images shown twice because the graphics chip was behind.
  int get repeatedImages => scene.pacedFrameCount;

  /// What the renderer really drew, for the speed test.
  Map<String, Object?> describe() {
    final drawn = scene.renderStats.history.where((f) => f.counters.draws > 0);
    final frame = drawn.isEmpty ? null : drawn.last;
    final view = frame == null || frame.views.isEmpty
        ? null
        : frame.views.first;
    return {
      'triangles': (frame?.counters.vertices ?? 0) ~/ 3,
      'draws': frame?.counters.draws ?? 0,
      'pixels': view == null ? null : '${view.width}x${view.height}',
      'antialiasing': scene.effectiveAntiAliasingMode.name,
      'quality': scene.effectiveRenderQualityTier.name,
    };
  }

  void dispose() => scene.dispose();

  static Rgba _rgba(int hex) => Rgba(
    ((hex >> 16) & 0xff) / 255,
    ((hex >> 8) & 0xff) / 255,
    (hex & 0xff) / 255,
  );
}
