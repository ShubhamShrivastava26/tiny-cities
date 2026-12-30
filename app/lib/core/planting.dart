import 'mesh_builder.dart';

/// Placing things on a slab the way every city does.
extension Planting on MeshBuilder {
  /// When something at ([x], [z]) starts to grow: the nearest corner first.
  static double birth(double x, double z) => 0.12 + (26 - (x + z)) * 0.02;

  /// Puts up a building.
  void building(
    double x,
    double y,
    double z,
    void Function() draw, {
    double turn = 0,
    double scale = 1,
  }) => object(x, y, z, draw, turn: turn, scale: scale, birth: birth(x, z));

  /// Plants a row of trees at `(x, z)`, each turned and sized a little
  /// differently. [heights] gives each its own ground instead of [y].
  void trees(
    void Function() draw,
    List<(double, double)> places, {
    double scale = 1,
    double y = 0.09,
    List<double>? heights,
  }) {
    for (final (i, (x, z)) in places.indexed) {
      object(
        x,
        heights?[i] ?? y,
        z,
        draw,
        turn: i * 2.4,
        scale: scale * (0.9 + 0.22 * (i * 7 % 5) / 4),
        birth: 0.45 + birth(x, z),
        sway: 1,
      );
    }
  }
}
