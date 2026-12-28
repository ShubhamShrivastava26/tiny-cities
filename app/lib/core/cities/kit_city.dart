import 'dart:math' as math;

import '../city_model.dart';
import '../kit/houses.dart';
import '../kit/streets.dart';
import '../kit/trees.dart';
import '../mesh_builder.dart';
import '../mover.dart';
import '../palette.dart';
import '../planting.dart';
import '../seeded_random.dart';
import '../slab.dart';
import 'kolkata.dart';

/// Kolkata's slab with one of everything in the kit: a row of houses, every
/// kind of tree, street lamps and the city's traffic.
abstract final class KitCity {
  static List<Mover> movers() => Kolkata.movers();

  static CityModel build() {
    final k = MeshBuilder(random: SeededRandom.forCity('kit'));
    final water = MeshBuilder();
    Kolkata.ground(k);
    Kolkata.river(water);
    for (final (i, (x, z, turn, floors, hasShop)) in const [
      (4.55, -4.2, 0.0, 3, true),
      (6.75, -4.2, 0.0, 2, false),
      (8.95, -4.2, 0.0, 3, true),
      (11.15, -4.2, 0.0, 2, false),
      (4.55, -6.9, math.pi, 2, false),
      (6.75, -6.9, math.pi, 3, false),
    ].indexed) {
      kolkataHouse(k, i, x, z, turn, floors, hasShop: hasShop);
    }
    k
      ..trees(k.roundTree, const [(4.6, 2.2), (6.4, 2.2)])
      ..trees(k.blossomTree, const [(8.2, 2.2), (10, 2.2)])
      ..trees(k.tallTree, const [(4.6, 5), (6.4, 5)])
      ..trees(k.bush, const [(8.2, 5), (10, 5)])
      ..trees(k.pine, const [(4.6, 7.8), (6.4, 7.8)])
      ..trees(() => k.pine(snow: true), const [(8.2, 7.8), (10, 7.8)])
      ..trees(k.palm, const [(4.6, 10.6), (6.4, 10.6), (0.62, 2.6)]);
    for (final (x, z, turn) in const [
      (3.5, 1.2, -math.pi / 2),
      (3.5, 5.4, -math.pi / 2),
      (6.3, -2.95, 0.0),
      (10.0, -2.95, 0.0),
      (-8.8, -2.95, 0.0),
      (-8.0, -0.25, math.pi),
    ]) {
      k.object(x, 0.09, z, k.streetLamp, turn: turn, birth: 0.9);
    }
    return CityModel.bake(
      still: k,
      water: water,
      movers: movers(),
      outline: squareSlab(),
    );
  }
}

/// House number [i] of Kolkata, which decides its colours and roof.
void kolkataHouse(
  MeshBuilder k,
  int i,
  double x,
  double z,
  double turn,
  int floors, {
  bool hasShop = false,
}) {
  const walls = [
    Palette.paper, Palette.sand, Palette.wall, Palette.blush, //
    Palette.paper, Palette.sand, Palette.wall,
  ];
  const roofs = [
    Palette.coral, Palette.stone, Palette.brick, Palette.stone, //
    Palette.coral, Palette.teal, Palette.stone,
  ];
  k.building(
    x,
    0.09,
    z,
    turn: turn,
    () => k.bengalHouse(
      1.95,
      1.85,
      floors,
      walls[i % 7],
      roofs[i * 3 % 7],
      shop: hasShop ? Palette.accents[i * 2 % 4] : null,
      variant: i,
    ),
  );
}
