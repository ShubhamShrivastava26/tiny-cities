import 'dart:math' as math;

import '../kit/details.dart';
import '../kit/trees.dart';
import '../mesh_builder.dart';
import '../palette.dart';
import '../shapes.dart';

const _tau = math.pi * 2;

/// Kolkata's landmarks, each standing on its own foot at the origin.
extension KolkataLandmarks on MeshBuilder {
  /// The steel bridge carrying the avenue over the river, [length] long and
  /// running along x.
  void howrahBridge(double length) {
    const steel = Palette.iron, deck = 0.02, side = 1.34;
    final half = length / 2, tower = half - 1.15;
    double top(double x) {
      final a = x.abs();
      return a < tower
          ? 4.7 - 2.05 * math.sin((tower - a) / tower * math.pi / 2)
          : 4.7 - (a - tower) / (half - tower) * 4.2;
    }

    box(0, deck - 0.24, 0, length, 0.24, 2.95, Palette.steel, bevel: 0.03);
    box(0, deck, 0, length, 0.012, 2.3, Palette.road, bevel: 0);
    for (var i = 0; i < (length / 1.24).floor(); i++) {
      box(
        -half + 0.7 + i * 1.24,
        deck + 0.012,
        0,
        0.62,
        0.006,
        0.045,
        Palette.line,
        bevel: 0,
      );
    }
    for (final s in const [-1, 1]) {
      final z = s * side;
      const bays = 18;
      for (var i = 0; i < bays; i++) {
        final a = -half + length * i / bays;
        final b = -half + length * (i + 1) / bays;
        final m = math.max(top(a), 0.3), n = math.max(top(b), 0.3);
        beam([a, m, z], [b, n, z], 0.15, steel);
        beam([a, 0.22, z], [b, 0.22, z], 0.12, steel);
        if (i > 0) beam([a, 0.2, z], [a, m, z], 0.07, steel);
        final up = i.isEven;
        beam([a, up ? 0.2 : m, z], [b, up ? n : 0.2, z], 0.055, steel);
      }
      for (final t in const [-1, 1]) {
        for (final o in const [-0.13, 0.13]) {
          box(t * tower + o, -1.3, z, 0.09, 6.1, 0.26, steel, bevel: 0);
        }
        for (var i = 0; i < 9; i++) {
          box(t * tower, -0.1 + i * 0.55, z, 0.3, 0.05, 0.2, steel, bevel: 0);
        }
        box(t * tower, 4.8, z, 0.5, 0.14, 0.42, steel, bevel: 0.02);
      }
      box(
        0,
        0.42,
        s * (side - 0.12),
        length,
        0.035,
        0.035,
        Palette.paper,
        bevel: 0,
      );
    }
    for (var i = 1; i < 14; i++) {
      final x = -half + length * i / 14;
      if (top(x) > 1.9) {
        beam([x, top(x), -side], [x, top(x), side], 0.07, steel);
      }
    }
    for (final t in const [-1, 1]) {
      final x = t * tower;
      beam([x, 3.1, -side], [x, 4.6, side], 0.06, steel);
      beam([x, 3.1, side], [x, 4.6, -side], 0.06, steel);
      beam([x, 3, -side], [x, 3, side], 0.1, steel);
      beam([x, 4.7, -side], [x, 4.7, side], 0.12, steel);
    }
  }

