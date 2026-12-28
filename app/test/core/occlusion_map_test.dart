import 'package:flutter_test/flutter_test.dart';
import 'package:tiny_cities/core/mesh_builder.dart';
import 'package:tiny_cities/core/occlusion_map.dart';

void main() {
  const size = 128;
  int texel(double world) =>
      ((world / OcclusionMap.span + 0.5) * size - 0.5).round();

  test('records the top of a box where it stands and nothing elsewhere', () {
    final mesh = (MeshBuilder()..box(5, 0, -3, 2, 3, 2, 0xffffff)).build();
    final heights = OcclusionMap.rasterizeHeights([mesh], size);
    expect(heights[texel(-3) * size + texel(5)], closeTo(3, 1e-4));
    expect(heights[texel(5) * size + texel(-3)], 0);
  });

  test('limits tall buildings', () {
    final mesh = (MeshBuilder()..box(0, 0, 0, 2, 12, 2, 0xffffff)).build();
    final heights = OcclusionMap.rasterizeHeights([mesh], size);
    expect(heights[texel(0) * size + texel(0)], OcclusionMap.maxHeight);
  });

  test('wider blurs reach further from a wall', () {
    final mesh = (MeshBuilder()..box(0, 0, 0, 4, 4, 4, 0xffffff)).build();
    final map = OcclusionMap.bake([mesh], size: size);
    double at(double x, int channel) =>
        map.texels[(texel(0) * size + texel(x)) * 4 + channel];
    expect(at(0, 0), closeTo(4, 0.01));
    expect(at(4, 0), closeTo(0, 0.01));
    expect(at(4, 2), greaterThan(at(4, 1)));
    expect(at(4, 1), greaterThan(at(4, 0)));
  });

  test('half floats keep heights accurate', () {
    expect(toHalfFloats([0, 1, 0.5, 7, 2.75]), [
      0,
      0x3c00,
      0x3800,
      0x4700,
      0x4180,
    ]);
  });
}
