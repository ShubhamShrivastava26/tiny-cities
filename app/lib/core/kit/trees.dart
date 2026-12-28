import 'dart:math' as math;

import '../mesh_builder.dart';
import '../palette.dart';
import '../shapes.dart';

/// A leafy clump of balls, each `(x, y, z, radius)`, with an uneven surface.
Shape _canopy(String name, List<(double, double, double, double)> balls) =>
    Shape.cached('canopy $name', () {
      final positions = <double>[], normals = <double>[];
      final ball = icosphere(4);
      for (final (bx, by, bz, r) in balls) {
        for (var i = 0; i < ball.length; i += 3) {
          final x = ball[i], y = ball[i + 1], z = ball[i + 2];
          final bump =
              r *
              (1 +
                  0.05 * math.sin(x * 7 + by * 9) * math.sin(y * 8 + bx * 7) +
                  0.04 * math.sin(z * 11 + bz * 5 + x * 6));
          positions.addAll([bx + x * bump, by + y * bump, bz + z * bump]);
          normals.addAll([
            x + 0.22 * math.sin(y * 13 + bx * 20),
            y + 0.22 * math.sin(z * 13 + by * 20),
            z + 0.22 * math.sin(x * 13 + bz * 20),
          ]);
        }
      }
      return Shape(positions, normals);
    });

Shape get _low => _canopy('low', const [
  (0, 0.95, 0, 0.46),
  (0.36, 0.82, 0.14, 0.36),
  (-0.34, 0.86, 0.2, 0.36),
  (0.08, 0.84, -0.36, 0.35),
  (-0.1, 0.78, 0.4, 0.32),
]);

Shape get _top => _canopy('top', const [
  (0.05, 1.3, 0.04, 0.4),
  (-0.24, 1.18, -0.12, 0.3),
  (0.28, 1.14, -0.1, 0.28),
]);

Shape get _column => _canopy('column', const [
  (0, 0.55, 0, 0.3),
  (0, 0.9, 0, 0.31),
  (0, 1.25, 0, 0.27),
  (0, 1.55, 0, 0.2),
  (0, 1.78, 0, 0.12),
]);

Shape get _bush => _canopy('bush', const [
  (0, 0.16, 0, 0.26),
  (0.24, 0.12, 0.06, 0.2),
  (-0.22, 0.13, 0.08, 0.21),
]);

/// One ragged skirt of a fir.
Shape get _firSkirt => Shape.cached('fir skirt', () {
  final cone = cylinderGrid(0, 1, 1, 18, open: true);
  cone
    ..bend((i, x, y, z) {
      if (y >= 0) return (x, y, z);
      final spread = i.isOdd ? 0.84 : 1.06;
      return (x * spread, y - (i.isOdd ? -0.05 : 0.04), z * spread);
    })
    ..smooth();
  return cone.build();
});

Shape get _palmLeaf => Shape.cached('palm leaf', () {
  final leaf = sphereGrid(14, 6);
  leaf
    ..bend((i, x, y, z) {
      final u = (x + 1) / 2;
      return (
        u * 0.98,
        y * 0.03 + 0.26 * math.sin(u * 2.3) - 0.5 * u * u - z.abs() * 0.09,
        z * 0.15 * (1 - 0.3 * u),
      );
    })
    ..smooth();
  return leaf.build();
});

/// Everything that grows. Each stands on the origin at about its natural size.
extension Trees on MeshBuilder {
  void roundTree({
    double scale = 1,
    int low = Palette.deep,
    int top = Palette.green,
  }) {
    cylinder(
      0,
      0,
      0,
      0.075 * scale,
      0.7 * scale,
      Palette.wood,
      top: 0.055 * scale,
    );
    shape(_low, low, scaleX: scale);
    shape(_top, top, scaleX: scale);
  }

  void blossomTree({double scale = 1}) => roundTree(
    scale: scale,
    low: Palette.snap(0xe79fb0),
    top: Palette.snap(0xf3bfca),
  );

  void tallTree({double scale = 1}) {
    cylinder(0, 0, 0, 0.05 * scale, 0.3 * scale, Palette.wood);
    shape(_column, Palette.deep, scaleX: scale);
  }

  void bush({double scale = 1}) => shape(_bush, Palette.green, scaleX: scale);

  void pine({double scale = 1, bool snow = false}) {
    cylinder(0, 0, 0, 0.07 * scale, 0.3 * scale, Palette.wood);
    for (final (i, (r, y, h)) in const [
      (0.56, 0.25, 0.7),
      (0.46, 0.62, 0.66),
      (0.35, 0.98, 0.6),
      (0.22, 1.32, 0.52),
    ].indexed) {
      shape(
        _firSkirt,
        i.isOdd ? Palette.firLight : Palette.firDark,
        y: (y + h / 2) * scale,
        turn: i * 0.4,
        scaleX: r * scale,
        scaleY: h * scale,
        scaleZ: r * scale,
      );
      if (!snow) continue;
      shape(
        _firSkirt,
        Palette.white,
        y: (y + h * 0.56) * scale,
        turn: i * 0.4,
        scaleX: r * 0.8 * scale,
        scaleY: h * 0.86 * scale,
        scaleZ: r * 0.8 * scale,
      );
    }
  }

  void palm({double scale = 1}) {
    const trunk = [
      (0.0, 0.0),
      (0.05, 0.5),
      (0.13, 1.0),
      (0.25, 1.5),
      (0.42, 1.98),
    ];
    for (var i = 0; i < 4; i++) {
      final (x0, y0) = trunk[i];
      final (x1, y1) = trunk[i + 1];
      beam(
        [x0 * scale, y0 * scale, 0],
        [x1 * scale, (y1 + 0.02) * scale, 0],
        (0.12 - i * 0.015) * scale,
        Palette.wood,
      );
    }
    for (var i = 0; i < 9; i++) {
      at(
        0.42 * scale,
        1.98 * scale,
        0,
        turn: i / 9 * math.pi * 2,
        () => shape(
          _palmLeaf,
          i.isOdd ? Palette.green : Palette.deep,
          roll: (i % 3 - 1) * 0.14,
          scaleX: scale,
        ),
      );
    }
  }
}
