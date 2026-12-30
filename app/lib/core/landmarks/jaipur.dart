import 'dart:math' as math;

import '../kit/details.dart';
import '../kit/houses.dart';
import '../mesh_builder.dart';
import '../palette.dart';
import '../shapes.dart';

const _quarter = math.pi / 2;

/// Jaipur's landmarks, each standing on its own foot at the origin.
extension JaipurLandmarks on MeshBuilder {
  /// The palace of winds: five tiers of arched bays.
  void palaceOfWinds() {
    const trim = Palette.white;
    final gold = Palette.snap(0xffcf4a);
    const widths = [8.6, 8.6, 6.9, 5.1, 3.2], bays = [7, 7, 5, 4, 1];
    box(0, 0, 0.1, 9.6, 0.4, 3.4, Palette.snap(0xffe6c8), bevel: 0.1);
    for (var i = 0; i < 3; i++) {
      box(0, i * 0.13, 2 - i * 0.16, 2.6, 0.13, 0.5, trim, bevel: 0.02);
    }
    for (final (i, width) in widths.indexed) {
      final y = 0.4 + i * 1.5, z = 0.7 - i * 0.06;
      box(0, y, -0.2, width, 1.5, 1.9 - i * 0.12, Palette.oldPink, bevel: 0.06);
      box(
        0,
        y + 1.36,
        -0.2,
        width + 0.26,
        // A hair above the walls' own top, or the two would flicker.
        0.144,
        2.15 - i * 0.12,
        trim,
        bevel: 0.04,
      );
      for (var j = 0; j < bays[i]; j++) {
        // The door takes the middle bay of the ground floor.
        if (i == 0 && j == 3) continue;
        _bay(
          (j - (bays[i] - 1) / 2) * 1.2,
          y,
          z,
          i.isOdd ? Palette.paper : Palette.sand,
          trim,
          gold,
        );
      }
      if (i > 1) {
        for (final s in const [-1, 1]) {
          final x = s * (width / 2 + 0.45);
          dome(x, y, -0.1, 0.38, Palette.sand, height: 0.95);
        }
      }
      final back = (width / 1.2).round();
      for (var j = 0; j < back; j++) {
        window(
          Detail.arch,
          (j - (back - 1) / 2) * 1.2,
          y + 0.3,
          -1.15 + i * 0.06,
          0.6,
          0.9,
          2,
        );
      }
    }
    dome(0, 7.9, -0.1, 0.75, gold, height: 0.95);
    detail(Detail.archDoor, 0, 0.4, 0.78, 1.1, 1.36);
  }

  /// One of the palace's eight-sided bays, with windows on three sides.
  void _bay(double x, double y, double z, int cap, int trim, int gold) {
    cylinder(x, y + 0.12, z, 0.5, 0.98, Palette.palePink, sides: 8);
    cylinder(x, y + 0.02, z, 0.57, 0.12, trim, sides: 8);
    cylinder(x, y + 1.04, z, 0.58, 0.08, trim, sides: 8);
    for (final a in const [-1, 0, 1]) {
      at(
        x,
        y + 0.2,
        z,
        turn: a * math.pi / 4,
        () => window(
          a == 0 ? Detail.lattice : Detail.arch,
          0,
          0,
          0.46,
          0.34,
          0.76,
          0,
        ),
      );
    }
    shape(
      Shape.cached(
        'bay dome',
        () => latheGrid(const [
          (1, 0), (1.05, 0.2), (1.03, 0.44), (0.9, 0.72), (0.66, 0.95), //
          (0.38, 1.1), (0.14, 1.2), (0, 1.3), //
        ], 20).build(),
      ),
      cap,
      x: x,
      y: y + 1.1,
      z: z,
      scaleX: 0.5,
      scaleY: 0.36,
      scaleZ: 0.5,
    );
    ball(x, y + 1.62, z, 0.06, gold);
  }

  /// The hill fort. Its walls reach down into the rock below its foot.
  void hillFort() {
    const stone = Palette.honey, trim = Palette.white;
    final red = Palette.snap(0xff8a7a), pale = Palette.snap(0xfff0cc);
    for (final (x, z, width, depth) in const [
      (0.0, 2.4, 8.4, 0.6),
      (0.0, -2.4, 8.4, 0.6),
      (4.1, 0.0, 0.6, 5.0),
      (-4.1, 0.0, 0.6, 5.0),
    ]) {
      box(x, -3.6, z, width, 5, depth, stone, bevel: 0.06);
      final alongX = width > depth;
      final teeth = (math.max(width, depth) / 0.55).floor();
      for (var i = 0; i < teeth; i++) {
        final u = 0.3 + i * 0.55;
        box(
          alongX ? x - width / 2 + u : x,
          1.36,
          alongX ? z : z - depth / 2 + u,
          0.34,
          0.34,
          0.34,
          stone,
          bevel: 0.08,
        );
      }
    }
    for (final i in const [-1, 0, 1]) {
      for (final j in const [-1, 1]) {
        if (i == 0 && j < 0) continue;
        final x = i == 0 ? -1.9 : i * 4.1, z = j * 2.4;
        cylinder(x, -3.6, z, 0.9, 5.7, stone, top: 0.76, sides: 14);
        cylinder(x, 2, z, 0.95, 0.24, Palette.snap(0xfff3e2), sides: 14);
        if (i != 0) chhatri(x, 2.22, z, 0.6, red);
      }
    }
    box(-0.4, 0, -0.5, 5, 2.5, 2.4, Palette.snap(0xffe9bd), bevel: 0.06);
    box(-0.4, 2.44, -0.5, 5.3, 0.16, 2.7, trim, bevel: 0.03);
    box(0.6, 2.5, -0.6, 2.6, 1.5, 1.8, pale, bevel: 0.06);
    box(0.6, 3.94, -0.6, 2.9, 0.14, 2.1, trim, bevel: 0.03);
    for (var i = 0; i < 5; i++) {
      window(Detail.arch, -2.4 + i, 0.7, 0.7, 0.62, 1.2, 0);
    }
    for (var i = 0; i < 3; i++) {
      window(Detail.lattice, -0.2 + i * 0.8, 2.75, 0.3, 0.55, 0.95, 0);
    }
    chhatri(0.6, 4.06, -0.6, 0.72, Palette.snap(0xffcf4a));
    for (final x in const [-2.4, -1.4]) {
      chhatri(x, 2.58, -0.5, 0.44, red);
    }
    detail(Detail.fan, 1.3, -1.1, 2.72, 1.7, 2.3);
    for (var i = 0; i < 4; i++) {
      box(1.3, -1.2 - i * 0.35, 3 + i * 0.4, 1.8, 0.3, 0.5, pale, bevel: 0.04);
    }
  }

