import 'dart:math' as math;
import 'dart:typed_data';

/// How a surface takes light. Kept in the last colour channel of each corner,
/// so one material can draw everything.
enum Finish {
  matte,

  /// Dark window glass, which never lights up.
  glass,

  /// A window with someone home: glass by day, warm light after dark.
  window,

  /// Lamps and headlights.
  bulb,

  /// The river and the sea. The corner's own colour is that of the bed, which
  /// shows through a little.
  water,

  /// The inside of an open hull on a vehicle, which the concept fills with the
  /// slab's flat colour, like the faces where its edge cuts one.
  inside,

  /// The same colour in any light, for falling snow.
  unlit;

  double get code => index.toDouble();
}

/// Triangles ready to upload, wound counter-clockwise seen from outside.
class MeshData {
  const MeshData({
    required this.positions,
    required this.normals,
    required this.colors,
    required this.anchors,
    required this.sways,
    this.indices,
  });

  /// A birth time so early that a part is always fully grown.
  static const alwaysThere = -1000.0;

  final Float32List positions;
  final Float32List normals;

  /// Linear RGB, then the [Finish] code.
  final Float32List colors;

  /// The foot of the object each corner belongs to, then the second at which
  /// it starts to grow.
  final Float32List anchors;

  /// How much the wind moves each corner's object.
  final Float32List sways;

  /// Which three corners make each triangle; null when they are simply in
  /// order.
  final Uint32List? indices;

  int get vertexCount => positions.length ~/ 3;
  int get triangleCount => (indices?.length ?? vertexCount) ~/ 3;

  /// All of [meshes] as one, for parts that never move apart. Every separate
  /// mesh costs the renderer work and leftovers in every frame.
  static MeshData merge(Iterable<MeshData> meshes) {
    Float32List join(Float32List Function(MeshData) of) {
      final parts = [for (final mesh in meshes) of(mesh)];
      final all = Float32List(parts.fold(0, (sum, part) => sum + part.length));
      var at = 0;
      for (final part in parts) {
        all.setAll(at, part);
        at += part.length;
      }
      return all;
    }

    Uint32List? indices;
    if (meshes.any((mesh) => mesh.indices != null)) {
      final all = <int>[];
      var first = 0;
      for (final mesh in meshes) {
        final own = mesh.indices;
        for (var i = 0; i < mesh.triangleCount * 3; i++) {
          all.add(first + (own == null ? i : own[i]));
        }
        first += mesh.vertexCount;
      }
      indices = Uint32List.fromList(all);
    }
    return MeshData(
      positions: join((mesh) => mesh.positions),
      normals: join((mesh) => mesh.normals),
      colors: join((mesh) => mesh.colors),
      anchors: join((mesh) => mesh.anchors),
      sways: join((mesh) => mesh.sways),
      indices: indices,
    );
  }

  /// The same triangles with matching corners shared, so the phone works out
  /// each one once.
  MeshData shared() {
    assert(indices == null);
    final n = vertexCount;
    final parts = [
      (positions, 3), (normals, 3), (colors, 4), (anchors, 4), (sways, 1), //
    ];
    final bits = [
      for (final (list, width) in parts)
        (list.buffer.asUint32List(list.offsetInBytes, list.length), width),
    ];
    var size = 1;
    while (size < n * 2) {
      size *= 2;
    }
    final slots = Int32List(size)..fillRange(0, size, -1);
    final kept = Int32List(n);
    var count = 0;
    final order = Uint32List(n);
    for (var i = 0; i < n; i++) {
      var hash = 17;
      for (final (list, width) in bits) {
        for (var k = i * width; k < (i + 1) * width; k++) {
          hash = (hash * 31 + list[k]) & 0x3fffffff;
        }
      }
      hash ^= hash >> 15;
      var slot = hash & (size - 1);
      while (true) {
        final other = slots[slot];
        if (other < 0) {
          slots[slot] = count;
          kept[count] = i;
          order[i] = count++;
          break;
        }
        final j = kept[other];
        var same = true;
        for (final (list, width) in bits) {
          for (var k = 0; k < width && same; k++) {
            same = list[i * width + k] == list[j * width + k];
          }
          if (!same) break;
        }
        if (same) {
          order[i] = other;
          break;
        }
        slot = (slot + 1) & (size - 1);
      }
    }
    Float32List pick(Float32List from, int width) {
      final list = Float32List(count * width);
      for (var i = 0; i < count; i++) {
        for (var k = 0; k < width; k++) {
          list[i * width + k] = from[kept[i] * width + k];
        }
      }
      return list;
    }

    return MeshData(
      positions: pick(positions, 3),
      normals: pick(normals, 3),
      colors: pick(colors, 4),
      anchors: pick(anchors, 4),
      sways: pick(sways, 1),
      indices: order,
    );
  }

  /// How far the mesh stretches from its own centre along x or z.
  double get reach {
    var furthest = 0.0;
    for (var i = 0; i < positions.length; i += 3) {
      furthest = math.max(
        furthest,
        math.max(positions[i].abs(), positions[i + 2].abs()),
      );
    }
    return furthest;
  }
}
