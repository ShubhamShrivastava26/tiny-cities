import '../mesh_builder.dart';
import '../palette.dart';
import 'details.dart';
import 'trees.dart';

/// Height of one floor.
const _floor = 1.06;

extension Houses on MeshBuilder {
  /// A striped awning over a shop, [out] deep.
  void awning(
    double x,
    double y,
    double z,
    double width,
    int color, {
    double out = 0.5,
  }) {
    const stripes = 5;
    final u = width / stripes;
    for (var i = 0; i < stripes; i++) {
      final m = x + (i - 2) * u;
      final stripe = i.isOdd ? Palette.white : color;
      final (left, right) = (m - u / 2, m + u / 2);
      polygon(
        [
          [left, y, z],
          [right, y, z],
          [right, y - 0.2, z + out],
          [left, y - 0.2, z + out],
        ],
        stripe,
        [m, y - 3, z],
      );
      polygon(
        [
          [left, y - 0.2, z + out],
          [right, y - 0.2, z + out],
          [right, y - 0.3, z + out],
          [left, y - 0.3, z + out],
        ],
        stripe,
        [m, y - 0.3, z],
      );
    }
  }

  /// Evenly spaced windows on every floor and side, leaving the front of the
  /// ground floor free.
  void facade(
    double width,
    double depth,
    int floors,
    Detail kind,
    double windowWidth,
    double windowHeight,
    double gap, {
    double floor = _floor,
  }) {
    for (var i = 0; i < floors; i++) {
      for (var side = 0; side < 4; side++) {
        if (i == 0 && side == 0) continue;
        final length = side.isOdd ? depth : width;
        final count = (length / gap).round().clamp(1, 99);
        for (var j = 0; j < count; j++) {
          final (x, z) = onSide(
            width,
            depth,
            side,
            (j - (count - 1) / 2) * length / count,
          );
          window(kind, x, i * floor + 0.3, z, windowWidth, windowHeight, side);
        }
      }
    }
  }

  /// The front of the ground floor: a shop with an awning in the colour
  /// [shop], or a plain door between two windows.
  void groundFloor(
    double width,
    double depth, {
    int? shop,
    Detail door = Detail.woodDoor,
  }) {
    final z = depth / 2;
    if (shop != null) {
      window(
        Detail.shop,
        width * 0.14,
        0.1,
        z,
        width * 0.58,
        0.72,
        0,
        lit: true,
      );
      detail(door, -width * 0.33, 0, z, 0.62, 0.88);
      awning(width * 0.14, 1.02, z, width * 0.64, shop);
      return;
    }
    detail(door, 0, 0, z, 0.7, 0.9);
    if (width <= 1.9) return;
    for (final s in const [-1, 1]) {
      window(Detail.sash, s * width * 0.32, 0.22, z, 0.62, 0.66, 0);
    }
  }

  /// A flat roof at height [y] with a toothed cornice and a low wall.
  void flatRoof(
    double width,
    double depth,
    double y,
    int color, {
    int rim = Palette.paper,
  }) {
    for (var side = 0; side < 4; side++) {
      final length = side.isOdd ? depth : width;
      final n = (length / 0.24).round();
      for (var i = 0; i < n; i++) {
        final (x, z) = onSide(
          width,
          depth,
          side,
          (i - (n - 1) / 2) * length / n,
          0.05,
        );
        box(x, y - 0.13, z, 0.09, 0.11, 0.09, rim, bevel: 0);
      }
    }
    box(0, y - 0.02, 0, width + 0.22, 0.13, depth + 0.22, rim, bevel: 0.03);
    box(0, y + 0.1, 0, width + 0.02, 0.02, depth + 0.02, color, bevel: 0);
    for (final s in const [-1, 1]) {
      final z = s * (depth / 2 + 0.04), x = s * (width / 2 + 0.04);
      box(0, y + 0.1, z, width + 0.22, 0.16, 0.12, rim, bevel: 0);
      box(x, y + 0.1, 0, 0.12, 0.16, depth + 0.22, rim, bevel: 0);
    }
  }

