import 'package:flutter_test/flutter_test.dart';
import 'package:tiny_cities/core/test_layout.dart';

void main() {
  final layout = TestLayout.build();

  test('drawn twice it is about 350,000 triangles', () {
    expect(layout.triangleCount * 2, inInclusiveRange(335000, 365000));
  });

  test('drawn twice it is about 90 draws', () {
    final draws = (layout.fixed.length + layout.movers.length) * 2;
    expect(draws, inInclusiveRange(85, 92));
  });

  test('has 12 moving boxes, all different so none are merged', () {
    expect(layout.movers, hasLength(12));
    final lengths = {
      for (final m in layout.movers)
        m.positions.reduce((a, b) => a > b ? a : b).toStringAsFixed(3),
    };
    expect(lengths, hasLength(12));
  });

  test('nothing fixed hangs over the slab edge', () {
    for (final mesh in layout.fixed) {
      final p = mesh.positions;
      for (var i = 0; i < p.length; i += 3) {
        expect(p[i].abs(), lessThanOrEqualTo(slabHalf + 1e-4));
        expect(p[i + 2].abs(), lessThanOrEqualTo(slabHalf + 1e-4));
      }
    }
  });

  test('is the same every time', () {
    expect(
      TestLayout.build().fixed.last.positions,
      layout.fixed.last.positions,
    );
  });
}
