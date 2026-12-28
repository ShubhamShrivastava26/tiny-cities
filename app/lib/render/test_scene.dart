import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/foundation.dart';
import 'package:flutter_scene/scene.dart' hide MeshData;
import 'package:vector_math/vector_math.dart';

import '../core/camera_rig.dart';
import '../core/mesh_builder.dart';
import '../core/occlusion_map.dart';
import '../core/palette.dart';
import '../core/test_layout.dart';
import '../core/traffic.dart';

/// How much of the invisible floor that catches the shadow is drawn.
enum ShadowFloor { wholeScreen, aroundSlab, none }

/// What one run of the test draws.
class RenderOptions {
  const RenderOptions({
    this.shadows = true,
    this.fullLook = false,
    this.floor = ShadowFloor.wholeScreen,
    this.shadowSize = 2048,
    this.shadowFilter = DirectionalShadowFilter.bilinearPcf,
    this.scale = 1,
    this.smoothEdges = true,
    this.houses = 1,
  });

  final bool shadows;

  /// Adds the baked occlusion and the clean cut at the slab edge.
  final bool fullLook;

  final ShadowFloor floor;

  /// Width of the shadow map in texels.
  final int shadowSize;
  final DirectionalShadowFilter shadowFilter;

  /// Resolution as a share of the screen's own.
  final double scale;
  final bool smoothEdges;

  /// Share of the houses drawn.
  final double houses;
}

final _shadowed = SceneFeatures.define(const {SceneFeature.shadows});

/// The renderer test's scene. Nothing outside this folder touches the 3D
/// package.
class TestScene {
  TestScene._(this._plain, this._city, this._cityCut);

  final Scene scene = Scene();
  final PhysicallyBasedMaterial _plain;
  final FmatMaterial _city;
  final FmatMaterial _cityCut;
  final List<Node> _fixed = [];
  final List<Node> _movers = [];
  final Map<ShadowFloor, Node> _floors = {};
  late final DirectionalLight _sun;
  late final int triangleCount;

  static Future<TestScene> load() async {
    await Scene.initializeStaticResources();
    final city = await loadFmatMaterial('assets/materials/city.fmat');
    final cityCut = await loadFmatMaterial('assets/materials/city_cut.fmat');
    // Built away from the UI thread, except on the web, which has only one.
    final (layout, heights) = await compute(_build, null);
    return TestScene._(
      PhysicallyBasedMaterial()
        ..metallicFactor = 0
        ..roughnessFactor = 0.86,
      city,
      cityCut,
    ).._assemble(layout, heights);
  }

  static (TestLayout, Uint16List) _build(void _) {
    final layout = TestLayout.build();
    return (layout, toHalfFloats(OcclusionMap.bake(layout.fixed).texels));
  }

  void _assemble(TestLayout layout, Uint16List heights) {
    triangleCount = layout.triangleCount;
    const size = OcclusionMap.defaultSize;
    final map = Texture2D.fromData(
      heights,
      size,
      size,
      format: DataTextureFormat.rgba16Float,
      sampling: TextureSampling.data,
    );
    for (final material in [_city, _cityCut]) {
      material.parameters
        ..setTextureSource('occlusion_map', map)
        ..setColor('occlusion_color', _rgba(Palette.occlusion));
    }
    _cityCut.parameters.setColor('cap_color', _rgba(Palette.slabTop));

    for (final mesh in layout.fixed) {
      final node = Node(mesh: Mesh(_upload(mesh), _plain))..shadowStatic = true;
      _fixed.add(node);
      scene.add(node);
    }
    for (final mesh in layout.movers) {
      final node = Node(mesh: Mesh(_upload(mesh), _plain));
      _movers.add(node);
      scene.add(node);
    }

    // Catches the city's shadow and is otherwise invisible, so the backdrop
    // and title behind the scene show through.
    final catcher = ShadowCatcherMaterial(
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
      final node = Node(mesh: Mesh(_upload(disc.build()), catcher))
        ..position = Vector3(0, -slabThickness - 0.01, 0)
        ..shadowCastingMode = ShadowCastingMode.off;
      _floors[floor] = node;
      scene.add(node);
    }

    _sun = DirectionalLight(
      intensity: 3.5,
      castsShadow: true,
      shadowCascadeCount: 1,
      shadowMapResolution: 2048,
      shadowFilter: DirectionalShadowFilter.bilinearPcf,
      shadowSoftness: 0.16,
      shadowDepthBias: 0.03,
      shadowNormalBias: 0.05,
    )..setColor(_rgba(0xfff0d9));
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
    _sun
      ..castsShadow = options.shadows
      ..shadowMapResolution = options.shadowSize
      ..shadowFilter = options.shadowFilter;
    scene
      ..renderScale = options.scale
      ..antiAliasingMode = options.smoothEdges
          ? AntiAliasingMode.auto
          : AntiAliasingMode.none;
    _floors.forEach((floor, node) => node.visible = floor == options.floor);
    // The slab comes first and is always drawn.
    for (var i = 1; i < _fixed.length; i++) {
      _fixed[i].visible = i <= (_fixed.length - 1) * options.houses;
    }
    for (final node in _fixed) {
      node.mesh!.primitives.single.material = options.fullLook ? _city : _plain;
    }
    for (final node in _movers) {
      node.mesh!.primitives.single.material = options.fullLook
          ? _cityCut
          : _plain;
    }
  }

  /// Moves the vehicles to where they are at [time] seconds, and the light to
  /// match a city turned by [yaw].
  void update({
    required double time,
    required double yaw,
    required bool turning,
  }) {
    for (var i = 0; i < _movers.length; i++) {
      final (x, z) = testLanes[i ~/ Lane.vehicles].positionAt(
        i % Lane.vehicles,
        time,
      );
      _movers[i].position = Vector3(x, 0, z);
    }
    final (sx, sy, sz) = CameraRig.sunAt(yaw);
    _sun
      ..direction = Vector3(sx, sy, sz)
      // Reusing the still city's shadow only pays off while the sun is still.
      ..cacheStaticShadows = !turning;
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
