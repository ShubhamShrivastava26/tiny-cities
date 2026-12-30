import 'dart:math' as math;

import '../affine.dart';
import '../city_model.dart';
import '../curve.dart';
import '../kit/details.dart';
import '../kit/houses.dart';
import '../kit/streets.dart';
import '../kit/trees.dart';
import '../kit/vehicles.dart';
import '../landmarks/shimla.dart';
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

/// How much is cut out of the slab's front corner.
const _notch = 4.1;

/// The height of each of the four steps, and how far they reach on x and z.
const _step = 1.3;
const _steps = [4.95, 1.55, -1.9, -5.4];

/// The middle of both roads on x and z, and how wide they are.
const _middle = 6.9, _road = 2.2;

/// Shimla: a toy train, tin roofs and fresh snow.
abstract final class Shimla {
  static const colors = CityColors.shimla;

  /// Where each house stands, on what height, which way it faces, its floors
  /// and whether it has a shop.
  static final List<(double, double, double, double, int, bool)> _houses = [
    for (final (i, v) in const [-11.8, -9.3, -6.8, -4.3, -1.8].indexed) ...[
      (v, -0.35, _step * 2, 0, 1 + i % 2, false),
      (-0.35, v, _step * 2, math.pi / 2, 2 - i % 2, false),
    ],
    for (final (i, v) in const [-11.6, -9.1, -6.6, -4.1].indexed) ...[
      (v, -3.75, _step * 3, 0, 1 + (i + 1) % 2, false),
      (-3.75, v, _step * 3, math.pi / 2, 1 + i % 2, false),
    ],
    (10.2, 3.6, 0.09, -math.pi / 2, 2, true),
    (10.2, 1.2, 0.09, -math.pi / 2, 1, false),
    (10.2, -1.2, 0.09, -math.pi / 2, 2, true),
    (10.2, -3.6, 0.09, -math.pi / 2, 1, false),
    (1.4, 10.4, 0.09, math.pi, 2, true),
    (3.8, 10.4, 0.09, math.pi, 1, true),
  ];

  /// What can be tapped.
  static final spots = [
    const Spot('Church on the ridge', -9.3, _step * 4, -9.3, 2.4, 8),
    const Spot('Hill lodge', -7.3, 0.09, 10.3, 3, 5),
    for (final (x, z, y, _, _, _) in _houses) Spot('', x, y, z, 1, 3.6),
  ];

  static final Outline _slab = roundCorners(const [
    [-_h, -_h],
    [_h, -_h],
    [_h, _h - _notch],
    [_h - _notch, _h - _notch, 0.7],
    [_h - _notch, _h],
    [-_h, _h],
  ], 1);

  static CityModel build() {
    final k = MeshBuilder(random: SeededRandom.forCity('shimla'));
    ground(k);
    buildings(k);
    return CityModel.bake(still: k, movers: movers(), outline: _slab);
  }

  /// The slab, its snowy steps, roads and pavements.
  static void ground(MeshBuilder k) {
    const inner = _middle - _road / 2, outer = _middle + _road / 2;
    const edge = _h - 0.12, block = _h - 0.35;
    k
      ..slab(colors, base: _slab)
      ..plate(
        [
          for (final [x, z] in _slab) [x * 0.991, z * 0.991],
        ],
        0.004,
        Palette.road,
      );
    for (final (i, reach) in _steps.indexed) {
      k.terrace(
        roundCorners([
          [-_h, -_h, 1],
          [reach, -_h, 0.05],
          [reach, reach, 1.3],
          [-_h, reach, 0.05],
        ], 0.05),
        i * _step,
        _step,
        colors.slabTop,
        i.isOdd ? Palette.snowShade : Palette.snow,
      );
    }
    final beside = _steps[0] - 0.05;
    k
      ..block(
        roundCorners(const [
          [-block, outer],
          [inner, outer],
          [inner, block],
          [-block, block],
        ], 0.6),
        color: Palette.snow,
      )
      ..block(
        roundCorners(const [
          [outer, -block],
          [block, -block],
          [block, inner],
          [outer, inner],
        ], 0.6),
        color: Palette.snow,
      )
      ..block(
        roundedRect(-block, beside, inner, inner, 0.1),
        color: Palette.snowShade,
        height: 0.07,
      )
      ..block(
        roundedRect(beside, -block, inner, inner, 0.1),
        color: Palette.snowShade,
        height: 0.07,
      );
    for (final alongX in const [true, false]) {
      k
        ..roadLines(_middle, _road, -edge, inner - 0.5, alongX: alongX)
        ..roadLines(_middle, _road, outer + 0.4, edge, alongX: alongX);
    }
    k
      ..zebra(inner - 0.5, _middle, _road - 0.3, alongX: false)
      ..zebra(_middle, inner - 0.5, _road - 0.3, alongX: true);
    _railway(k);
  }

