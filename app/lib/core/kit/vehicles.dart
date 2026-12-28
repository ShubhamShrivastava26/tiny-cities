import 'dart:math' as math;

import '../curve.dart';
import '../mesh_builder.dart';
import '../palette.dart';
import '../shapes.dart';
import 'details.dart';

const _quarter = math.pi / 2;

Shape get _tyre =>
    Shape.cached('tyre', () => cylinderGrid(1, 1, 1, 20).build());

Shape get _hull => Shape.cached('hull', () {
  final hull = sphereGrid(28, 12, from: _quarter, sweep: _quarter);
  hull
    ..bend((i, x, y, z) => (x, y * 0.5 + 0.42 * z * z * z * z, z))
    ..smooth();
  return hull.build();
});

Shape get _deck =>
    Shape.cached('deck', () => cylinderGrid(1, 1, 1, 28).build());

Shape get _ear => Shape.cached('ear', () => sphereGrid(16, 10).build());

/// Half a tube: a boat's curved roof, seen from above.
Shape _halfTube(double radius) => cylinderGrid(
  radius,
  radius,
  1,
  20,
  open: true,
  start: -_quarter,
  sweep: math.pi,
).build();

/// Everything that moves. Vehicles stand on the origin and face +z.
extension Vehicles on MeshBuilder {
  void _wheels(
    double x,
    double z, {
    double radius = 0.17,
    List<double> rows = const [1, -1],
  }) {
    for (final row in rows) {
      for (final side in const [-1, 1]) {
        shape(
          _tyre,
          Palette.ink,
          x: side * x,
          y: radius,
          z: row * z,
          roll: _quarter,
          scaleX: radius,
          scaleY: 0.14,
          scaleZ: radius,
        );
      }
    }
  }

  void _headlights(double x, double y, double z) {
    for (final side in const [-1, 1]) {
      shape(
        _tyre,
        Palette.paper,
        x: side * x,
        y: y,
        z: z,
        pitch: _quarter,
        scaleX: 0.07,
        scaleY: 0.04,
        scaleZ: 0.07,
        finish: Finish.bulb,
      );
    }
  }

  /// Kolkata's yellow taxi.
  void ambassador() {
    _wheels(0.4, 0.54);
    box(0, 0.16, 0, 0.92, 0.34, 1.86, Palette.ochre, bevel: 0.12);
    box(0, 0.44, 0.58, 0.66, 0.13, 0.62, Palette.ochre);
    box(0, 0.5, -0.1, 0.76, 0.32, 0.94, Palette.ink, bevel: 0.08);
    box(0, 0.8, -0.1, 0.8, 0.1, 0.96, Palette.ochre, bevel: 0.04);
    box(0, 0.9, -0.1, 0.26, 0.1, 0.16, Palette.paper, bevel: 0);
    _headlights(0.32, 0.36, 0.93);
  }

  /// Mumbai's black and yellow taxi.
  void blackTaxi() {
    _wheels(0.4, 0.5);
    box(0, 0.16, 0, 0.9, 0.36, 1.75, Palette.ink, bevel: 0.1);
    box(0, 0.5, -0.06, 0.74, 0.3, 0.9, Palette.glass, bevel: 0.06);
    box(0, 0.78, -0.06, 0.78, 0.1, 0.92, Palette.ochre, bevel: 0.03);
    _headlights(0.3, 0.36, 0.875);
  }

  void car([int variant = 0]) {
    const length = 1.7;
    final color = Palette.accents[variant % 5];
    _wheels(0.38, length * 0.3);
    box(0, 0.16, 0, 0.88, 0.36, length, color, bevel: 0.1);
    box(0, 0.5, -0.06, 0.74, 0.3, length * 0.52, Palette.ink, bevel: 0.06);
    box(0, 0.78, -0.06, 0.76, 0.06, length * 0.5, Palette.paper, bevel: 0);
    _headlights(0.3, 0.36, length / 2);
  }

