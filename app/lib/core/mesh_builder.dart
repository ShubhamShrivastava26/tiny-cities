import 'dart:math' as math;
import 'dart:typed_data';

import 'affine.dart';
import 'mesh_data.dart';
import 'outline.dart';
import 'palette.dart';
import 'seeded_random.dart';
import 'shapes.dart';

export 'mesh_data.dart';

/// Collects shapes into one mesh.
///
/// Sizes, names and order follow the concept's own builder, so its models can
/// be carried over line by line.
class MeshBuilder {
  MeshBuilder({SeededRandom? random}) : random = random ?? SeededRandom();

  /// Decides small details such as which windows are lit. Shared by every
  /// builder of a city.
  final SeededRandom random;

  final _positions = _Floats(), _normals = _Floats(), _colors = _Floats();
  final _anchors = _Floats(), _sways = _Floats();

  Affine _place = Affine.identity;
  List<double> _anchor = const [0, 0, 0, MeshData.alwaysThere];
  double _sway = 0;
  final Map<int, List<double>> _linear = {};

  int get triangleCount => _positions.length ~/ 9;

  MeshData build() => MeshData(
    positions: _positions.take(),
    normals: _normals.take(),
    colors: _colors.take(),
    anchors: _anchors.take(),
    sways: _sways.take(),
  );

  /// Runs [draw] with everything in it moved, turned and scaled.
  void at(
    double x,
    double y,
    double z,
    void Function() draw, {
    double turn = 0,
    double scale = 1,
    double pitch = 0,
    double roll = 0,
  }) {
    final before = _place;
    _place =
        before *
        Affine.place(
          x,
          y,
          z,
          pitch: pitch,
          turn: turn,
          roll: roll,
          scaleX: scale,
          scaleY: scale,
          scaleZ: scale,
        );
    draw();
    _place = before;
  }

  /// Like [at], for a whole building or tree: it grows out of its own foot at
  /// [birth] seconds and moves in the wind by [sway].
  void object(
    double x,
    double y,
    double z,
    void Function() draw, {
    double turn = 0,
    double scale = 1,
    double birth = MeshData.alwaysThere,
    double sway = 0,
  }) {
    final (anchor, swayBefore) = (_anchor, _sway);
    _anchor = [x, y, z, birth];
    _sway = sway;
    at(x, y, z, draw, turn: turn, scale: scale);
    _anchor = anchor;
    _sway = swayBefore;
  }