  /// The palace standing in the lake, on a footing that reaches the bed.
  void lakePalace() {
    const trim = Palette.white;
    box(0, -1.5, 0, 5.6, 0.95, 4.2, Palette.honey, bevel: 0.04);
    box(0, -1.4, 0, 5, 2.6, 3.6, Palette.snap(0xffe7a8), bevel: 0.08);
    box(0, 1.16, 0, 5.4, 0.16, 4, trim, bevel: 0.04);
    box(0, 1.3, 0, 3, 1.2, 2, Palette.snap(0xfff0c4), bevel: 0.06);
    box(0, 2.46, 0, 3.3, 0.14, 2.3, trim, bevel: 0.03);
    for (final i in const [-1, 1]) {
      for (final j in const [-1, 1]) {
        chhatri(i * 2.1, 1.3, j * 1.4, 0.5, Palette.snap(0xff8a9a));
      }
    }
    chhatri(0, 2.6, 0, 0.7, Palette.snap(0xffcf4a));
    for (var i = 0; i < 5; i++) {
      for (final (side, z) in const [(0, 1.8), (2, -1.8)]) {
        window(Detail.arch, (i - 2) * 0.95, 0.05, z, 0.66, 0.95, side);
      }
    }
    for (var i = 0; i < 3; i++) {
      window(Detail.lattice, (i - 1) * 0.9, 1.4, 1, 0.6, 0.95, 0);
    }
  }

  /// The great stone sundial.
  void royalSundial() {
    final face = Palette.snap(0xffd877), red = Palette.snap(0xff9d94);
    box(0, 0, 0, 4.4, 0.14, 4.4, Palette.snap(0xffe6c8), bevel: 0.04);
    polygon(
      const [
        [-0.3, 0.1, 1.8],
        [0.3, 0.1, 1.8],
        [0.3, 3.4, -1.6],
        [-0.3, 3.4, -1.6],
      ],
      Palette.snap(0xffc34f),
      const [0, 0, -1.5],
    );
    for (final s in const [-1, 1]) {
      polygon(
        [
          [s * 0.3, 0.1, 1.8],
          [s * 0.3, 0.1, -1.6],
          [s * 0.3, 3.4, -1.6],
        ],
        face,
        const [0, 1, -0.5],
      );
    }
    box(0, 0.1, -1.6, 0.6, 3.3, 0.12, Palette.snap(0xffcf66), bevel: 0.02);
    for (var i = 0; i < 12; i++) {
      box(
        0,
        0.14 + i * 0.265,
        1.6 - i * 0.275,
        0.4,
        0.1,
        0.2,
        Palette.white,
        bevel: 0,
      );
    }
    for (final s in const [-1, 1]) {
      shape(
        Shape.cached(
          'quarter ring',
          () => ringGrid(0.14, 6, 14, sweep: _quarter).build(),
        ),
        Palette.snap(0xfff3e2),
        x: s * 0.35,
        y: 1.7,
        z: -0.2,
        roll: s > 0 ? -_quarter : math.pi,
        scaleX: 1.5,
        scaleY: 1.5,
        scaleZ: 2.4,
      );
    }
    dome(0, 3.4, -1.6, 0.34, Palette.snap(0xff8a7a));
    cylinder(1.5, 0.1, 1.5, 0.5, 0.25, red, sides: 14);
    cylinder(-1.5, 0.1, 1.5, 0.5, 0.25, red, sides: 14);
  }

  /// The round fountain in the middle of the garden.
  void fountain() {
    const stone = Palette.paper;
    cylinder(0, 0, 0, 1.05, 0.2, stone, sides: 48);
    cylinder(0, 0.17, 0, 0.92, 0.045, Palette.water, sides: 48);
    cylinder(0, 0.2, 0, 0.1, 0.5, stone, top: 0.08, sides: 16);
    cylinder(0, 0.66, 0, 0.42, 0.06, stone, top: 0.48, sides: 32);
    cylinder(0, 0.72, 0, 0.07, 0.26, stone, top: 0.05, sides: 14);
    cylinder(0, 0.95, 0, 0.2, 0.05, stone, top: 0.24, sides: 24);
  }
}
