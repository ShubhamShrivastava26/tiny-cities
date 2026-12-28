import 'dart:math' as math;
import 'dart:typed_data';

import 'outline.dart';

/// The soft dark patch where the slab meets the ground: the slab's own outline,
/// blurred at three widths.
abstract final class ContactShadow {
  /// World units covered, centred on the slab. The shader uses the same value.
  static const span = 44.0;
  static const size = 256;

  // Blur widths in world units with their strengths, from the concept's
  // drawing: half of 14, 44 and 90 pixels on a canvas 512 wide.
  static const _layers = [
    (7 * span / 512, 0.55),
    (22 * span / 512, 0.5),
    (45 * span / 512, 0.4),
  ];

  /// How dark each texel is, from 0 to 255, row by row along z.
  static Uint8List bake(Outline outline) {
    final filled = _fill(outline);
    final light = Float64List(size * size)..fillRange(0, size * size, 1);
    for (final (radius, strength) in _layers) {
      final blurred = _blur(filled, radius * size / span);
      for (var i = 0; i < light.length; i++) {
        light[i] *= 1 - strength * blurred[i];
      }
    }
    return Uint8List.fromList([for (final v in light) ((1 - v) * 255).round()]);
  }

  /// The share of each texel inside the outline, from four rows of samples.
  static Float64List _fill(Outline outline) {
    const rows = 4;
    final result = Float64List(size * size);
    double texel(double v) => (v / span + 0.5) * size;
    for (var line = 0; line < size * rows; line++) {
      final z = (line + 0.5) / rows;
      final crossings = <double>[];
      for (var i = 0; i < outline.length; i++) {
        final a = outline[i], b = outline[(i + 1) % outline.length];
        final az = texel(a[1]), bz = texel(b[1]);
        if ((az <= z) == (bz <= z)) continue;
        final ax = texel(a[0]), bx = texel(b[0]);
        crossings.add(ax + (z - az) / (bz - az) * (bx - ax));
      }
      crossings.sort();
      for (var c = 0; c + 1 < crossings.length; c += 2) {
        final from = crossings[c], to = crossings[c + 1];
        for (var x = from.floor(); x < to; x++) {
          final covered = math.min(to, x + 1.0) - math.max(from, x.toDouble());
          result[line ~/ rows * size + x] += covered / rows;
        }
      }
    }
    return result;
  }

  static Float64List _blur(Float64List source, double sigma) {
    final reach = (sigma * 3).ceil();
    final weights = [
      for (var i = -reach; i <= reach; i++)
        math.exp(-i * i / 2 / sigma / sigma),
    ];
    final total = weights.reduce((a, b) => a + b);
    Float64List pass(Float64List from, int step, int lineStep) {
      final to = Float64List(from.length);
      for (var line = 0; line < size; line++) {
        for (var i = 0; i < size; i++) {
          var sum = 0.0;
          for (var k = -reach; k <= reach; k++) {
            final j = i + k;
            if (j < 0 || j >= size) continue;
            sum += from[line * lineStep + j * step] * weights[k + reach];
          }
          to[line * lineStep + i * step] = sum / total;
        }
      }
      return to;
    }

    return pass(pass(source, 1, size), size, 1);
  }
}
