import 'package:flutter_test/flutter_test.dart';
import 'package:tiny_cities/core/test_layout.dart';
import 'package:tiny_cities/core/traffic.dart';

void main() {
  test('vehicles move at the lane speed in the lane direction', () {
    for (final lane in testLanes) {
      final (x0, z0) = lane.positionAt(1, 0);
      final (x1, z1) = lane.positionAt(1, 0.1);
      final moved = lane.alongX ? x1 - x0 : z1 - z0;
      expect(moved, closeTo(lane.direction * 0.15, 1e-9));
    }
  });

  test('vehicles only jump back when they are clear of the slab', () {
    for (final lane in testLanes) {
      for (var i = 0; i < Lane.vehicles; i++) {
        var last = lane.positionAt(i, 0);
        for (var t = 0.05; t < 30; t += 0.05) {
          final now = lane.positionAt(i, t);
          final jump = (now.$1 - last.$1).abs() + (now.$2 - last.$2).abs();
          if (jump > 1) {
            expect(last.$1.abs() + last.$2.abs(), greaterThan(slabHalf + 2));
          }
          last = now;
        }
      }
    }
  });

  test('a vehicle is drawn until its last part has left the slab', () {
    expect(isOverSlab(13.5, 0.5, 0.75, cutHalf), isTrue);
    expect(isOverSlab(13.8, 0.5, 0.75, cutHalf), isFalse);
    expect(isOverSlab(0.5, -13.8, 0.75, cutHalf), isFalse);
  });

  test('crossing vehicles never touch', () {
    for (var t = 0.0; t < 24; t += 0.02) {
      final along = <(double, double)>[], across = <(double, double)>[];
      for (final lane in testLanes) {
        for (var i = 0; i < Lane.vehicles; i++) {
          (lane.alongX ? along : across).add(lane.positionAt(i, t));
        }
      }
      for (final a in along) {
        for (final b in across) {
          // Longest and widest boxes in the scene.
          final overlap =
              (a.$1 - b.$1).abs() < (1.74 + 0.75) / 2 &&
              (a.$2 - b.$2).abs() < (1.74 + 0.75) / 2;
          expect(overlap, isFalse, reason: 'at $t: $a and $b');
        }
      }
    }
  });
}