  /// Adds a convex polygon facing away from [inside]. Without [normals] it is
  /// shaded flat.
  void polygon(
    List<List<double>> points,
    int color,
    List<double> inside, {
    List<List<double>>? normals,
    Finish finish = Finish.matte,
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
    for (var i = 1; i < order.length - 1; i++) {
      for (final j in [order[0], order[i], order[i + 1]]) {
        final p = points[j], m = normals == null ? n : normals[j];
        _vertex(p[0], p[1], p[2], m[0], m[1], m[2], color, finish);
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
    Finish finish = Finish.matte,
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
          finish: finish,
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
            finish: finish,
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
            finish: finish,
          );
        }
      }
    }
  }

  /// Adds [shape], turned about z, y and x and scaled along each axis.
  void shape(
    Shape shape,
    int color, {
    double x = 0,
    double y = 0,
    double z = 0,
    double pitch = 0,
    double turn = 0,
    double roll = 0,
    double scaleX = 1,
    double? scaleY,
    double? scaleZ,
    Finish finish = Finish.matte,
  }) {
    final sx = scaleX, sy = scaleY ?? scaleX, sz = scaleZ ?? scaleX;
    final before = _place;
    _place =
        before *
        Affine.place(
          x,
          y,
          z,
          pitch: pitch,
          turn: turn,
          roll: roll,
          scaleX: sx,
          scaleY: sy,
          scaleZ: sz,
        );
    final p = shape.positions, n = shape.normals;
    for (var i = 0; i < p.length; i += 3) {
      _vertex(
        p[i],
        p[i + 1],
        p[i + 2],
        n[i] / (sx * sx),
        n[i + 1] / (sy * sy),
        n[i + 2] / (sz * sz),
        color,
        finish,
      );
    }
    _place = before;
  }

  /// Adds an upright cylinder standing on [y]. [top] is its upper radius.
  void cylinder(
    double x,
    double y,
    double z,
    double radius,
    double height,
    int color, {
    double? top,
    int? sides,
    Finish finish = Finish.matte,
  }) {
    final n = sides == null
        ? (radius > 0.6 ? 28 : (radius > 0.2 ? 18 : 10))
        : (sides < 8 && sides > 3 ? 8 : sides);
    final taper = (top ?? radius) / radius;
    shape(
      Shape.cached(
        'cylinder $taper $n',
        () => cylinderGrid(taper, 1, 1, n).build(),
      ),
      color,
      x: x,
      y: y + height / 2,
      z: z,
      scaleX: radius,
      scaleY: height,
      scaleZ: radius,
      finish: finish,
    );
  }

  /// Adds a ball centred on ([x], [y], [z]). Tiny matte ones are left out, as
  /// they would only shimmer.
  void ball(
    double x,
    double y,
    double z,
    double radius,
    int color, {
    double flatten = 1,
    Finish finish = Finish.matte,
  }) {
    if (radius < 0.1 && finish == Finish.matte) return;
    final (around, down) = radius > 0.35
        ? (24, 16)
        : (radius > 0.18 ? (16, 10) : (8, 6));
    shape(
      Shape.cached('ball $around', () => sphereGrid(around, down).build()),
      color,
      x: x,
      y: y,
      z: z,
      scaleX: radius,
      scaleY: radius * flatten,
      scaleZ: radius,
      finish: finish,
    );
  }

  void cone(
    double x,
    double y,
    double z,
    double radius,
    double height,
    int color, {
    int sides = 20,
    double turn = 0,
  }) => shape(
    Shape.cached('cone $sides', () => cylinderGrid(0, 1, 1, sides).build()),
    color,
    x: x,
    y: y + height / 2,
    z: z,
    turn: turn,
    scaleX: radius,
    scaleY: height,
    scaleZ: radius,
  );

  /// Adds an onion dome standing on [y]. [height] stretches it upward.
  void dome(
    double x,
    double y,
    double z,
    double radius,
    int color, {
    double height = 1,
  }) {
    final sides = radius > 0.6 ? 28 : 18;
    shape(
      Shape.cached(
        'dome $sides',
        () => latheGrid(const [
          (1, 0), (1.05, 0.2), (1.03, 0.44), (0.9, 0.72), (0.66, 0.95), //
          (0.38, 1.1), (0.14, 1.2), (0.04, 1.34), (0, 1.42), //
        ], sides).build(),
      ),
      color,
      x: x,
      y: y,
      z: z,
      scaleX: radius,
      scaleY: radius * height * 0.84,
      scaleZ: radius,
    );
  }

  /// Adds a square bar of [width] from [a] to [b].
  void beam(List<double> a, List<double> b, double width, int color) {
    final d = _sub(b, a);
    final length = math.sqrt(_dot(d, d));
    final [x, y, z] = [for (final v in d) v / length];
    // The shortest turn from straight up to the bar's direction, as a matrix
    // (row then column) and then as angles.
    final down = y < -1 + 1e-12;
    final k = down ? 0.0 : 1 / (1 + y);
    final m11 = down ? -1.0 : y + z * z * k, m12 = down ? 0.0 : x;
    final m13 = -x * z * k, m22 = y, m23 = -z, m32 = z;
    final m33 = down ? 1.0 : y + x * x * k;
    final turn = math.asin(m13.clamp(-1.0, 1.0));
    final (pitch, roll) = m13.abs() < 0.9999999
        ? (math.atan2(-m23, m33), math.atan2(-m12, m11))
        : (math.atan2(m32, m22), 0.0);
    shape(
      Shape.cached('bar', () => (MeshBuilder().._unitBox())._asShape()),
      color,
      x: (a[0] + b[0]) / 2,
      y: (a[1] + b[1]) / 2,
      z: (a[2] + b[2]) / 2,
      pitch: pitch,
      turn: turn,
      roll: roll,
      scaleX: width,
      scaleY: length,
      scaleZ: width,
    );
  }

  /// Adds a pitched roof standing on [y], its ridge along z. [hip] pulls the
  /// ends of the ridge in.
  void prism(
    double x,
    double y,
    double z,
    double width,
    double height,
    double depth,
    int color, {
    double hip = 0,
  }) {
    final (left, right) = (x - width / 2, x + width / 2);
    final (back, front) = (z - depth / 2, z + depth / 2);
    final a = [left, y, back], b = [right, y, back];
    final c = [right, y, front], d = [left, y, front];
    final e = [x, y + height, back + hip], f = [x, y + height, front - hip];
    for (final face in [
      [a, d, f, e],
      [b, c, f, e],
      [a, b, e],
      [d, c, f],
      [a, b, c, d],
    ]) {
      polygon(face, color, [x, y + height / 3, z]);
    }
  }

  void _unitBox() => box(0, -0.5, 0, 1, 1, 1, 0, bevel: 0);

  Shape _asShape() => Shape(_positions.take(), _normals.take());

  /// Adds a flat panel for a window or door. [side] 0 faces +z, 1 +x, 2 -z and
  /// 3 -x; [lift] is how far it stands off the wall.
  void panel(
    int color,
    double x,
    double y,
    double z,
    double width,
    double height,
    int side, {
    PanelTop top = PanelTop.flat,
    double lift = 0.014,
    Finish finish = Finish.matte,
  }) {
    final a = side * math.pi / 2;
    final c = math.cos(a), s = math.sin(a);
    final points = <List<double>>[];
    void add(double u, double v) =>
        points.add([x + c * u + s * lift, y + v, z - s * u + c * lift]);
    switch (top) {
      case PanelTop.flat:
        add(-width / 2, 0);
        add(width / 2, 0);
        add(width / 2, height);
        add(-width / 2, height);
      case PanelTop.arch:
        add(-width / 2, 0);
        add(width / 2, 0);
        final r = width / 2;
        for (var i = 0; i <= 10; i++) {
          final t = i / 10 * math.pi;
          add(math.cos(t) * r, height - r + math.sin(t) * r);
        }
      case PanelTop.round:
        for (var i = 0; i < 24; i++) {
          final t = i / 24 * math.pi * 2;
          add(math.cos(t) * width / 2, height / 2 + math.sin(t) * height / 2);
        }
    }
    polygon(points, color, [x - s, y + height / 2, z - c], finish: finish);
  }

  /// Adds a plate in the shape of [outline], standing on [y]. Without [height]
  /// it is a single upward face. A [bevel] rounds the edges and also reaches
  /// that far below [y].
  void plate(
    Outline outline,
    double y,
    int color, {
    double height = 0,
    double bevel = 0,
  }) => shape(
    plateShape(outline, height: height, bevel: bevel),
    color,
    y: y,
  );

  void _vertex(
    double x,
    double y,
    double z,
    double nx,
    double ny,
    double nz,
    int color,
    Finish finish,
  ) {
    final (px, py, pz) = _place.point(x, y, z);
    final (mx, my, mz) = _place.direction(nx, ny, nz);
    final [r, g, b] = _linear[color] ??= linearRgb(color);
    _positions.add3(px, py, pz);
    _normals.add3(mx, my, mz);
    _colors
      ..add3(r, g, b)
      ..add(finish.code);
    _anchors
      ..add3(_anchor[0], _anchor[1], _anchor[2])
      ..add(_anchor[3]);
    _sways.add(_sway);
  }
}

/// The upper edge of a panel.
enum PanelTop { flat, arch, round }

/// A list of 32-bit floats that grows as it fills.
class _Floats {
  Float32List _list = Float32List(1024);
  int length = 0;

  void add(double value) {
    if (length == _list.length) {
      _list = Float32List(length * 2)..setAll(0, _list);
    }
    _list[length++] = value;
  }

  void add3(double a, double b, double c) {
    add(a);
    add(b);
    add(c);
  }

  Float32List take() => _list.sublist(0, length);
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
