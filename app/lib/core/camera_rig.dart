import 'dart:math' as math;

/// Frames the slab the way the concept does. A [zoom] above 1 comes closer,
/// and [shift] slides the view towards the front of the room.
class CameraRig {
  CameraRig(double aspect, {this.zoom = 1, this.shift = 0})
    : slim = aspect < 0.8,
      distance =
          math.max(
            (aspect < 0.8 ? 39.5 : 44) / 2 / _tan / aspect,
            (aspect < 0.8 ? 40 : 36) / 2 / _tan,
          ) /
          zoom;

  static const fieldOfView = 12 * math.pi / 180;
  static final _tan = math.tan(fieldOfView / 2);

  /// How far the slab, its houses and its shadow reach in front of and behind
  /// the point the camera looks at.
  static const reach = 28.0;

  /// The renderer fades shadows out over the last tenth of their distance.
  static const shadowFade = 0.1;

  final bool slim;
  final double distance;
  final double zoom, shift;

  double get pitch => slim ? 0.62 : 0.56;

  /// The height the camera looks at, which rises as it comes closer.
  double get targetHeight {
    final wide = slim ? 0.6 : 0.9;
    return wide + (1.2 - wide) * (1 - 1 / zoom);
  }

  double get near => math.max(4, distance - reach - shift.abs());
  double get far => distance + 90;

  /// Far enough that the fade only starts behind the scene.
  double get shadowDistance => (distance + reach) / (1 - shadowFade);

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
