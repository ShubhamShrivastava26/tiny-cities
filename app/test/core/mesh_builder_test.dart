import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:tiny_cities/core/mesh_builder.dart';
import 'package:tiny_cities/core/outline.dart';

/// Signed volume; positive when every face winds outward.
double volume(MeshData mesh) {
  final p = mesh.positions;
  var sum = 0.0;
  for (var i = 0; i < p.length; i += 9) {
    sum +=
        p[i] * (p[i + 4] * p[i + 8] - p[i + 5] * p[i + 7]) -
        p[i + 1] * (p[i + 3] * p[i + 8] - p[i + 5] * p[i + 6]) +
        p[i + 2] * (p[i + 3] * p[i + 7] - p[i + 4] * p[i + 6]);
  }
  return sum / 6;
}

void expectSound(MeshData mesh) {
  final p = mesh.positions, n = mesh.normals;
  for (var i = 0; i < p.length; i += 9) {
    final ux = p[i + 3] - p[i], uy = p[i + 4] - p[i + 1];
    final uz = p[i + 5] - p[i + 2];
    final vx = p[i + 6] - p[i], vy = p[i + 7] - p[i + 1];
    final vz = p[i + 8] - p[i + 2];
    final fx = uy * vz - uz * vy, fy = uz * vx - ux * vz;
    final fz = ux * vy - uy * vx;
    for (var v = i; v < i + 9; v += 3) {
      expect(fx * n[v] + fy * n[v + 1] + fz * n[v + 2], greaterThan(0));
      final length = math.sqrt(
        n[v] * n[v] + n[v + 1] * n[v + 1] + n[v + 2] * n[v + 2],
      );
      expect(length, closeTo(1, 1e-5));
    }
  }
}

void main() {
  test('a sharp box has 12 outward triangles and the right volume', () {
    final mesh = (MeshBuilder()..box(1, 2, 3, 0.1, 2, 4, 0xffffff)).build();
    expect(mesh.triangleCount, 12);
    expect(volume(mesh), closeTo(0.8, 1e-4));
    expectSound(mesh);
  });

  test('a bevelled box has 44 outward triangles and loses a little volume', () {
    final mesh = (MeshBuilder()..box(0, 0, 0, 1, 1, 1, 0xffffff)).build();
    expect(mesh.triangleCount, 44);
    expect(volume(mesh), inExclusiveRange(0.97, 1.0));
    expectSound(mesh);
  });

  test('a box stands on the height it is given', () {
    final mesh = (MeshBuilder()..box(0, 5, 0, 1, 2, 1, 0xffffff)).build();
    final ys = [
      for (var i = 1; i < mesh.positions.length; i += 3) mesh.positions[i],
    ];
    expect(ys.reduce(math.min), closeTo(5, 1e-6));
    expect(ys.reduce(math.max), closeTo(7, 1e-6));
  });

  test('a rounded plate is closed and faces outward', () {
    final outline = roundedRect(-2, -1, 2, 1, 0.5);
    final mesh =
        (MeshBuilder()..plate(outline, -1, 0xffffff, height: 1, bevel: 0.1))
            .build();
    // The bevel swells the plate by its own size, sideways and downwards.
    expect(volume(mesh), inExclusiveRange(8, 4.2 * 2.2 * 1.1));
    expectSound(mesh);
  });

  test('reach is the furthest point along x or z', () {
    final mesh = (MeshBuilder()..box(0.5, 0, 0, 1, 9, 3, 0xffffff)).build();
    expect(mesh.reach, closeTo(1.5, 1e-6));
  });

  test('merging keeps every mesh, in order', () {
    final a = (MeshBuilder()..box(0, 0, 0, 1, 1, 1, 0xff0000)).build();
    final b = (MeshBuilder()..box(4, 0, 0, 1, 2, 1, 0x00ff00)).build();
    final merged = MeshData.merge([a, b]);
    expect(merged.triangleCount, a.triangleCount + b.triangleCount);
    expect(merged.positions, [...a.positions, ...b.positions]);
    expect(merged.normals, [...a.normals, ...b.normals]);
    expect(merged.colors, [...a.colors, ...b.colors]);
  });
}
