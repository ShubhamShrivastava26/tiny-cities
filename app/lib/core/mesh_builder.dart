import 'dart:math' as math;
import 'dart:typed_data';

import 'palette.dart';

/// Triangles ready to upload: three vertices each, wound counter-clockwise
/// seen from outside.
class MeshData {
  const MeshData(this.positions, this.normals, this.colors);

  final Float32List positions;
  final Float32List normals;

  /// Linear RGBA.
  final Float32List colors;

  /// All of [meshes] as one, for parts that never move apart. Every separate
  /// mesh costs the renderer work and leftovers in every frame.
  static MeshData merge(Iterable<MeshData> meshes) {
    Float32List join(Float32List Function(MeshData) of) {
      final parts = [for (final mesh in meshes) of(mesh)];
      final all = Float32List(parts.fold(0, (sum, part) => sum + part.length));
      var at = 0;
      for (final part in parts) {
        all.setAll(at, part);
        at += part.length;
      }
      return all;
    }

    return MeshData(
      join((mesh) => mesh.positions),
      join((mesh) => mesh.normals),
      join((mesh) => mesh.colors),
    );
  }

  int get triangleCount => positions.length ~/ 9;

  /// How far the mesh stretches from its own centre along x or z.
  double get reach {
    var furthest = 0.0;
    for (var i = 0; i < positions.length; i += 3) {
      furthest = math.max(
        furthest,
        math.max(positions[i].abs(), positions[i + 2].abs()),
      );
    }
    return furthest;
  }
}

/// Collects flat-coloured shapes into one mesh.
class MeshBuilder {
  final List<double> _positions = [];
  final List<double> _normals = [];
  final List<double> _colors = [];

  int get triangleCount => _positions.length ~/ 9;

  MeshData build() => MeshData(
    Float32List.fromList(_positions),
    Float32List.fromList(_normals),
    Float32List.fromList(_colors),
  );

  /// Adds a convex polygon facing away from [inside]. Without [normals] it is
  /// shaded flat.
  void polygon(
    List<List<double>> points,
    int color,
    List<double> inside, {
    List<List<double>>? normals,
  }) {
    final a = points[0], b = points[1], c = points[2];
    var n = _cross(_sub(b, a), _sub(c, a));
    final centre = [0.0, 0.0, 0.0];
    for (final p in points) {
      for (var i = 0; i < 3; i++) {
        centre[i] += p[i] / points.length;
      }
    }
    var order = [for (var i = 0; i < points.length; i++) i];
    if (_dot(n, _sub(centre, inside)) < 0) {
      order = order.reversed.toList();
      n = [-n[0], -n[1], -n[2]];
    }
    final rgb = linearRgb(color);
    for (var i = 1; i < order.length - 1; i++) {
      for (final j in [order[0], order[i], order[i + 1]]) {
        _vertex(points[j], normals == null ? n : normals[j], rgb);
      }
    }
  }

  /// Adds a box standing on [y], centred on [x] and [z]. Edges are softened by
  /// [bevel] with smooth normals; thin boxes stay sharp.
  void box(
    double x,
    double y,
    double z,
    double width,
    double height,
    double depth,
    int color, {
    double bevel = 0.05,
  }) {
    final centre = [x, y + height / 2, z];
    final half = [width / 2, height / 2, depth / 2];
    final thinnest = math.min(width, math.min(height, depth));
    final b = thinnest < 0.22 ? 0.0 : math.min(bevel, thinnest / 3);

    // The corner in direction [s], pulled in by the bevel on every axis but
    // [axis].
    List<double> corner(List<double> s, int axis) => [
      for (var i = 0; i < 3; i++)
        centre[i] + s[i] * (half[i] - (i == axis ? 0 : b)),
    ];
    List<double> along(List<double> s, int axis) => [
      for (var i = 0; i < 3; i++) i == axis ? s[i] : 0,
    ];

    for (var a = 0; a < 3; a++) {
      final e = (a + 1) % 3, f = (a + 2) % 3;
      for (final s in const [-1.0, 1.0]) {
        polygon(
          [
            for (final (i, j) in const [
              (-1.0, -1.0),
              (1.0, -1.0),
              (1.0, 1.0),
              (-1.0, 1.0),
            ])
              corner(
                [0.0, 0.0, 0.0]
                  ..[a] = s
                  ..[e] = i
                  ..[f] = j,
                a,
              ),
          ],
          color,
          centre,
        );
      }
      if (b == 0) continue;
      for (final s in const [-1.0, 1.0]) {
        for (final t in const [-1.0, 1.0]) {
          final ends = [(-1.0, e), (1.0, e), (1.0, f), (-1.0, f)];
          final signs = [
            for (final (i, _) in ends)
              [0.0, 0.0, 0.0]
                ..[a] = i
                ..[e] = s
                ..[f] = t,
          ];
          polygon(
            [for (var i = 0; i < 4; i++) corner(signs[i], ends[i].$2)],
            color,
            centre,
            normals: [for (var i = 0; i < 4; i++) along(signs[i], ends[i].$2)],
          );
        }
      }
    }
    if (b == 0) return;
    for (final i in const [-1.0, 1.0]) {
      for (final j in const [-1.0, 1.0]) {
        for (final k in const [-1.0, 1.0]) {
          final s = [i, j, k];
          polygon(
            [for (var a = 0; a < 3; a++) corner(s, a)],
            color,
            centre,
            normals: [for (var a = 0; a < 3; a++) along(s, a)],
          );
        }
      }
    }
  }

