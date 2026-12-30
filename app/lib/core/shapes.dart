import 'dart:math' as math;

/// Triangles of a basic solid, three corners each, before they are placed in a
/// mesh. The concept's basic solids, triangle for triangle.
class Shape {
  const Shape(this.positions, this.normals);

  final List<double> positions;

  /// Not always one unit long; a mesh evens them out.
  final List<double> normals;

  static final Map<String, Shape> _made = {};

  /// Builds a shape once per [key], since cities repeat them hundreds of times.
  static Shape cached(String key, Shape Function() build) =>
      _made[key] ??= build();

  /// Flips the shape left to right, which leaves its inside showing.
  Shape mirrored() => Shape(
    [
      for (var i = 0; i < positions.length; i++)
        i % 3 == 0 ? -positions[i] : positions[i],
    ],
    [
      for (var i = 0; i < normals.length; i++)
        i % 3 == 0 ? -normals[i] : normals[i],
    ],
  );
}

/// Corners shared between triangles, for shapes that are bent out of a simpler
/// one and then need smooth normals.
class ShapeGrid {
  final List<double> positions = [];
  final List<double> normals = [];
  final List<int> indices = [];

  int get length => positions.length ~/ 3;

  int add(double x, double y, double z, double nx, double ny, double nz) {
    positions.addAll([x, y, z]);
    normals.addAll([nx, ny, nz]);
    return length - 1;
  }

  void triangle(int a, int b, int c) => indices.addAll([a, b, c]);

  /// Moves every corner to where [move] puts it.
  void bend(
    (double, double, double) Function(int i, double x, double y, double z) move,
  ) {
    for (var i = 0; i < length; i++) {
      final (x, y, z) = move(
        i,
        positions[i * 3],
        positions[i * 3 + 1],
        positions[i * 3 + 2],
      );
      positions.setAll(i * 3, [x, y, z]);
    }
  }

  /// Averages the faces round each corner, larger faces counting for more.
  void smooth() {
    normals.fillRange(0, normals.length, 0);
    for (var t = 0; t < indices.length; t += 3) {
      final a = indices[t] * 3, b = indices[t + 1] * 3, c = indices[t + 2] * 3;
      final p = positions;
      final ux = p[c] - p[b], uy = p[c + 1] - p[b + 1];
      final uz = p[c + 2] - p[b + 2];
      final vx = p[a] - p[b], vy = p[a + 1] - p[b + 1];
      final vz = p[a + 2] - p[b + 2];
      final n = [uy * vz - uz * vy, uz * vx - ux * vz, ux * vy - uy * vx];
      for (final corner in [a, b, c]) {
        for (var i = 0; i < 3; i++) {
          normals[corner + i] += n[i];
        }
      }
    }
  }

  Shape build() => Shape(
    [for (final i in indices) ...positions.getRange(i * 3, i * 3 + 3)],
    [for (final i in indices) ...normals.getRange(i * 3, i * 3 + 3)],
  );
}

const _tau = math.pi * 2;

/// A cylinder or cone of [height], centred on the origin.
ShapeGrid cylinderGrid(
  double top,
  double bottom,
  double height,
  int sides, {
  bool open = false,
  double start = 0,
  double sweep = _tau,
}) {
  final grid = ShapeGrid();
  final slope = (bottom - top) / height;
  for (var row = 0; row < 2; row++) {
    final radius = row == 0 ? top : bottom;
    for (var i = 0; i <= sides; i++) {
      final a = i / sides * sweep + start;
      final s = math.sin(a), c = math.cos(a);
      final l = math.sqrt(1 + slope * slope);
      grid.add(
        radius * s,
        height * (0.5 - row),
        radius * c,
        s / l,
        slope / l,
        c / l,
      );
    }
  }
  for (var i = 0; i < sides; i++) {
    final below = i + sides + 1;
    grid
      ..triangle(i, below, i + 1)
      ..triangle(below, below + 1, i + 1);
  }
  if (open) return grid;
  for (final (radius, up) in [(top, 1.0), (bottom, -1.0)]) {
    if (radius <= 0) continue;
    final y = height / 2 * up;
    final centre = grid.length;
    for (var i = 0; i < sides; i++) {
      grid.add(0, y, 0, 0, up, 0);
    }
    final ring = grid.length;
    for (var i = 0; i <= sides; i++) {
      final a = i / sides * sweep + start;
      grid.add(radius * math.sin(a), y, radius * math.cos(a), 0, up, 0);
    }
    for (var i = 0; i < sides; i++) {
      if (up > 0) {
        grid.triangle(ring + i, ring + i + 1, centre + i);
      } else {
        grid.triangle(ring + i + 1, ring + i, centre + i);
      }
    }
  }
  return grid;
}

/// A ball one unit in radius, or the band of it between two angles from the
/// top.
ShapeGrid sphereGrid(
  int around,
  int down, {
  double from = 0,
  double sweep = math.pi,
}) {
  final grid = ShapeGrid();
  final end = math.min(from + sweep, math.pi);
  for (var j = 0; j <= down; j++) {
    final t = from + j / down * sweep;
    for (var i = 0; i <= around; i++) {
      final a = i / around * _tau;
      final x = -math.cos(a) * math.sin(t);
      final y = math.cos(t);
      final z = math.sin(a) * math.sin(t);
      grid.add(x, y, z, x, y, z);
    }
  }
  for (var j = 0; j < down; j++) {
    for (var i = 0; i < around; i++) {
      final b = j * (around + 1) + i, a = b + 1;
      final c = b + around + 1, d = c + 1;
      if (j != 0 || from > 0) grid.triangle(a, b, d);
      if (j != down - 1 || end < math.pi) grid.triangle(b, c, d);
    }
  }
  return grid;
}

