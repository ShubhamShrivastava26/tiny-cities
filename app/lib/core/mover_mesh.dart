import 'dart:typed_data';

import 'mesh_data.dart';

/// Every mover of a city in one mesh, each corner tagged with the number of
/// its mover, so one draw can show them all.
class MoverMesh {
  const MoverMesh(this.corners, this.indices);

  factory MoverMesh.join(List<MeshData> movers) {
    final mesh = MeshData.merge(movers);
    final corners = Float32List(mesh.vertexCount * floats);
    var corner = 0;
    for (final (number, mover) in movers.indexed) {
      for (var i = 0; i < mover.vertexCount; i++, corner++) {
        final at = corner * floats;
        for (var k = 0; k < 3; k++) {
          corners[at + k] = mover.positions[i * 3 + k];
          corners[at + 3 + k] = mover.normals[i * 3 + k];
        }
        corners[at + 6] = mover.sways[i];
        for (var k = 0; k < 4; k++) {
          corners[at + 10 + k] = mover.colors[i * 4 + k];
        }
        corners[at + 18] = number.toDouble();
        corners[at + 22] = 1;
      }
    }
    return MoverMesh(corners, mesh.indices ?? Uint32List(0));
  }

  /// Numbers per corner, in the renderer's order: place 3, facing 3, two
  /// texture places of 2, colour 4, tangent 4, four joints and their weights.
  static const floats = 26;

  final Float32List corners;
  final Uint32List indices;

  int get cornerCount => corners.length ~/ floats;
  int get triangleCount => indices.length ~/ 3;
}
