import 'affine.dart';
import 'mesh_builder.dart';
import 'traffic.dart';

/// Something that moves on its own: its shape, and where it is at any time.
class Mover {
  const Mover(this.draw, this.placeAt, {this.free = false});

  /// Vehicle [index] of [lane].
  factory Mover.inLane(
    void Function(MeshBuilder) draw,
    Lane lane,
    int index, {
    double scale = 0.8,
  }) => Mover(draw, (time) {
    final (x, z) = lane.positionAt(index, time);
    return Affine.place(
      x,
      0.012,
      z,
      turn: lane.heading,
      scaleX: scale,
      scaleY: scale,
      scaleZ: scale,
    );
  });

  final void Function(MeshBuilder) draw;
  final Affine Function(double time) placeAt;

  /// Whether it may leave the slab without being cut at the edge.
  final bool free;
}
