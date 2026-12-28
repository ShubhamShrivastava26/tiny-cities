import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/foundation.dart';
import 'package:flutter_scene/scene.dart' hide MeshData;
import 'package:vector_math/vector_math.dart';

import '../core/camera_rig.dart';
import '../core/mesh_builder.dart';
import '../core/occlusion_map.dart';
import '../core/palette.dart';
import '../core/studio_light.dart';
import '../core/sun_box.dart';
import '../core/test_layout.dart';
import '../core/traffic.dart';

/// How much of the invisible floor that catches the shadow is drawn.
enum ShadowFloor { wholeScreen, aroundSlab, none }

/// Which materials the test draws the city with.
enum Look {
  /// The renderer's general-purpose material.
  standard,

  /// The same, plus the baked occlusion and the clean cut at the slab edge.
  standardFull,

  /// The app's own light material, with everything the app needs.
  light,
}

/// What one run of the test draws.
class RenderOptions {
  const RenderOptions({
    this.shadows = true,
    this.look = Look.light,
    this.floor = ShadowFloor.aroundSlab,
    this.shadowSize = 1024,
    this.shadowFilter = DirectionalShadowFilter.bilinearPcf,
    this.scale = 1,
    this.smoothEdges = true,
    this.houses = 1,
    this.framesAhead = 2,
    this.merged = true,
  });

  final bool shadows;
  final Look look;

  final ShadowFloor floor;

  /// Width of the shadow map in texels.
  final int shadowSize;
  final DirectionalShadowFilter shadowFilter;

  /// Resolution as a share of the screen's own.
  final double scale;
  final bool smoothEdges;

  /// Share of the houses drawn.
  final double houses;

  /// Frames that may wait on the GPU before one is skipped. With 1, the
  /// renderer's default on Android, the GPU slows its clock until a frame only
  /// just fits, and the odd one misses.
  final int framesAhead;

  /// Whether everything that never moves is drawn as one mesh. Drawn apart,
  /// the leftovers of so many draws freeze the picture every few seconds while
  /// they are cleared.
  final bool merged;
}

extension type const _CityFeature._(String name) implements FmatFeature {
  static const cut = _CityFeature._('cut');
}

const _citySource = FmatSource<_CityFeature>(
  'assets/materials/city_light.fmat',
);
final _cityLight = FmatMaterial.define(_citySource);
final _cityLightCut = FmatMaterial.define(
  _citySource,
  features: const {_CityFeature.cut},
);

/// Fits the shadow map to the slab for the app's own material. The
/// general-purpose material needs the renderer's fit, which covers the view.
class _Sun extends DirectionalLight {
  _Sun()
    : super(
        intensity: 3.5,
        castsShadow: true,
        shadowCascadeCount: 1,
        shadowSoftness: 0.16,
        shadowDepthBias: 0.03,
        shadowNormalBias: 0.05,
        // Reusing the still city's shadow saves triangles, but freezes the
        // picture for up to 80 ms several times a minute.
        cacheStaticShadows: false,
      );

  bool fitSlab = true;

  @override
  List<ShadowCascade> computeCascades(
    Camera camera,
    double aspectRatio, [
    Vector3? worldDirection,
  ]) {
    if (!fitSlab) {
      return super.computeCascades(camera, aspectRatio, worldDirection);
    }
    final d = worldDirection ?? direction;
    return [
      ShadowCascade(
        lightSpaceMatrix: Matrix4.fromList(
          SunBox.matrix(d.x, d.y, d.z, shadowMapResolution),
        ),
        splitDistance: shadowMaxDistance,
        boxSize: SunBox.reach * 2,
        center: Vector3(0, SunBox.centreHeight, 0),
        radius: SunBox.radius,
      ),
    ];
  }
}

final _shadowed = SceneFeatures.define(const {SceneFeature.shadows});

/// The renderer test's scene. Nothing outside this folder touches the 3D
/// package.
class TestScene {
  TestScene._(
    this._plain,
    this._city,
    this._cityCut,
    this._light,
    this._lightCut,
    this._groundShadow,
  );

  final Scene scene = Scene();
  final PhysicallyBasedMaterial _plain;
  final FmatMaterial _city;
  final FmatMaterial _cityCut;
  final FmatMaterial _light;
  final FmatMaterial _lightCut;
  final FmatMaterial _groundShadow;
  final List<Node> _fixed = [];
  late final Node _merged;
  final List<Node> _movers = [];
  final List<double> _moverReach = [];
  final Map<ShadowFloor, Node> _floors = {};
  late final ShadowCatcherMaterial _standardShadow;
  late final _Sun _sun;
  late final int triangleCount;

