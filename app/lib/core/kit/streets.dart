import 'dart:math' as math;

import '../mesh_builder.dart';
import '../outline.dart';
import '../palette.dart';
import '../slab.dart';
import '../time_of_day.dart';

/// The slab itself, and everything flat or small that lies along a street.
extension Streets on MeshBuilder {
  /// The slab: a [base] in one piece, and [land] on top with gaps for water.
  void slab(CityColors colors, {required Outline base, List<Outline>? land}) {
    plate(
      base,
      -slabThickness,
      colors.slabMiddle,
      height: slabThickness - 1.52,
      bevel: 0.1,
    );
    plate(
      [
        for (final p in base) [p[0] * 0.994, p[1] * 0.994],
      ],
      -1.54,
      colors.slabBase,
      height: 0.06,
    );
    for (final piece in land ?? [base]) {
      plate(piece, -1.5, colors.slabTop, height: 1.5, bevel: 0.07);
    }
  }

  /// Water filling a gap in the land, seen from the side at the slab's edge.
  void waterBody(Outline outline, CityColors colors) => shape(
    plateShape(outline, height: 0.98),
    colors.slabBase,
    y: -1.5,
    finish: Finish.water,
  );

  /// A raised block of pavement.
  void block(Outline outline, {int color = Palette.pave}) =>
      plate(outline, 0, color, height: 0.09, bevel: 0.03);

  /// A flat stripe from ([x0], [z0]) to ([x1], [z1]), dashed by [dash] as
  /// `(length, gap)`.
  void stripe(
    double x0,
    double z0,
    double x1,
    double z1,
    double width,
    double y,
    int color, {
    (double, double)? dash,
  }) {
    final dx = x1 - x0, dz = z1 - z0;
    final length = math.sqrt(dx * dx + dz * dz);
    final ux = dx / length, uz = dz / length;
    final step = dash == null ? length : dash.$1 + dash.$2;
    List<double> point(double along, double side) => [
      x0 + ux * along - uz * side,
      y,
      z0 + uz * along + ux * side,
    ];
    for (
      var s = dash == null ? 0.0 : dash.$2 / 2;
      s < length - 0.01;
      s += step
    ) {
      final e = math.min(length, s + (dash?.$1 ?? length));
      final w = width / 2;
      polygon(
        [point(s, -w), point(s, w), point(e, w), point(e, -w)],
        color,
        [x0, y - 1, z0],
      );
    }
  }

  /// The painted lines of a road along x, or along z.
  void roadLines(
    double centre,
    double width,
    double from,
    double to, {
    required bool alongX,
  }) {
    void line(double side, double w, [(double, double)? dash]) => alongX
        ? stripe(
            from,
            centre + side,
            to,
            centre + side,
            w,
            0.01,
            Palette.line,
            dash: dash,
          )
        : stripe(
            centre + side,
            from,
            centre + side,
            to,
            w,
            0.01,
            Palette.line,
            dash: dash,
          );
    line(-(width / 2 - 0.1), 0.035);
    line(width / 2 - 0.1, 0.035);
    line(0, 0.045, (0.62, 0.62));
  }

  void zebra(double x, double z, double width, {required bool alongX}) {
    for (var i = 0; i < 6; i++) {
      final u = (i - 2.5) * width / 6;
      alongX
          ? stripe(x + u, z - 0.42, x + u, z + 0.42, 0.16, 0.012, Palette.white)
          : stripe(
              x - 0.42,
              z + u,
              x + 0.42,
              z + u,
              0.16,
              0.012,
              Palette.white,
            );
    }
  }

  void streetLamp() {
    cylinder(0, 0, 0, 0.035, 1.45, Palette.slate, top: 0.026);
    box(0, 1.43, 0.16, 0.05, 0.04, 0.4, Palette.slate, bevel: 0);
    box(
      0,
      1.39,
      0.3,
      0.09,
      0.045,
      0.2,
      Palette.paper,
      bevel: 0,
      finish: Finish.bulb,
    );
    cylinder(0, 0, 0, 0.075, 0.12, Palette.slate, top: 0.06);
  }
}
