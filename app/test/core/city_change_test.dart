import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:tiny_cities/core/city.dart';
import 'package:tiny_cities/core/city_change.dart';
import 'package:tiny_cities/core/glide.dart';
import 'package:tiny_cities/core/motion.dart';

/// Runs a change frame by frame, the way the screen does.
class Show {
  Show() : change = CityChange(City.kolkata);

  final CityChange change;
  int opened = 0;
  bool ready = true;

  void run(double seconds) {
    for (var i = 0; i < (seconds * 60).round(); i++) {
      if (change.step(1 / 60, ready: ready)) opened++;
    }
  }

  /// With the first city open and at rest.
  static Show atRest() => Show()..run(6);
}

void main() {
  test('the first city opens by itself, with its title already there', () {
    final show = Show();
    expect(show.change.opacity, 0);
    expect(show.change.titleOpacity, 1);
    show.run(1 / 60);
    expect(show.opened, 1);
    expect(show.change.grown, closeTo(1 / 60, 1e-9));
    show.run(1);
    expect(show.change.opacity, greaterThan(0.95));
    expect(show.change.grown, closeTo(1 + 1 / 60, 1e-6));
    expect(show.change.titleOpacity, 1);
    show.run(5);
    expect(show.opened, 1);
    expect(show.change.busy, isFalse);
    expect(show.change.moving, isFalse);
  });

  test('the buildings sink 3.4 times as fast as they grow', () {
    final show = Show.atRest();
    expect(show.change.choose(City.mumbai), isTrue);
    expect(show.change.grown, 2.1);
    show.run(0.5);
    expect(show.change.grown, closeTo(2.1 - 0.5 * 3.4, 1e-9));
    show.run(0.15);
    expect(show.change.grown, 0);
    expect(show.opened, 1);
  });

  test('the picture and the title fade only after 0.26 seconds', () {
    final show = Show.atRest()..change.choose(City.mumbai);
    show.run(0.25);
    expect(show.change.opacity, closeTo(1, 1e-6));
    expect(show.change.titleOpacity, 1);
    show.run(0.4);
    expect(show.change.opacity, lessThan(0.06));
    expect(show.change.titleOpacity, 0);
    expect(show.change.cameraDistance, closeTo(1.07, 0.005));
  });

  test('the new city takes over after 0.66 seconds and grows in', () {
    final show = Show.atRest()..change.choose(City.mumbai);
    show.run(0.65);
    expect(show.change.shown, City.kolkata);
    show.run(0.05);
    expect(show.opened, 2);
    expect(show.change.shown, City.mumbai);
    expect(show.change.busy, isFalse);
    show.run(1.5);
    expect(show.change.opacity, greaterThan(0.99));
    expect(show.change.titleOpacity, 1);
    expect(show.change.cameraDistance, closeTo(1, 1e-3));
  });

  test('the colours change over 0.9 seconds, once nothing shows', () {
    final show = Show.atRest()..change.choose(City.mumbai);
    show.run(0.65);
    expect(show.change.backdrop, City.kolkata.colors.backdrop);
    expect(show.change.title, City.kolkata.colors.title);
    show.run(0.4);
    expect(show.change.backdrop, isNot(City.kolkata.colors.backdrop));
    expect(show.change.backdrop, isNot(City.mumbai.colors.backdrop));
    show.run(0.7);
    expect(show.change.backdrop, City.mumbai.colors.backdrop);
    expect(show.change.title, City.mumbai.colors.title);
  });

  test('the marker sets off at once and takes 0.6 seconds', () {
    final show = Show.atRest()..change.choose(City.shimla);
    expect(show.change.markerShare, 0);
    expect(
      (show.change.before, show.change.chosen),
      (City.kolkata, City.shimla),
    );
    show.run(0.2);
    expect(show.change.markerShare, inExclusiveRange(0.85, 1));
    show.run(0.42);
    expect(show.change.markerShare, 1);
    expect(show.change.labelShare, 1);
  });

  test('choosing the city on show does nothing', () {
    final show = Show.atRest();
    expect(show.change.choose(City.kolkata), isFalse);
    show.run(1);
    expect(show.opened, 1);
    expect(show.change.grown, greaterThan(6));
  });

  test('choosing during a change is ignored until the new city opens', () {
    final show = Show.atRest()..change.choose(City.mumbai);
    show.run(0.3);
    expect(show.change.choose(City.jaipur), isFalse);
    expect(show.change.choose(City.kolkata), isFalse);
    expect(show.change.chosen, City.mumbai);
    show.run(0.4);
    expect(show.change.shown, City.mumbai);
    // It is still growing, but may leave again.
    expect(show.change.choose(City.jaipur), isTrue);
    expect(show.change.grown, lessThan(0.1));
    show.run(6);
    expect(show.change.shown, City.jaipur);
    expect(show.change.backdrop, City.jaipur.colors.backdrop);
    expect(show.change.opacity, closeTo(1, 1e-3));
  });

  test('a city that is not ready is waited for on an empty screen', () {
    final show = Show.atRest()..change.choose(City.mumbai);
    show
      ..ready = false
      ..run(3);
    expect(show.change.empty, isTrue);
    expect(show.change.shown, City.kolkata);
    expect(show.change.opacity, closeTo(0, 1e-6));
    expect(show.change.titleOpacity, 0);
    show
      ..ready = true
      ..run(1 / 60);
    expect(show.change.shown, City.mumbai);
    expect(show.change.grown, closeTo(1 / 60, 1e-9));
    show.run(1);
    expect(show.change.opacity, greaterThan(0.95));
  });

  test('matches the concept frame by frame, turned and zoomed in', () {
    final change = CityChange(City.kolkata);
    final motion = CityMotion()..resize(393, 826);
    void frame() {
      if (change.step(1 / 60)) motion.open();
      motion.step(1 / 60);
    }

    for (var i = 0; i < 261; i++) {
      frame();
      if (i == 0) expect(motion.yaw, closeTo(-1.284625, 2e-6));
      if (i == 60) expect(motion.yaw, closeTo(-0.855668, 2e-6));
    }
    motion
      ..zoomBy(2)
      ..turnBy(2);
    for (var i = 0; i < 240; i++) {
      frame();
    }
    change.choose(City.mumbai);
    // Read off the concept while its clock was turned by hand: growth,
    // opacity, turn and zoom after so many frames.
    const seen = {
      1: (2.043333, 1.0, 2.356194, 2.0),
      15: (1.25, 1.0, 2.356194, 2.0),
      16: (1.193333, 0.979658, 2.356194, 2.0),
      18: (1.08, 0.861376, 2.356194, 2.0),
      21: (0.91, 0.626823, 2.356194, 2.0),
      31: (0.343333, 0.139453, 2.356194, 2.0),
      39: (0.0, 0.034203, 2.356194, 2.0),
      40: (0.016667, 0.0, 1.848817, 1.0),
      42: (0.05, 0.006187, 1.796168, 1.0),
      46: (0.116667, 0.104598, 1.588019, 1.0),
      61: (0.366667, 0.608404, 0.528524, 1.0),
      81: (0.7, 0.912393, -0.339998, 1.0),
      101: (1.033333, 0.98346, -0.654348, 1.0),
      160: (2.016667, 0.999917, -0.782858, 1.0),
    };
    for (var i = 1; i <= 160; i++) {
      frame();
      final numbers = seen[i];
      if (numbers == null) continue;
      final (grown, opacity, yaw, zoom) = numbers;
      expect(change.grown, closeTo(grown, 2e-6), reason: 'growth at $i');
      expect(change.opacity, closeTo(opacity, 1e-4), reason: 'opacity at $i');
      expect(motion.yaw, closeTo(yaw, 1e-4), reason: 'turn at $i');
      expect(motion.zoom, closeTo(zoom, 1e-4), reason: 'zoom at $i');
    }
  });

  test('the title and colours match the concept frame by frame', () {
    final show = Show()..run(4);
    show.change.choose(City.mumbai);
    show.run(6);
    show.change.choose(City.jaipur);
    const seen = {
      17: (0xcfe0e6, 0x83a9b8, 0.969244),
      24: (0xcfe0e6, 0x83a9b8, 0.345524),
      36: (0xcfe0e6, 0x83a9b8, 0.0012457),
      41: (0xcfe0e6, 0x84a9b8, 0.0307563),
      44: (0xd1e0e5, 0x87a8b5, 0.273584),
      50: (0xd8dedf, 0x97a4aa, 0.777666),
      60: (0xe6dcd6, 0xb39c96, 0.998754),
      70: (0xeedad1, 0xc4978a, 1.0),
      100: (0xf3d9cd, 0xcf9482, 1.0),
    };
    for (var i = 1; i <= 100; i++) {
      show.run(1 / 60);
      final numbers = seen[i];
      if (numbers == null) continue;
      final (backdrop, title, opacity) = numbers;
      expect(show.change.titleOpacity, closeTo(opacity, 1e-4), reason: '$i');
      for (final (now, then) in [
        (show.change.backdrop, backdrop),
        (show.change.title, title),
      ]) {
        for (final shift in const [16, 8, 0]) {
          final apart = ((now >> shift) & 0xff) - ((then >> shift) & 0xff);
          expect(apart.abs(), lessThanOrEqualTo(1), reason: 'colours at $i');
        }
      }
    }
  });

  test('a curve runs from 0 to 1 without turning back', () {
    for (final pace in const [Pace.ease, Pace.slide]) {
      expect((pace.at(-1), pace.at(0), pace.at(1), pace.at(2)), (0, 0, 1, 1));
      var before = 0.0;
      for (var i = 1; i < 100; i++) {
        final now = pace.at(i / 100);
        expect(now, greaterThanOrEqualTo(before));
        before = now;
      }
    }
    // The browser's own value half way.
    expect(Pace.ease.at(0.5), closeTo(0.8024, 1e-3));
  });

  test('a glide interrupted half way carries on from there', () {
    final glide = Glide(const [0], seconds: 1)..to(const [10]);
    glide.step(0.3);
    final middle = glide.values.first;
    glide.to(const [0]);
    expect(glide.values.first, closeTo(middle, 1e-9));
    var highest = 0.0;
    for (var i = 0; i < 60; i++) {
      glide.step(1 / 60);
      highest = math.max(highest, glide.values.first);
    }
    expect(highest, lessThanOrEqualTo(middle));
    glide.step(0.01);
    expect(glide.values, [0]);
    expect(glide.moving, isFalse);
  });
}
