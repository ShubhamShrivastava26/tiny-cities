import 'dart:math' as math;

typedef Point3 = (double, double, double);

double _distance(Point3 a, Point3 b) {
  final x = a.$1 - b.$1, y = a.$2 - b.$2, z = a.$3 - b.$3;
  return math.sqrt(x * x + y * y + z * z);
}

/// A smooth curve through [points] that never loops or overshoots at tight
/// spacing (a centripetal Catmull-Rom spline).
class SmoothCurve {
  SmoothCurve(this.points, {this.closed = false});

  final List<Point3> points;
  final bool closed;

  /// The point a share [t] of the way along, counted in points, not distance.
  Point3 at(double t) {
    final n = points.length;
    final p = (n - (closed ? 0 : 1)) * t;
    var i = p.floor();
    var weight = p - i;
    if (!closed && weight == 0 && i == n - 1) {
      i = n - 2;
      weight = 1;
    }
    Point3 beyond(Point3 end, Point3 inner) =>
        (2 * end.$1 - inner.$1, 2 * end.$2 - inner.$2, 2 * end.$3 - inner.$3);
    final p0 = closed || i > 0
        ? points[(i - 1 + n) % n]
        : beyond(points[0], points[1]);
    final p1 = points[i % n], p2 = points[(i + 1) % n];
    final p3 = closed || i + 2 < n
        ? points[(i + 2) % n]
        : beyond(points[n - 1], points[n - 2]);
    var d0 = math.sqrt(_distance(p0, p1));
    var d1 = math.sqrt(_distance(p1, p2));
    var d2 = math.sqrt(_distance(p2, p3));
    if (d1 < 1e-4) d1 = 1;
    if (d0 < 1e-4) d0 = d1;
    if (d2 < 1e-4) d2 = d1;
    double axis(double x0, double x1, double x2, double x3) {
      final a = ((x1 - x0) / d0 - (x2 - x0) / (d0 + d1) + (x2 - x1) / d1) * d1;
      final b = ((x2 - x1) / d1 - (x3 - x1) / (d1 + d2) + (x3 - x2) / d2) * d1;
      final w = weight;
      return x1 +
          a * w +
          (-3 * x1 + 3 * x2 - 2 * a - b) * w * w +
          (2 * x1 - 2 * x2 + a + b) * w * w * w;
    }

    return (
      axis(p0.$1, p1.$1, p2.$1, p3.$1),
      axis(p0.$2, p1.$2, p2.$2, p3.$2),
      axis(p0.$3, p1.$3, p2.$3, p3.$3),
    );
  }

  List<Point3> sample(int parts) => [
    for (var i = 0; i <= parts; i++) at(i / parts),
  ];
}

/// Where something on a path is and which way it heads.
typedef TrackPoint = ({
  double x,
  double y,
  double z,
  double headX,
  double headY,
  double headZ,
});

/// A path with even spacing and blended headings, so whatever follows it moves
/// at a steady speed and never snaps round a corner.
class Track {
  Track._(this._points, this.length, this.closed);

  /// Runs through [points] in order.
  factory Track(List<Point3> points, {bool closed = true}) {
    const parts = 600, steps = 1200;
    final curve = SmoothCurve(points, closed: closed);
    final travelled = <double>[0];
    var last = curve.at(0);
    for (var i = 1; i <= steps; i++) {
      final here = curve.at(i / steps);
      travelled.add(travelled.last + _distance(last, here));
      last = here;
    }
    final length = travelled.last;
    var step = 0;
    final even = <Point3>[];
    for (var i = 0; i <= parts; i++) {
      final target = i / parts * length;
      while (step < steps - 1 && travelled[step + 1] <= target) {
        step++;
      }
      final part =
          (target - travelled[step]) / (travelled[step + 1] - travelled[step]);
      even.add(curve.at((step + part) / steps));
    }
    return Track._(even, length, closed);
  }

  final List<Point3> _points;
  final double length;
  final bool closed;

  /// The place [distance] along the path. A closed path repeats; an open one
  /// stops at its ends.
  TrackPoint at(double distance) {
    final n = _points.length - 1;
    final share = distance / length;
    final u = (closed ? share % 1 : share.clamp(0.0, 1.0)) * n;
    final i = math.min(n - 1, u.floor());
    final t = u - i;
    Point3 near(int j) => _points[closed ? j % n : j.clamp(0, n)];
    Point3 heading(int j) {
      final a = near(j + 2), b = near(j - 2);
      final l = _distance(a, b);
      return ((a.$1 - b.$1) / l, (a.$2 - b.$2) / l, (a.$3 - b.$3) / l);
    }

    double mix(double a, double b) => a + (b - a) * t;
    final a = _points[i], b = _points[i + 1];
    final from = heading(i), to = heading(i + 1);
    final hx = mix(from.$1, to.$1), hy = mix(from.$2, to.$2);
    final hz = mix(from.$3, to.$3);
    final l = math.sqrt(hx * hx + hy * hy + hz * hz);
    return (
      x: mix(a.$1, b.$1),
      y: mix(a.$2, b.$2),
      z: mix(a.$3, b.$3),
      headX: hx / l,
      headY: hy / l,
      headZ: hz / l,
    );
  }
}