  /// The white marble memorial with its dome, corner towers and pools.
  void victoriaMemorial() {
    const marble = Palette.white, trim = Palette.paper;
    box(0, 0, 0, 10.4, 0.3, 5.6, Palette.snap(0xf3e9f0), bevel: 0.08);
    box(0, 0.28, 0, 9.6, 0.26, 4.9, marble, bevel: 0.06);
    for (var i = 0; i < 3; i++) {
      box(
        0,
        0.02 + i * 0.13,
        2.9 - i * 0.16,
        2.8,
        0.13,
        0.5,
        marble,
        bevel: 0.02,
      );
    }
    _memorialWing(-2.9, 3, marble, trim);
    _memorialWing(2.9, 3, marble, trim);
    box(0, 0.5, 0, 2.9, 2.9, 3.9, marble, bevel: 0.06);
    box(0, 3.35, 0, 3.2, 0.18, 4.2, trim, bevel: 0.03);
    shape(
      Shape.cached(
        'half disc',
        () => cylinderGrid(
          1,
          1,
          0.2,
          20,
          start: -math.pi / 2,
          sweep: math.pi,
        ).build(),
      ),
      trim,
      y: 2.1,
      z: 1.95,
      pitch: math.pi / 2,
      scaleX: 1.05,
      scaleY: 1,
      scaleZ: 1.05,
    );
    box(0, 0.5, 1.96, 2.1, 1.62, 0.2, trim, bevel: 0.02);
    detail(Detail.fan, 0, 0.55, 2.06, 1.5, 2.3);
    for (final s in const [-1, 1]) {
      cylinder(s * 1.22, 0.5, 2.02, 0.13, 2.8, marble, top: 0.12, sides: 8);
    }

    cylinder(0, 3.5, 0, 1.5, 0.3, marble, sides: 20);
    cylinder(0, 3.8, 0, 1.22, 1, marble, top: 1.2, sides: 20);
    for (var i = 0; i < 14; i++) {
      final a = i / 14 * _tau;
      cylinder(
        math.cos(a) * 1.36,
        3.8,
        math.sin(a) * 1.36,
        0.07,
        1,
        marble,
        sides: 6,
      );
    }
    cylinder(0, 4.78, 0, 1.52, 0.14, trim, sides: 20);
    shape(
      Shape.cached(
        'memorial dome',
        () => latheGrid(const [
          (1, 0), (1.02, 0.2), (0.97, 0.5), (0.84, 0.82), (0.62, 1.08), //
          (0.34, 1.24), (0.2, 1.28), (0.2, 1.5), (0.12, 1.66), (0, 1.7), //
        ], 22).build(),
      ),
      marble,
      y: 4.9,
      scaleX: 1.3,
    );
    for (var i = 0; i < 10; i++) {
      final a = i / 10 * _tau;
      List<double> rib(double t) => [
        math.cos(a) * 1.34 * math.cos(t),
        4.98 + 1.42 * math.sin(t),
        math.sin(a) * 1.34 * math.cos(t),
      ];
      beam(rib(0), rib(0.6), 0.05, trim);
      beam(rib(0.6), rib(1.15), 0.05, trim);
    }
    cone(0, 7.05, 0, 0.14, 0.55, Palette.slate, sides: 8);
    box(0, 7.35, 0, 0.5, 0.07, 0.1, Palette.slate, bevel: 0);
    ball(0, 7.62, 0, 0.1, Palette.slate);

    for (final i in const [-1, 1]) {
      for (final j in const [-1, 1]) {
        _memorialTower(i * 4.4, j * 1.75, j, marble, trim);
      }
    }
    for (final s in const [-1, 1]) {
      final x = s * 3.0;
      box(x, 0.12, 4.6, 3.4, 0.16, 1.7, Palette.snap(0xfff0e0));
      box(x, 0.2, 4.6, 3, 0.1, 1.3, Palette.snap(0x5fc8ee), bevel: 0.02);
      cylinder(x, 0.28, 4.6, 0.1, 0.4, marble, top: 0.16, sides: 8);
      ball(x, 0.78, 4.6, 0.13, Palette.snap(0xd8f6ff));
      for (var i = 0; i < 4; i++) {
        at(s * (1.3 + i * 1.15), 0, 5.75, () => bush(scale: 0.75));
      }
    }
    cylinder(0, 0, 4.7, 0.55, 0.35, marble, top: 0.45, sides: 10);
    box(0, 0.35, 4.7, 0.5, 0.7, 0.4, Palette.slate, bevel: 0.08);
    ball(0, 1.2, 4.7, 0.17, Palette.slate);
  }

