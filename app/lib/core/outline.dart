import 'dart:math' as math;

import 'shapes.dart';

/// A closed line on the ground, as `[x, z]` points.
typedef Outline = List<List<double>>;

/// Rounds the corners of [points] by [radius]. A point with a third value uses
/// that as its own radius.
Outline roundCorners(Outline points, double radius) {
  final result = <List<double>>[];
  for (var i = 0; i < points.length; i++) {
    final b = points[i];
    (double, double, double) towards(List<double> q) {
      final x = q[0] - b[0], z = q[1] - b[1];
      final l = math.sqrt(x * x + z * z);
      return (x / l, z / l, l);
    }

    final (ax, az, al) = towards(
      points[(i + points.length - 1) % points.length],
    );
    final (cx, cz, cl) = towards(points[(i + 1) % points.length]);
    final k = math.min(b.length > 2 ? b[2] : radius, math.min(al, cl) * 0.48);
    for (var j = 0; j <= 18; j++) {
      final t = j / 18, m = 1 - t;
      result.add([
        m * m * (b[0] + ax * k) + 2 * m * t * b[0] + t * t * (b[0] + cx * k),
        m * m * (b[1] + az * k) + 2 * m * t * b[1] + t * t * (b[1] + cz * k),
      ]);
    }
  }
  return result;
}

/// [outline] with extra points, about [step] apart, along its long sides.
Outline withSteps(Outline outline, double step) => [
  for (final (i, a) in outline.indexed)
    ..._between(a, outline[(i + 1) % outline.length], step),
];

Outline _between(List<double> a, List<double> b, double step) {
  final x = b[0] - a[0], z = b[1] - a[1];
  final n = math.max(1, (math.sqrt(x * x + z * z) / step).round());
  return [
    for (var j = 0; j < n; j++) [a[0] + x * j / n, a[1] + z * j / n],
  ];
}

/// An open [path] carried straight on past both ends by [count] points, [step]
/// apart.
Outline extended(Outline path, int count, double step) {
  Outline beyond(List<double> end, List<double> inner) {
    final x = end[0] - inner[0], z = end[1] - inner[1];
    final by = step / math.sqrt(x * x + z * z);
    return [
      for (var i = 1; i <= count; i++)
        [end[0] + x * by * i, end[1] + z * by * i],
    ];
  }

  return [
    ...beyond(path.first, path[1]).reversed,
    ...path,
    ...beyond(path.last, path[path.length - 2]),
  ];
}

/// A rectangle between two corners, rounded by [radius].
Outline roundedRect(
  double x0,
  double z0,
  double x1,
  double z1, [
  double radius = 0.5,
]) => roundCorners([
  [x0, z0],
  [x1, z0],
  [x1, z1],
  [x0, z1],
], radius);

/// [outline] cut into triangles, as triples of point indices. Works for any
/// outline that does not cross itself.
List<int> triangulate(Outline outline) {
  double cross(int a, int b, int c) =>
      (outline[b][0] - outline[a][0]) * (outline[c][1] - outline[a][1]) -
      (outline[b][1] - outline[a][1]) * (outline[c][0] - outline[a][0]);
  var area = 0.0;
  for (var i = 0; i < outline.length; i++) {
    final p = outline[i], q = outline[(i + 1) % outline.length];
    area += p[0] * q[1] - q[0] * p[1];
  }
  final sign = area < 0 ? -1.0 : 1.0;
  final left = [for (var i = 0; i < outline.length; i++) i];
  final triangles = <int>[];
  var i = 0, misses = 0;
  while (left.length > 3) {
    final n = left.length;
    final a = left[(i + n - 1) % n], b = left[i % n], c = left[(i + 1) % n];
    final turn = cross(a, b, c) * sign;
    bool holds(int p) =>
        cross(a, b, p) * sign >= 0 &&
        cross(b, c, p) * sign >= 0 &&
        cross(c, a, p) * sign >= 0;
    final clear =
        turn > 1e-12 &&
        !left.any((p) => p != a && p != b && p != c && holds(p));
    // A point on a straight line, or one left over once nothing else fits,
    // goes without leaving a hole.
    if (clear || turn.abs() <= 1e-12 || misses > n) {
      if (turn.abs() > 1e-12) triangles.addAll([a, b, c]);
      left.removeAt(i % n);
      misses = 0;
      // Skipping one point keeps triangles from fanning out of one corner.
      i = (i % n + 1) % left.length;
    } else {
      i = (i + 1) % n;
      misses++;
    }
  }
  triangles.addAll(left);
  return triangles;
}

