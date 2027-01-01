import 'package:flutter_test/flutter_test.dart';
import 'package:tiny_cities/core/motion.dart';

/// A phone's screen, and a clock that runs with the frames.
class Hand {
  Hand() {
    motion.resize(393, 825);
  }

  final motion = CityMotion();
  double time = 0;

  void wait(double seconds) {
    for (var i = 0; i < (seconds * 60).round(); i++) {
      time += 1 / 60;
      motion.step(1 / 60);
    }
  }

  /// Drags by ([dx], [dy]) over [frames] frames and lets go.
  void drag(double dx, double dy, {int frames = 10, double rest = 0}) {
    motion.press(1, 200, 400, time);
    for (var i = 1; i <= frames; i++) {
      wait(1 / 60);
      motion.move(1, 200 + dx * i / frames, 400 + dy * i / frames, time);
    }
    wait(rest);
    motion.release(1, time);
  }

  bool tap() {
    motion.press(1, 200, 400, time);
    wait(0.05);
    return motion.release(1, time);
  }

  void pinch(double from, double to) {
    motion
      ..press(1, 200 - from / 2, 400, time)
      ..press(2, 200 + from / 2, 400, time);
    for (var i = 0; i <= 10; i++) {
      final spread = from + (to - from) * i / 10;
      motion
        ..move(1, 200 - spread / 2, 400, time)
        ..move(2, 200 + spread / 2, 400, time);
      wait(1 / 60);
    }
    motion
      ..release(1, time)
      ..release(2, time);
  }

  /// Quarter turns away from the first view.
  double get quarters => (motion.yaw - CityMotion.home) / CityMotion.quarter;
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

  test('a small drag settles back to the first view', () {
    final hand = Hand()..drag(60, 0, rest: 0.2);
    expect(hand.quarters, greaterThan(0.1));
    hand.wait(4);
    expect(hand.quarters, closeTo(0, 1e-4));
  });

  test('a flick carries on to the next corner view', () {
    final hand = Hand()
      ..drag(110, 0, frames: 6)
      ..wait(4);
    expect(hand.quarters, closeTo(hand.quarters.roundToDouble(), 1e-4));
    expect(hand.quarters.round(), greaterThanOrEqualTo(1));
  });

  test('the city keeps up with the finger', () {
    final hand = Hand()..motion.press(1, 0, 400, 0);
    hand.motion.move(1, 393, 400, 0.5);
    hand.wait(0.5);
    // Across the whole screen is 2.7 radians.
    expect(hand.motion.yaw - CityMotion.home, closeTo(2.7, 1e-3));
  });

  test('two taps zoom in and two more zoom out', () {
    final hand = Hand();
    expect(hand.tap(), isTrue);
    hand.wait(0.1);
    expect(hand.tap(), isFalse);
    hand.wait(2);
    expect(hand.motion.zoom, closeTo(2.1, 1e-4));
    hand
      ..tap()
      ..wait(0.1)
      ..tap()
      ..wait(2);
    expect(hand.motion.zoom, closeTo(1, 1e-4));
  });

  test('two slow taps do not zoom', () {
    final hand = Hand();
    expect(hand.tap(), isTrue);
    hand.wait(0.4);
    expect(hand.tap(), isTrue);
    hand.wait(1);
    expect(hand.motion.zoom, 1);
  });

  test('pinching zooms within its limits and is never a tap', () {
    final hand = Hand()
      ..pinch(100, 200)
      ..wait(2);
    expect(hand.motion.zoom, closeTo(2, 0.01));
    hand
      ..pinch(50, 350)
      ..wait(2);
    expect(hand.motion.zoom, closeTo(CityMotion.maxZoom, 1e-3));
    hand
      ..pinch(350, 20)
      ..wait(2);
    expect(hand.motion.zoom, closeTo(CityMotion.minZoom, 1e-3));
  });

  test('zoomed in, a finger slides the view and nothing snaps', () {
    final hand = Hand();
    hand.motion.zoomBy(2.1);
    hand
      ..wait(2)
      ..drag(60, -200, rest: 0.2)
      ..wait(4);
    expect(hand.motion.shift, closeTo(200 / 825 * 44 / 2.1, 0.02));
    expect(hand.quarters.abs(), inExclusiveRange(0.05, 0.45));
    // Zooming out brings the view back to the middle.
    hand.motion.zoomBy(0.4);
    hand.wait(3);
    expect(hand.motion.shift, closeTo(0, 1e-4));
  });

  test('up and down does nothing until zoomed in', () {
    final hand = Hand()
      ..drag(0, 200)
      ..wait(1);
    expect(hand.motion.shift, 0);
    expect(hand.motion.tilt, 0);
  });

  test('the hint goes once the city has been dragged, not tapped', () {
    final hand = Hand()..tap();
    expect(hand.motion.discovered, isFalse);
    hand.drag(20, 0);
    expect(hand.motion.discovered, isTrue);
  });

  test('opening ends in the first view', () {
    final hand = Hand();
    hand.motion.open();
    expect(hand.motion.yaw, closeTo(CityMotion.home - 0.5, 1e-9));
    hand.wait(5);
    expect(hand.quarters, closeTo(0, 1e-4));
  });

  test('opening again turns back from any side and drops the zoom', () {
    final hand = Hand();
    hand.motion.turnBy(2);
    hand.motion.zoomBy(2);
    hand.wait(4);
    final before = hand.motion.yaw;
    hand.motion.open();
    expect(hand.motion.yaw, closeTo(before - 0.5, 1e-9));
    expect(hand.motion.zoom, 1);
    expect(hand.motion.shift, 0);
    hand.wait(5);
    expect(hand.quarters, closeTo(0, 1e-4));
    expect(hand.motion.zoom, closeTo(1, 1e-9));
  });

  test('a finger taken over by the system does not leave the city held', () {
    final hand = Hand();
    hand.motion
      ..press(1, 200, 400, 0)
      ..move(1, 230, 400, 0.02);
    expect(hand.motion.release(1, 0.03, cancelled: true), isFalse);
    hand.wait(5);
    expect(hand.quarters, closeTo(hand.quarters.roundToDouble(), 1e-4));
  });

  test('spinning keeps a steady speed, then comes to rest', () {
    final hand = Hand();
    for (var i = 0; i < 60; i++) {
      hand.motion.spin(1, 1 / 60);
    }
    expect(hand.motion.yaw, closeTo(CityMotion.home + 1, 1e-9));
    hand.motion.rest();
    hand.wait(5);
    expect(hand.quarters, closeTo(1, 1e-4));
  });
}
