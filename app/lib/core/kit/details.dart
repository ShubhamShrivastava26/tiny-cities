import 'dart:math' as math;

import '../mesh_builder.dart';
import '../palette.dart';

/// Windows, doors and signs that sit on a wall.
enum Detail {
  sash,
  wide,
  shop,
  shuttersTeal,
  shuttersPlum,
  shuttersBrick,
  fan,
  arch,
  lattice,
  round,
  archDoor,
  woodDoor,
  tealDoor,
  rail,
  clock,
  towerGrid,
  stripe,
  hanging,
  books,
}

/// Which way a wall faces: 0 is +z, 1 is +x, 2 is -z and 3 is -x.
typedef Side = int;

/// The spot [along] a wall of a [width] by [depth] building, [out] from it.
(double, double) onSide(
  double width,
  double depth,
  Side side,
  double along, [
  double out = 0,
]) => switch (side) {
  0 => (along, depth / 2 + out),
  1 => (width / 2 + out, -along),
  2 => (-along, -depth / 2 - out),
  _ => (-width / 2 - out, along),
};

extension Details on MeshBuilder {
  /// A window that is lit after dark about six times in ten, unless [lit]
  /// says.
  void window(
    Detail kind,
    double x,
    double y,
    double z,
    double width,
    double height,
    Side side, {
    bool? lit,
  }) => detail(
    kind,
    x,
    y,
    z,
    width,
    height,
    side: side,
    lit: lit ?? random.next() < 0.6,
  );

