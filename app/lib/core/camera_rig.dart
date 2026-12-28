import 'dart:math' as math;

/// Frames the slab the way the concept does.
class CameraRig {
  CameraRig(double aspect)
    : slim = aspect < 0.8,
      distance = math.max(
        (aspect < 0.8 ? 39.5 : 44) / 2 / _tan / aspect,
        (aspect < 0.8 ? 40 : 36) / 2 / _tan,
      );

  static const fieldOfView = 12 * math.pi / 180;
  static final _tan = math.tan(fieldOfView / 2);

  /// How far the slab, its houses and its shadow reach in front of and behind
  /// the point the camera looks at.
  static const reach = 28.0;

  /// The renderer fades shadows out over the last tenth of their distance.
  static const shadowFade = 0.1;

  final bool slim;
  final double distance;

  double get pitch => slim ? 0.62 : 0.56;
  double get targetHeight => slim ? 0.6 : 0.9;
  double get near => distance - reach;
  double get far => distance + 90;

  /// Far enough that the fade only starts behind the scene.
  double get shadowDistance => (distance + reach) / (1 - shadowFade);

  /// The camera orbits instead of the city turning, so world space stays fixed
  /// to the slab. A city yaw of `a` is the same picture as the camera and sun
  /// going round by `-a`.
  (double, double, double) positionAt(double yaw) {
    final (x, z) = orbit(0, math.cos(pitch) * distance, yaw);
    return (x, math.sin(pitch) * distance + targetHeight, z);
  }

  /// Direction the sunlight travels.
  static (double, double, double) sunAt(double yaw) {
    final (x, z) = orbit(30, -14, yaw);
    return (x, -34, z);
  }

  static (double, double) orbit(double x, double z, double yaw) {
    final c = math.cos(yaw), s = math.sin(yaw);
    return (x * c - z * s, x * s + z * c);
  }
}