  void autoRickshaw() {
    _wheels(0.3, 0.38, radius: 0.15);
    box(0, 0.14, 0, 0.78, 0.4, 1.2, Palette.teal, bevel: 0.1);
    box(0, 0.52, -0.12, 0.64, 0.36, 0.74, Palette.ink, bevel: 0.04);
    box(0, 0.86, -0.06, 0.8, 0.12, 1, Palette.ochre);
    _headlights(0.24, 0.32, 0.6);
  }

  void bus([int color = Palette.coral]) {
    _wheels(0.46, 0.85, radius: 0.2);
    box(0, 0.2, 0, 1.08, 0.62, 2.7, color, bevel: 0.08);
    box(0, 0.8, 0, 1.04, 0.46, 2.62, Palette.glass);
    box(0, 1.24, 0, 1.08, 0.12, 2.7, Palette.paper, bevel: 0.04);
    for (var i = 0; i < 4; i++) {
      final z = -1 + i * 0.66;
      box(0, 0.8, z, 1.07, 0.46, 0.08, Palette.paper, bevel: 0);
    }
    _headlights(0.38, 0.42, 1.35);
  }

  void tram() {
    for (final j in const [-1, 1]) {
      at(0, 0, j * 1.62, () {
        _wheels(0.42, 0.8, radius: 0.15);
        box(0, 0.18, 0, 1.1, 0.62, 3, Palette.teal, bevel: 0.08);
        box(0, 0.78, 0, 1.06, 0.52, 2.92, Palette.glass);
        box(0, 1.28, 0, 1.14, 0.12, 3.04, Palette.paper, bevel: 0.04);
        box(0, 1.4, 0, 0.6, 0.1, 2, Palette.stone, bevel: 0.02);
        box(0, 0.66, 0, 1.12, 0.1, 3.02, Palette.paper, bevel: 0);
        for (var i = 0; i < 5; i++) {
          final z = -1.2 + i * 0.6;
          box(0, 0.78, z, 1.09, 0.52, 0.07, Palette.paper, bevel: 0);
        }
      });
    }
    box(0, 0.3, 0, 0.5, 0.3, 0.4, Palette.ink, bevel: 0);
    beam([0, 1.5, 1.4], [0, 2, 0.9], 0.05, Palette.slate);
    box(0, 1.98, 0.9, 0.8, 0.05, 0.05, Palette.slate, bevel: 0);
    _headlights(0.36, 0.42, 3.13);
    at(0, 0, 0, () => _headlights(0.36, 0.42, -3.13), turn: math.pi);
  }

  void _boatBody(int color, double hull, double deck) {
    for (final (side, finish) in [
      (_hull, Finish.matte),
      (Shape.cached('hull inside', _hull.mirrored), Finish.inside),
    ]) {
      shape(
        side,
        color,
        y: 0.28,
        scaleX: 0.46,
        scaleY: 0.6,
        scaleZ: hull,
        finish: finish,
      );
    }
    shape(
      _deck,
      Palette.sand,
      y: 0.27,
      scaleX: 0.42,
      scaleY: 0.03,
      scaleZ: deck,
    );
  }

  /// A wooden river boat with a curved roof.
  void nouka([int color = Palette.brick]) {
    _boatBody(color, 1.5, 1.3);
    shape(
      Shape.cached('boat roof', () => _halfTube(1)),
      Palette.ochre,
      y: 0.28,
      z: -0.1,
      pitch: -_quarter,
      scaleX: 0.36,
      scaleY: 1,
      scaleZ: 0.44,
    );
    shape(
      Shape.cached('boat roof lining', () => _halfTube(0.96).mirrored()),
      Palette.wood,
      y: 0.28,
      z: -0.1,
      pitch: -_quarter,
      scaleX: 0.36,
      scaleY: 0.99,
      scaleZ: 0.44,
    );
  }