/// A flat plate in the shape of [outline] standing on height 0, or a single
/// upward face without [height]. [bevel] rounds its top and bottom edges; the
/// bottom one reaches [bevel] below 0, as in the concept.
Shape plateShape(Outline outline, {double height = 0, double bevel = 0}) {
  final points = <List<double>>[];
  for (var i = 0; i < outline.length; i++) {
    final p = outline[i];
    final q = outline[(i + outline.length - 1) % outline.length];
    final x = p[0] - q[0], z = p[1] - q[1];
    if (x * x + z * z > 1e-8) points.add(p);
  }
  final n = points.length;
  final faces = triangulate(points);
  final positions = <double>[];

  void lid(double y, double grow, bool up, List<List<double>> outward) {
    for (var t = 0; t < faces.length; t += 3) {
      final a = points[faces[t]], b = points[faces[t + 1]];
      final c = points[faces[t + 2]];
      final facesUp =
          (b[1] - a[1]) * (c[0] - a[0]) - (b[0] - a[0]) * (c[1] - a[1]) > 0;
      final order = facesUp == up ? const [0, 1, 2] : const [0, 2, 1];
      for (final o in order) {
        final i = faces[t + o];
        positions.addAll([
          points[i][0] + outward[i][0] * grow,
          y,
          points[i][1] + outward[i][1] * grow,
        ]);
      }
    }
  }

  var area = 0.0;
  for (var i = 0; i < n; i++) {
    final p = points[i], q = points[(i + 1) % n];
    area += p[0] * q[1] - q[0] * p[1];
  }
  final side = area > 0 ? 1.0 : -1.0;
  final outward = [
    for (var i = 0; i < n; i++)
      outwardAt(points[(i + n - 1) % n], points[i], points[(i + 1) % n], side),
  ];
  if (height == 0) {
    lid(0, 0, true, outward);
    return Shape(positions, [
      for (var i = 0; i < positions.length; i++) i % 3 == 1 ? 1 : 0,
    ]);
  }

  final depth = height - bevel;
  const steps = 3;
  final rings = <(double, double)>[
    if (bevel > 0)
      for (var b = 0; b < steps; b++)
        (
          -bevel * math.cos(b / steps * math.pi / 2),
          bevel * (math.sin(b / steps * math.pi / 2) - 1),
        ),
    (0, 0),
    (depth, 0),
    if (bevel > 0)
      for (var b = steps - 1; b >= 0; b--)
        (
          depth + bevel * math.cos(b / steps * math.pi / 2),
          bevel * (math.sin(b / steps * math.pi / 2) - 1),
        ),
  ];
  lid(rings.first.$1, rings.first.$2, false, outward);
  lid(rings.last.$1, rings.last.$2, true, outward);
  for (var r = 0; r < rings.length - 1; r++) {
    final (y0, g0) = rings[r];
    final (y1, g1) = rings[r + 1];
    for (var i = 0; i < n; i++) {
      final j = (i + 1) % n;
      List<double> at(int k, double y, double g) => [
        points[k][0] + outward[k][0] * g,
        y,
        points[k][1] + outward[k][1] * g,
      ];
      final a = at(i, y0, g0), b = at(j, y0, g0);
      final c = at(j, y1, g1), d = at(i, y1, g1);
      final quad = side > 0 ? [a, c, b, a, d, c] : [a, b, c, a, c, d];
      for (final p in quad) {
        positions.addAll(p);
      }
    }
  }
  return Shape(positions, _smoothNormals(positions));
}

/// How far [p] moves when the edges on both sides of it move one unit outward.
/// [side] is 1 when the outline runs with x turning towards z, else -1.
List<double> outwardAt(
  List<double> before,
  List<double> p,
  List<double> after,
  double side,
) {
  final ax = p[0] - before[0], az = p[1] - before[1];
  final bx = after[0] - p[0], bz = after[1] - p[1];
  final al = math.sqrt(ax * ax + az * az), bl = math.sqrt(bx * bx + bz * bz);
  final nx = az / al * side, nz = -ax / al * side;
  final mx = bz / bl * side, mz = -bx / bl * side;
  final along = 1 + nx * mx + nz * mz;
  if (along < 1e-6) return [nx, nz];
  var x = (nx + mx) / along, z = (nz + mz) / along;
  // Very sharp points are held back, or they would shoot out.
  final l = math.sqrt(x * x + z * z);
  if (l > math.sqrt2) {
    x *= math.sqrt2 / l;
    z *= math.sqrt2 / l;
  }
  return [x, z];
}

/// Shades faces that meet at a shallow angle as one smooth surface.
List<double> _smoothNormals(List<double> p) {
  final flat = List<double>.filled(p.length, 0);
  final meeting = <(int, int, int), List<int>>{};
  for (var t = 0; t < p.length; t += 9) {
    final ux = p[t + 3] - p[t], uy = p[t + 4] - p[t + 1];
    final uz = p[t + 5] - p[t + 2];
    final vx = p[t + 6] - p[t], vy = p[t + 7] - p[t + 1];
    final vz = p[t + 8] - p[t + 2];
    final x = uy * vz - uz * vy, y = uz * vx - ux * vz, z = ux * vy - uy * vx;
    final l = math.sqrt(x * x + y * y + z * z);
    for (var i = t; i < t + 9; i += 3) {
      if (l > 0) flat.setAll(i, [x / l, y / l, z / l]);
      final key = (
        (p[i] * 500).round(),
        (p[i + 1] * 500).round(),
        (p[i + 2] * 500).round(),
      );
      (meeting[key] ??= []).add(i);
    }
  }
  final smooth = List<double>.filled(p.length, 0);
  for (final corners in meeting.values) {
    for (final i in corners) {
      var x = 0.0, y = 0.0, z = 0.0;
      for (final j in corners) {
        final facing =
            flat[i] * flat[j] +
            flat[i + 1] * flat[j + 1] +
            flat[i + 2] * flat[j + 2];
        if (facing <= 0.62) continue;
        x += flat[j];
        y += flat[j + 1];
        z += flat[j + 2];
      }
      smooth.setAll(i, x == 0 && y == 0 && z == 0 ? [0, 1, 0] : [x, y, z]);
    }
  }
  return smooth;
}
