import 'dart:math' as math;

import '../kit/details.dart';
import '../mesh_builder.dart';
import '../outline.dart';
import '../palette.dart';
import '../shapes.dart';

/// Mumbai's landmarks, each standing on its own foot at the origin.
extension MumbaiLandmarks on MeshBuilder {
  /// The stone arch on the harbour, on the pier that carries it down to the
  /// sea bed.
  void harbourGateway() {
    box(0, -1.5, 0.2, 8.4, 1.35, 5, Palette.stone);
    box(0, -1.5, -2.8, 4.6, 1.55, 2.4, Palette.stone, bevel: 0.04);
    at(0, -0.15, 0.2, () {
      final step = Palette.snap(0xffecc8);
      box(0, -1.2, 0, 8.8, 1.5, 4.2, step, bevel: 0.1);
      for (var i = 0; i < 4; i++) {
        final y = -0.3 - i * 0.2, z = 2.3 + i * 0.32;
        box(0, y, z, 5, 0.3, 0.4, step, bevel: 0.03);
      }
      at(0, 0.3, 0, _gate);
    });
  }

  void _gate() {
    const stone = Palette.honey, trim = Palette.white;
    shape(Shape.cached('gateway wall', gatewayWall), stone, z: -1.15);
    box(0, 3.3, 0, 7.6, 0.16, 2.8, Palette.sand, bevel: 0.04);
    box(0, 4.35, 0, 7.6, 0.16, 2.8, trim, bevel: 0.04);
    for (var i = 0; i < 9; i++) {
      final x = (i - 4) * 0.78;
      window(Detail.lattice, x, 3.55, 1.16, 0.5, 0.66, 0);
      window(Detail.lattice, -x, 3.55, -1.16, 0.5, 0.66, 2);
    }
    box(0, 4.45, 0, 3.4, 0.7, 2.4, stone, bevel: 0.08);
    cylinder(0, 5.1, 0, 1.25, 0.3, trim, top: 1.2, sides: 20);
    dome(0, 5.35, 0, 1.15, stone);
    for (final x in const [-1.65, 1.65, -3.45, 3.45]) {
      for (final z in const [-1.15, 1.15]) {
        cylinder(x, 0, z, 0.34, 4.6, Palette.sand, top: 0.3, sides: 10);
        cylinder(x, 4.5, z, 0.44, 0.14, trim, sides: 10);
        for (var i = 0; i < 4; i++) {
          final a = i * math.pi / 2;
          final px = x + math.cos(a) * 0.24, pz = z + math.sin(a) * 0.24;
          cylinder(px, 4.62, pz, 0.04, 0.5, trim, sides: 5);
        }
        dome(x, 5.1, z, 0.34, stone, height: 1.1);
      }
    }
  }

  /// The Victorian railway terminus.
  void grandTerminus() {
    const stone = Palette.honey, roof = Palette.teal;
    final trim = Palette.snap(0xfff3dc);
    box(0, 0, 0, 10, 2.6, 3, stone, bevel: 0.06);
    box(0, 2.54, 0, 10.3, 0.16, 3.3, trim, bevel: 0.03);
    for (final (kind, y, height) in const [
      (Detail.arch, 0.2, 1.05),
      (Detail.sash, 1.45, 0.8),
    ]) {
      for (var i = -5; i <= 5; i++) {
        // The hall stands in the middle.
        if (i.abs() <= 1) continue;
        window(kind, i * 0.9, y, 1.5, 0.62, height, 0);
        window(kind, -i * 0.9, y, -1.5, 0.62, height, 2);
      }
    }
    box(0, 0, 0.2, 2.9, 3.8, 3.4, stone, bevel: 0.06);
    detail(Detail.fan, 0, 0.1, 1.92, 1.6, 2.1);
    detail(Detail.clock, 0, 2.4, 1.92, 1.1, 1.1);
    box(0, 3.74, 0.2, 3.2, 0.16, 3.7, trim, bevel: 0.03);
    cylinder(0, 3.9, 0.2, 1.25, 0.9, stone, top: 1.2, sides: 12);
    for (var i = 0; i < 8; i++) {
      at(
        0,
        4,
        0.2,
        () => window(Detail.arch, 0, 0, 1.2, 0.5, 0.7, 0),
        turn: i * math.pi / 4,
      );
    }
    dome(0, 4.8, 0.2, 1.35, roof, height: 1.15);
    cone(0, 6.5, 0.2, 0.1, 0.9, Palette.snap(0xffcf4a), sides: 6);
    for (final s in const [-1, 1]) {
      prism(s * 3.2, 2.68, 0, 1.8, 1.3, 3.3, roof, hip: 0.4);
      for (final x in const [1.65, 4.9]) {
        for (final z in const [1.5, -1.3]) {
          cylinder(s * x, 0, z, 0.46, 3.7, stone, top: 0.42, sides: 10);
          cylinder(s * x, 3.66, z, 0.56, 0.12, trim, sides: 10);
          cone(s * x, 3.76, z, 0.5, 1.3, roof, sides: 10);
        }
      }
    }
  }

