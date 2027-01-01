import 'dart:math' as math;

/// Frames the slab the way the concept does. A [zoom] above 1 comes closer,
/// and [shift] slides the view towards the front of the room. An [away] above 1
/// stands further back without counting as zoom.
class CameraRig {
  CameraRig(
    this.aspect, {
    this.zoom = 1,
    this.shift = 0,
    this.tilt = 0,
    double away = 1,
  }) : slim = aspect < 0.8,
       distance =
           math.max(
             (aspect < 0.8 ? 39.5 : 44) / 2 / _tan / aspect,
             (aspect < 0.8 ? 40 : 36) / 2 / _tan,
           ) /
           zoom *
           away;

  static const fieldOfView = 12 * math.pi / 180;
  static final _tan = math.tan(fieldOfView / 2);

  /// How far the slab, its houses and its shadow reach in front of and behind
  /// the point the camera looks at.
  static const reach = 28.0;

  /// The renderer fades shadows out over the last tenth of their distance.
  static const shadowFade = 0.1;

  /// Width of the picture over its height.
  final double aspect;
  final bool slim;
  final double distance;
  final double zoom, shift;

  /// Radians added to the usual angle.
  final double tilt;

  double get pitch => (slim ? 0.62 : 0.56) + tilt;

  /// The height the camera looks at, which rises as it comes closer.
  double get targetHeight {
    final wide = slim ? 0.6 : 0.9;
    return wide + (1.2 - wide) * (1 - 1 / zoom);
  }

  double get near => math.max(4, distance - reach - shift.abs());
  double get far => distance + 90;

  /// Far enough that the fade only starts behind the scene.
  double get shadowDistance => (distance + reach) / (1 - shadowFade);

  /// How much of the scene one point covers in a picture [height] points high.
  double sizeOfPoint(double height) => distance * _tan * 2 / height;

  /// The camera orbits instead of the city turning, so world space stays fixed
  /// to the slab. A city yaw of `a` is the same picture as the camera and sun
  /// going round by `-a`.
  (double, double, double) positionAt(double yaw) {
    final (x, z) = orbit(0, math.cos(pitch) * distance + shift, yaw);
    return (x, math.sin(pitch) * distance + targetHeight, z);
  }

  /// The point the camera looks at.
  (double, double, double) targetAt(double yaw) {
    final (x, z) = orbit(0, shift, yaw);
    return (x, targetHeight, z);
  }

  /// The direction seen at ([across], [up]) in the picture, which run from -1
  /// to 1, starting from [positionAt].
  (double, double, double) directionAt(double across, double up, double yaw) {
    final side = across * _tan * aspect, rise = up * _tan;
    final (x, z) = orbit(side, -math.cos(pitch) - rise * math.sin(pitch), yaw);
    return (x, -math.sin(pitch) + rise * math.cos(pitch), z);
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