  /// Adds a convex plate standing on [y] with a chamfered top edge. The
  /// [outline] holds `[x, z]` pairs; the walls are shaded smoothly round it.
  void plate(
    List<List<double>> outline,
    double y,
    double height,
    int color, {
    double chamfer = 0,
  }) {
    final n = outline.length;
    final cx = outline.fold(0.0, (s, p) => s + p[0]) / n;
    final cz = outline.fold(0.0, (s, p) => s + p[1]) / n;
    final inside = [cx, y + height / 2, cz];

    // Each point's outward direction, averaged from its two edges.
    final out = <List<double>>[];
    for (var i = 0; i < n; i++) {
      final a = outline[(i + n - 1) % n], p = outline[i];
      final c = outline[(i + 1) % n];
      var ox = 0.0, oz = 0.0;
      for (final (q, r) in [(a, p), (p, c)]) {
        var ex = r[1] - q[1], ez = q[0] - r[0];
        final l = math.sqrt(ex * ex + ez * ez);
        if (l < 1e-9) continue;
        if (ex * (p[0] - cx) + ez * (p[1] - cz) < 0) {
          ex = -ex;
          ez = -ez;
        }
        ox += ex / l;
        oz += ez / l;
      }
      final l = math.sqrt(ox * ox + oz * oz);
      out.add([ox / l, oz / l]);
    }

    List<double> at(int i, double level, double inset) => [
      outline[i % n][0] - out[i % n][0] * inset,
      level,
      outline[i % n][1] - out[i % n][1] * inset,
    ];
    List<double> facing(int i, double up) => [
      out[i % n][0] * (1 - up),
      up,
      out[i % n][1] * (1 - up),
    ];

    final top = y + height;
    final shoulder = top - chamfer;
    for (var i = 0; i < n; i++) {
      polygon(
        [
          at(i, y, 0),
          at(i + 1, y, 0),
          at(i + 1, shoulder, 0),
          at(i, shoulder, 0),
        ],
        color,
        inside,
        normals: [
          facing(i, 0),
          facing(i + 1, 0),
          facing(i + 1, 0),
          facing(i, 0),
        ],
      );
      if (chamfer == 0) continue;
      polygon(
        [
          at(i, shoulder, 0),
          at(i + 1, shoulder, 0),
          at(i + 1, top, chamfer),
          at(i, top, chamfer),
        ],
        color,
        inside,
        normals: [
          facing(i, 0),
          facing(i + 1, 0),
          facing(i + 1, 1),
          facing(i, 1),
        ],
      );
    }
    polygon([for (var i = 0; i < n; i++) at(i, top, chamfer)], color, inside);
    polygon([for (var i = 0; i < n; i++) at(i, y, 0)], color, inside);
  }

  void _vertex(List<double> p, List<double> n, List<double> rgb) {
    final l = math.sqrt(_dot(n, n));
    _positions.addAll(p);
    _normals.addAll([n[0] / l, n[1] / l, n[2] / l]);
    _colors.addAll([...rgb, 1]);
  }
}

/// A rectangle's outline as `[x, z]` pairs with its corners rounded by
/// [radius].
List<List<double>> roundedRect(
  double x0,
  double z0,
  double x1,
  double z1,
  double radius, {
  int steps = 12,
}) {
  final points = <List<double>>[];
  for (final (cx, cz, start) in [
    (x1 - radius, z1 - radius, 0.0),
    (x0 + radius, z1 - radius, 0.5),
    (x0 + radius, z0 + radius, 1.0),
    (x1 - radius, z0 + radius, 1.5),
  ]) {
    for (var i = 0; i <= steps; i++) {
      final a = (start + i / steps / 2) * math.pi;
      points.add([cx + math.cos(a) * radius, cz + math.sin(a) * radius]);
    }
  }
  return points;
}

List<double> _sub(List<double> a, List<double> b) => [
  a[0] - b[0],
  a[1] - b[1],
  a[2] - b[2],
];

double _dot(List<double> a, List<double> b) =>
    a[0] * b[0] + a[1] * b[1] + a[2] * b[2];

List<double> _cross(List<double> a, List<double> b) => [
  a[1] * b[2] - a[2] * b[1],
  a[2] * b[0] - a[0] * b[2],
  a[0] * b[1] - a[1] * b[0],
];
