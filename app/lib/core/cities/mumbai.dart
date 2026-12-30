import 'dart:math' as math;

import '../affine.dart';
import '../city_model.dart';
import '../curve.dart';
import '../kit/houses.dart';
import '../kit/streets.dart';
import '../kit/trees.dart';
import '../kit/vehicles.dart';
import '../landmarks/mumbai.dart';
import '../mesh_builder.dart';
import '../mover.dart';
import '../outline.dart';
import '../palette.dart';
import '../planting.dart';
import '../seeded_random.dart';
import '../slab.dart';
import '../spot.dart';
import '../time_of_day.dart';

const _h = slabHalf;

/// How far the bay reaches from the slab's front corner, then the middle of
/// the seafront drive, and how wide that is.
const _shore = 12.6, _drive = 14.55, _road = 2.3;

/// The raised railway's place on z.
const _railway = -10.6;

/// Mumbai: a curved bay, its seafront drive and busy trains.
abstract final class Mumbai {
  static const colors = CityColors.mumbai;

  /// Where each house stands, which way it faces, its floors and whether it
  /// has a shop.
  static const _houses = [
    (-4.6, 11.4, math.pi / 2, 3, true),
    (11.4, -4.6, 0.0, 2, false),
    (-4.5, 9.1, math.pi / 2, 2, false),
    (9.1, -4.5, 0.0, 3, true),
    (-4.0, 6.8, math.pi / 2, 3, true),
    (6.8, -4.0, 0.0, 2, false),
    (-3.1, 4.5, math.pi / 2, 2, false),
    (4.5, -3.1, 0.0, 3, true),
    (-7.4, 11.4, -math.pi / 2, 2, true),
    (-7.4, 9.1, -math.pi / 2, 3, true),
    (-7.4, 6.8, -math.pi / 2, 2, true),
  ];

  /// Place on x and z, width, height and the colour of the ribs.
  static const _towers = [
    (11.0, -7.3, 2.4, 9.4, Palette.paper),
    (7.9, -7.4, 2.2, 7.0, Palette.white),
    (4.9, -7.2, 2.4, 11.6, Palette.paper),
    (1.9, -7.3, 2.0, 6.2, Palette.paper),
  ];

  static final (double, double) _gateway = _onBay(
    _shore - 2.35,
    math.pi * 1.25,
  );

  /// What can be tapped.
  static final spots = [
    Spot('Harbour gateway', _gateway.$1, 0.02, _gateway.$2, 3.4, 6.4),
    const Spot('Grand terminus', -7, 0.09, -3.6, 4.3, 7),
    const Spot('Lighthouse', 10.7, -0.12, 10.2, 1.2, 4),
    for (final (x, z, _, _, _) in _houses) Spot('', x, 0.09, z, 1.05, 4),
    for (final (x, z, width, height, _) in _towers)
      Spot('Glass tower', x, 0.09, z, width / 2 + 0.2, height + 1),
    const Spot('', -9.8, 0.09, 12, 0.7, 1.6),
  ];

  static CityModel build() {
    final k = MeshBuilder(random: SeededRandom.forCity('mumbai'));
    ground(k);
    buildings(k);
    final water = MeshBuilder()..waterBody(_sea, colors);
    return CityModel.bake(
      still: k,
      water: water,
      movers: movers(),
      outline: squareSlab(),
    );
  }

  /// The place [radius] from the slab's front corner, at [angle].
  static (double, double) _onBay(double radius, double angle) =>
      (_h + math.cos(angle) * radius, _h + math.sin(angle) * radius);

  /// A quarter circle round the front corner, from the slab's front edge to
  /// its right one.
  static Outline _arc(double radius, [int parts = 48]) => [
    for (var i = 0; i <= parts; i++)
      switch (_onBay(radius, math.pi + i / parts * math.pi / 2)) {
        (final x, final z) => [x, z],
      },
  ];

  /// [_arc] the other way round, without its two ends.
  static Iterable<List<double>> _arcBack(double radius) =>
      _arc(radius).reversed.skip(1).take(47);

  static final Outline _sea = [
    ..._arc(_shore),
    [_h, _h - 1.1],
    ...roundCorners(const [
      [_h, 0],
      [_h, _h, 1.1],
      [0, _h],
    ], 0.01).where((p) => p[0] > _h - 1.3 && p[1] > _h - 1.3),
  ];

  static final Outline _land = [
    [_h - _shore, _h],
    ...roundCorners(const [
      [0, _h],
      [-_h, _h, 1.1],
      [-_h, -_h, 1.1],
      [_h, -_h, 1.1],
      [_h, 0],
    ], 0.01).where(
      (p) => !(p[0] > -0.5 && p[1] > 12.9) && !(p[0] > 12.9 && p[1] > -0.5),
    ),
    [_h, _h - _shore],
    ..._arcBack(_shore),
  ];

