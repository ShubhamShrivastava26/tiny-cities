import 'dart:math' as math;

import '../affine.dart';
import '../city_model.dart';
import '../kit/houses.dart';
import '../kit/streets.dart';
import '../kit/trees.dart';
import '../kit/vehicles.dart';
import '../landmarks/kolkata.dart';
import '../mesh_builder.dart';
import '../motion.dart';
import '../mover.dart';
import '../outline.dart';
import '../palette.dart';
import '../planting.dart';
import '../seeded_random.dart';
import '../slab.dart';
import '../spot.dart';
import '../time_of_day.dart';
import '../traffic.dart';

const _h = slabHalf;

/// The river's two banks.
const _west = -6.0, _east = 0.2;

/// The avenue's place on z, the cross street's on x, and how wide both are.
const _avenue = -1.6, _street = 2.0, _road = 2.3;

/// Kolkata: trams, yellow taxis and the Hooghly.
abstract final class Kolkata {
  static const colors = CityColors.kolkata;

  /// The town quarter: where each house stands, which way it faces, its floors
  /// and whether it has a shop.
  static const _houses = [
    (4.55, -4.2, 0.0, 3, true),
    (6.75, -4.2, 0.0, 2, false),
    (8.95, -4.2, 0.0, 3, true),
    (11.15, -4.2, 0.0, 2, false),
    (4.55, -6.9, math.pi, 2, false),
    (6.75, -6.9, math.pi, 3, false),
    (4.45, -9.6, -math.pi / 2, 3, true),
    (4.45, -11.7, -math.pi / 2, 2, false),
  ];

  /// What can be tapped.
  static final spots = [
    Spot('Howrah Bridge', (_west + _east) / 2, 0, _avenue, 3.3, 5.4),
    Spot('Howrah station', -10, 0.09, -7.6, 2.4, 6),
    Spot('Dakshineswar temple', -9.5, 0.09, 6.6, 2.7, 8.4),
    Spot('Victoria Memorial', 8, 0.09, 4.5, 3.8, 8),
    for (final (x, z, _, _, _) in _houses) Spot('', x, 0.09, z, 1.05, 4),
    Spot('Glass tower', 10.6, 0.09, -10.2, 1.5, 12),
    Spot('Glass tower', 7.5, 0.09, -10.7, 1.3, 9),
    Spot('', -11.4, 0.09, 0.9, 0.7, 1.6),
    Spot('', -9.6, 0.09, 0.9, 0.7, 1.6),
  ];

  static CityModel build() {
    final k = MeshBuilder(random: SeededRandom.forCity('kolkata'));
    ground(k);
    buildings(k);
    final water = MeshBuilder();
    river(water);
    return CityModel.bake(
      still: k,
      water: water,
      movers: movers(),
      outline: squareSlab(),
    );
  }

  /// The slab cut by the river, with its roads and pavements.
  static void ground(MeshBuilder k) {
    const edge = 0.12, kerb = _road / 2;
    k.slab(
      colors,
      base: squareSlab(),
      land: [
        roundCorners(const [
          [-_h, -_h],
          [_west, -_h, 0.02],
          [_west, _h, 0.02],
          [-_h, _h],
        ], 1.1),
        roundCorners(const [
          [_east, -_h, 0.02],
          [_h, -_h],
          [_h, _h],
          [_east, _h, 0.02],
        ], 1.1),
      ],
    );
    for (final (x0, x1) in const [(-_h, _west), (_east, _h)]) {
      k.plate(
        roundedRect(x0 + edge, -_h + edge, x1 - edge, _h - edge, 1),
        0.004,
        Palette.road,
      );
    }
    for (final (x0, x1, radius) in const [
      (-_h + 0.35, _west - 0.2, 0.7),
      (_east + 0.2, _street - kerb, 0.12),
      (_street + kerb, _h - 0.35, 0.6),
    ]) {
      k
        ..block(roundedRect(x0, -_h + 0.35, x1, _avenue - kerb, radius))
        ..block(roundedRect(x0, _avenue + kerb, x1, _h - 0.35, radius));
    }
    k
      ..roadLines(_avenue, _road, -_h + edge, _west - edge, alongX: true)
      ..roadLines(_avenue, _road, _street + kerb + 0.6, _h - edge, alongX: true)
      ..roadLines(
        _street,
        _road,
        -_h + edge,
        _avenue - kerb - 0.6,
        alongX: false,
      )
      ..roadLines(
        _street,
        _road,
        _avenue + kerb + 0.6,
        _h - edge,
        alongX: false,
      )
      ..zebra(_street + kerb + 0.55, _avenue, _road - 0.3, alongX: false)
      ..zebra(_street, _avenue + kerb + 0.55, _road - 0.3, alongX: true)
      ..zebra(_street, _avenue - kerb - 0.55, _road - 0.3, alongX: true)
      // Lawns in front of the memorial.
      ..plate(roundedRect(3.6, 7.3, 7.1, 12.2, 0.4), 0.092, Palette.turf)
      ..plate(roundedRect(8.9, 7.3, 12.2, 12.2, 0.4), 0.092, Palette.turf);
    // The tram's own green track.
    const track = _street + kerb + 0.3, end = _h - 0.35;
    k.plate(roundedRect(track, -0.28, end, 0.92, 0.2), 0.092, Palette.grass);
    for (final side in const [-0.27, 0.27]) {
      final z = 0.32 + side;
      k.stripe(track + 0.1, z, end, z, 0.05, 0.1, Palette.slate);
    }
  }