  void sailingBoat([int color = Palette.coral]) {
    _boatBody(Palette.paper, 1.35, 1.18);
    cylinder(0, 0.28, 0.1, 0.035, 2.1, Palette.wood);
    for (final s in const [-1.0, 1.0]) {
      final x = s * 0.012;
      polygon(
        [
          [x, 2.35, 0.04],
          [x, 0.6, -0.95],
          [x, 0.6, 0.04],
        ],
        Palette.white,
        [-s, 1, 0],
      );
      polygon(
        [
          [x, 2.1, 0.18],
          [x, 0.6, 0.9],
          [x, 0.6, 0.18],
        ],
        color,
        [-s, 1, 0],
      );
    }
  }

  void ferry() {
    box(0, 0, 0, 1.2, 0.42, 3, Palette.slate, bevel: 0.12);
    box(0, 0.4, 0, 1.24, 0.08, 3.04, Palette.paper, bevel: 0);
    box(0, 0.48, -0.15, 0.95, 0.5, 1.9, Palette.paper);
    box(0, 0.98, -0.15, 1.1, 0.07, 2.1, Palette.stone, bevel: 0);
    box(0, 1.05, 0.35, 0.6, 0.4, 0.6, Palette.paper, bevel: 0.04);
    cylinder(0, 1.05, -0.6, 0.15, 0.5, Palette.coral, sides: 16);
    for (var i = 0; i < 4; i++) {
      for (final side in const [1, 3]) {
        window(
          Detail.sash,
          side == 1 ? 0.475 : -0.475,
          0.56,
          -0.85 + i * 0.48,
          0.42,
          0.34,
          side,
          lit: true,
        );
      }
    }
  }

  void elephant() {
    for (final i in const [-1, 1]) {
      for (final j in const [-1, 1]) {
        cylinder(
          i * 0.27,
          0,
          j * 0.36,
          0.16,
          0.55,
          Palette.steel,
          top: 0.15,
          sides: 14,
        );
      }
    }
    ball(0, 0.86, 0, 0.6, Palette.steel, flatten: 0.86);
    ball(0, 1.12, 0.66, 0.4, Palette.steel);
    box(0, 1.2, -0.05, 0.86, 0.12, 0.7, Palette.coral, bevel: 0.03);
    box(0, 1.3, -0.05, 0.6, 0.3, 0.5, Palette.ochre);
    for (final s in const [-1, 1]) {
      shape(
        _ear,
        Palette.steel,
        x: s * 0.42,
        y: 1.12,
        z: 0.56,
        turn: s * 0.5,
        scaleX: 0.24,
        scaleY: 0.32,
        scaleZ: 0.06,
      );
    }
    for (var i = 0; i < 6; i++) {
      ball(
        0,
        1 - i * 0.15,
        1 + math.sin(i * 0.5) * 0.12,
        0.13 - i * 0.009,
        Palette.steel,
      );
    }
  }

  void camel() {
    for (final i in const [-1, 1]) {
      for (final j in const [-1, 1]) {
        cylinder(
          i * 0.15,
          0,
          j * 0.32,
          0.06,
          0.7,
          Palette.sand,
          top: 0.07,
          sides: 10,
        );
      }
    }
    ball(0, 0.9, 0, 0.42, Palette.sand, flatten: 0.72);
    ball(0, 1.24, -0.04, 0.22, Palette.sand);
    box(0, 1.16, -0.04, 0.5, 0.1, 0.4, Palette.plum, bevel: 0.02);
    beam([0, 0.95, 0.36], [0, 1.5, 0.68], 0.17, Palette.sand);
    ball(0, 1.58, 0.8, 0.19, Palette.sand, flatten: 0.85);
  }

