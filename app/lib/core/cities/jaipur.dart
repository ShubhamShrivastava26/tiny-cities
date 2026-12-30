import 'dart:math' as math;

import '../affine.dart';
import '../city_model.dart';
import '../curve.dart';
import '../kit/houses.dart';
import '../kit/streets.dart';
import '../kit/trees.dart';
import '../kit/vehicles.dart';
import '../landmarks/jaipur.dart';
import '../mesh_builder.dart';
import '../motion.dart';
import '../mover.dart';
import '../outline.dart';
import '../palette.dart';
import '../planting.dart';
import '../seeded_random.dart';
import '../slab.dart';
import '../spot.dart';
import '../thread.dart';
import '../time_of_day.dart';
import '../traffic.dart';

const _h = slabHalf;

/// How much the slab's four corners are cut off.
const _cut = 4.4;

/// The avenue's place on z, the cross street's on x, and how wide both are.
const _avenue = -3.0, _street = 2.2, _road = 2.3;

/// The lake fills the corner beyond this place on x and z.
const _shoreX = 4.7, _shoreZ = -5.0;

/// The middle of the garden.
const _gardenX = -5.7, _gardenZ = 7.4;

/// Jaipur: pink streets, a hill fort and a sky of kites.
abstract final class Jaipur {
  static const colors = CityColors.jaipur;

  /// Where each house stands, which way it faces, its floors, whether it has a
  /// shop, and its depth.
  static const _houses = [
    (4.6, -0.8, -math.pi / 2, 3, true, 1.85),
    (4.6, 1.45, -math.pi / 2, 2, false, 1.85),
    (4.6, 3.7, -math.pi / 2, 3, true, 1.85),
    (4.6, 5.95, -math.pi / 2, 2, false, 1.85),
    (4.6, 8.2, -math.pi / 2, 2, true, 1.85),
    (7.2, -0.75, math.pi, 3, false, 1.85),
    (9.45, -0.75, math.pi, 2, true, 1.85),
    (11.6, -0.75, math.pi, 3, false, 1.85),
    (7.1, 2.1, 0.0, 2, true, 1.85),
    (9.3, 2.1, 0.0, 3, false, 1.85),
    (11.5, 2.1, 0.0, 2, true, 1.85),
    (-0.5, -5.6, math.pi / 2, 2, false, 1.7),
    (-0.5, -7.8, math.pi / 2, 3, true, 1.7),
    (-0.5, -10.0, math.pi / 2, 2, false, 1.7),
    (-0.5, -12.0, math.pi / 2, 2, true, 1.7),
    (4.55, 10.6, -math.pi / 2, 2, true, 1.85),
  ];

  /// What can be tapped.
  static final spots = [
    const Spot('Hill fort', -7.9, 2.7, -9, 3.9, 6),
    const Spot('Palace of winds', _gardenX, 0.09, 1.1, 3.8, 9),
    const Spot('Lake palace', 8.5, -0.28, -9, 2.4, 5),
    const Spot('Royal sundial', 8.6, 0.09, 8.2, 1.9, 3.6),
    for (final (x, z, _, _, _, _) in _houses) Spot('', x, 0.09, z, 1.05, 4),
  ];

  static CityModel build() {
    final k = MeshBuilder(random: SeededRandom.forCity('jaipur'));
    ground(k);
    buildings(k);
    final water = MeshBuilder()..waterBody(_lake, colors);
    return CityModel.bake(
      still: k,
      water: water,
      movers: movers(),
      outline: outline,
    );
  }

  /// The slab, a square with its corners cut off.
  static final Outline outline = roundCorners(const [
    [-_h + _cut, -_h],
    [_h - _cut, -_h],
    [_h, -_h + _cut],
    [_h, _h - _cut],
    [_h - _cut, _h],
    [-_h + _cut, _h],
    [-_h, _h - _cut],
    [-_h, -_h + _cut],
  ], 0.9);

  static final Outline _lake = roundCorners(const [
    [_shoreX, -_h],
    [_h - _cut, -_h, 0.9],
    [_h, -_h + _cut, 0.9],
    [_h, _shoreZ],
  ], 0.05);

