import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:tiny_cities/core/camera_rig.dart';
import 'package:tiny_cities/core/cities/kolkata.dart';
import 'package:tiny_cities/core/city.dart';
import 'package:tiny_cities/core/city_change.dart';
import 'package:tiny_cities/core/curve.dart';
import 'package:tiny_cities/core/mesh_data.dart';
import 'package:tiny_cities/core/mover.dart';
import 'package:tiny_cities/core/mover_mesh.dart';
import 'package:tiny_cities/core/slab.dart';
import 'package:tiny_cities/core/sun_box.dart';
import 'package:tiny_cities/core/traffic.dart';

void main() {
  for (final city in City.all) {
    group(city.name, () => _check(city));
  }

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

  test('a vehicle waits out of sight at the end of an open road', () {
    final road = Track(const [(0, 0, 0), (1, 0, 0), (10, 0, 0)], closed: false);
    final mover = Mover.onRoad((_) {}, road, start: 0, loop: 12);
    double sizeAt(double along) => mover.placeAt(along / Lane.speed).columns[5];
    expect(sizeAt(5), closeTo(0.8, 1e-9));
    expect(sizeAt(11), 0);
    expect(sizeAt(13), closeTo(0.8, 1e-9));
  });
}

void _check(City scene) {
  final city = scene.build();

  test('is the same every time', () {
    expect(scene.build().still.positions, city.still.positions);
    expect(scene.build().movers.corners, city.movers.corners);
  });

  test('every spot is the foot of something that was built', () {
    final anchors = city.still.anchors;
    for (final spot in scene.spots) {
      var found = false;
      for (var i = 0; i < anchors.length && !found; i += 4) {
        found =
            (anchors[i] - spot.x).abs() < 1e-4 &&
            (anchors[i + 1] - spot.y).abs() < 1e-4 &&
            (anchors[i + 2] - spot.z).abs() < 1e-4;
      }
      expect(found, isTrue, reason: '${spot.name} at ${spot.x}, ${spot.z}');
    }
  });

  test('its shadows fit the shadow map and the shadow floor', () {
    final p = city.still.positions;
    var furthest = 0.0, out = 0.0;
    void cast(List<double> sun, List<double> m, double x, double y, double z) {
      double seen(int row) =>
          m[row] * x + m[4 + row] * y + m[8 + row] * z + m[12 + row];
      furthest = math.max(furthest, math.max(seen(0).abs(), seen(1).abs()));
      if (seen(2) < 0 || seen(2) > 1) fail('Out of depth at ${seen(2)}');
      final t = (y + slabThickness) / -sun[1];
      final fx = x + sun[0] * t, fz = z + sun[2] * t;
      out = math.max(out, math.sqrt(fx * fx + fz * fz));
    }

    final movers = scene.movers().where((mover) => mover.shadow);
    for (var turn = 0; turn < 16; turn++) {
      final (dx, dy, dz) = CameraRig.sunAt(turn * math.pi / 8);
      final m = SunBox.matrix(dx, dy, dz, 2048, radius: scene.sunRadius);
      for (var i = 0; i < p.length; i += 3) {
        cast([dx, dy, dz], m, p[i], p[i + 1], p[i + 2]);
      }
      final c = city.movers.corners;
      for (final (n, mover) in movers.indexed) {
        if (!mover.free) continue;
        for (final time in const [0.0, 7.0, 14.0, 30.0]) {
          final place = mover.placeAt(time);
          for (var i = 0; i < c.length; i += MoverMesh.floats) {
            if (c[i + 18] != n) continue;
            final (x, y, z) = place.point(c[i], c[i + 1], c[i + 2]);
            cast([dx, dy, dz], m, x, y, z);
          }
        }
      }
    }
    // The shader ignores the outer 1% of the map.
    expect(furthest, lessThan(0.98));
    expect(out, lessThan(shadowReach));
  });

  test('nothing still hangs over the edge of the slab', () {
    // The base swells by its bevel, and leaves may reach out further.
    final p = city.still.positions;
    var furthest = 0.0;
    for (var i = 0; i < p.length; i += 3) {
      if (city.still.sways[i ~/ 3] > 0) continue;
      furthest = math.max(furthest, math.max(p[i].abs(), p[i + 2].abs()));
    }
    expect(furthest, lessThanOrEqualTo(slabHalf + 0.1001));
  });

  test('has glass, lit windows and lamps, and water but in the hills', () {
    final finishes = {
      for (var i = 3; i < city.still.colors.length; i += 4)
        city.still.colors[i].toInt(),
    };
    expect(finishes, {
      Finish.matte.index,
      Finish.glass.index,
      Finish.window.index,
      Finish.bulb.index,
      if (scene != City.shimla) Finish.water.index,
    });
  });

  test('buildings grow from the nearest corner, and the slab is there', () {
    final births = {
      for (var i = 3; i < city.still.anchors.length; i += 4)
        city.still.anchors[i],
    };
    expect(births, contains(MeshData.alwaysThere));
    final growing = births.where((b) => b > MeshData.alwaysThere);
    expect(growing.reduce(math.min), greaterThan(0));
    expect(growing.reduce(math.max), lessThan(2));
    // Growing takes 1.15 seconds.
    expect(growing.reduce(math.max) + 1.15, lessThan(CityChange.grownAfter));
  });

  test('every corner that moves knows its mover', () {
    for (final (mesh, shadow) in [(city.movers, true), (city.airy, false)]) {
      final count = scene.movers().where((m) => m.shadow == shadow).length;
      if (count == 0) {
        expect(mesh.cornerCount, 0);
        continue;
      }
      final c = mesh.corners;
      final numbers = {
        for (var i = 18; i < c.length; i += MoverMesh.floats) c[i].toInt(),
      };
      expect(numbers, {for (var i = 0; i < count; i++) i});
      expect(mesh.indices.reduce(math.max), mesh.cornerCount - 1);
    }
  });

  test('stays within what the phone can draw', () {
    // Everything is drawn twice, once for its shadow.
    expect(city.triangleCount * 2, lessThan(360000));
  });
}