  /// The railway round the first step, running on past both cut edges.
  static final Track _line = () {
    const reach = 3.45, bend = 2.5, straight = reach - bend + _h;
    return Track([
      for (final [x, z] in extended(
        [
          for (var i = 0; i < 14; i++) [-_h + i * straight / 14, reach],
          for (var i = 0; i < 15; i++)
            [
              reach - bend + math.sin(i / 14 * math.pi / 2) * bend,
              reach - bend + math.cos(i / 14 * math.pi / 2) * bend,
            ],
          for (var i = 1; i <= 14; i++)
            [reach, reach - bend - i * straight / 14],
        ],
        18,
        0.8,
      ))
        (x, 0, z),
    ], closed: false);
  }();

  /// The height the sleepers lie on.
  static const _bed = _step + 0.01;

  static void _railway(MeshBuilder k) {
    bool within(TrackPoint p, double margin) =>
        math.max(p.x.abs(), p.z.abs()) < _h - margin;
    for (var s = 0.0; s < _line.length; s += 0.42) {
      final p = _line.at(s);
      if (!within(p, 0.15)) continue;
      k.at(
        p.x,
        _bed,
        p.z,
        () => k.box(0, 0, 0, 0.95, 0.04, 0.17, Palette.wood, bevel: 0),
        turn: math.atan2(p.headX, p.headZ),
      );
    }
    const parts = 260;
    for (final side in const [-0.3, 0.3]) {
      List<double> rail(TrackPoint p) => [
        p.x - p.headZ * side,
        _bed + 0.07,
        p.z + p.headX * side,
      ];
      for (var i = 0; i < parts; i++) {
        final a = _line.at(i / parts * _line.length);
        final b = _line.at((i + 1) / parts * _line.length);
        if (!within(a, 0.05) || !within(b, 0.05)) continue;
        k.beam(rail(a), rail(b), 0.05, Palette.slate);
      }
    }
  }

  /// Everything that stands on the ground. The order matters: it decides which
  /// windows are lit.
  static void buildings(MeshBuilder k) {
    k
      ..building(
        -9.3,
        _step * 4,
        -9.3,
        () => k.at(0, 1, 0, k.ridgeChurch),
        turn: math.pi / 4,
        scale: 0.92,
      )
      ..building(
        -7.3,
        0.09,
        10.3,
        () => k.at(0, 0.02, 0, k.hillLodge),
        scale: 0.82,
      );
    for (final (i, (x, z, y, turn, floors, hasShop)) in _houses.indexed) {
      _house(k, i, x, y, z, turn, floors, hasShop: hasShop);
    }
    _pines(k, 1.15, const [
      (-12.1, 9.8, 0), (-11.9, 12.1, 0), (-2.6, 9.4, 0), (-2.4, 11.9, 0), //
      (-0.4, 12.2, 0), (2.6, 12.2, 0), (5.1, 12.1, 0), (8.6, 4.9, 0), //
      (12, 4.8, 0), (12.1, 2.4, 0), (12, -0.1, 0), (12.2, -2.5, 0), //
      (12, -5, 0), (8.7, -5.6, 0), (8.6, -7.6, 0), (12.1, -12, 0), //
      (9.2, -12.1, 0),
    ]);
    _pines(k, 1, const [
      (-12.2, -0.2, 2), (-0.3, -12.4, 2), (0.55, 0.5, 2), (-3, -0.1, 2), //
      (-0.1, -3, 2), (-2.7, -2.7, 3), (-3.5, -12.4, 3), (-12.4, -3.6, 3), //
      (-5.4, -2.8, 3), (-12, -7.2, 4), (-7, -12, 4), (-11.9, -11.8, 4), //
      (-10.4, -12.1, 4), (-12.2, -9.8, 4), (-6.1, -9, 4), (-9, -6.2, 4), //
    ]);
    _pines(k, 0.72, const [
      (2.4, 2.2, 1), (-12.2, 2.3, 1), (2.3, -12.2, 1), (-6, 2.2, 1), //
      (2.2, -6, 1), //
    ]);
    for (final (x, z, turn) in const [
      (-4.6, 8.25, 0.0), (-10.0, 8.25, 0.0), (0.0, 8.25, 0.0), //
      (8.25, 0.0, math.pi / 2), (8.25, -6.0, math.pi / 2), //
      (-2.0, 5.55, math.pi), (-8.0, 5.55, math.pi), //
    ]) {
      k.object(x, 0.09, z, k.streetLamp, turn: turn, birth: 0.9);
    }
    for (final (x, z, turn) in const [
      (-9.6, 8.4, 0.0),
      (-5.0, 8.4, 0.0),
      (9.0, -8.9, math.pi / 2),
    ]) {
      k.object(x, 0.09, z, k.bench, turn: turn, scale: 0.8, birth: 0.9);
    }
    k
      ..object(10.4, 0.09, -8.6, () => _iceRink(k), birth: 0.6)
      ..object(0, 0, 0, () => _ropeway(k), birth: 0.5);
  }

