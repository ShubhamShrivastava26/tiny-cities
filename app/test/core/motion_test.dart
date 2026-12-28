import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:tiny_cities/core/motion.dart';

void settle(TurnMotion motion) {
  for (var i = 0; i < 300; i++) {
    motion.step(1 / 60);
  }
}

void main() {
  test('the spring lands in the same place at any frame rate', () {
    final slow = Spring(0), fast = Spring(0);
    for (var i = 0; i < 30; i++) {
      slow.step(1, 4.6, 1 / 30);
    }
    for (var i = 0; i < 120; i++) {
      fast.step(1, 4.6, 1 / 120);
    }
    expect(slow.value, closeTo(fast.value, 1e-9));
    expect(slow.velocity, closeTo(fast.velocity, 1e-9));
  });

  test('the spring never overshoots from rest', () {
    final spring = Spring(0);
    for (var i = 0; i < 300; i++) {
      spring.step(1, 4.6, 1 / 60);
      expect(spring.value, lessThanOrEqualTo(1));
    }
    expect(spring.value, closeTo(1, 1e-6));
  });

  test('a small drag settles back to the home view', () {
    final motion = TurnMotion()..press();
    motion.drag(0.05, 1 / 60, slim: true);
    motion.step(1 / 60);
    motion.release(stopped: true);
    settle(motion);
    expect(motion.yaw, closeTo(TurnMotion.home, 1e-6));
  });

  test('a flick carries on to the next corner view', () {
    final motion = TurnMotion()..press();
    for (var i = 0; i < 6; i++) {
      motion.drag(0.03, 1 / 60, slim: true);
      motion.step(1 / 60);
    }
    motion.release();
    settle(motion);
    final turned = (motion.yaw - TurnMotion.home) / (math.pi / 2);
    expect(turned, greaterThan(0.5));
    expect(turned, closeTo(turned.roundToDouble(), 1e-6));
  });

  test('spinning keeps a steady speed', () {
    final motion = TurnMotion();
    for (var i = 0; i < 60; i++) {
      motion.spin(0.5, 1 / 60);
    }
    expect(motion.yaw, closeTo(TurnMotion.home + 0.5, 1e-9));
  });

  test('letting go after spinning settles into a corner view', () {
    final motion = TurnMotion()..spin(1, 1);
    motion.release(stopped: true);
    settle(motion);
    expect(motion.yaw, closeTo(TurnMotion.home + math.pi / 2, 1e-6));
    expect(motion.moving, isFalse);
  });
}
