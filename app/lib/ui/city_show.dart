import 'package:flutter/foundation.dart';

import '../core/city.dart';
import '../core/city_change.dart';
import '../core/motion.dart';
import '../render/city_scene.dart';

/// Runs the picture: moves the city, the camera and the change from one city
/// to the next, all by the same clock. Tells its listeners while the page
/// round the city has to follow.
class CityShow extends ChangeNotifier {
  CityShow(this.scene, {this.onFailed});

  /// Null until the first city is ready.
  CityScene? scene;

  /// Called when a city that was chosen cannot be shown.
  final void Function(Object error, StackTrace stack)? onFailed;

  CityChange change = CityChange(City.first);
  CityMotion motion = CityMotion();
  double time = 0;

  bool _wasMoving = true, _failed = false;

  /// Goes to [city], if it is not on show and nothing else is under way.
  void choose(City city) {
    if (scene == null || !change.choose(city)) return;
    // The web has no other thread. There the city is built once the screen is
    // empty, as in the concept, so that the old one can still leave smoothly.
    if (!kIsWeb) scene!.prepare(city).ignore();
  }

  /// Moves everything on by [dt] seconds, turning at a steady [spin] if given.
  void advance(double dt, {double? spin}) {
    final scene = this.scene!, city = change.chosen;
    if (change.step(dt, ready: scene.isReady(city))) {
      motion.open();
      scene.show(city);
    } else if (change.empty && !_failed) {
      scene.prepare(city).catchError((Object error, StackTrace stack) {
        _failed = true;
        onFailed?.call(error, stack);
      });
    }
    time += dt;
    spin == null ? motion.step(dt) : motion.spin(spin, dt);
    scene.update(time: time, yaw: motion.yaw, grown: change.grown);
    final moving = change.moving;
    if (moving || _wasMoving) notifyListeners();
    _wasMoving = moving;
  }

  /// Starts all over with the first city, for the fixed views.
  void restart() {
    change = CityChange(City.first);
    motion = CityMotion();
    time = 0;
    notifyListeners();
  }

  @override
  void dispose() {
    scene?.dispose();
    super.dispose();
  }
}
