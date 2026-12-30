import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:tiny_cities/core/cities/jaipur.dart';
import 'package:tiny_cities/core/cities/kolkata.dart';
import 'package:tiny_cities/core/cities/mumbai.dart';
import 'package:tiny_cities/core/cities/shimla.dart';
import 'package:tiny_cities/core/curve.dart';
import 'package:tiny_cities/core/kit/details.dart';
import 'package:tiny_cities/core/kit/houses.dart';
import 'package:tiny_cities/core/kit/streets.dart';
import 'package:tiny_cities/core/kit/trees.dart';
import 'package:tiny_cities/core/kit/vehicles.dart';
import 'package:tiny_cities/core/landmarks/jaipur.dart';
import 'package:tiny_cities/core/landmarks/kolkata.dart';
import 'package:tiny_cities/core/landmarks/mumbai.dart';
import 'package:tiny_cities/core/landmarks/shimla.dart';
import 'package:tiny_cities/core/mesh_builder.dart';
import 'package:tiny_cities/core/mover.dart';
import 'package:tiny_cities/core/outline.dart';
import 'package:tiny_cities/core/palette.dart';
import 'package:tiny_cities/core/seeded_random.dart';
import 'package:tiny_cities/core/shapes.dart';

import 'concept_numbers.dart';

const _iron = 0x8f99a6, _honey = 0xe6c48f;

final _models = <String, void Function(MeshBuilder)>{
  'boxes': (k) => k
    ..box(1, 2, 3, 0.1, 2, 4, Palette.paper)
    ..box(0, 0, 0, 1, 1, 1, Palette.coral)
    ..box(-1, 0.3, 0.2, 2, 1, 0.5, Palette.teal, bevel: 0.2),
  'beams': (k) => k
    ..beam([0, 0, 0], [1, 2, 3], 0.1, _iron)
    ..beam([1, 1, 1], [1, -2, 1], 0.2, Palette.ink)
    ..beam([0, 0, 0], [3, 0, 0], 0.1, Palette.wood)
    ..beam([0, 0, 0], [-1, -1, 2], 0.1, Palette.wood),
  'nested': (k) => k.at(1, 2, 3, turn: 1.1, scale: 1.2, () {
    k.box(0, 0, 0, 1, 2, 3, Palette.paper);
    k.at(
      0,
      1,
      0,
      turn: 0.5,
      scale: 0.7,
      pitch: 0.2,
      roll: 0.3,
      () => k.cylinder(0, 0, 0, 0.3, 1, Palette.ink),
    );
  }),
  'round': (k) => k.roundTree(),
  'blossom': (k) => k.blossomTree(),
  'tall': (k) => k.tallTree(),
  'bush': (k) => k.bush(),
  'pine': (k) => k.pine(snow: true),
  'palm': (k) => k.palm(),
  'bengal0': (k) => k.bengalHouse(
    1.95,
    1.85,
    3,
    Palette.paper,
    Palette.coral,
    shop: Palette.coral,
  ),
  'bengal1': (k) =>
      k.bengalHouse(1.95, 1.85, 2, Palette.sand, Palette.stone, variant: 1),
  'bengal2': (k) => k.bengalHouse(
    1.95,
    1.85,
    3,
    Palette.wall,
    Palette.brick,
    shop: Palette.sage,
    variant: 2,
  ),
  'details': (k) {
    for (final (i, kind) in Detail.values.indexed) {
      k.detail(
        kind,
        i.toDouble(),
        0.2 * i,
        -i.toDouble(),
        1 + 0.05 * i,
        1.2,
        side: i % 4,
        lit: kind != Detail.shuttersTeal && kind != Detail.arch,
      );
    }
  },
  'amby': (k) => k.ambassador(),
  'taxi': (k) => k.blackTaxi(),
  'car': (k) => k.car(3),
  'auto': (k) => k.autoRickshaw(),
  'bus': (k) => k.bus(),
  'tram': (k) => k.tram(),
  'nouka': (k) => k.nouka(),
  'sail': (k) => k.sailingBoat(),
  'ferry': (k) => k.ferry(),
  'elephant': (k) => k.elephant(),
  'camel': (k) => k.camel(),
  'balloon': (k) => k.balloon(),
  'kite': (k) => k.kite(Palette.coral),
  'engine': (k) => k.engine(),
  'coach': (k) => k.coach(),
  'cabin': (k) => k.cabin(Palette.teal),
  'prism': (k) => k
    ..prism(-0.2, 2.4, -2.9, 2.6, 0.8, 2.4, Palette.teal, hip: 0.5)
    ..prism(1, 0, 1, 2, 1, 3, Palette.coral),
  'bridge': (k) => k.howrahBridge(8.8),
  'memorial': (k) => k.victoriaMemorial(),
  'temple': (k) => k.dakshineswar(),
  'station': (k) => k.howrahStation(),
  'tower': (k) => k.glassTower(2.7, 2.7, 11.4),
  'bench': (k) => k.bench(),
  'stall': (k) =>
      k.stall(Palette.teal, const [Palette.ochre, Palette.brick, Palette.sage]),
  'stairs': (k) => k.stairs(5, 3.2, 0.2),
  'chhatri': (k) => k.chhatri(1, 0.5, 2, 0.6, Palette.ochre),
  'windPalace': (k) => k.palaceOfWinds(),
  'fort': (k) => k.hillFort(),
  'sundial': (k) => k.royalSundial(),
  'pink0': (k) => k.pinkHouse(
    1.95,
    1.85,
    3,
    Palette.palePink,
    Palette.paper,
    shop: Palette.coral,
  ),
  'pink1': (k) =>
      k.pinkHouse(1.95, 1.7, 2, Palette.blush, Palette.coral, variant: 1),
  'pink2': (k) => k.pinkHouse(
    1.95,
    1.85,
    2,
    Palette.oldPink,
    Palette.stone,
    shop: Palette.teal,
    variant: 2,
  ),
  'church': (k) => k.ridgeChurch(),
  'lodge': (k) => k.hillLodge(),
  'hill0': (k) => k.hillHouse(
    1.72,
    1.65,
    2,
    Palette.paper,
    Palette.coral,
    shop: Palette.coral,
  ),
  'hill1': (k) => k.hillHouse(1.72, 1.65, 1, Palette.sand, Palette.ochre),
  'terminus': (k) => k.grandTerminus(),
  'lighthouse': (k) => k.lighthouse(),
  'deco0': (k) => k.decoHouse(
    1.95,
    1.85,
    3,
    Palette.paper,
    Palette.coral,
    shop: Palette.coral,
  ),
  'deco1': (k) =>
      k.decoHouse(1.95, 1.85, 2, Palette.sand, Palette.teal, variant: 1),
  'tower2': (k) => k.glassTower(2.2, 2.2, 7, ribs: Palette.white),
};