  /// Adds [kind] with the foot of its middle at ([x], [y], [z]).
  void detail(
    Detail kind,
    double x,
    double y,
    double z,
    double w,
    double h, {
    Side side = 0,
    bool lit = true,
  }) {
    final a = side * math.pi / 2;
    final nx = math.sin(a), nz = math.cos(a);
    final across = side.isOdd;
    (double, double) along(double u) => (x + nz * u, z - nx * u);

    void frame(
      double width,
      double height,
      double foot,
      PanelTop top, {
      int color = Palette.paper,
      bool bars = true,
    }) {
      const edge = 0.075;
      panel(
        color,
        x,
        foot - edge,
        z,
        width + edge * 2,
        height + edge * 2,
        side,
        top: top,
        lift: 0.012,
      );
      panel(
        Palette.glass,
        x,
        foot,
        z,
        width,
        height,
        side,
        top: top,
        lift: 0.02,
        finish: lit ? Finish.window : Finish.glass,
      );
      if (!bars) return;
      panel(color, x, foot, z, 0.032, height, side, lift: 0.026);
      final middle = height * (top == PanelTop.flat ? 0.52 : 0.5);
      panel(color, x, foot + middle, z, width, 0.032, side, lift: 0.026);
    }

    void sill(double width, double foot) => box(
      x + nx * 0.05,
      foot,
      z + nz * 0.05,
      across ? 0.12 : width,
      0.055,
      across ? width : 0.12,
      Palette.paper,
      bevel: 0,
    );

    switch (kind) {
      case Detail.sash:
        frame(w * 0.68, h * 0.7, y + h * 0.12, PanelTop.flat);
        sill(w * 0.92, y + h * 0.02);
      case Detail.wide:
        frame(w * 0.8, h * 0.7, y + h * 0.12, PanelTop.flat, bars: false);
        for (final u in const [-1, 1]) {
          final (px, pz) = along(u * w * 0.135);
          panel(
            Palette.paper,
            px,
            y + h * 0.12,
            pz,
            0.03,
            h * 0.7,
            side,
            lift: 0.026,
          );
        }
      case Detail.shop:
        frame(
          w * 0.92,
          h * 0.8,
          y + h * 0.06,
          PanelTop.flat,
          color: Palette.slate,
          bars: false,
        );
      case Detail.shuttersTeal || Detail.shuttersPlum || Detail.shuttersBrick:
        final color = switch (kind) {
          Detail.shuttersTeal => Palette.teal,
          Detail.shuttersPlum => Palette.plum,
          _ => Palette.brick,
        };
        frame(w * 0.4, h * 0.8, y + h * 0.1, PanelTop.flat);
        for (final u in const [-1, 1]) {
          final (px, pz) = along(u * w * 0.36);
          box(
            px + nx * 0.02,
            y + h * 0.06,
            pz + nz * 0.02,
            across ? 0.05 : w * 0.2,
            h * 0.88,
            across ? w * 0.2 : 0.05,
            color,
            bevel: 0,
          );
        }
        sill(w * 1.02, y);
        box(
          x + nx * 0.04,
          y + h * 0.98,
          z + nz * 0.04,
          across ? 0.1 : w * 0.62,
          0.05,
          across ? w * 0.62 : 0.1,
          Palette.paper,
          bevel: 0,
        );
      case Detail.fan || Detail.arch || Detail.lattice:
        frame(
          w * (kind == Detail.fan ? 0.72 : 0.6),
          h * 0.88,
          y + 0.06,
          PanelTop.arch,
          bars: w > 0.4,
        );
      case Detail.round:
        frame(w * 0.72, h * 0.72, y + h * 0.06, PanelTop.round, bars: false);
      case Detail.archDoor || Detail.woodDoor || Detail.tealDoor:
        final top = kind == Detail.archDoor ? PanelTop.arch : PanelTop.flat;
        final color = kind == Detail.tealDoor ? Palette.teal : Palette.wood;
        panel(
          Palette.paper,
          x,
          y,
          z,
          w * 0.74,
          h * 0.98,
          side,
          top: top,
          lift: 0.012,
        );
        panel(color, x, y, z, w * 0.58, h * 0.88, side, top: top, lift: 0.022);
        panel(Palette.ink, x, y, z, 0.02, h * 0.86, side, lift: 0.028);
      case Detail.rail:
        box(
          x - nx * 0.03,
          y,
          z - nz * 0.03,
          across ? 0.05 : w,
          h * 0.5,
          across ? w : 0.05,
          Palette.paper,
          bevel: 0,
        );
      case Detail.clock:
        panel(
          Palette.paper,
          x,
          y,
          z,
          w,
          h,
          side,
          top: PanelTop.round,
          lift: 0.02,
          finish: Finish.window,
        );
        panel(
          Palette.ink,
          x,
          y + h * 0.48,
          z,
          w * 0.07,
          h * 0.34,
          side,
          lift: 0.035,
        );
        final (px, pz) = along(w * 0.12);
        panel(
          Palette.ink,
          px,
          y + h * 0.47,
          pz,
          w * 0.27,
          h * 0.07,
          side,
          lift: 0.035,
        );
      case Detail.towerGrid:
        final columns = math.max(2, (w / 0.5).round());
        final rows = math.max(2, (h / 0.62).round());
        for (var i = 0; i < rows; i++) {
          for (var j = 0; j < columns; j++) {
            final (px, pz) = along((j - (columns - 1) / 2) * w / columns);
            panel(
              Palette.glass,
              px,
              y + h * (i + 0.22) / rows,
              pz,
              w / columns * 0.62,
              h / rows * 0.58,
              side,
              finish: (i * 3 + j * 5 + side) % 7 < 4
                  ? Finish.window
                  : Finish.glass,
            );
          }
        }
      case Detail.stripe:
        panel(Palette.ochre, x, y, z, w, h, side);
      case Detail.hanging:
        panel(Palette.coral, x, y, z, w, h, side);
      case Detail.books:
        for (var i = 0; i < 8; i++) {
          final (px, pz) = along((i % 4 - 1.5) * w / 4);
          panel(
            Palette.accents[i * 3 % 5],
            px,
            y + (i >> 2) * h / 2 + 0.05,
            pz,
            w / 4 * 0.72,
            h * 0.36,
            side,
          );
        }
    }
  }
}