  /// Everything but the lake, [inset] from its shore.
  static Outline _land([double inset = 0]) => roundCorners([
    const [-_h + _cut, -_h, 0.9],
    [_shoreX - inset, -_h],
    [_shoreX - inset, _shoreZ + inset],
    [_h, _shoreZ + inset],
    const [_h, _h - _cut, 0.9],
    const [_h - _cut, _h, 0.9],
    const [-_h + _cut, _h, 0.9],
    const [-_h, _h - _cut, 0.9],
    const [-_h, -_h + _cut, 0.9],
  ], 0.05);

  /// The slab, streets, pavements, the hill's two terraces and the garden.
  static void ground(MeshBuilder k) {
    const edge = _h - 0.35, corner = _cut + 0.1, kerb = _road / 2;
    const west = _street - kerb, east = _street + kerb;
    const north = _avenue - kerb, south = _avenue + kerb;
    k
      ..slab(colors, base: outline, land: [_land()])
      ..plate(
        [
          for (final [x, z] in _land(0.1)) [x * 0.991, z * 0.991],
        ],
        0.004,
        Palette.road,
      )
      ..block(
        roundCorners(const [
          [-edge, south],
          [west, south],
          [west, edge],
          [-edge + corner, edge],
          [-edge, edge - corner],
        ], 0.6),
      )
      ..block(
        roundCorners(const [
          [east, south],
          [edge, south],
          [edge, edge - corner],
          [edge - corner, edge],
          [east, edge],
        ], 0.6),
      )
      ..block(roundedRect(-2.2, -edge, west, north, 0.15))
      ..block(roundedRect(east, -edge, _shoreX - 0.15, north, 0.12))
      ..block(roundedRect(_shoreX - 0.2, _shoreZ + 0.2, edge, north, 0.12))
      ..roadLines(_avenue, _road, -_h + 0.12, west - 0.5, alongX: true)
      ..roadLines(_avenue, _road, east + 0.5, _h - 0.12, alongX: true)
      ..roadLines(_street, _road, -_h + 0.12, north - 0.5, alongX: false)
      ..roadLines(_street, _road, south + 0.5, _h - 0.12, alongX: false)
      ..zebra(west - 0.55, _avenue, _road - 0.3, alongX: false)
      ..zebra(east + 0.55, _avenue, _road - 0.3, alongX: false)
      ..zebra(_street, south + 0.55, _road - 0.3, alongX: true)
      ..terrace(
        roundCorners(const [
          [-_h + _cut, -_h, 0.9],
          [-2.4, -_h],
          [-2.4, -4.5, 0.7],
          [-_h, -4.5],
          [-_h, -_h + _cut, 0.9],
        ], 0.05),
        0,
        1.35,
        colors.slabTop,
        Palette.turf,
      )
      ..terrace(
        roundCorners(const [
          [-_h + _cut + 0.02, -_h, 0.9],
          [-3.4, -_h],
          [-3.4, -5.6, 0.7],
          [-_h, -5.6],
          [-_h, -_h + _cut + 0.02, 0.9],
        ], 0.05),
        1.35,
        1.35,
        colors.slabTop,
        Palette.grass,
      );
    for (final a in const [-1, 1]) {
      for (final b in const [-1, 1]) {
        final x = _gardenX + a * 2.75, z = _gardenZ + b * 1.75;
        k.plate(
          roundedRect(x - 2.1, z - 1.25, x + 2.1, z + 1.25, 0.3),
          0.092,
          Palette.turf,
        );
      }
    }
  }

