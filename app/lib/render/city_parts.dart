import 'dart:typed_data';

import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_scene/scene.dart' hide MeshData;

import '../core/city.dart';
import '../core/city_model.dart';
import '../core/contact_shadow.dart';
import '../core/mesh_builder.dart';
import '../core/mover.dart';
import '../core/mover_mesh.dart';
import '../core/occlusion_map.dart';
import '../core/studio_light.dart';
import '../core/thread.dart';
import '../core/time_of_day.dart';
import 'mover_nodes.dart';

typedef BuiltCity = (CityModel, AmbientLight);

/// Everything that belongs to one city, on the graphics chip and ready to
/// show. What it was built from is let go once uploaded.
class CityParts {
  CityParts(this.city, DayTime time, this._material, this._cutMaterial)
    : light = LightSetting.of(city.colors, time);

  final City city;
  final LightSetting light;
  final Material _material, _cutMaterial;

  /// Holds everything the city draws.
  final Node root = Node();

  late final AmbientLight ambient;
  late final TextureSource heights, contact;
  late final List<Mover> movers = city.movers();
  late final List<double> reach;

  /// The nodes that show each mover, and its number among them.
  late final List<(MoverNodes, int)> places;
  MoverNodes? threads;

  /// Does the slow part away from the UI thread.
  static Future<BuiltCity> build(City city, DayTime time) =>
      compute(_build, (city.build, city.colors, time));

  static BuiltCity _build((CityModel Function(), CityColors, DayTime) request) {
    final (build, colors, time) = request;
    return (build(), LightSetting.of(colors, time).ambient);
  }

  /// Hands [built] to the graphics chip, [spread] over a few frames while
  /// another city is on show.
  Future<void> upload(BuiltCity built, {bool spread = false}) async {
    Future<void> pause() async {
      if (spread) await SchedulerBinding.instance.endOfFrame;
    }

    final (model, light) = built;
    ambient = light;
    reach = model.reaches;
    await pause();
    root.add(Node(mesh: Mesh(uploadMesh(model.still), _material)));
    await pause();
    _addMovers(model);
    await pause();
    heights = Texture2D.fromData(
      model.heights,
      OcclusionMap.defaultSize,
      OcclusionMap.defaultSize,
      format: DataTextureFormat.rgba16Float,
      sampling: TextureSampling.data,
    );
    await pause();
    contact = Texture2D.fromData(
      // One channel alone reads as black on OpenGL.
      Uint32List.fromList([for (final v in model.contact) v * 0x01010101]),
      ContactShadow.size,
      ContactShadow.size,
      sampling: TextureSampling.data,
    );
  }

  void _addMovers(CityModel model) {
    final airy = movers.where((mover) => !mover.shadow).length;
    final solid = MoverNodes(model.movers, movers.length - airy, _cutMaterial);
    root.add(solid.root);
    MoverNodes? light;
    if (airy > 0) {
      light = MoverNodes(model.airy, airy, _cutMaterial, shadows: false);
      root.add(light.root);
    }
    var solids = 0, lights = 0;
    places = [
      for (final mover in movers)
        mover.shadow ? (solid, solids++) : (light!, lights++),
    ];
    if (city.threads.isEmpty) return;
    final builder = MeshBuilder();
    Thread.draw(builder);
    final band = builder.build().shared();
    // The edge of the slab does not cut them.
    band.sways.fillRange(0, band.sways.length, 1);
    final count = city.threads.length;
    final nodes = threads = MoverNodes(
      MoverMesh.join(List.filled(count, band)),
      count,
      _cutMaterial,
      shadows: false,
    );
    root.add(nodes.root);
  }
}
