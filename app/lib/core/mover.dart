import 'dart:math' as math;

import 'affine.dart';
import 'curve.dart';
import 'mesh_builder.dart';
import 'traffic.dart';

/// Something that moves on its own: its shape, and where it is at any time.
class Mover {
  const Mover(this.draw, this.placeAt, {this.free = false, this.shadow = true});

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

  /// A vehicle on an open [road] that sets off from [start] and comes round
  /// again after [loop]. It is out of sight from the road's end until then.
  factory Mover.onRoad(
    void Function(MeshBuilder) draw,
    Track road, {
    required double start,
    required double loop,
    double scale = 0.8,
  }) => Mover(draw, (time) {
    final along = (start + time * Lane.speed) % loop;
    if (along >= road.length) return Affine.nowhere;
    final p = road.at(along);
    return Affine.sized(
      p.x,
      0.012,
      p.z,
      scale,
      turn: math.atan2(p.headX, p.headZ),
    );
  });

  final void Function(MeshBuilder) draw;
  final Affine Function(double time) placeAt;

  /// Whether it may leave the slab without being cut at the edge.
  final bool free;

  final bool shadow;
}