  /// The lighthouse on its rock in the bay.
  void lighthouse() {
    const white = Palette.white;
    final red = Palette.snap(0xff6b70);
    cylinder(0, -1.5, 0, 2.3, 1.5, Palette.stone, top: 1.7, sides: 11);
    at(0, 0.1, 0, () {
      final rock = Palette.snap(0xc9b4c8);
      cylinder(0, -1.6, 0, 1.5, 1.9, rock, top: 1.2, sides: 9);
      for (var i = 0; i < 5; i++) {
        final radius = 0.72 - i * 0.07;
        cylinder(
          0,
          0.3 + i * 0.9,
          0,
          radius,
          0.9,
          i.isOdd ? white : red,
          top: 0.65 - i * 0.07,
          sides: 14,
        );
      }
      cylinder(0, 4.8, 0, 0.62, 0.12, white, sides: 14);
      cylinder(0, 4.92, 0, 0.3, 0.55, white, sides: 10, finish: Finish.window);
      cylinder(0, 5.47, 0, 0.46, 0.1, red, sides: 12);
      dome(0, 5.55, 0, 0.4, red, height: 0.8);
      detail(Detail.archDoor, 0, 0.3, 0.72, 0.5, 0.8);
    });
  }
}

/// The gateway's wall, pierced by three pointed arches: upright, facing z,
/// from z = -0.05 to 2.35, its edges cut off at an angle.
Shape gatewayWall() {
  const depth = 2.3, bevel = 0.05;
  // Each arch from its left foot over the top to its right foot.
  final arches = [
    for (final (x, w, h) in const [
      (-2.45, 0.6, 1.3),
      (0.0, 1.1, 1.8),
      (2.45, 0.6, 1.3),
    ])
      [
        [x - w, 0.0],
        [x - w, h],
        for (var i = 1; i <= 10; i++)
          _bend([x - w, h], [x - w, h + w * 0.9], [x, h + w * 1.2], i / 10),
        for (var i = 1; i <= 10; i++)
          _bend([x, h + w * 1.2], [x + w, h + w * 0.9], [x + w, h], i / 10),
        [x + w, 0.0],
      ],
  ];
  const left = [-3.6, 0.0], right = [3.6, 0.0];
  const top = [
    [3.6, 4.4],
    [-3.6, 4.4],
  ];
  final positions = <double>[], normals = <double>[];
  void face(List<List<double>> corners) {
    final [a, b, c] = corners;
    final ux = b[0] - a[0], uy = b[1] - a[1], uz = b[2] - a[2];
    final vx = c[0] - a[0], vy = c[1] - a[1], vz = c[2] - a[2];
    for (final p in corners) {
      positions.addAll(p);
      normals.addAll([uy * vz - uz * vy, uz * vx - ux * vz, ux * vy - uy * vx]);
    }
  }

  // Front and back: the arches are notches in the lower edge.
  final Outline outline = [
    left,
    for (final arch in arches) ...arch,
    right,
    ...top,
  ];
  final triangles = triangulate(outline);
  for (var t = 0; t < triangles.length; t += 3) {
    final [a, b, c] = [for (var i = 0; i < 3; i++) outline[triangles[t + i]]];
    final turn = (b[0] - a[0]) * (c[1] - a[1]) - (b[1] - a[1]) * (c[0] - a[0]);
    final around = turn > 0 ? [a, b, c] : [a, c, b];
    face([
      for (final p in around) [...p, depth + bevel],
    ]);
    face([
      for (final p in around.reversed) [...p, -bevel],
    ]);
  }
  // The sides, all round the wall and all round each arch.
  const rings = [
    (-bevel, 0.0),
    (0.0, bevel),
    (depth, bevel),
    (depth + bevel, 0.0),
  ];
  for (final edge in [
    [left, right, ...top],
    ...arches,
  ]) {
    final n = edge.length;
    final out = [
      for (var i = 0; i < n; i++)
        outwardAt(edge[(i + n - 1) % n], edge[i], edge[(i + 1) % n], 1),
    ];
    for (var r = 0; r < rings.length - 1; r++) {
      List<double> at(int i, (double, double) ring) => [
        edge[i][0] + out[i][0] * ring.$2,
        edge[i][1] + out[i][1] * ring.$2,
        ring.$1,
      ];
      for (var i = 0; i < n; i++) {
        final j = (i + 1) % n;
        final a = at(i, rings[r]), b = at(j, rings[r]);
        final c = at(j, rings[r + 1]), d = at(i, rings[r + 1]);
        face([a, b, c]);
        face([a, c, d]);
      }
    }
  }
  return Shape(positions, normals);
}

/// A share [t] of the way along a curve from [a] to [c], pulled towards [b].
List<double> _bend(List<double> a, List<double> b, List<double> c, double t) {
  final m = 1 - t;
  return [
    for (var i = 0; i < 2; i++) m * m * a[i] + 2 * m * t * b[i] + t * t * c[i],
  ];
}
