import 'dart:typed_data';

import 'package:flutter_scene/gpu.dart' as gpu;
import 'package:flutter_scene/scene.dart' hide MeshData;
import 'package:vector_math/vector_math.dart';

import '../core/affine.dart';
import '../core/mesh_data.dart';
import '../core/mover_mesh.dart';

MeshGeometry uploadMesh(MeshData mesh) {
  final uv = Float32List(mesh.vertexCount * 2);
  for (var i = 0; i < mesh.vertexCount; i++) {
    uv[i * 2] = mesh.sways[i];
  }
  return MeshGeometry.fromArrays(
    positions: mesh.positions,
    normals: mesh.normals,
    colors: mesh.colors,
    texCoords: uv,
    tangents: mesh.anchors,
    indices: mesh.indices,
    retainCpuData: false,
  );
}

/// Draws everything that moves in a single draw: one mesh in which every mover
/// follows a joint of its own, the way a skeleton moves a figure.
///
/// A draw per mover, or per kind of mover, leaves so much behind in every
/// frame that clearing it up freezes the picture for 80 ms every few seconds.
class MoverNodes {
  MoverNodes(
    MoverMesh movers,
    int count,
    Material material, {
    bool shadows = true,
  }) {
    final skin = Skin();
    for (var i = 0; i < count; i++) {
      final joint = Node();
      _joints.add(joint);
      skin.joints.add(joint);
      skin.inverseBindMatrices.add(Matrix4.identity());
    }
    root
      ..mesh = Mesh(
        SkinnedGeometry()..uploadVertexData(
          movers.corners,
          movers.cornerCount,
          movers.indices,
          indexType: gpu.IndexType.int32,
        ),
        material,
      )
      ..skin = skin
      ..shadowCastingMode = shadows
          ? ShadowCastingMode.on
          : ShadowCastingMode.off;
  }

  final Node root = Node();
  final List<Node> _joints = [];

  void place(int index, Affine place) =>
      _joints[index].localTransform = Matrix4.fromList(place.columns);
}