  static Future<TestScene> load() async {
    await Scene.initializeStaticResources();
    final city = await loadFmatMaterial('assets/materials/city.fmat');
    final cityCut = await loadFmatMaterial('assets/materials/city_cut.fmat');
    final light = await FmatMaterial.load(_cityLight);
    final lightCut = await FmatMaterial.load(_cityLightCut);
    final groundShadow = await loadFmatMaterial(
      'assets/materials/ground_shadow.fmat',
    );
    // Built away from the UI thread, except on the web, which has only one.
    final (layout, heights, ambient) = await compute(_build, null);
    return TestScene._(
      PhysicallyBasedMaterial()
        ..metallicFactor = 0
        ..roughnessFactor = 0.86,
      city,
      cityCut,
      light,
      lightCut,
      groundShadow,
    ).._assemble(layout, heights, ambient);
  }

  static (TestLayout, Uint16List, AmbientLight) _build(void _) {
    final layout = TestLayout.build();
    return (
      layout,
      toHalfFloats(OcclusionMap.bake(layout.fixed).texels),
      AmbientLight.from(
        StudioRoom.day(backdrop: Palette.backdrop, slabTop: Palette.slabTop),
        roomStrength: 0.6,
        sky: 0xfff6e6,
        ground: Palette.slabTop,
        skyStrength: 0.3,
      ),
    );
  }

  void _assemble(TestLayout layout, Uint16List heights, AmbientLight ambient) {
    triangleCount = layout.triangleCount;
    const size = OcclusionMap.defaultSize;
    final map = Texture2D.fromData(
      heights,
      size,
      size,
      format: DataTextureFormat.rgba16Float,
      sampling: TextureSampling.data,
    );
    for (final material in [_city, _cityCut, _light, _lightCut]) {
      material.parameters
        ..setTextureSource('occlusion_map', map)
        ..setColor('occlusion_color', _rgba(Palette.occlusion));
    }
    for (final material in [_cityCut, _lightCut]) {
      material.parameters
        ..setColor('cap_color', _rgba(Palette.slabTop))
        ..setFloat('half_width', cutHalf);
    }
    final (sx, sy, sz) = CameraRig.sunAt(0);
    final towardsSun = -Vector3(sx, sy, sz).normalized();
    // A matte surface sends back 1 / pi of the light that reaches it.
    final sunColor = [for (final c in linearRgb(0xfff0d9)) c * 3.5 / math.pi];
    for (final material in [_light, _lightCut]) {
      final p = material.parameters
        ..setVec4(
          'sun_direction',
          Vector4(towardsSun.x, towardsSun.y, towardsSun.z, 0),
        )
        ..setVec4(
          'sun_color',
          Vector4(sunColor[0], sunColor[1], sunColor[2], 0),
        );
      for (final (i, [r, g, b]) in ambient.terms.indexed) {
        p.setVec4('room_$i', Vector4(r, g, b, 0));
      }
    }
    _groundShadow.parameters.setColor('shadow_color', _rgba(Palette.shadow));

    for (final mesh in layout.fixed) {
      final node = Node(mesh: Mesh(_upload(mesh), _plain));
      _fixed.add(node);
      scene.add(node);
    }
    _merged = Node(mesh: Mesh(_upload(MeshData.merge(layout.fixed)), _plain));
    scene.add(_merged);
    for (final mesh in layout.movers) {
      final node = Node(mesh: Mesh(_upload(mesh), _plain));
      _movers.add(node);
      _moverReach.add(mesh.reach);
      scene.add(node);
    }

    // Catches the city's shadow and is otherwise invisible, so the backdrop
    // and title behind the scene show through.
    _standardShadow = ShadowCatcherMaterial(
      shadowColor: _rgba(Palette.shadow),
      shadowIntensity: 0.34,
      aoStrength: 0,
    );
    for (final (floor, reach) in const [
      (ShadowFloor.wholeScreen, 80.0),
      (ShadowFloor.aroundSlab, shadowReach),
    ]) {
      final disc = MeshBuilder()
        ..polygon(
          [
            for (var i = 0; i < 48; i++)
              [
                math.cos(i * math.pi / 24) * reach,
                0,
                math.sin(i * math.pi / 24) * reach,
              ],
          ],
          0xffffff,
          const [0, -1, 0],
        );
      final node = Node(mesh: Mesh(_upload(disc.build()), _standardShadow))
        ..position = Vector3(0, -slabThickness - 0.01, 0)
        ..shadowCastingMode = ShadowCastingMode.off;
      _floors[floor] = node;
      scene.add(node);
    }

    _sun = _Sun()..setColor(_rgba(0xfff0d9));
    scene
      ..features = _shadowed
      ..directionalLight = _sun
      ..hemisphereLight = (HemisphereLight(intensity: 0.3)
        ..setSkyColor(_rgba(0xfff6e6))
        ..setGroundColor(_rgba(Palette.slabTop)))
      ..environmentIntensity = 0.6;
    apply(const RenderOptions());
  }