  /// Everything that stands on the ground. The order matters: it decides which
  /// windows are lit.
  static void buildings(MeshBuilder k) {
    k
      ..object(0, 0, 0, () => _rails(k), birth: 0.4)
      ..building(
        (_west + _east) / 2,
        0,
        _avenue,
        () => k.howrahBridge(_east - _west + 2.6),
      )
      ..building(-10, 0.09, -7.6, k.howrahStation, scale: 0.96)
      ..building(-9.5, 0.09, 6.6, k.dakshineswar, scale: 0.92)
      ..building(8, 0.09, 4.5, k.victoriaMemorial, scale: 0.84);
    for (final (x, z, width, depth) in const [
      (5.35, 12.35, 3.6, 0.26),
      (10.55, 12.35, 3.4, 0.26),
      (3.42, 9.8, 0.26, 4.6),
      (12.42, 9.8, 0.26, 4.6),
    ]) {
      k.object(x, 0.09, z, () => k.hedge(width, depth), birth: 0.7);
    }
    k
      ..trees(k.tallTree, const [
        (7.25, 8.2), (7.25, 9.8), (7.25, 11.4), //
        (8.75, 8.2), (8.75, 9.8), (8.75, 11.4), //
      ], scale: 0.62)
      ..trees(k.roundTree, const [
        (4.2, 11.2), (5.9, 11.3), (10.2, 11.3), //
        (11.7, 11.2), (4.2, 8.3), (11.7, 8.3), //
      ], scale: 0.95);
    for (final (i, (x, z, turn, floors, hasShop)) in _houses.indexed) {
      _house(k, i, x, z, turn, floors, hasShop: hasShop);
    }
    k
      ..building(10.6, 0.09, -10.2, () => k.glassTower(2.7, 2.7, 11.4))
      ..building(7.5, 0.09, -10.7, () => k.glassTower(2.3, 2.3, 8))
      ..trees(k.roundTree, const [
        (9.2, -7.2), (10.8, -7.1), (12, -6.6), (8.3, -6.8), //
      ], scale: 0.95)
      ..trees(k.roundTree, const [
        (-7.1, -3.7), (-7.1, -11.6), (-11.9, -12), (-7, 3.2), (-7, 10.4), //
        (-12, 11.6), (-10.4, 12), (-8.7, 11.8), (-12.1, 1.6), //
      ], scale: 1.02)
      ..trees(k.palm, const [
        (-7.1, 1.2), (-7.1, 12), (0.62, -4.4), //
        (0.62, 2.6), (0.62, 7.4), (0.62, 12), //
      ], scale: 0.95)
      ..trees(k.bush, const [
        (-12.2, 3), (-7.2, 4.6), (-12.1, 10), (12.2, -8), (5.9, -8.4), //
      ]);
    for (final (x, z, turn) in const [
      (3.5, 1.2, -math.pi / 2),
      (3.5, 5.4, -math.pi / 2),
      (3.5, 9.0, -math.pi / 2),
      (6.3, -2.95, 0.0),
      (10.0, -2.95, 0.0),
      (0.75, -8.0, math.pi / 2),
      (-8.8, -2.95, 0.0),
      (-11.4, -0.25, math.pi),
      (-8.0, -0.25, math.pi),
    ]) {
      k.object(x, 0.09, z, k.streetLamp, turn: turn, birth: 0.9);
    }
    for (final (x, z) in const [(0.72, 4.8), (0.72, 9.8), (-6.7, 7.6)]) {
      k.object(x, 0.09, z, k.bench, turn: math.pi / 2, scale: 0.8, birth: 0.9);
    }
    k
      ..object(
        _west - 0.1,
        0.02,
        6.6,
        () => k.stairs(5, 3.2, 0.2),
        turn: math.pi,
        birth: 0.5,
      )
      ..building(
        -11.4,
        0.09,
        0.9,
        () => k.stall(Palette.coral, const [Palette.ochre, Palette.coral]),
        scale: 0.95,
      )
      ..building(
        -9.6,
        0.09,
        0.9,
        () => k.stall(Palette.teal, const [
          Palette.ochre,
          Palette.brick,
          Palette.sage,
        ]),
        scale: 0.95,
      );
  }