  void waterTank(double x, double y, double z) {
    cylinder(x, y, z, 0.24, 0.42, Palette.slate, sides: 16);
    cylinder(x, y + 0.42, z, 0.24, 0.08, Palette.slate, top: 0.1, sides: 16);
  }

  void roofHut(double x, double y, double z) {
    box(x, y, z, 0.8, 0.62, 0.7, Palette.paper, bevel: 0.03);
    box(x, y + 0.62, z, 0.94, 0.07, 0.84, Palette.stone, bevel: 0);
  }

  /// A small open pavilion under a dome.
  void chhatri(double x, double y, double z, double radius, int color) {
    const stone = Palette.paper;
    for (final i in const [-1, 1]) {
      for (final j in const [-1, 1]) {
        cylinder(
          x + i * radius * 0.62,
          y,
          z + j * radius * 0.62,
          0.07,
          radius * 1.05,
          stone,
          top: 0.06,
          sides: 6,
        );
      }
    }
    final width = radius * 1.7;
    box(x, y - 0.02, z, width, 0.1, width, stone, bevel: 0);
    cylinder(
      x,
      y + radius * 1.02,
      z,
      radius * 1.28,
      0.1,
      stone,
      top: radius * 1.1,
      sides: 12,
    );
    dome(x, y + radius * 1.08, z, radius * 0.84, color);
  }

  /// Jaipur's houses: arched windows, and a pavilion, a hut or two small
  /// pavilions on the roof depending on [variant].
  void pinkHouse(
    double width,
    double depth,
    int floors,
    int walls,
    int roof, {
    int? shop,
    int variant = 0,
  }) {
    final h = floors * _floor;
    box(0, 0, 0, width, h, depth, walls, bevel: 0.04);
    for (var i = 1; i < floors; i++) {
      box(
        0,
        i * _floor - 0.05,
        0,
        width + 0.1,
        0.08,
        depth + 0.1,
        Palette.paper,
        bevel: 0,
      );
    }
    facade(width, depth, floors, Detail.arch, 0.62, 0.72, 0.84);
    groundFloor(width, depth, shop: shop, door: Detail.archDoor);
    flatRoof(width, depth, h, roof);
    final top = h + 0.12;
    switch (variant % 3) {
      case 0:
        chhatri(0, top, 0, 0.46, Palette.ochre);
      case 1:
        roofHut(-width * 0.18, top, -depth * 0.14);
      default:
        chhatri(-width * 0.28, top, depth * 0.2, 0.3, Palette.paper);
        chhatri(width * 0.28, top, depth * 0.2, 0.3, Palette.paper);
    }
  }

  /// Shimla's houses: a steep tin roof with snow on it, its gable over the
  /// front.
  void hillHouse(
    double width,
    double depth,
    int floors,
    int walls,
    int roof, {
    int? shop,
  }) {
    const floor = 1.04, eaves = 0.22;
    final h = floors * floor, rise = width * 0.5, half = width / 2;
    box(0, -0.6, 0, width, h + 0.6, depth, walls, bevel: 0.03);
    facade(width, depth, floors, Detail.sash, 0.68, 0.72, 0.96, floor: floor);
    groundFloor(width, depth, shop: shop);
    for (final z in [depth / 2, -depth / 2]) {
      polygon(
        [
          [-half, h, z],
          [half, h, z],
          [0, h + rise, z],
        ],
        walls,
        [0, h, 0],
      );
    }
    detail(Detail.round, 0, h + 0.16, depth / 2, 0.4, 0.4);
    final out = half + eaves, end = depth / 2 + eaves;
    final low = h - eaves * rise / half;
    for (final s in const [-1, 1]) {
      // One sheet from a share [from] of the way up to the ridge, between two
      // heights above the slope.
      void sheet(double from, int color, double under, double over) {
        List<double> point(double up, double lift, double z) => [
          s * out * (1 - up),
          low + (h + rise - low) * up + lift,
          z,
        ];
        List<List<double>> slope(double lift) => [
          point(from, lift, -end),
          point(from, lift, end),
          point(1, lift, end),
          point(1, lift, -end),
        ];
        polygon(slope(over), color, [0, h - 9, 0]);
        polygon(slope(under), color, [s * out, h + 9, 0]);
        polygon(
          [
            point(from, under, -end),
            point(from, under, end),
            point(from, over, end),
            point(from, over, -end),
          ],
          color,
          [0, h, 0],
        );
        for (final z in [-end, end]) {
          polygon(
            [
              point(from, under, z),
              point(1, under, z),
              point(1, over, z),
              point(from, over, z),
            ],
            color,
            [0, h, 0],
          );
        }
      }

      sheet(0, roof, 0, 0.12);
      sheet(0.52, Palette.white, 0.11, 0.21);
    }
    box(
      width * 0.24,
      h + rise * 0.3,
      -depth * 0.2,
      0.26,
      rise * 0.75,
      0.26,
      Palette.steel,
      bevel: 0.02,
    );
  }

