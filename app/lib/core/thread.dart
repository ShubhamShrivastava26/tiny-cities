import 'dart:math' as math;

import 'affine.dart';
import 'curve.dart';
import 'mesh_builder.dart';
import 'palette.dart';

/// A kite's string: a line that stays as thin in the picture however close the
/// camera comes, and casts no shadow.
class Thread {
  const Thread(this.from, this.to, {this.sag = 0.9});

  final Point3 Function(double time) from;
  final Point3 to;

  /// How far the middle hangs down.
  final double sag;

  /// The shape every thread shares: a flat band one unit wide along z, from
  /// x = 0 to 1, rising by 1 along y in the middle. It shows from both sides.
  static void draw(MeshBuilder k) {
    const parts = 16;
    List<double> point(int i, double z) => [
      i / parts,
      math.sin(i / parts * math.pi),
      z,
    ];
    for (var i = 0; i < parts; i++) {
      for (final behind in const [2.0, -2.0]) {
        k.polygon(
          [
            point(i, -0.5),
            point(i + 1, -0.5),
            point(i + 1, 0.5),
            point(i, 0.5),
          ],
          Palette.string,
          [0.5, behind, 0],
        );
      }
    }
  }

  /// Lays the band out at [time], its flat side to a camera that lies
  /// [towards] that way, and [width] wide.
  Affine placeAt(double time, Point3 towards, double width) {
    final (x, y, z) = from(time);
    final dx = to.$1 - x, dy = to.$2 - y, dz = to.$3 - z;
    final (cx, cy, cz) = towards;
    final sx = dy * cz - dz * cy,
        sy = dz * cx - dx * cz,
        sz = dx * cy - dy * cx;
    final l = math.max(1e-6, math.sqrt(sx * sx + sy * sy + sz * sz)) / width;
    return Affine.axes(
      (dx, dy, dz),
      (0, -sag, 0),
      (sx / l, sy / l, sz / l),
      (x, y, z),
    );
  }
}