  /// Everything that stands on the ground. The order matters: it decides which
  /// windows are lit.
  static void buildings(MeshBuilder k) {
    k
      ..building(-7.9, 2.7, -9, k.hillFort, scale: 0.86)
      ..building(_gardenX, 0.09, 1.1, k.palaceOfWinds, scale: 0.92)
      ..building(8.5, -0.28, -9, k.lakePalace, scale: 0.86)
      ..building(8.6, 0.09, 8.2, k.royalSundial, scale: 0.82)
      ..object(_gardenX, 0.09, _gardenZ, k.fountain, birth: 0.7);
    for (final a in const [-1, 1]) {
      for (final (x, z, width, depth) in [
        (_gardenX + a * 2.75, 10.45, 4.2, 0.22),
        (_gardenX + a * 4.95, _gardenZ, 0.22, 6.0),
      ]) {
        k.object(x, 0.09, z, () => k.hedge(width, depth), birth: 0.7);
      }
    }
    k
      ..trees(k.tallTree, [
        for (final a in const [-1, 1]) ...[
          (_gardenX + a * 0.95, 5.4),
          (_gardenX + a * 0.95, 9.4),
          (_gardenX + a * 4.5, 4.7),
          (_gardenX + a * 4.5, 10),
        ],
      ], scale: 0.62)
      ..trees(k.roundTree, [
        for (final a in const [-1, 1]) ...[
          (_gardenX + a * 2.4, 5.8),
          (_gardenX + a * 3.4, 9.1),
        ],
      ], scale: 0.85);
    for (final (i, (x, z, turn, floors, hasShop, depth)) in _houses.indexed) {
      _house(k, i, x, z, turn, floors, depth, hasShop: hasShop);
    }
    k
      ..trees(k.palm, const [
        (3.95, -5.2), (3.95, -8.2), (3.95, -11.4), //
        (6.2, -4.6), (9.8, -4.6), (12.1, -4.6), //
      ], scale: 0.95)
      ..trees(k.roundTree, const [
        (-12.1, -0.9), (-12.1, 2.2), (-12.1, 5), (-11.9, 8), (0.2, -1.1), //
        (0.3, 4.8), (0.3, 8), (0.2, 11.8), (-9, 12), (-2.6, 12), //
        (11.9, 5.4), (11.6, 7.6), //
      ])
      ..trees(k.blossomTree, const [
        (6.6, 4.9), (8.4, 5), (10.2, 4.9), (6.3, 11.6), (6.5, 8.2), //
      ], scale: 0.95)
      ..trees(
        k.bush,
        const [
          (-11.8, -5.1), (-9.2, -5.05), (-6, -5.05), (-3, -5.1), //
          (-2.9, -8.6), (-12.2, -6.4), (-3.9, -6.2), (-3.9, -12), //
        ],
        scale: 1.1,
        heights: const [1.36, 1.36, 1.36, 1.36, 1.36, 2.71, 2.71, 2.71],
      )
      ..trees(
        k.roundTree,
        const [(-4.1, -10.4), (-12.1, -7.4), (-11.7, -8.9)],
        scale: 0.8,
        y: 2.71,
      );
    for (final (x, z, turn) in const [
      (0.85, 1.5, math.pi / 2),
      (0.85, 6.6, math.pi / 2),
      (0.85, 10.2, math.pi / 2),
      (-10.6, -1.6, math.pi),
      (-5.7, -1.6, math.pi),
      (7.6, -4.4, 0.0),
      (10.9, -4.4, 0.0),
    ]) {
      k.object(x, 0.09, z, k.streetLamp, turn: turn, birth: 0.9);
    }
    for (final (x, z, turn) in const [
      (-3.1, 11.0, math.pi),
      (-8.3, 11.0, math.pi),
      (7.6, 6.0, 0.0),
      (9.6, 6.0, 0.0),
    ]) {
      k.object(x, 0.09, z, k.bench, turn: turn, scale: 0.8, birth: 0.9);
    }
  }

  /// House number [i], which decides its colours and roof.
  static void _house(
    MeshBuilder k,
    int i,
    double x,
    double z,
    double turn,
    int floors,
    double depth, {
    required bool hasShop,
  }) {
    const walls = [
      Palette.palePink, Palette.blush, Palette.oldPink, //
      Palette.palePink, Palette.blush,
    ];
    const roofs = [
      Palette.paper, Palette.stone, Palette.paper, //
      Palette.coral, Palette.stone,
    ];
    k.building(
      x,
      0.09,
      z,
      turn: turn,
      () => k.pinkHouse(
        1.95,
        depth,
        floors,
        walls[i % 5],
        roofs[i * 2 % 5],
        shop: hasShop ? Palette.accents[i * 2 % 4] : null,
        variant: i,
      ),
    );
  }

