import 'dart:math' as math;

/// The box of space the sun's shadow map covers.
///
/// Only things that cast a shadow need to be inside: whatever they shade lies
/// on the same sun rays. Fitting the box to the slab instead of the screen
/// gives every shadow several times more detail from the same map.
abstract final class SunBox {
  /// Just reaches the slab's corners and the tallest roofs from any side.
  static const radius = 19.0;

  /// Height of the box's centre, between the slab's underside and the roofs.
  static const centreHeight = 2.4;

  /// The renderer enlarges the box by this much when it keeps the still
  /// city's shadow. Using it all the time stops shadows changing as a turn
  /// begins or ends.
  static const slack = 1.15;
  static const reach = radius * slack;

  // The renderer's own depth range, which its depth bias relies on.
  static const _towardsSun = 12.0, _pastCity = 2.0;

  /// The matrix from world space to the shadow map, column by column, for
  /// light travelling along ([dx], [dy], [dz]). It snaps to whole texels.
  static List<double> matrix(double dx, double dy, double dz, int resolution) {
    final length = math.sqrt(dx * dx + dy * dy + dz * dz);
    final (fx, fy, fz) = (dx / length, dy / length, dz / length);
    final level = math.sqrt(fx * fx + fz * fz);
    final (rx, rz) = (-fz / level, fx / level);
    final (ux, uy, uz) = (-rz * fy, rz * fx - rx * fz, rx * fy);
    double snap(double t) {
      final texel = (t * 0.5 + 0.5) * resolution;
      return t + (texel.roundToDouble() - texel) / resolution * 2;
    }

    const depth = 1 / (reach * (_towardsSun + _pastCity));
    final ty = snap(-uy * centreHeight / reach);
    final tz = (-fy * centreHeight + reach * _towardsSun) * depth;
    return [
      rx / reach, ux / reach, fx * depth, 0, //
      0, uy / reach, fy * depth, 0, //
      rz / reach, uz / reach, fz * depth, 0, //
      snap(0), ty, tz, 1, //
    ];
  }
}
