import 'dart:math' as math;

/// A building that answers a tap: the upright box around it, centred on its
/// foot at ([x], [y], [z]).
class Spot {
  const Spot(this.name, this.x, this.y, this.z, this.radius, this.height);

  /// Empty for a building too ordinary to have a name.
  final String name;
  final double x, y, z;

  /// Half the box's width and depth.
  final double radius;
  final double height;

  /// How far along a line this box is met, or null if the line misses it.
  double? _distance(
    (double, double, double) from,
    (double, double, double) towards,
  ) {
    var (near, far) = (0.0, double.infinity);
    for (final (start, step, low, high) in [
      (from.$1, towards.$1, x - radius, x + radius),
      (from.$2, towards.$2, y, y + height),
      (from.$3, towards.$3, z - radius, z + radius),
    ]) {
      if (step == 0) {
        if (start < low || start > high) return null;
        continue;
      }
      final a = (low - start) / step, b = (high - start) / step;
      near = math.max(near, math.min(a, b));
      far = math.min(far, math.max(a, b));
    }
    return near <= far ? near : null;
  }

  /// The first of [spots] on the line [from] a point [towards] a direction.
  static Spot? firstHit(
    Iterable<Spot> spots,
    (double, double, double) from,
    (double, double, double) towards,
  ) {
    Spot? first;
    var nearest = double.infinity;
    for (final spot in spots) {
      final distance = spot._distance(from, towards);
      if (distance != null && distance < nearest) {
        nearest = distance;
        first = spot;
      }
    }
    return first;
  }
}