  /// Snowy pines at `(x, z)`, each on its own step.
  static void _pines(
    MeshBuilder k,
    double scale,
    List<(double, double, int)> places,
  ) {
    for (final (i, (x, z, step)) in places.indexed) {
      k.object(
        x,
        step == 0 ? 0.09 : step * _step,
        z,
        () => k.pine(snow: true),
        turn: i.toDouble(),
        scale: scale * (0.88 + 0.24 * (i * 7 % 5) / 4),
        birth: 0.33 + Planting.birth(x, z),
        sway: 0.5,
      );
    }
  }

  /// House number [i], which decides its colours.
  static void _house(
    MeshBuilder k,
    int i,
    double x,
    double y,
    double z,
    double turn,
    int floors, {
    required bool hasShop,
  }) {
    const walls = [
      Palette.paper, Palette.sand, Palette.wall, //
      Palette.blush, Palette.paper,
    ];
    const roofs = [
      Palette.coral, Palette.teal, Palette.brick, Palette.ochre, //
      Palette.plum, Palette.coral, Palette.stone, //
    ];
    k.building(
      x,
      y,
      z,
      turn: turn,
      () => k.hillHouse(
        1.72,
        1.65,
        floors,
        walls[i % 5],
        roofs[i * 3 % 7],
        shop: hasShop ? Palette.accents[i * 2 % 4] : null,
      ),
    );
  }

  static void _iceRink(MeshBuilder k) => k
    ..cylinder(0, 0, 0, 1.55, 0.12, Palette.white, sides: 56)
    ..cylinder(0, 0.1, 0, 1.4, 0.03, Palette.ice, sides: 56);

  /// The ropeway's two ends, where its cables hang.
  static const Point3 _valley = (10.4, 3.1, -11);
  static const Point3 _hilltop = (-8.6, _step * 4 + 3, -11.6);

  static void _ropeway(MeshBuilder k) {
    for (final ((x, top, z), y, roof) in const [
      (_valley, 0.09, Palette.coral),
      (_hilltop, _step * 4, Palette.teal),
    ]) {
      k
        ..box(x, y, z, 1.5, 1.5, 1.4, Palette.paper, bevel: 0.03)
        ..box(x, y + 1.5, z, 1.8, 0.11, 1.7, roof, bevel: 0.02)
        ..box(x, y + 1.6, z, 1.6, 0.08, 1.5, Palette.white, bevel: 0.03)
        ..beam([x, y + 1.6, z], [x, top + 0.1, z], 0.12, Palette.slate)
        ..box(x, top, z, 0.12, 0.1, 1.3, Palette.slate, bevel: 0)
        ..window(Detail.wide, x, y + 0.45, z + 0.7, 1, 0.7, 0, lit: true);
    }
    final (ax, ay, az) = _valley;
    final (bx, by, bz) = _hilltop;
    for (final s in const [-0.5, 0.5]) {
      k.beam(
        [ax, ay + 0.05, az + s],
        [bx, by + 0.05, bz + s],
        0.028,
        Palette.slate,
      );
    }
  }

  /// The toy train with its smoke, two cable cars, twelve road vehicles and
  /// falling snow.
  static List<Mover> movers() => [
    for (var i = 0; i < 5; i++) _carriage(i),
    for (var i = 0; i < 7; i++) _smoke(i),
    for (var i = 0; i < 2; i++) _cableCar(i),
    for (final (lane, vehicles) in _traffic)
      for (final (i, draw) in vehicles.indexed)
        Mover.inLane((k) => draw(k, i), lane, i),
    ..._snowfall(),
  ];

  /// How fast the train runs, and how far before it comes round again.
  static const _trainSpeed = 1.35;
  static final double _trainLoop = _line.length + 4;

