/// A straight lane that runs off both cut edges of the slab.
class Lane {
  const Lane({
    required this.alongX,
    required this.offset,
    required this.direction,
    required this.phase,
  });

  /// Whether vehicles travel along x; otherwise along z.
  final bool alongX;

  /// The lane's fixed position on the other axis.
  final double offset;

  /// 1 towards positive, -1 towards negative.
  final int direction;

  /// Offset in periods. Crossing lanes run half a period apart, so vehicles
  /// never meet at the junction.
  final double phase;

  static const speed = 1.5;

  /// Distance between vehicles in units, and half the slab's looping length.
  static const spacing = 12.0;
  static const vehicles = 3;
  static const loop = spacing * vehicles;

  /// Where vehicle [index] is at [time] seconds, as `(x, z)`. The junction is
  /// at the origin.
  (double, double) positionAt(int index, double time) {
    final travelled =
        loop / 2 - phase * spacing + index * spacing + time * speed;
    final along = (travelled % loop - loop / 2) * direction;
    return alongX ? (along, offset) : (offset, along);
  }
}

/// Whether any part of a vehicle at ([x], [z]) is still over a slab reaching
/// [half] from its centre. The shader flattens what is past the edge, so a
/// vehicle that is wholly past it must not be drawn at all.
bool isOverSlab(double x, double z, double reach, double half) =>
    x.abs() - reach < half && z.abs() - reach < half;

/// Two lanes each way on two crossing roads.
const testLanes = [
  Lane(alongX: true, offset: -0.55, direction: 1, phase: 0),
  Lane(alongX: true, offset: 0.55, direction: -1, phase: 0.16),
  Lane(alongX: false, offset: 0.55, direction: -1, phase: 0.5),
  Lane(alongX: false, offset: -0.55, direction: 1, phase: 0.66),
];
