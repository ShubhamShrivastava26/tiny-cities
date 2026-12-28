import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:tiny_cities/core/camera_rig.dart';
import 'package:tiny_cities/core/sun_box.dart';
import 'package:tiny_cities/core/test_layout.dart';

void main() {
  List<double> project(List<double> m, double x, double y, double z) => [
    for (var row = 0; row < 3; row++)
      m[row] * x + m[4 + row] * y + m[8 + row] * z + m[12 + row],
  ];

  test('holds everything that casts a shadow, at every angle', () {
    for (var i = 0; i < 48; i++) {
      final (dx, dy, dz) = CameraRig.sunAt(i * math.pi / 24);
      final m = SunBox.matrix(dx, dy, dz, 1024);
      for (final x in const [-slabHalf, slabHalf]) {
        for (final z in const [-slabHalf, slabHalf]) {
          for (final y in const [-slabThickness, 7.0]) {
            final [u, v, depth] = project(m, x, y, z);
            // The shader ignores the outer 1% of the map.
            expect(u.abs(), lessThan(0.98));
            expect(v.abs(), lessThan(0.98));
            expect(depth, inInclusiveRange(0, 1));
          }
        }
      }
    }
  });

  test('points along one sun ray land on the same spot', () {
    final (dx, dy, dz) = CameraRig.sunAt(0.7);
    final m = SunBox.matrix(dx, dy, dz, 1024);
    final near = project(m, 1, 5, 2);
    final far = project(m, 1 + dx * 0.1, 5 + dy * 0.1, 2 + dz * 0.1);
    expect(far[0], closeTo(near[0], 1e-9));
    expect(far[1], closeTo(near[1], 1e-9));
    expect(far[2], greaterThan(near[2]));
  });
}