/// Part of a ring one unit in radius, standing upright, with a round section
/// [thickness] in radius.
ShapeGrid ringGrid(
  double thickness,
  int round,
  int along, {
  double sweep = _tau,
}) {
  final grid = ShapeGrid();
  for (var j = 0; j <= round; j++) {
    final v = j / round * _tau;
    final out = math.cos(v), side = math.sin(v);
    for (var i = 0; i <= along; i++) {
      final u = i / along * sweep;
      final c = math.cos(u), s = math.sin(u);
      final r = 1 + thickness * out;
      grid.add(r * c, r * s, thickness * side, out * c, out * s, side);
    }
  }
  for (var j = 1; j <= round; j++) {
    for (var i = 1; i <= along; i++) {
      final a = (along + 1) * j + i - 1, b = a - along - 1;
      grid
        ..triangle(a, b, a + 1)
        ..triangle(b, b + 1, a + 1);
    }
  }
  return grid;
}

/// A profile of `(radius, height)` points spun round the vertical axis.
ShapeGrid latheGrid(
  List<(double, double)> profile,
  int sides, {
  double sweep = _tau,
}) {
  final grid = ShapeGrid();
  final facing = <(double, double)>[];
  var before = (0.0, 0.0);
  for (var j = 0; j < profile.length; j++) {
    if (j == profile.length - 1) {
      facing.add(before);
      break;
    }
    final (x0, y0) = profile[j];
    final (x1, y1) = profile[j + 1];
    final here = (y1 - y0, x0 - x1);
    final sum = (here.$1 + before.$1, here.$2 + before.$2);
    final l = math.sqrt(sum.$1 * sum.$1 + sum.$2 * sum.$2);
    facing.add(l == 0 ? sum : (sum.$1 / l, sum.$2 / l));
    before = here;
  }
  for (var i = 0; i <= sides; i++) {
    final a = i / sides * sweep;
    final s = math.sin(a), c = math.cos(a);
    for (var j = 0; j < profile.length; j++) {
      final (r, y) = profile[j];
      final (n, up) = facing[j];
      grid.add(r * s, y, r * c, n * s, up, n * c);
    }
  }
  final n = profile.length;
  for (var i = 0; i < sides; i++) {
    for (var j = 0; j < n - 1; j++) {
      final a = j + i * n, b = a + n;
      grid
        ..triangle(a, b, a + 1)
        ..triangle(b + 1, a + 1, b);
    }
  }
  return grid;
}

/// The points of a ball made of near-equal triangles, each edge of a
/// twenty-sided solid split into [splits].
List<double> icosphere(int splits) {
  final t = (1 + math.sqrt(5)) / 2;
  final corners = [
    [-1.0, t, 0.0], [1.0, t, 0.0], [-1.0, -t, 0.0], [1.0, -t, 0.0], //
    [0.0, -1.0, t], [0.0, 1.0, t], [0.0, -1.0, -t], [0.0, 1.0, -t], //
    [t, 0.0, -1.0], [t, 0.0, 1.0], [-t, 0.0, -1.0], [-t, 0.0, 1.0], //
  ];
  const faces = [
    [0, 11, 5], [0, 5, 1], [0, 1, 7], [0, 7, 10], [0, 10, 11], //
    [1, 5, 9], [5, 11, 4], [11, 10, 2], [10, 7, 6], [7, 1, 8], //
    [3, 9, 4], [3, 4, 2], [3, 2, 6], [3, 6, 8], [3, 8, 9], //
    [4, 9, 5], [2, 4, 11], [6, 2, 10], [8, 6, 7], [9, 8, 1], //
  ];
  List<double> between(List<double> a, List<double> b, double t) => [
    for (var i = 0; i < 3; i++) a[i] + (b[i] - a[i]) * t,
  ];
  final points = <double>[];
  for (final [ia, ib, ic] in faces) {
    final a = corners[ia], b = corners[ib], c = corners[ic];
    final rows = [
      for (var i = 0; i <= splits; i++)
        [
          for (var j = 0; j <= splits - i; j++)
            i == splits
                ? c
                : between(
                    between(a, c, i / splits),
                    between(b, c, i / splits),
                    j / (splits - i),
                  ),
        ],
    ];
    for (var i = 0; i < splits; i++) {
      for (var j = 0; j < 2 * (splits - i) - 1; j++) {
        final k = j ~/ 2;
        final triangle = j.isEven
            ? [rows[i][k + 1], rows[i + 1][k], rows[i][k]]
            : [rows[i][k + 1], rows[i + 1][k + 1], rows[i + 1][k]];
        for (final p in triangle) {
          final l = math.sqrt(p[0] * p[0] + p[1] * p[1] + p[2] * p[2]);
          points.addAll([p[0] / l, p[1] / l, p[2] / l]);
        }
      }
    }
  }
  return points;
}
