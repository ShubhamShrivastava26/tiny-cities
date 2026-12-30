import 'dart:math' as math;

import '../kit/details.dart';
import '../mesh_builder.dart';
import '../palette.dart';

/// Shimla's landmarks, each standing on its own foot at the origin.
extension ShimlaLandmarks on MeshBuilder {
  /// The yellow church on the ridge, its tower towards +z.
  void ridgeChurch() {
    const walls = Palette.butter, roof = Palette.teal, snow = Palette.white;
    const quarter = math.pi / 4;
    final trim = Palette.snap(0xfffaf2), gold = Palette.snap(0xffcf4a);
    box(0, -1, 0, 3.4, 3.6, 5, walls, bevel: 0.06);
    prism(0, 2.55, -0.1, 4.1, 2, 5.5, roof);
    box(0, -1, 3, 2.1, 5.4, 2.1, walls, bevel: 0.06);
    box(0, 4.3, 3, 2.5, 0.2, 2.5, trim);
    for (final z in const [2.67, -2.87]) {
      polygon(
        [
          [-1.86, 2.6, z],
          [1.86, 2.6, z],
          [0, 4.38, z],
        ],
        walls,
        const [0, 3, 0],
      );
    }
    prism(0, 3.62, -0.1, 2.02, 1.02, 5.62, snow);
    for (final i in const [-1.0, 1.0]) {
      for (final j in const [-1, 1]) {
        cone(i, 4.45, 3.0 + j, 0.24, 1.1, trim, sides: 4, turn: quarter);
      }
    }
    cone(0, 4.5, 3, 1.3, 3.3, roof, sides: 4, turn: quarter);
    cone(0, 5.9, 3, 0.62, 1.75, trim, sides: 4, turn: quarter);
    box(0, 7.7, 3, 0.12, 0.7, 0.12, gold, bevel: 0);
    box(0, 8.05, 3, 0.44, 0.12, 0.12, gold, bevel: 0);
    for (var side = 0; side < 4; side++) {
      final a = side * math.pi / 2;
      detail(
        Detail.clock,
        math.sin(a) * 1.05,
        3.05,
        3 + math.cos(a) * 1.05,
        1.1,
        1.1,
        side: side,
      );
    }
    window(Detail.fan, 0, 1.6, 4.05, 1, 1.35, 0, lit: true);
    detail(Detail.archDoor, 0, 0, 4.05, 1.05, 1.45);
    for (final side in const [1, 3]) {
      for (var i = 0; i < 4; i++) {
        final x = side == 1 ? 1.7 : -1.7, z = -1.8 + i * 1.05;
        window(Detail.fan, x, 0.5, z, 0.7, 1.6, side, lit: true);
      }
    }
    for (var i = 0; i < 5; i++) {
      for (final s in const [-1, 1]) {
        final z = -2.3 + i * 1.05;
        box(s * 1.78, -1, z, 0.26, 3.1, 0.2, trim, bevel: 0);
      }
    }
  }

  /// The grey stone lodge with three round towers.
  void hillLodge() {
    const stone = Palette.stone, roof = Palette.slate, snow = Palette.white;
    box(0, -1.5, 0, 7, 4, 3.2, stone, bevel: 0.06);
    for (final (kind, y) in const [(Detail.arch, 0.2), (Detail.sash, 1.4)]) {
      for (var i = -3; i <= 3; i++) {
        window(kind, i * 0.95, y, 1.6, 0.62, 0.95, 0);
        window(kind, -i * 0.95, y, -1.6, 0.62, 0.95, 2);
      }
    }
    prism(-1.9, 2.45, 0, 3, 1.6, 3.6, roof, hip: 0.5);
    prism(1.9, 2.45, 0, 3, 1.6, 3.6, roof, hip: 0.5);
    for (final x in const [-3.5, 0.0, 3.5]) {
      cylinder(x, -1.5, 1.5, 0.8, 5.4, stone, top: 0.76, sides: 12);
      cylinder(x, 3.85, 1.5, 0.92, 0.14, snow, sides: 12);
      cone(x, 3.95, 1.5, 0.9, 1.5, roof, sides: 12);
      cone(x, 4.7, 1.5, 0.46, 0.78, snow, sides: 12);
      at(x, 0, 1.5, () {
        window(Detail.sash, 0, 0.3, 0.76, 0.6, 0.8, 0);
        window(Detail.sash, 0, 1.8, 0.74, 0.6, 0.8, 0);
        window(Detail.round, 0, 3, 0.74, 0.5, 0.5, 0);
      });
    }
    detail(Detail.archDoor, 0, 0.05, 2.33, 0.7, 1);
  }
}