  /// Twelve road vehicles, two elephants and two camels, three kites, two
  /// balloons and a boat.
  static List<Mover> movers() {
    final walk = Track([
      for (final [x, z] in withSteps(
        roundCorners(const [
          [-11.3, 11.2],
          [-0.4, 11.2],
          [-0.4, 3.75],
          [-11.3, 3.75],
        ], 1.5),
        0.8,
      ))
        (x, 0, z),
    ]);
    return [
      for (final (lane, vehicles) in _traffic)
        for (final (i, draw) in vehicles.indexed)
          Mover.inLane((k) => draw(k, i), lane, i),
      for (var i = 0; i < 4; i++)
        Mover((k) => i < 2 ? k.elephant() : k.camel(), (time) {
          final p = walk.at(30 - i * 2.4 + time * 0.3);
          return Affine.sized(
            p.x,
            0.09 + 0.028 * (1 - math.cos(time * 2.6 + i * 1.4)),
            p.z,
            i < 2 ? 0.78 : 0.74,
            turn: math.atan2(p.headX, p.headZ),
            roll: 0.02 * math.sin(time * 1.3 + i * 1.4),
          );
        }),
      for (var i = 0; i < _kites.length; i++)
        Mover((k) => k.kite(Palette.accents[i]), (time) {
          final (x, y, z) = _kiteAt(i, time);
          return Affine.sized(
            x,
            y,
            z,
            1.05,
            pitch: -0.35,
            turn: 0.6 + math.sin(time * 0.33 + i) * 0.25,
            roll: math.sin(time * 0.5 + i) * 0.2,
          );
        }),
      for (final (i, (x, y, z, color)) in _balloons.indexed)
        Mover(
          (k) => k.balloon([color, Palette.paper]),
          (time) => Affine.sized(
            x + math.sin(time * 0.13 + i * 2) * 0.6,
            y + math.sin(time * 0.27 + i * 2) * 0.45,
            z,
            0.95,
            turn: time * 0.05,
          ),
          free: true,
        ),
      Mover(
        (k) => k.nouka(),
        (time) => Affine.sized(
          5.9 + (11.2 - 5.9) * shuttle(time, 40),
          -0.72 + 0.016 * math.sin(time),
          -5.95,
          0.7,
          turn: math.pi / 2,
        ),
      ),
    ];
  }

  /// The roof each kite is flown from, and how high it flies.
  static const _kites = [
    (4.6, -0.8, 8.6),
    (9.45, -0.75, 10.0),
    (-0.5, -7.8, 9.6),
  ];

  static final threads = [
    for (final (i, (x, z, _)) in _kites.indexed)
      Thread((time) => _kiteAt(i, time), (x, 3, z)),
  ];

  static Point3 _kiteAt(int i, double time) {
    final (x, z, y) = _kites[i];
    return (
      x + 1.5 + math.sin(time * 0.42 + i * 2) * 1.1,
      y + math.sin(time * 0.61 + i) * 0.5,
      z - 1 + math.cos(time * 0.34 + i) * 0.8,
    );
  }

  static const _balloons = [
    (-14.8, 8.5, 8.6, Palette.coral),
    (14.6, 9.5, -2.0, Palette.ochre),
  ];

  static const _traffic = [
    (
      Lane(
        alongX: true,
        offset: _avenue - 0.55,
        direction: 1,
        phase: 0,
        junction: _street,
      ),
      [_auto, _car, _auto],
    ),
    (
      Lane(
        alongX: true,
        offset: _avenue + 0.55,
        direction: -1,
        phase: 0.16,
        junction: _street,
      ),
      [_auto, _minibus, _auto],
    ),
    (
      Lane(
        alongX: false,
        offset: _street - 0.55,
        direction: -1,
        phase: 0.5,
        junction: _avenue,
      ),
      [_auto, _auto, _car],
    ),
    (
      Lane(
        alongX: false,
        offset: _street + 0.55,
        direction: 1,
        phase: 0.66,
        junction: _avenue,
      ),
      [_car, _auto, _auto],
    ),
  ];

  static void _auto(MeshBuilder k, int i) => k.autoRickshaw();
  static void _minibus(MeshBuilder k, int i) => k.bus(Palette.teal);
  static void _car(MeshBuilder k, int i) => k.car(i);
}
