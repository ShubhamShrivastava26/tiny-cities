import 'dart:math' as math;

import '../affine.dart';
import '../city_model.dart';
import '../kit/trees.dart';
import '../kit/vehicles.dart';
import '../mesh_builder.dart';
import '../mover.dart';
import '../palette.dart';
import '../planting.dart';
import '../seeded_random.dart';
import '../slab.dart';
import 'kit_city.dart';
import 'kolkata.dart';

/// The speed test's city: Kolkata's slab and traffic, filled with houses until
/// it weighs as much as the heaviest city in the concept, plus Jaipur's
/// animals, balloons and kites, so it also has more movers than any of them.
abstract final class SpeedCity {
  static List<Mover> movers() => [
    ...Kolkata.movers(),
    for (var i = 0; i < 4; i++)
      Mover((k) => i < 2 ? k.elephant() : k.camel(), (time) {
        final along = (time * 0.3 + i * 2.4) % 10;
        return Affine.place(
          3.6,
          0.09 + 0.028 * (1 - math.cos(time * 2.6 + i * 1.4)),
          1.4 + along,
          roll: 0.02 * math.sin(time * 1.3 + i * 1.4),
          scaleX: _animal,
          scaleY: _animal,
          scaleZ: _animal,
        );
      }),
    for (final (i, (x, y, z, color)) in const [
      (-14.8, 8.5, 8.6, Palette.coral),
      (14.6, 9.5, -2.0, Palette.ochre),
    ].indexed)
      Mover(
        (k) => k.balloon([color, Palette.paper]),
        (time) => Affine.place(
          x + math.sin(time * 0.13 + i * 2) * 0.6,
          y + math.sin(time * 0.27 + i * 2) * 0.45,
          z,
          turn: time * 0.05,
          scaleX: 0.95,
          scaleY: 0.95,
          scaleZ: 0.95,
        ),
        free: true,
      ),
    for (final (i, (x, y, z)) in const [
      (4.6, 8.6, -0.8),
      (9.45, 10.0, -0.75),
      (-0.5, 9.6, -7.8),
    ].indexed)
      Mover(
        (k) => k.kite(Palette.accents[i]),
        (time) => Affine.place(
          x + 1.5 + math.sin(time * 0.42 + i * 2) * 1.1,
          y + math.sin(time * 0.61 + i) * 0.5,
          z - 1 + math.cos(time * 0.34 + i) * 0.8,
          pitch: -0.35,
          turn: 0.6 + math.sin(time * 0.33 + i) * 0.25,
          roll: math.sin(time * 0.5 + i) * 0.2,
          scaleX: 1.05,
          scaleY: 1.05,
          scaleZ: 1.05,
        ),
      ),
  ];

  static const _animal = 0.76;

  static CityModel build() {
    final k = MeshBuilder(random: SeededRandom());
    final water = MeshBuilder();
    Kolkata.ground(k);
    Kolkata.river(water);
    var house = 0;
    for (final x in const [-11.3, -9.1, -7.35, 5.3, 7.4, 9.5, 11.6]) {
      for (final z in const [-11.2, -7.8, -4.2, 1.2, 4.2, 7.2, 10.2]) {
        kolkataHouse(
          k,
          house,
          x,
          z,
          house.isEven ? 0 : math.pi / 2,
          2 + house % 2,
          hasShop: house % 3 == 0,
        );
        house++;
      }
    }
    k
      ..trees(k.palm, const [(0.62, -8), (0.62, -4.4), (0.62, 2.6), (0.62, 7)])
      ..trees(k.roundTree, const [(0.62, 5), (0.62, 9), (0.62, 11.4)]);
    return CityModel.bake(
      still: k,
      water: water,
      movers: movers(),
      outline: squareSlab(),
    );
  }
}
