import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:tiny_cities/core/studio_light.dart';

AmbientLight _light(StudioRoom room, {double sky = 0}) => AmbientLight.from(
  room,
  roomStrength: 1,
  sky: 0xffffff,
  ground: 0x000000,
  skyStrength: sky,
);

void main() {
  test('an evenly lit room lights every side the same', () {
    final light = _light(
      StudioRoom(top: 0xffffff, horizon: 0xffffff, low: 0xffffff, panels: []),
    );
    for (final (x, y, z) in const [(1.0, 0.0, 0.0), (0.0, -1.0, 0.0)]) {
      for (final channel in light.facing(x, y, z)) {
        expect(channel, closeTo(1, 0.01));
      }
    }
  });

  test('matches adding up the room directly', () {
    final room = StudioRoom.day(backdrop: 0xf2e4cd, slabTop: 0xecd9bb);
    final light = _light(room);
    for (final (x, y, z) in const [
      (0.0, 1.0, 0.0),
      (1.0, 0.0, 0.0),
      (-0.6, 0.0, 0.8),
    ]) {
      const samples = 40000;
      final golden = math.pi * (3 - math.sqrt(5));
      var sum = 0.0;
      for (var i = 0; i < samples; i++) {
        final v = 1 - (2 * i + 1) / samples;
        final r = math.sqrt(1 - v * v);
        final (u, w) = (math.cos(golden * i) * r, math.sin(golden * i) * r);
        sum += room.radiance(u, v, w)[0] * math.max(0, u * x + v * y + w * z);
      }
      expect(light.facing(x, y, z)[0], closeTo(sum * 4 / samples, 0.03));
    }
  });

  test('panels glow only where they are', () {
    final room = StudioRoom.day(backdrop: 0xf2e4cd, slabTop: 0xecd9bb);
    final away = math.sqrt(12 * 12 + 9 * 9 + 6 * 6);
    expect(room.radiance(-12 / away, 9 / away, 6 / away)[0], 3.2);
    expect(room.radiance(0, 0, -1)[0], lessThan(1));
  });

  test('the sky light comes from above', () {
    final dark = StudioRoom(top: 0, horizon: 0, low: 0, panels: []);
    final light = _light(dark, sky: math.pi);
    expect(light.facing(0, 1, 0)[0], closeTo(1, 1e-6));
    expect(light.facing(0, -1, 0)[0], closeTo(0, 1e-6));
    expect(light.facing(1, 0, 0)[0], closeTo(0.5, 1e-6));
  });
}
