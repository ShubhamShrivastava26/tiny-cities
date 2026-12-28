import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:tiny_cities/core/camera_rig.dart';
import 'package:tiny_cities/core/cities/speed_city.dart';
import 'package:tiny_cities/core/slab.dart';

void main() {
  test('the whole slab fits a phone at every angle', () {
    final rig = CameraRig(9 / 20);
    final halfWidth =
        math.tan(CameraRig.fieldOfView / 2) * 9 / 20 * rig.distance;
    expect(halfWidth, greaterThan(slabHalf * math.sqrt2));
  });

  test('turning the city is the same picture as orbiting the camera', () {
    final rig = CameraRig(0.5);
    final (hx, hy, hz) = rig.positionAt(0);
    expect(hx, closeTo(0, 1e-9));
    for (final yaw in [0.3, -math.pi / 4, 2.0]) {
      final (cx, cy, cz) = rig.positionAt(yaw);
      expect(cy, hy);
      // Turn a point with the city, then measure it from the still camera.
      const px = 3.0, py = 1.0, pz = -5.0;
      final tx = px * math.cos(yaw) + pz * math.sin(yaw);
      final tz = -px * math.sin(yaw) + pz * math.cos(yaw);
      double square(double v) => v * v;
      final turned = square(tx - hx) + square(py - hy) + square(tz - hz);
      final orbited = square(px - cx) + square(py - cy) + square(pz - cz);
      expect(orbited, closeTo(turned, 1e-6));
    }
  });

  test('shadows are at full strength across the whole scene', () {
    for (final aspect in [0.45, 0.6, 1.8]) {
      final rig = CameraRig(aspect);
      final fadeStart = rig.shadowDistance * (1 - CameraRig.shadowFade);
      expect(fadeStart, greaterThanOrEqualTo(rig.distance + 27.9));
      expect(rig.near, greaterThan(0));
    }
  });

  test('the whole shadow falls within its reach', () {
    // Sunlight drops 34 units for every 33.1 it travels sideways.
    final (sx, sy, sz) = CameraRig.sunAt(0);
    final slope = math.sqrt(sx * sx + sz * sz) / -sy;
    final p = SpeedCity.build().still.positions;
    var furthest = 0.0;
    for (var i = 0; i < p.length; i += 3) {
      final out = math.sqrt(p[i] * p[i] + p[i + 2] * p[i + 2]);
      furthest = math.max(furthest, out + (p[i + 1] + slabThickness) * slope);
    }
    expect(furthest, lessThan(shadowReach));
  });
}