  void apply(RenderOptions options) {
    final light = options.look == Look.light;
    _sun
      ..fitSlab = light
      ..castsShadow = options.shadows
      ..shadowMapResolution = options.shadowSize
      ..shadowFilter = options.shadowFilter;
    scene
      ..maxGpuFramesInFlight = options.framesAhead
      ..renderScale = options.scale
      ..antiAliasingMode = options.smoothEdges
          ? AntiAliasingMode.auto
          : AntiAliasingMode.none;
    scene.toneMapping = light
        // The material has already done it.
        ? ToneMappingMode.linear
        : ToneMappingMode.pbrNeutral;
    _floors.forEach((floor, node) {
      node.visible = floor == options.floor;
      node.mesh!.primitives.single.material = light
          ? _groundShadow
          : _standardShadow;
    });
    // The merged mesh cannot leave houses out.
    final merged = options.merged && options.houses == 1;
    _merged.visible = merged;
    // The slab comes first and is always drawn.
    _fixed.first.visible = !merged;
    for (var i = 1; i < _fixed.length; i++) {
      _fixed[i].visible = !merged && i <= (_fixed.length - 1) * options.houses;
    }
    final (still, moving) = switch (options.look) {
      Look.standard => (_plain, _plain),
      Look.standardFull => (_city, _cityCut),
      Look.light => (_light, _lightCut),
    };
    for (final node in [_merged, ..._fixed]) {
      node.mesh!.primitives.single.material = still;
    }
    for (final node in _movers) {
      node.mesh!.primitives.single.material = moving;
    }
  }

  /// Moves the vehicles to where they are at [time] seconds, and the light to
  /// match a city turned by [yaw].
  void update({required double time, required double yaw}) {
    for (var i = 0; i < _movers.length; i++) {
      final (x, z) = testLanes[i ~/ Lane.vehicles].positionAt(
        i % Lane.vehicles,
        time,
      );
      _movers[i]
        ..position = Vector3(x, 0, z)
        ..visible = isOverSlab(x, z, _moverReach[i], cutHalf);
    }
    final (sx, sy, sz) = CameraRig.sunAt(yaw);
    _sun.direction = Vector3(sx, sy, sz);
    final turn = Vector4(math.cos(yaw), math.sin(yaw), 0, 0);
    _light.parameters.setVec4('turn', turn);
    _lightCut.parameters.setVec4('turn', turn);
    scene.environmentTransform = Matrix3.rotationY(yaw);
  }

  Camera camera(CameraRig rig, double yaw) {
    _sun.shadowMaxDistance = rig.shadowDistance;
    final (x, y, z) = rig.positionAt(yaw);
    return PerspectiveCamera(
      fovRadiansY: CameraRig.fieldOfView,
      position: Vector3(x, y, z),
      target: Vector3(0, rig.targetHeight, 0),
      fovNear: rig.near,
      fovFar: rig.far,
    );
  }

  /// Images shown twice because the GPU was behind.
  int get repeatedImages => scene.pacedFrameCount;

  /// What the renderer really drew, for the results.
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

  static MeshGeometry _upload(MeshData mesh) => MeshGeometry.fromArrays(
    positions: mesh.positions,
    normals: mesh.normals,
    colors: mesh.colors,
    retainCpuData: false,
  );

  static Rgba _rgba(int hex) => Rgba(
    ((hex >> 16) & 0xff) / 255,
    ((hex >> 8) & 0xff) / 255,
    (hex & 0xff) / 255,
  );
}