List<double> _measure(MeshData mesh, Finish finish) {
  final sums = List<double>.filled(13, 0);
  for (var v = 0; v < mesh.vertexCount; v++) {
    if (mesh.colors[v * 4 + 3] != finish.code) continue;
    sums[0] += 1 / 3;
    for (var a = 0; a < 3; a++) {
      final p = mesh.positions[v * 3 + a];
      sums[1 + a] += p;
      sums[4 + a] += p * p;
      sums[7 + a] += p * mesh.normals[v * 3 + a];
      sums[10 + a] += mesh.colors[v * 4 + a];
    }
  }
  return sums;
}

void _compare(MeshData mesh, Finish finish, List<num> expected) {
  final actual = _measure(mesh, finish);
  for (var i = 0; i < expected.length; i++) {
    expect(
      actual[i],
      closeTo(expected[i], math.max(0.02, expected[i].abs() * 2e-4)),
      reason: '${finish.name}, measure $i',
    );
  }
}

/// Checks where [movers] are after 7.3 seconds.
void _comparePlaces(List<Mover> movers, List<List<num>?> places) {
  expect(movers, hasLength(places.length));
  for (final (i, expected) in places.indexed) {
    final m = movers[i].placeAt(7.3).columns;
    final size = math.sqrt(m[0] * m[0] + m[1] * m[1] + m[2] * m[2]);
    if (expected == null) {
      expect(size, 0, reason: 'mover $i');
      continue;
    }
    // Only smoke changes its size as it goes; the rest are measured unscaled.
    final [x, y, z, ...] = expected;
    final length = math.sqrt(x * x + y * y + z * z);
    if ((length - 1).abs() > 1e-4) {
      expect(size, closeTo(length, 1e-4), reason: 'mover $i');
    }
    for (final (j, from) in const [0, 1, 2, 4, 5, 6, 8, 9, 10].indexed) {
      expect(
        m[from] / size,
        closeTo(expected[j] / length, 1e-4),
        reason: 'mover $i',
      );
    }
    for (var j = 0; j < 3; j++) {
      expect(m[12 + j], closeTo(expected[9 + j], 1e-4), reason: 'mover $i');
    }
  }
}