  /// Mumbai's seafront houses: rounded corners, wide windows and a stepped
  /// crest over the front.
  void decoHouse(
    double width,
    double depth,
    int floors,
    int walls,
    int roof, {
    int? shop,
    int variant = 0,
  }) {
    const trim = Palette.white;
    final h = floors * _floor, top = h + 0.1;
    box(0, 0, 0, width, h, depth, walls, bevel: 0.22);
    for (var i = 1; i < floors; i++) {
      box(
        0,
        i * _floor - 0.07,
        0.05,
        width + 0.22,
        0.09,
        depth + 0.28,
        trim,
        bevel: 0,
      );
    }
    facade(width, depth, floors, Detail.wide, 0.86, 0.62, 1);
    groundFloor(width, depth, shop: shop);
    final front = depth / 2;
    box(0, h - 0.03, 0, width + 0.22, 0.14, depth + 0.22, trim, bevel: 0.04);
    box(0, top, 0, width - 0.1, 0.05, depth - 0.1, roof, bevel: 0);
    box(0, top, front - 0.16, width * 0.36, 0.62, 0.16, trim, bevel: 0.04);
    box(0, top, front - 0.1, width * 0.16, 0.82, 0.16, roof, bevel: 0.04);
    if (variant.isOdd) {
      waterTank(width * 0.26, top, -depth * 0.2);
    } else {
      roofHut(-width * 0.16, top, -depth * 0.18);
    }
  }

  /// Kolkata's houses: green shutters, a balcony on every other one, and a
  /// hut, tank or garden on the roof depending on [variant].
  void bengalHouse(
    double width,
    double depth,
    int floors,
    int walls,
    int roof, {
    int? shop,
    int variant = 0,
  }) {
    final h = floors * _floor;
    box(0, 0, 0, width, h, depth, walls, bevel: 0.04);
    for (var i = 1; i < floors; i++) {
      box(
        0,
        i * _floor - 0.05,
        0,
        width + 0.08,
        0.07,
        depth + 0.08,
        Palette.paper,
        bevel: 0,
      );
    }
    facade(width, depth, floors, Detail.shuttersTeal, 0.74, 0.68, 0.98);
    groundFloor(width, depth, shop: shop);
    if (floors > 1 && variant.isEven) {
      final z = depth / 2;
      box(
        0,
        _floor - 0.04,
        z + 0.22,
        width * 0.84,
        0.08,
        0.46,
        Palette.paper,
        bevel: 0,
      );
      box(
        0,
        _floor + 0.04,
        z + 0.43,
        width * 0.84,
        0.24,
        0.05,
        Palette.slate,
        bevel: 0,
      );
      for (final s in const [-1, 1]) {
        box(
          s * width * 0.42,
          _floor + 0.04,
          z + 0.22,
          0.05,
          0.24,
          0.44,
          Palette.slate,
          bevel: 0,
        );
      }
    }
    flatRoof(width, depth, h, roof);
    switch (variant % 3) {
      case 0:
        roofHut(-width * 0.18, h + 0.12, -depth * 0.16);
      case 1:
        waterTank(width * 0.24, h + 0.12, -depth * 0.22);
      default:
        box(
          -width * 0.12,
          h + 0.12,
          depth * 0.06,
          width * 0.6,
          0.12,
          depth * 0.5,
          Palette.wood,
          bevel: 0.02,
        );
        box(
          -width * 0.12,
          h + 0.2,
          depth * 0.06,
          width * 0.54,
          0.06,
          depth * 0.44,
          Palette.lawn,
          bevel: 0,
        );
        for (final (j, u) in const [-0.3, -0.05, 0.12].indexed) {
          at(
            width * u,
            h + 0.2,
            depth * (0.02 + j * 0.08),
            () => bush(scale: 0.6),
          );
        }
        waterTank(width * 0.3, h + 0.12, -depth * 0.28);
    }
  }

