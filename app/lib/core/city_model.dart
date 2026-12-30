import 'dart:typed_data';

import 'contact_shadow.dart';
import 'mesh_builder.dart';
import 'mover.dart';
import 'mover_mesh.dart';
import 'occlusion_map.dart';
import 'outline.dart';
import 'seeded_random.dart';

/// A finished city, ready to upload. Slow to build, so do it away from the
/// screen's own thread.
class CityModel {
  const CityModel({
    required this.still,
    required this.movers,
    required this.airy,
    required this.reaches,
    required this.heights,
    required this.contact,
  });

  /// Bakes a city out of what stands [still] (its [water] apart, which the
  /// baked shading must not see), its [movers] and its slab's [outline].
  factory CityModel.bake({
    required MeshBuilder still,
    MeshBuilder? water,
    required List<Mover> movers,
    required Outline outline,
  }) {
    final mesh = still.build();
    final moving = [for (final mover in movers) _shape(mover, still.random)];
    MoverMesh join({required bool shadow}) => MoverMesh.join([
      for (final (i, mover) in movers.indexed)
        if (mover.shadow == shadow) moving[i],
    ]);
    return CityModel(
      still: MeshData.merge([
        mesh.shared(),
        if (water != null) water.build().shared(),
      ]),
      movers: join(shadow: true),
      airy: join(shadow: false),
      reaches: [for (final mesh in moving) mesh.reach],
      heights: toHalfFloats(OcclusionMap.bake([mesh]).texels),
      contact: ContactShadow.bake(outline),
    );
  }

  static MeshData _shape(Mover mover, SeededRandom random) {
    final builder = MeshBuilder(random: random);
    mover.draw(builder);
    final mesh = builder.build().shared();
    // Nothing that moves sways, so the shader reads this as the mark of a
    // mover the slab's edge does not cut.
    if (mover.free) mesh.sways.fillRange(0, mesh.sways.length, 1);
    return mesh;
  }

  /// Everything that stands still, as one mesh.
  final MeshData still;

  /// Everything that moves and casts a shadow, in the order it was given.
  final MoverMesh movers;

  /// The movers without a shadow, such as smoke and snow.
  final MoverMesh airy;

  /// How far each mover stretches from its own centre.
  final List<double> reaches;

  /// An [OcclusionMap], packed for the graphics chip.
  final Uint16List heights;

  /// A [ContactShadow].
  final Uint8List contact;

  int get triangleCount =>
      still.triangleCount + movers.triangleCount + airy.triangleCount;
}