void main() {
  // Its flat faces are cut into other triangles than the concept's, so the
  // sums leave this wall out and a test of its own measures it.
  Shape.cached('gateway wall', () => const Shape([], []));

  for (final MapEntry(key: name, value: finishes) in conceptShapes.entries) {
    if (!_models.containsKey(name)) continue;
    test('$name matches the concept', () {
      final mesh = (MeshBuilder()..apply(_models[name]!)).build();
      for (final finish in Finish.values) {
        // The concept draws these as the other side of the same triangles.
        if (finish == Finish.inside) continue;
        _compare(mesh, finish, finishes[finish.name] ?? [0]);
      }
    });
  }

  for (final (name, build, births, sway, next) in [
    ('kolkata', Kolkata.buildings, 302891.16, 215664, 0.781960621374641),
    ('jaipur', Jaipur.buildings, 384764.6, 273144, 0.22084432524668254),
    ('mumbai', Mumbai.buildings, 305674.96, 215016, 0.5794916272067892),
    ('shimla', Shimla.buildings, 63165.62, 18696, 0.162315840442812),
  ]) {
    test('all of $name stands where it does in the concept', () {
      final k = MeshBuilder(random: SeededRandom.forCity(name));
      build(k);
      final mesh = k.build();
      for (final MapEntry(key: finish, value: expected)
          in conceptShapes[name]!.entries) {
        _compare(mesh, Finish.values.byName(finish), expected);
      }
      // When each corner starts to grow, and how far it sways, all added up.
      var sum = 0.0;
      for (var v = 0; v < mesh.vertexCount; v++) {
        if (mesh.colors[v * 4 + 3] == Finish.matte.code) {
          sum += mesh.anchors[v * 4 + 3];
        }
      }
      expect(sum, closeTo(births, 1));
      expect(mesh.sways.reduce((a, b) => a + b), sway);
      // The same windows are lit when the random numbers end up in step.
      expect(k.random.next(), closeTo(next, 1e-12));
    });
  }

  test("Mumbai's movers are where they are in the concept", () {
    _comparePlaces(Mumbai.movers(), mumbaiPlaces);
  });

  test("Shimla's movers and snow are where they are in the concept", () {
    final movers = Shimla.movers();
    _comparePlaces(movers.sublist(0, movers.length - 120), shimlaPlaces);
    final flakes = [
      for (final mover in movers.sublist(movers.length - 120))
        switch (mover.placeAt(7.3).columns) {
          final m => [m[12], m[13], m[14], m[0]],
        },
    ];
    final sum = [
      for (var i = 0; i < 4; i++)
        flakes.fold(0.0, (total, flake) => total + flake[i]),
    ];
    for (final (i, flake) in [...flakes.take(3), flakes.last, sum].indexed) {
      for (var j = 0; j < 4; j++) {
        expect(flake[j], closeTo(shimlaSnow[i][j], 1e-3), reason: '$i');
      }
    }
  });

  test("the gateway's wall is pierced as in the concept", () {
    final Shape(positions: p) = gatewayWall();
    final sums = List<double>.filled(10, 0);
    for (var i = 0; i < p.length; i += 9) {
      final [a, b, c] = [
        for (var k = 0; k < 9; k += 3) p.sublist(i + k, i + k + 3),
      ];
      final u = [for (var k = 0; k < 3; k++) b[k] - a[k]];
      final v = [for (var k = 0; k < 3; k++) c[k] - a[k]];
      final n = [
        for (var k = 0; k < 3; k++)
          u[(k + 1) % 3] * v[(k + 2) % 3] - u[(k + 2) % 3] * v[(k + 1) % 3],
      ];
      final area = math.sqrt(n[0] * n[0] + n[1] * n[1] + n[2] * n[2]) / 2;
      sums[0] += area;
      for (var k = 0; k < 3; k++) {
        final middle = (a[k] + b[k] + c[k]) / 3;
        sums[1 + k] += area * middle;
        sums[4 + k] += n[k].abs() / 2;
        sums[7 + k] += middle * n[k] / 2;
      }
    }
    for (var i = 0; i < 10; i++) {
      expect(sums[i], closeTo(gatewayWallNumbers[i], 1e-3), reason: '$i');
    }
  });

  test("Jaipur's movers are where they are in the concept", () {
    _comparePlaces(Jaipur.movers(), jaipurPlaces);
    for (final (i, points) in jaipurStrings.indexed) {
      final string = Jaipur.threads[i].placeAt(7.3, (0, 1, 5), 0.1);
      final a = string.point(0.5, 1, -0.5), b = string.point(0.5, 1, 0.5);
      final (x, y, z) = (b.$1 - a.$1, b.$2 - a.$2, b.$3 - a.$3);
      expect(math.sqrt(x * x + y * y + z * z), closeTo(0.1, 1e-9));
      // Flat towards the camera.
      expect(y + z * 5, closeTo(0, 1e-9));
      for (final (point, share) in const [(0, 0.0), (1, 10 / 29), (2, 1.0)]) {
        final (x, y, z) = string.point(share, math.sin(share * math.pi), 0);
        for (final (j, v) in [x, y, z].indexed) {
          expect(v, closeTo(points[point][j], 1e-4), reason: 'string $i');
        }
      }
    }
  });

  test('round solids match the concept', () {
    final mesh =
        (MeshBuilder()
              ..cylinder(1, 2, 3, 0.5, 2, Palette.paper, top: 0.2)
              ..cylinder(0, 0, 0, 0.7, 1, Palette.ink)
              ..cone(1, 0, 0, 0.5, 2, Palette.teal, sides: 8, turn: 0.4)
              ..ball(0, 3, 0, 0.6, Palette.steel, flatten: 0.8)
              ..ball(2, 1, 1, 0.2, Palette.steel)
              ..ball(2, 1, 1, 0.12, Palette.steel)
              ..ball(0, 0, 0, 0.05, Palette.steel)
              ..dome(3, 0, 1, 0.75, _honey, height: 0.95))
            .build();
    final actual = _measure(mesh, Finish.matte);
    // The last three are colours, which use a different honey here.
    for (final (i, value) in conceptShapes['solids']!['matte']!.indexed) {
      if (i >= 10) break;
      expect(actual[i], closeTo(value, math.max(0.02, value.abs() * 2e-4)));
    }
  });

  test('random numbers come out in the same order', () {
    final random = SeededRandom.forCity('kolkata');
    for (final value in const [
      0.05436196087597029, 0.6614764424327185, 0.434567966700796, //
      0.7838163402787486, 0.6012310649274062, 0.8905082349155602, //
    ]) {
      expect(random.next(), closeTo(value, 1e-12));
    }
  });

  test('other colours snap to the same shared ones', () {
    const pairs = {
      0xfff3e2: 0xf7f1e6, 0xe8705c: 0xd2714f, 0x5fc8ee: 0x5ea6bd, //
      0x86a35f: 0x7aa65a, 0xc9b4c8: 0xd2c7b6, 0xffcf4a: 0xdfa543, //
      0x4fa08c: 0x4f9187, 0xfdf9f1: 0xffffff, 0xefe9de: 0xf7f1e6, //
      0xe79fb0: 0xe2a593, 0xf3bfca: 0xf0b6c2, //
    };
    pairs.forEach((from, to) => expect(Palette.snap(from), to));
  });

  test('paths run at the same places and headings', () {
    final open = Track(const [
      (0, 0, 0),
      (3, 0.5, 1),
      (5, 1, 4),
      (9, 2, 4),
    ], closed: false);
    expect(open.length, closeTo(11.086701, 1e-5));
    final p = open.at(2.2);
    expect(
      [p.x, p.z, p.headX, p.headZ, p.y, p.headY],
      [
        for (final v in const [
          2.103329, 0.544278, 0.935475, 0.316958, 0.339353, 0.156279, //
        ])
          closeTo(v, 1e-5),
      ],
    );
    final end = open.at(99);
    expect([end.x, end.z, end.y], [9, 4, 2]);
    expect(end.headX, closeTo(0.970136, 1e-5));
  });

  test('plates match the concept in size', () {
    // The flat faces may be cut into different triangles, so only the counts
    // and the outward volume are compared.
    void check(MeshData mesh, int triangles, List<double> reach) {
      expect(mesh.triangleCount, triangles);
      final sums = _measure(mesh, Finish.matte);
      expect(sums[7] / reach[0], closeTo(1, 0.01));
      expect(sums[9] / reach[1], closeTo(1, 0.01));
    }

    final square = roundedRect(-13, -13, 13, 13, 1.1);
    check(
      (MeshBuilder()
            ..plate(square, -2.9, Palette.white, height: 1.38, bevel: 0.1))
          .build(),
      1212,
      [17925.849, 17925.838],
    );
    const h = 13.0, n = 4.1;
    final stepped = roundCorners([
      [-h, -h],
      [h, -h],
      [h, h - n],
      [h - n, h - n, 0.7],
      [h - n, h],
      [-h, h],
    ], 1);
    check(
      (MeshBuilder()
            ..plate(stepped, -1.5, Palette.white, height: 1.5, bevel: 0.07))
          .build(),
      1820,
      [24163.138, 24163.206],
    );
    final flat = (MeshBuilder()..plate(stepped, 0.004, Palette.road)).build();
    expect(flat.triangleCount, 112);
  });
}

extension on MeshBuilder {
  void apply(void Function(MeshBuilder) draw) => draw(this);
}