  void _memorialWing(double x, double width, int marble, int trim) {
    box(x, 0.5, 0, width, 1.9, 3.2, marble);
    box(x, 2.36, 0, width + 0.24, 0.16, 3.44, trim, bevel: 0.03);
    box(x, 2.5, 0, width, 0.24, 3.2, marble, bevel: 0.03);
    final n = (width / 0.72).round();
    for (var i = 0; i < n; i++) {
      final u = (i - (n - 1) / 2) * width / n;
      for (final (side, s) in const [(0, 1), (2, -1)]) {
        window(Detail.arch, x + u * s, 0.7, 1.6 * s, 0.52, 1.2, side);
        cylinder(
          x + u + (i < n - 1 ? width / n / 2 : 0),
          0.5,
          1.72 * s,
          0.07,
          1.85,
          marble,
          sides: 6,
        );
      }
    }
  }

  void _memorialTower(double x, double z, int front, int marble, int trim) {
    cylinder(x, 0.5, z, 0.72, 2.5, marble, top: 0.68, sides: 14);
    cylinder(x, 2.95, z, 0.86, 0.14, trim, sides: 14);
    for (var i = 0; i < 6; i++) {
      final a = i * math.pi / 3;
      cylinder(
        x + math.cos(a) * 0.5,
        3.08,
        z + math.sin(a) * 0.5,
        0.06,
        0.62,
        marble,
        sides: 5,
      );
    }
    cylinder(x, 3.68, z, 0.72, 0.1, trim, top: 0.66, sides: 14);
    dome(x, 3.76, z, 0.56, marble);
    window(
      Detail.arch,
      x,
      1,
      z + front * 0.72,
      0.5,
      1.2,
      front > 0 ? 0 : 2,
      lit: true,
    );
  }

  /// The river temple with its nine spires.
  void dakshineswar() {
    final cream = Palette.snap(0xfff3dc);
    box(0, 0, 0, 6, 0.3, 6, Palette.snap(0xffe2c8), bevel: 0.08);
    box(0, 0.28, 0, 5.2, 0.3, 5.2, Palette.white);
    for (var i = 0; i < 4; i++) {
      box(
        0,
        0.02 + i * 0.14,
        3 - i * 0.15,
        2,
        0.14,
        0.5,
        Palette.white,
        bevel: 0.02,
      );
    }
    box(0, 0.55, 0, 4, 2.3, 4, cream, bevel: 0.06);
    for (var side = 0; side < 4; side++) {
      for (var i = 0; i < 3; i++) {
        final along = (i - 1) * 1.2;
        final (x, z) = onSide(4, 4, side, along);
        detail(Detail.fan, x, 0.6, z, 0.9, 1.5, side: side);
        final (sx, sz) = onSide(4, 4, side, along, 0.01);
        detail(Detail.stripe, sx, 2.2, sz, 0.9, 0.1, side: side);
      }
    }
    _curvedRoof(2.85, 4.1, cream);
    for (final i in const [-1, 1]) {
      for (final j in const [-1, 1]) {
        _spire(i * 1.55, 3.1, j * 1.55, 0.8, cream);
      }
    }
    box(0, 3.1, 0, 2.5, 1.3, 2.5, cream, bevel: 0.06);
    for (var side = 0; side < 4; side++) {
      final (x, z) = onSide(2.5, 2.5, side, 0);
      detail(Detail.fan, x, 3.3, z, 1, 1, side: side);
    }
    _curvedRoof(4.4, 2.6, cream);
    for (final i in const [-1, 1]) {
      for (final j in const [-1, 1]) {
        _spire(i * 0.95, 4.65, j * 0.95, 0.6, cream);
      }
    }
    _spire(0, 4.6, 0, 1.25, cream);
  }

  /// A square roof whose red eaves bow upward in the middle.
  void _curvedRoof(double y, double width, int cream) {
    const parts = 8;
    final red = Palette.snap(0xe2574c);
    for (var side = 0; side < 4; side++) {
      for (var i = 0; i < parts; i++) {
        final u = (i + 0.5) / parts * 2 - 1;
        final (x, z) = onSide(width, width, side, u * width / 2, 0.14);
        at(
          x,
          y + (1 - u * u) * 0.24,
          z,
          turn: side * math.pi / 2,
          () => box(0, 0, 0, width / parts + 0.03, 0.2, 0.34, red, bevel: 0.04),
        );
      }
    }
    box(0, y - 0.02, 0, width, 0.36, width, cream, bevel: 0.1);
  }

