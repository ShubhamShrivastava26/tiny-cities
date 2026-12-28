import 'package:flutter_test/flutter_test.dart';
import 'package:tiny_cities/core/contact_shadow.dart';
import 'package:tiny_cities/core/slab.dart';

void main() {
  final shadow = ContactShadow.bake(squareSlab());
  int at(double x, double z) {
    int texel(double v) =>
        ((v / ContactShadow.span + 0.5) * ContactShadow.size).floor();
    return shadow[texel(z) * ContactShadow.size + texel(x)];
  }

  test('is dark under the slab and fades out before the edge', () {
    expect(at(0, 0) / 255, closeTo(1 - 0.45 * 0.5 * 0.6, 0.02));
    expect(at(13, 0), lessThan(at(12, 0)));
    expect(at(15, 0), inExclusiveRange(10, at(13, 0)));
    expect(at(21.9, 21.9), lessThan(3));
  });

  test('is the same on all four sides', () {
    for (final (x, z) in const [(14.0, 3.0), (17.0, -6.0)]) {
      expect(at(-x, z), closeTo(at(x, z), 4));
      expect(at(z, x), closeTo(at(x, z), 4));
    }
  });
}
