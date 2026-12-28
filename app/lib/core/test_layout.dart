import 'dart:math' as math;

import 'mesh_builder.dart';
import 'palette.dart';
import 'traffic.dart';

/// Half the slab's width, and its thickness.
const slabHalf = 13.0;
const slabThickness = 2.9;

/// Where vehicles are cut, just inside the slab's side.
const cutHalf = slabHalf - 0.02;

/// How far from the centre the city's shadow can fall on the ground, whichever
/// way the sun comes from.
const shadowReach = 27.0;

/// The renderer test's scene, sized to the heaviest city in the concept: about
/// 350,000 triangles and 90 draw calls once every mesh is drawn a second time
/// for the shadows.
class TestLayout {
  const TestLayout({required this.fixed, required this.movers});

  /// The slab first, then groups of houses. Each group is its own mesh so it
  /// stays its own draw call.
  final List<MeshData> fixed;

  /// One mesh per vehicle, in lane order.
  final List<MeshData> movers;

  int get triangleCount =>
      [...fixed, ...movers].fold(0, (sum, mesh) => sum + mesh.triangleCount);

  static const houseGroups = 31;

  static TestLayout build() {
    final random = math.Random(7);
    final groups = [for (var i = 0; i < houseGroups; i++) MeshBuilder()];
    var house = 0;
    for (final sx in const [-1, 1]) {
      for (final sz in const [-1, 1]) {
        for (var i = 0; i < 5; i++) {
          for (var j = 0; j < 5; j++) {
            _house(
              groups[house * houseGroups ~/ 100],
              sx * (2.45 + i * 2.18),
              sz * (2.45 + j * 2.18),
              2 + random.nextInt(4),
              house,
            );
            house++;
          }
        }
      }
    }
    return TestLayout(
      fixed: [_slab(), for (final g in groups) g.build()],
      movers: [
        for (var i = 0; i < testLanes.length * Lane.vehicles; i++)
          _mover(i, testLanes[i ~/ Lane.vehicles].alongX),
      ],
    );
  }

  static MeshData _slab() {
    final mesh = MeshBuilder();
    List<List<double>> square(double half, double radius) =>
        roundedRect(-half, -half, half, half, radius);
    mesh.plate(
      square(slabHalf, 1.1),
      -slabThickness,
      slabThickness - 1.52,
      Palette.slabMiddle,
      chamfer: 0.1,
    );
    mesh.plate(square(slabHalf - 0.08, 1.1), -1.54, 0.06, Palette.slabBase);
    mesh.plate(
      square(slabHalf, 1.1),
      -1.5,
      1.5,
      Palette.slabTop,
      chamfer: 0.07,
    );
    mesh.plate(square(slabHalf - 0.12, 1), 0, 0.004, Palette.road);
    for (final sx in const [-1, 1]) {
      for (final sz in const [-1, 1]) {
        final x = [sx * 1.15, sx * 12.65]..sort();
        final z = [sz * 1.15, sz * 12.65]..sort();
        mesh.plate(
          roundedRect(x[0], z[0], x[1], z[1], 0.6),
          0,
          0.09,
          Palette.pave,
          chamfer: 0.03,
        );
      }
    }
    return mesh.build();
  }

  /// A block of boxes with windows on every side, about as detailed as a house
  /// in the concept.
  static void _house(MeshBuilder mesh, double x, double z, int floors, int i) {
    const walls = [
      Palette.paper,
      Palette.sand,
      Palette.wall,
      Palette.blush,
      Palette.stone,
    ];
    const roofs = [Palette.coral, Palette.teal, Palette.brick, Palette.stone];
    const width = 1.5, floor = 0.9, ground = 0.09;
    final height = floors * floor;
    mesh.box(x, ground, z, width, height, width, walls[i % 5], bevel: 0.04);
    mesh.box(x, ground + height, z, 1.62, 0.1, 1.62, Palette.paper);
    mesh.box(x, ground + height + 0.1, z, 1.4, 0.03, 1.4, roofs[i * 3 % 4]);
    mesh.box(
      x - 0.3,
      ground + height + 0.1,
      z + 0.25,
      0.5,
      0.4,
      0.5,
      Palette.paper,
    );
    mesh.box(
      x + 0.35,
      ground + height + 0.1,
      z - 0.4,
      0.26,
      0.6,
      0.26,
      Palette.stone,
    );
    for (var side = 0; side < 4; side++) {
      final alongX = side.isEven;
      final face = (side < 2 ? 1 : -1) * width / 2;
      void panel(double u, double y, double w, double h, double d, int color) {
        mesh.box(
          alongX ? x + u : x + face,
          y,
          alongX ? z + face : z + u,
          alongX ? w : d,
          h,
          alongX ? d : w,
          color,
        );
      }

      // The low wall round the roof.
      panel(0, ground + height + 0.1, 1.62, 0.14, 0.1, Palette.paper);
      for (var level = 0; level < floors; level++) {
        final y = ground + level * floor + 0.2;
        for (final u in const [-0.48, 0.0, 0.48]) {
          panel(u, y, 0.34, 0.56, 0.04, Palette.paper);
          panel(u, y + 0.05, 0.25, 0.46, 0.06, Palette.glass);
          panel(u, y - 0.04, 0.38, 0.04, 0.12, Palette.paper);
        }
      }
    }
  }

  static MeshData _mover(int i, bool alongX) {
    const colors = [Palette.ochre, Palette.coral, Palette.teal, Palette.plum];
    // Lengths differ so that no two vehicles can be merged into one draw.
    final length = 1.3 + i * 0.04;
    return (MeshBuilder()..box(
          0,
          0.02,
          0,
          alongX ? length : 0.75,
          0.6,
          alongX ? 0.75 : length,
          colors[i % 4],
          bevel: 0.1,
        ))
        .build();
  }
}
