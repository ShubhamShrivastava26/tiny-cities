import 'dart:math' as math;
import 'dart:typed_data';

import 'mesh_builder.dart';

/// The city's height seen from above, blurred at three sizes. The shader
/// compares it with a point's own height to tell how enclosed that point is.
class OcclusionMap {
  const OcclusionMap(this.size, this.texels);

  /// World units covered, centred on the slab. The shader uses the same value.
  static const span = 36.0;
  static const defaultSize = 512;
  static const maxHeight = 7.0;
  static const blurs = [0.3, 0.95, 2.4];

  final int size;

  /// RGBA floats: one blur in each of red, green and blue.
  final Float32List texels;

  static OcclusionMap bake(
    Iterable<MeshData> meshes, {
    int size = defaultSize,
  }) {
    final heights = rasterizeHeights(meshes, size);
    final texels = Float32List(size * size * 4);
    for (var c = 0; c < 3; c++) {
      final blurred = _blur(heights, size, blurs[c]);
      for (var i = 0; i < blurred.length; i++) {
        texels[i * 4 + c] = blurred[i];
      }
    }
    for (var i = 3; i < texels.length; i += 4) {
      texels[i] = 1;
    }
    return OcclusionMap(size, texels);
  }

  /// The highest surface above each texel, up to [maxHeight], and 0 where
  /// there is none. A river bed is below 0. Columns run along x and rows along
  /// z.
  static Float32List rasterizeHeights(Iterable<MeshData> meshes, int size) {
    const nothing = -1e9;
    final heights = Float32List(size * size)
      ..fillRange(0, size * size, nothing);
    final scale = size / span;
    for (final mesh in meshes) {
      assert(mesh.indices == null, 'Bake before sharing corners.');
      final p = mesh.positions;
      for (var t = 0; t < p.length; t += 9) {
        final x0 = (p[t] + span / 2) * scale - 0.5;
        final z0 = (p[t + 2] + span / 2) * scale - 0.5;
        final x1 = (p[t + 3] + span / 2) * scale - 0.5;
        final z1 = (p[t + 5] + span / 2) * scale - 0.5;
        final x2 = (p[t + 6] + span / 2) * scale - 0.5;
        final z2 = (p[t + 8] + span / 2) * scale - 0.5;
        final area = (x1 - x0) * (z2 - z0) - (x2 - x0) * (z1 - z0);
        // Walls have no footprint, and downward faces are never on top.
        if (area > -1e-9) continue;
        final left = math.max(0, math.min(x0, math.min(x1, x2)).ceil());
        final right = math.min(
          size - 1,
          math.max(x0, math.max(x1, x2)).floor(),
        );
        final front = math.max(0, math.min(z0, math.min(z1, z2)).ceil());
        final back = math.min(size - 1, math.max(z0, math.max(z1, z2)).floor());
        for (var z = front; z <= back; z++) {
          for (var x = left; x <= right; x++) {
            final u = ((x - x0) * (z2 - z0) - (x2 - x0) * (z - z0)) / area;
            final v = ((x1 - x0) * (z - z0) - (x - x0) * (z1 - z0)) / area;
            if (u < 0 || v < 0 || u + v > 1) continue;
            final y =
                p[t + 1] +
                u * (p[t + 4] - p[t + 1]) +
                v * (p[t + 7] - p[t + 1]);
            final i = z * size + x;
            if (y > heights[i]) heights[i] = math.min(y, maxHeight);
          }
        }
      }
    }
    for (var i = 0; i < heights.length; i++) {
      if (heights[i] == nothing) heights[i] = 0;
    }
    return heights;
  }

  /// A two-pass Gaussian blur, [radius] world units wide, with 19 samples.
  static Float32List _blur(Float32List source, int size, double radius) {
    final step = radius / 3.6 * size / span;
    final across = _blurPass(source, size, step, 1, size);
    return _blurPass(across, size, step, size, 1);
  }

  static Float32List _blurPass(
    Float32List source,
    int size,
    double step,
    int stride,
    int lineStride,
  ) {
    final result = Float32List(source.length);
    for (var tap = -9; tap <= 9; tap++) {
      final weight = math.exp(-tap * tap / 26) / _weightSum;
      final offset = tap * step;
      final whole = offset.floor();
      final part = offset - whole;
      for (var line = 0; line < size; line++) {
        final start = line * lineStride;
        for (var i = 0; i < size; i++) {
          final a = (i + whole).clamp(0, size - 1);
          final b = (i + whole + 1).clamp(0, size - 1);
          final va = source[start + a * stride];
          final vb = source[start + b * stride];
          result[start + i * stride] += weight * (va + (vb - va) * part);
        }
      }
    }
    return result;
  }

  static final double _weightSum = [
    for (var i = -9; i <= 9; i++) math.exp(-i * i / 26),
  ].reduce((a, b) => a + b);
}

/// Packs values up to 65,504 either side of 0 as 16-bit floats, which every phone can
/// filter smoothly. 32-bit float textures often cannot be.
Uint16List toHalfFloats(List<double> values) {
  final bits = ByteData(4);
  final result = Uint16List(values.length);
  for (var i = 0; i < values.length; i++) {
    bits.setFloat32(0, values[i]);
    final single = bits.getUint32(0);
    final sign = (single >> 16) & 0x8000;
    final exponent = ((single >> 23) & 0xff) - 112;
    result[i] = exponent <= 0
        ? sign
        : sign + (exponent << 10) + (((single & 0x7fffff) + 0x1000) >> 13);
  }
  return result;
}