  /// An office tower of glass between thin fins, with a garden on top.
  void glassTower(
    double width,
    double depth,
    double height, {
    int ribs = Palette.paper,
  }) {
    const spacing = 0.3;
    double length(Side side) => side.isOdd ? depth : width;
    box(0, 0, 0, width + 0.3, 0.9, depth + 0.3, Palette.stone, bevel: 0.04);
    for (var side = 0; side < 4; side++) {
      final (x, z) = onSide(width + 0.3, depth + 0.3, side, 0);
      panel(
        Palette.glass,
        x,
        0.12,
        z,
        length(side) * 0.92,
        0.62,
        side,
        lift: 0.015,
        finish: Finish.window,
      );
    }
    box(
      0,
      0.9,
      0,
      width,
      height - 0.9,
      depth,
      Palette.glass,
      bevel: 0.02,
      finish: Finish.glass,
    );
    for (var side = 0; side < 4; side++) {
      final n = (length(side) / spacing).round();
      for (var i = 0; i <= n; i++) {
        final along = (i / n - 0.5) * length(side);
        final (x, z) = onSide(width, depth, side, along, 0.02);
        box(
          x,
          0.9,
          z,
          side.isOdd ? 0.06 : 0.045,
          height - 0.9,
          side.isOdd ? 0.045 : 0.06,
          ribs,
          bevel: 0,
        );
      }
    }
    for (var y = 0.9; y < height - 0.8; y += 0.6) {
      for (var side = 0; side < 4; side++) {
        final n = (length(side) / spacing).round();
        for (var i = 0; i < n; i++) {
          if (random.next() >= 0.2) continue;
          final along = ((i + 0.5) / n - 0.5) * length(side);
          final (x, z) = onSide(width, depth, side, along);
          panel(
            Palette.glass,
            x,
            y + 0.05,
            z,
            length(side) / n - 0.05,
            0.54,
            side,
            lift: 0.006,
            finish: Finish.window,
          );
        }
      }
    }
    for (var y = 1.5; y < height - 0.2; y += 0.6) {
      box(0, y, 0, width + 0.05, 0.05, depth + 0.05, ribs, bevel: 0);
    }
    box(
      0,
      height - 0.04,
      0,
      width + 0.14,
      0.18,
      depth + 0.14,
      ribs,
      bevel: 0.03,
    );
    final roof = height + 0.14;
    box(0, roof, 0, width - 0.2, 0.02, depth - 0.2, Palette.lawn, bevel: 0);
    box(
      -width * 0.12,
      roof,
      -depth * 0.1,
      width * 0.42,
      0.42,
      depth * 0.42,
      Palette.paper,
      bevel: 0.03,
    );
    at(width * 0.28, roof, depth * 0.28, () => bush(scale: 0.8));
    at(-width * 0.28, roof, depth * 0.3, () => bush(scale: 0.7));
  }
}
