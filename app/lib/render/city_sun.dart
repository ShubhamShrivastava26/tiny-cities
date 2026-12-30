import 'package:flutter_scene/scene.dart';
import 'package:vector_math/vector_math.dart';

import '../core/sun_box.dart';

/// The sun, with its shadow map fitted to the slab instead of the view.
class CitySun extends DirectionalLight {
  CitySun({this.radius = SunBox.slabRadius})
    : super(
        castsShadow: true,
        shadowCascadeCount: 1,
        shadowMapResolution: 1024,
        shadowFilter: DirectionalShadowFilter.bilinearPcf,
        shadowSoftness: 0.16,
        shadowDepthBias: 0.03,
        shadowNormalBias: 0.05,
        // Reusing the still city's shadow saves triangles, but freezes the
        // picture for up to 80 ms several times a minute.
        cacheStaticShadows: false,
      );

  /// Half the width of the space the shadow map covers.
  final double radius;

  @override
  List<ShadowCascade> computeCascades(
    Camera camera,
    double aspectRatio, [
    Vector3? worldDirection,
  ]) {
    final d = worldDirection ?? direction;
    return [
      ShadowCascade(
        lightSpaceMatrix: Matrix4.fromList(
          SunBox.matrix(d.x, d.y, d.z, shadowMapResolution, radius: radius),
        ),
        splitDistance: shadowMaxDistance,
        boxSize: radius * 2,
        center: Vector3(0, SunBox.centreHeight, 0),
        radius: radius,
      ),
    ];
  }
}
