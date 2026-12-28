import 'package:flutter_test/flutter_test.dart';
import 'package:tiny_cities/core/camera_rig.dart';
import 'package:tiny_cities/core/cities/kolkata.dart';
import 'package:tiny_cities/core/motion.dart';
import 'package:tiny_cities/core/spot.dart';

void main() {
  /// Where a point of the city shows in the picture, from -1 to 1.
  (double, double) seen(
    CameraRig rig,
    double yaw,
    (double, double, double) point,
  ) {
    final (px, py, pz) = rig.positionAt(yaw);
    final (dx, dy, dz) = (point.$1 - px, point.$2 - py, point.$3 - pz);
    double along((double, double, double) d) =>
        d.$1 * dx + d.$2 * dy + d.$3 * dz;
    final middle = rig.directionAt(0, 0, yaw);
    final right = rig.directionAt(1, 0, yaw), top = rig.directionAt(0, 1, yaw);
    (double, double, double) less(
      (double, double, double) a,
      (double, double, double) b,
    ) => (a.$1 - b.$1, a.$2 - b.$2, a.$3 - b.$3);
    double square((double, double, double) v) =>
        v.$1 * v.$1 + v.$2 * v.$2 + v.$3 * v.$3;
    final r = less(right, middle), t = less(top, middle);
    final depth = along(middle);
    return (along(r) / square(r) / depth, along(t) / square(t) / depth);
  }

  test('the middle of the picture is what the camera looks at', () {
    final rig = CameraRig(0.48, zoom: 2, shift: 3);
    for (final yaw in [CityMotion.home, 1.0]) {
      final (px, py, pz) = rig.positionAt(yaw);
      final (tx, ty, tz) = rig.targetAt(yaw);
      final (dx, dy, dz) = rig.directionAt(0, 0, yaw);
      expect(px + dx * rig.distance, closeTo(tx, 1e-6));
      expect(py + dy * rig.distance, closeTo(ty, 1e-6));
      expect(pz + dz * rig.distance, closeTo(tz, 1e-6));
    }
  });

  test('a tap on a landmark finds it, from its open side', () {
    final rig = CameraRig(0.48);
    for (final (name, quarters) in [
      ('Victoria Memorial', 0),
      ('Dakshineswar temple', 1),
      ('Howrah station', 2),
      ('Glass tower', 3),
    ]) {
      final yaw = CityMotion.home + quarters * CityMotion.quarter;
      final spot = Kolkata.spots.firstWhere((s) => s.name == name);
      final (across, up) = seen(rig, yaw, (spot.x, spot.y + 2, spot.z));
      expect(across.abs(), lessThan(1));
      final hit = Spot.firstHit(
        Kolkata.spots,
        rig.positionAt(yaw),
        rig.directionAt(across, up, yaw),
      );
      expect(hit?.name, name);
    }
  });

  test('a tap on the empty room finds nothing', () {
    final rig = CameraRig(0.48);
    expect(
      Spot.firstHit(
        Kolkata.spots,
        rig.positionAt(CityMotion.home),
        rig.directionAt(0, 0.95, CityMotion.home),
      ),
      isNull,
    );
  });

  test('every spot is the foot of something that was built', () {
    final anchors = Kolkata.build().still.anchors;
    for (final spot in Kolkata.spots) {
      var found = false;
      for (var i = 0; i < anchors.length && !found; i += 4) {
        found =
            (anchors[i] - spot.x).abs() < 1e-4 &&
            (anchors[i + 2] - spot.z).abs() < 1e-4;
      }
      expect(found, isTrue, reason: '${spot.name} at ${spot.x}, ${spot.z}');
    }
  });
}