  /// The slab, the drive along the bay, pavements and the lawn.
  static void ground(MeshBuilder k) {
    const edge = _h - 0.12, block = _h - 0.35;
    const inner = _drive - _road / 2, outer = _drive + _road / 2;
    k
      ..slab(colors, base: squareSlab(), land: [_land])
      ..plate(
        [
          [_h - _shore - 0.12, edge],
          [-edge, edge],
          [-edge, -edge],
          [edge, -edge],
          [edge, _h - _shore - 0.12],
          ..._arcBack(_shore + 0.12),
        ],
        0.004,
        Palette.road,
      )
      ..block([
        ...roundCorners(const [
          [_h - outer, block],
          [-block, block, 0.7],
          [-block, -block, 0.7],
          [block, -block, 0.7],
          [block, _h - outer],
        ], 0.02),
        ..._arcBack(outer),
      ])
      ..block([..._arc(inner), ..._arc(_shore + 0.12).reversed]);
    for (final (radius, width, dash) in const [
      (_drive, 0.045, 0.6),
      (inner + 0.1, 0.035, null),
      (outer - 0.1, 0.035, null),
    ]) {
      k.pathLine(_along(_arc(radius, 60)), width, 0.012, dash: dash);
    }
    k.plate(roundedRect(-11.4, 1.1, -4.8, 3.6, 0.4), 0.092, Palette.turf);
  }

  static Track _along(Outline path) =>
      Track([for (final [x, z] in path) (x, 0, z)], closed: false);

  /// Everything that stands on the ground. The order matters: it decides which
  /// windows are lit.
  static void buildings(MeshBuilder k) {
    k.object(0, 0.09, 0, () => _railing(k), birth: 0.5);
    for (var i = 0; i < 9; i++) {
      // The gateway stands in front of the middle one.
      if (i == 4) continue;
      final a = math.pi + (i + 0.5) / 9 * math.pi / 2;
      final (x, z) = _onBay(_drive - _road / 2 - 0.2, a);
      k.object(x, 0.09, z, k.streetLamp, turn: math.pi * 1.5 - a, birth: 0.9);
    }
    k
      ..trees(k.palm, [
        for (var i = 0; i < 14; i++)
          _onBay(
            _drive + _road / 2 + 0.42,
            math.pi + (i + 0.5) / 14 * math.pi / 2,
          ),
      ], scale: 0.95)
      ..building(
        _gateway.$1,
        0.02,
        _gateway.$2,
        k.harbourGateway,
        turn: math.pi / 4,
        scale: 0.8,
      )
      ..building(-7, 0.09, -3.6, k.grandTerminus, scale: 0.92)
      ..building(
        10.7,
        -0.12,
        10.2,
        k.lighthouse,
        turn: -math.pi / 4,
        scale: 0.62,
      );
    for (final (i, (x, z, turn, floors, hasShop)) in _houses.indexed) {
      _house(k, i, x, z, turn, floors, hasShop: hasShop);
    }
    for (final (x, z, width, height, ribs) in _towers) {
      k.building(
        x,
        0.09,
        z,
        () => k.glassTower(width, width, height, ribs: ribs),
      );
    }
    k
      ..object(0, 0, _railway, () => _viaduct(k), birth: 0.3)
      ..trees(k.roundTree, const [
        (-12, -11.6), (-9, -12.2), (-5.4, -12.1), (-1.4, -12.1), //
        (3.2, -12.2), (7, -12.1), (11.8, -12), (-12, -7.7), (-9.6, -7.6), //
        (-1.4, -7), (-12, -0.2), (-12, 2.4), (-2.1, -3.4), (-12, 5), //
      ])
      ..trees(k.roundTree, const [
        (-10.4, 5.4), (-10.6, 8), (-10.4, 10.8), (-12.1, 12), //
      ], scale: 1.05)
      ..trees(k.tallTree, const [
        (-9.9, 0.1), (-8.5, 0.1), (-5.5, 0.1), (-4.1, 0.1), //
      ], scale: 0.62)
      ..object(-8.1, 0.09, 3.8, () => k.hedge(6.4, 0.22), birth: 0.7)
      ..object(-6.4, 0.09, 0.7, k.bench, scale: 0.8, birth: 0.9)
      ..object(-9.6, 0.09, 0.7, k.bench, scale: 0.8, birth: 0.9)
      ..building(
        -9.8,
        0.09,
        12,
        () => k.stall(Palette.coral, const [Palette.ochre, Palette.coral]),
        turn: math.pi,
        scale: 0.95,
      );
  }

  /// White railings along the bay.
  static void _railing(MeshBuilder k) {
    const posts = 44, end = 0.02;
    (double, double)? last;
    for (var i = 0; i <= posts; i++) {
      final a = math.pi + end + (math.pi / 2 - end * 2) * i / posts;
      final (x, z) = _onBay(_shore + 0.28, a);
      k.box(x, 0, z, 0.07, 0.4, 0.07, Palette.paper, bevel: 0);
      if (last case (final fromX, final fromZ)) {
        for (final (y, width) in const [(0.37, 0.05), (0.2, 0.028)]) {
          k.beam([fromX, y, fromZ], [x, y, z], width, Palette.paper);
        }
      }
      last = (x, z);
    }
  }

