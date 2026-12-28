import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:tiny_cities/core/cities/kit_city.dart';
import 'package:tiny_cities/core/cities/kolkata.dart';
import 'package:tiny_cities/core/cities/speed_city.dart';
import 'package:tiny_cities/core/mesh_data.dart';
import 'package:tiny_cities/core/mover_mesh.dart';
import 'package:tiny_cities/core/slab.dart';

void main() {
  final kit = KitCity.build();

  test('is the same every time', () {
    expect(KitCity.build().still.positions, kit.still.positions);
    expect(KitCity.build().movers.corners, kit.movers.corners);
  });

  test('nothing still hangs over the edge of the slab', () {
    // The base swells by its bevel.
    final p = kit.still.positions;
    var furthest = 0.0;
    for (var i = 0; i < p.length; i += 3) {
      furthest = math.max(furthest, math.max(p[i].abs(), p[i + 2].abs()));
    }
    expect(furthest, lessThanOrEqualTo(slabHalf + 0.1001));
  });

  test('has glass, lit windows, lamps and water', () {
    final finishes = {
      for (var i = 3; i < kit.still.colors.length; i += 4)
        kit.still.colors[i].toInt(),
    };
    expect(
      finishes,
      {for (final f in Finish.values) f.index}..remove(Finish.inside.index),
    );
  });

  test('buildings grow from the nearest corner, and the slab is there', () {
    final births = {
      for (var i = 3; i < kit.still.anchors.length; i += 4)
        kit.still.anchors[i],
    };
    expect(births, contains(MeshData.alwaysThere));
    final growing = births.where((b) => b > MeshData.alwaysThere);
    expect(growing.reduce(math.min), greaterThan(0));
    expect(growing.reduce(math.max), lessThan(2));
  });

  test('every corner that moves knows its mover', () {
    final c = kit.movers.corners;
    final numbers = {
      for (var i = 18; i < c.length; i += MoverMesh.floats) c[i].toInt(),
    };
    expect(numbers, {for (var i = 0; i < Kolkata.movers().length; i++) i});
    expect(kit.movers.indices.reduce(math.max), kit.movers.cornerCount - 1);
  });

  test("Kolkata's movers follow the concept's paths", () {
    final movers = Kolkata.movers();
    // The tram waits, then the first taxi passes the crossing at x = 2.
    final (tramX, tramY, tramZ) = movers[0].placeAt(8).point(0, 0, 0);
    expect(tramX, closeTo(17, 1e-9));
    expect((tramY, tramZ), (0.11, 0.32));
    final (x, y, z) = movers[1].placeAt(0).point(0, 0, 0);
    expect(x, closeTo(2, 1e-9));
    expect(y, closeTo(0.012, 1e-9));
    expect(z, closeTo(-2.15, 1e-9));
    final (bx, by, bz) = movers[13].placeAt(0).point(0, 0, 0);
    expect(bx, closeTo(-4.7, 1e-9));
    expect(by, closeTo(-0.72, 1e-9));
    expect(bz, closeTo(-17, 1e-9));
  });

  test('the speed test is as heavy as the heaviest city', () {
    final city = SpeedCity.build();
    expect(city.triangleCount * 2, inInclusiveRange(335000, 365000));
    expect(SpeedCity.movers(), hasLength(26));
  });
}