  void balloon([List<int> colors = const [Palette.coral, Palette.paper]]) {
    final gore = Shape.cached('balloon gore', () {
      final outline = SmoothCurve(const [
        (0.24, -1.35, 0),
        (0.72, -0.92, 0),
        (1.16, -0.3, 0),
        (1.3, 0.25, 0),
        (1.14, 0.82, 0),
        (0.7, 1.24, 0),
        (0.02, 1.42, 0),
      ]).sample(18);
      return latheGrid(
        [for (final (x, y, _) in outline) (x, y)],
        4,
        sweep: math.pi / 6,
      ).build();
    });
    for (var s = 0; s < 12; s++) {
      shape(gore, colors[s % 2], y: 2.9, turn: s * math.pi / 6);
    }
    cylinder(0, 0.75, 0, 0.3, 0.42, Palette.wood, top: 0.34, sides: 18);
    cylinder(0, 1.14, 0, 0.36, 0.07, Palette.sand, sides: 18);
    for (var i = 0; i < 4; i++) {
      final c = math.cos(i * _quarter), s = math.sin(i * _quarter);
      beam(
        [c * 0.3, 1.18, s * 0.3],
        [c * 0.24, 1.6, s * 0.24],
        0.025,
        Palette.slate,
      );
    }
  }

  void kite(int color) {
    for (final z in const [0.012, -0.012]) {
      for (final (y, x, c) in [
        (0.7, 0.52, color),
        (0.7, -0.52, Palette.paper),
        (-0.6, 0.52, Palette.paper),
        (-0.6, -0.52, color),
      ]) {
        polygon(
          [
            [0, y, z],
            [x, 0.1, z],
            [0, 0.1, z],
          ],
          c,
          const [0, 0, 0],
        );
      }
    }
    for (var i = 0; i < 4; i++) {
      final x = math.sin(i) * 0.05;
      box(x, -0.8 - i * 0.2, 0, 0.13, 0.08, 0.02, color, bevel: 0);
    }
  }

  void engine() {
    _wheels(0.42, 0.42, radius: 0.2, rows: const [1, 0, -1]);
    box(0, 0.2, 0, 0.92, 0.2, 2.1, Palette.ink, bevel: 0.03);
    for (final (color, z, radius, length) in const [
      (Palette.coral, 0.32, 0.4, 1.3),
      (Palette.ink, 0.98, 0.42, 0.08),
    ]) {
      shape(
        _tyre,
        color,
        y: 0.82,
        z: z,
        pitch: _quarter,
        scaleX: radius,
        scaleY: length,
        scaleZ: radius,
      );
    }
    box(0, 0.4, -0.62, 0.94, 1, 0.8, Palette.coral);
    box(0, 1.4, -0.62, 1.08, 0.1, 0.96, Palette.ink, bevel: 0.03);
    cylinder(0, 1.18, 0.68, 0.1, 0.42, Palette.ink, top: 0.17, sides: 18);
    for (final side in const [1, 3]) {
      window(
        Detail.sash,
        side == 1 ? 0.47 : -0.47,
        0.85,
        -0.62,
        0.62,
        0.52,
        side,
        lit: true,
      );
    }
    _headlights(0.24, 0.4, 1.05);
  }

  void coach([int color = Palette.coral]) {
    _wheels(0.42, 0.64);
    box(0, 0.18, 0, 0.98, 0.56, 2.1, color, bevel: 0.06);
    box(0, 0.72, 0, 0.94, 0.42, 2.04, Palette.glass, bevel: 0.04);
    box(0, 1.12, 0, 1.02, 0.12, 2.14, Palette.paper, bevel: 0.04);
    for (var i = 0; i < 4; i++) {
      final z = -0.84 + i * 0.56;
      box(0, 0.72, z, 0.97, 0.42, 0.08, Palette.paper, bevel: 0);
    }
  }

  /// A cable car, hanging from the origin.
  void cabin(int color) {
    box(0, -1.2, 0, 0.74, 0.34, 0.74, color, bevel: 0.06);
    box(0, -0.88, 0, 0.7, 0.32, 0.7, Palette.glass, bevel: 0.04);
    box(0, -0.58, 0, 0.78, 0.08, 0.78, color, bevel: 0.02);
    beam([0, -0.5, 0], [0, 0, 0], 0.04, Palette.slate);
  }
}