  /// One of the temple's small towers with a fluted dome.
  void _spire(double x, double y, double z, double scale, int cream) =>
      at(x, y, z, scale: scale, () {
        final gold = Palette.snap(0xffcf4a);
        box(0, 0, 0, 1, 1, 1, cream);
        for (var side = 0; side < 4; side++) {
          final (px, pz) = onSide(1, 1, side, 0);
          detail(Detail.fan, px, 0.05, pz, 0.66, 0.82, side: side);
        }
        box(0, 0.98, 0, 1.24, 0.12, 1.24, Palette.snap(0xe2574c), bevel: 0.04);
        shape(
          Shape.cached('fluted dome', () {
            final grid = latheGrid(const [
              (0.62, 0), (0.66, 0.2), (0.6, 0.55), (0.42, 0.95), //
              (0.2, 1.25), (0.08, 1.4), (0, 1.5), //
            ], 16);
            grid
              ..bend((_, x, y, z) {
                final flute = 1 + 0.07 * math.cos(math.atan2(z, x) * 8);
                return (x * flute, y, z * flute);
              })
              ..smooth();
            return grid.build();
          }),
          cream,
          y: 1.08,
        );
        ball(0, 2.6, 0, 0.12, gold);
        cone(0, 2.68, 0, 0.05, 0.5, gold, sides: 6);
      });

  /// The red brick railway station with its clock towers.
  void howrahStation() {
    final brick = Palette.snap(0xe8705c), trim = Palette.snap(0xfff0d8);
    final copper = Palette.snap(0x4fa08c), gold = Palette.snap(0xffcf4a);
    box(0, 0, 0, 3, 2.3, 8.4, brick, bevel: 0.06);
    box(0, 2.24, 0, 3.3, 0.16, 8.7, trim, bevel: 0.03);
    for (var i = 0; i < 8; i++) {
      final z = (i - 3.5) * 1.02;
      window(Detail.arch, 1.5, 0.1, z, 0.78, 1.15, 1);
      window(Detail.sash, 1.5, 1.4, z, 0.55, 0.66, 1);
    }
    for (final (side, z) in const [(0, 4.2), (2, -4.2)]) {
      for (var i = 0; i < 3; i++) {
        window(Detail.arch, (i - 1) * 0.9, 0.4, z, 0.62, 1.3, side);
      }
    }
    box(0.55, 0, 0, 2.6, 3.2, 2.4, brick, bevel: 0.06);
    box(0.55, 3.14, 0, 2.9, 0.16, 2.7, trim, bevel: 0.03);
    detail(Detail.fan, 1.86, 0.1, 0, 1.7, 2.5, side: 1);
    for (final s in const [-1, 1]) {
      final z = s * 1.7;
      box(1.15, 0, z, 1.25, 4.5, 1.25, brick, bevel: 0.06);
      for (final y in const [2.3, 3.3, 4.45]) {
        box(1.15, y, z, 1.5, 0.14, 1.5, trim, bevel: 0.03);
      }
      for (var side = 0; side < 4; side++) {
        final a = side * math.pi / 2;
        detail(
          Detail.clock,
          1.15 + math.sin(a) * 0.63,
          3.5,
          z + math.cos(a) * 0.63,
          0.86,
          0.86,
          side: side,
        );
      }
      window(Detail.arch, 1.78, 2.5, z, 0.5, 0.76, 1, lit: true);
      shape(
        Shape.cached(
          'square roof',
          () => cylinderGrid(0.18, 0.95, 1, 4).build(),
        ),
        copper,
        x: 1.15,
        y: 5.1,
        z: z,
        turn: math.pi / 4,
        scaleX: 0.98,
        scaleY: 1,
        scaleZ: 0.98,
      );
      ball(1.15, 5.72, z, 0.14, gold);
      cone(1.15, 5.8, z, 0.05, 0.55, gold, sides: 6);
    }
    for (final z in const [-2.9, 2.9]) {
      prism(-0.2, 2.4, z, 2.6, 0.8, 2.4, copper, hip: 0.5);
    }
  }
}