  /// The raised railway, cut at both edges of the slab.
  static void _viaduct(MeshBuilder k) {
    const length = _h * 2 - 0.06;
    k.box(0, 1.45, 0, length, 0.26, 2.5, Palette.paper, bevel: 0.03);
    for (var i = -3; i <= 3; i++) {
      final x = i * 3.9;
      k
        ..box(x, 0.05, 0, 0.55, 1.45, 1.5, Palette.stone)
        ..box(x, 1.25, 0, 0.8, 0.24, 2.2, Palette.stone, bevel: 0.04);
    }
    for (final track in const [-0.6, 0.6]) {
      for (final rail in const [-0.24, 0.24]) {
        final z = track + rail;
        k.box(0, 1.71, z, length - 0.02, 0.04, 0.05, Palette.slate, bevel: 0);
      }
    }
    for (var i = 0; i < 52; i++) {
      for (final track in const [-0.6, 0.6]) {
        final x = (i - 25.5) * 0.5;
        k.box(x, 1.705, track, 0.12, 0.02, 0.72, Palette.wood, bevel: 0);
      }
    }
    for (final s in const [-1, 1]) {
      k.box(0, 1.7, s * 1.2, length, 0.16, 0.05, Palette.paper, bevel: 0);
    }
  }

  /// House number [i], which decides its colours and roof.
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
      Palette.paper, Palette.sand, Palette.blush, //
      Palette.paper, Palette.wall,
    ];
    const roofs = [
      Palette.coral, Palette.stone, Palette.teal, //
      Palette.paper, Palette.coral,
    ];
    k.building(
      x,
      0.09,
      z,
      turn: turn,
      () => k.decoHouse(
        1.95,
        1.85,
        floors,
        walls[i % 5],
        roofs[i * 2 % 5],
        shop: hasShop ? Palette.accents[i * 3 % 4] : null,
        variant: i,
      ),
    );
  }

  /// Two trains, ten road vehicles on the drive, a ferry and two sailing
  /// boats.
  static List<Mover> movers() {
    final cruise = Track([
      for (final [x, z] in roundCorners(const [
        [12.2, 1.7],
        [12.2, 6.4],
        [8.6, 8.6],
        [6.4, 12.2],
        [1.7, 12.2],
        [1.6, 10.2],
        [8.2, 8.2],
        [10.2, 1.6],
      ], 1.1))
        (x, 0, z),
    ]);
    return [
      for (final (i, (direction, color)) in const [
        (1, Palette.plum),
        (-1, Palette.teal),
      ].indexed)
        Mover((k) => _train(k, color), (time) {
          final along = (time * 2.6 + i * 26) % 52 - 26;
          return Affine.sized(
            along * direction,
            1.73,
            _railway - 0.6 * direction,
            0.86,
            turn: direction * math.pi / 2,
          );
        }),
      for (final (path, start, vehicles) in [
        (_arc(_drive - 0.55), 0.0, const [_taxi, _taxi, _bus, _taxi, _car]),
        (
          _arc(_drive + 0.55).reversed.toList(),
          3.0,
          const [_taxi, _car, _taxi, _taxi, _taxi],
        ),
      ])
        ..._stream(_along(extended(path, 10, 0.8)), start, vehicles),
      for (final (i, start) in const [0.0, 0.36, 0.7].indexed)
        Mover((k) => i == 0 ? k.ferry() : k.sailingBoat(Palette.accents[i]), (
          time,
        ) {
          final p = cruise.at(start * cruise.length + time * 0.36);
          return Affine.sized(
            p.x,
            -0.74 + 0.018 * math.sin(time * 0.8 + i),
            p.z,
            i == 0 ? 0.66 : 0.74,
            turn: math.atan2(p.headX, p.headZ),
            roll: 0.028 * math.sin(time * 0.7 + i),
          );
        }),
    ];
  }

  static Iterable<Mover> _stream(
    Track road,
    double start,
    List<void Function(MeshBuilder, int)> vehicles,
  ) => [
    for (final (i, draw) in vehicles.indexed)
      Mover.onRoad(
        (k) => draw(k, i),
        road,
        start: start + i * 8.2,
        loop: vehicles.length * 8.2,
      ),
  ];

  static void _train(MeshBuilder k, int color) {
    for (var i = -2; i <= 2; i++) {
      k.at(0, 0, i * 2.2, () => k.coach(color));
    }
  }

  static void _taxi(MeshBuilder k, int i) => k.blackTaxi();
  static void _bus(MeshBuilder k, int i) => k.bus();
  static void _car(MeshBuilder k, int i) => k.car(i);
}