  /// White railings along both banks, open where the bridge lands.
  static void _rails(MeshBuilder k) {
    const gap = _road / 2 + 0.5;
    for (final x in const [_west - 0.32, _east + 0.32]) {
      for (final (from, to) in const [
        (-_h + 0.6, _avenue - gap),
        (_avenue + gap, _h - 0.6),
      ]) {
        final middle = (from + to) / 2, length = to - from;
        k
          ..box(x, 0.44, middle, 0.05, 0.05, length, Palette.paper, bevel: 0)
          ..box(x, 0.28, middle, 0.03, 0.03, length, Palette.paper, bevel: 0);
        final posts = (length / 0.8).round();
        for (var i = 0; i <= posts; i++) {
          final z = from + length * i / posts;
          k.box(x, 0.09, z, 0.07, 0.4, 0.07, Palette.paper, bevel: 0);
        }
      }
    }
  }

  /// House number [i] of the town quarter, which decides its colours and roof.
  static void _house(
    MeshBuilder k,
    int i,
    double x,
    double z,
    double turn,
    int floors, {
    required bool hasShop,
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

  static void river(MeshBuilder k) => k.waterBody(
    roundedRect(_west - 0.02, -_h, _east + 0.02, _h, 0.01),
    colors,
  );

  /// The tram, twelve road vehicles and four boats.
  static List<Mover> movers() => [
    Mover((k) => k.tram(), (time) {
      final x = 6.4 + (17 - 6.4) * shuttle(time + 4, 26, 0.12);
      return _placed(x, 0.11, 0.32, scale: 0.8, turn: math.pi / 2);
    }),
    for (final (lane, vehicles) in _traffic)
      for (final (i, draw) in vehicles.indexed)
        Mover.inLane((k) => draw(k, i), lane, i),
    for (final (i, (x, direction, speed, color, start)) in _boats.indexed)
      Mover(
        (k) => color == null ? k.ferry() : k.nouka(color),
        (time) => _placed(
          x,
          (color == null ? -0.74 : -0.72) +
              0.018 * math.sin(time * 0.9 + i * 2),
          ((start + time * speed) % 34 - 17) * direction,
          scale: color == null ? 0.72 : 0.82,
          turn: direction > 0 ? 0 : math.pi,
          roll: 0.022 * math.sin(time * 0.7 + i),
        ),
      ),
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
      [_taxi, _bus, _taxi],
    ),
    (
      Lane(
        alongX: true,
        offset: _avenue + 0.55,
        direction: -1,
        phase: 0.16,
        junction: _street,
      ),
      [_taxi, _car, _taxi],
    ),
    (
      Lane(
        alongX: false,
        offset: _street - 0.55,
        direction: -1,
        phase: 0.5,
        junction: _avenue,
      ),
      [_taxi, _minibus, _taxi],
    ),
    (
      Lane(
        alongX: false,
        offset: _street + 0.55,
        direction: 1,
        phase: 0.66,
        junction: _avenue,
      ),
      [_taxi, _taxi, _car],
    ),
  ];

  /// Place on x, direction, speed, colour (none for the ferry) and where it
  /// starts.
  static const _boats = [
    (-4.7, 1, 0.42, Palette.brick, 0.0),
    (-3.0, -1, 0.5, null, 9.0),
    (-1.3, 1, 0.42, Palette.teal, 20.0),
    (-4.4, 1, 0.42, Palette.wood, 19.0),
  ];

  static void _taxi(MeshBuilder k, int i) => k.ambassador();
  static void _bus(MeshBuilder k, int i) => k.bus();
  static void _minibus(MeshBuilder k, int i) => k.bus(Palette.teal);
  static void _car(MeshBuilder k, int i) => k.car(i);
}

Affine _placed(
  double x,
  double y,
  double z, {
  required double scale,
  double turn = 0,
  double roll = 0,
}) => Affine.place(
  x,
  y,
  z,
  turn: turn,
  roll: roll,
  scaleX: scale,
  scaleY: scale,
  scaleZ: scale,
);