  /// The engine, then four coaches behind it.
  static Mover _carriage(int i) => Mover(
    (k) =>
        i == 0 ? k.engine() : k.coach(i.isOdd ? Palette.ochre : Palette.teal),
    (time) {
      final along =
          time * _trainSpeed % _trainLoop - i * 1.98 - (i == 0 ? 0 : 0.08);
      if (along <= 0 || along >= _line.length) return Affine.nowhere;
      final p = _line.at(along);
      return Affine.sized(
        p.x,
        _bed + 0.09,
        p.z,
        0.86,
        turn: math.atan2(p.headX, p.headZ),
      );
    },
  );

  /// A puff that leaves the funnel, rises, swells and fades.
  static Mover _smoke(int i) => Mover(
    (k) => k
      ..ball(0, 0, 0, 0.24, Palette.white)
      ..ball(0.16, 0.1, 0.02, 0.17, Palette.white)
      ..ball(-0.14, 0.06, 0.05, 0.15, Palette.white),
    (time) {
      final age = (time * 0.3 + i / 7) % 1;
      final along = (time - age / 0.3) * _trainSpeed % _trainLoop + 0.55;
      if (along <= 1 || along >= _line.length) return Affine.nowhere;
      final p = _line.at(along);
      final swell = math.sin(math.pow(age, 0.55) * math.pi);
      return Affine.sized(
        p.x + age * 0.5,
        _step + 1.55 + age * 1.9,
        p.z - age * 0.3,
        math.max(1e-4, math.pow(math.max(0, swell), 1.3) * (0.45 + age * 0.8)),
      );
    },
    shadow: false,
  );

  static Mover _cableCar(int i) =>
      Mover((k) => k.cabin(i == 0 ? Palette.coral : Palette.teal), (time) {
        final u = shuttle(time, 46, 0.06);
        final share = 0.06 + 0.88 * (i == 0 ? u : 1 - u);
        final (ax, ay, az) = _valley;
        final (bx, by, bz) = _hilltop;
        return Affine.sized(
          ax + (bx - ax) * share,
          ay + (by - ay) * share,
          az + (bz - az) * share + (i == 0 ? -0.5 : 0.5),
          0.9,
          roll: 0.02 * math.sin(time * 0.9 + i * 2),
        );
      });

  /// Where the city's random numbers have got to once it is built. The snow
  /// takes the next ones.
  static const snowSeed = 702262075;

  static List<Mover> _snowfall() {
    final random = SeededRandom(snowSeed);
    return [
      for (var i = 0; i < 120; i++)
        _flake(
          i,
          random.between(-12.5, 12.5),
          random.between(0, 15),
          random.between(-12.5, 12.5),
          random.between(0.6, 1.25),
        ),
    ];
  }

  /// A snowflake that falls from [start] at a pace that follows its [size].
  static Mover _flake(int i, double x, double start, double z, double size) =>
      Mover(
        (k) => k.ball(0, 0, 0, 0.045, Palette.white, finish: Finish.unlit),
        (time) {
          final y = (start - time * 0.5 * size) % 15;
          return Affine.sized(
            x + math.sin(time * 0.32 + i) * 0.5,
            y,
            z,
            size * _smooth(y / 1.5) * (1 - _smooth((y - 13) / 2)) + 1e-4,
          );
        },
        free: true,
        shadow: false,
      );

  /// Eases from 0 to 1.
  static double _smooth(double t) {
    final u = t.clamp(0.0, 1.0);
    return u * u * (3 - 2 * u);
  }

  static const _traffic = [
    (
      Lane(
        alongX: true,
        offset: _middle - 0.55,
        direction: 1,
        phase: 0,
        junction: _middle,
      ),
      [_car, _bus, _car],
    ),
    (
      Lane(
        alongX: true,
        offset: _middle + 0.55,
        direction: -1,
        phase: 0.16,
        junction: _middle,
      ),
      [_car, _car, _minibus],
    ),
    (
      Lane(
        alongX: false,
        offset: _middle - 0.55,
        direction: -1,
        phase: 0.5,
        junction: _middle,
      ),
      [_car, _car, _car],
    ),
    (
      Lane(
        alongX: false,
        offset: _middle + 0.55,
        direction: 1,
        phase: 0.66,
        junction: _middle,
      ),
      [_minibus, _car, _car],
    ),
  ];

  static void _car(MeshBuilder k, int i) => k.car(i);
  static void _bus(MeshBuilder k, int i) => k.bus();
  static void _minibus(MeshBuilder k, int i) => k.bus(Palette.teal);
}
