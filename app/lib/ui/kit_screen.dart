import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../bench/bench_screen.dart';
import '../core/city.dart';
import '../core/motion.dart';
import '../core/time_of_day.dart';
import '../render/city_scene.dart';
import '../render/city_view.dart';

/// Steps through fixed views on its own, to compare with the concept:
/// `--dart-define=KIT_POSES=true`.
const _showPoses = bool.fromEnvironment('KIT_POSES');

/// Quarter turns, zoom and shift of each fixed view.
const _poses = [
  (0, 1.0, 0.0),
  (1, 1.0, 0.0),
  (2, 1.0, 0.0),
  (3, 1.0, 0.0),
  (0, 3.4, 0.0),
  (0, 3.4, -5.0),
  (1, 3.4, 5.0),
  (2, 3.4, 4.0),
  (3, 3.4, -4.0),
];
const _poseSeconds = 4.0;

/// The moment the traffic stands still at in a fixed view.
const _poseTime = 12.0;

/// The building kit: houses, trees, lamps, water and traffic on Kolkata's
/// slab.
class KitScreen extends StatefulWidget {
  const KitScreen({super.key});

  @override
  State<KitScreen> createState() => _KitScreenState();
}

class _KitScreenState extends State<KitScreen> {
  final TurnMotion _motion = TurnMotion();
  CityScene? _scene;
  Object? _error;
  double _time = 0;
  double _shown = 0;
  int _pose = 0;

  @override
  void initState() {
    super.initState();
    CityScene.load(City.kit).then(
      (scene) => mounted ? setState(() => _scene = scene) : scene.dispose(),
      onError: (Object error, StackTrace stack) {
        debugPrint('Could not load the city: $error\n$stack');
        if (mounted) setState(() => _error = error);
      },
    );
  }

  @override
  void dispose() {
    _scene?.dispose();
    super.dispose();
  }

  void _onTick(Duration elapsed, double dt) {
    final step = dt.clamp(0.0, 0.06);
    _time += step;
    if (!_showPoses) {
      _motion.step(step);
      _scene!.update(time: _time, yaw: _motion.yaw, grown: _time);
      return;
    }
    _shown += dt;
    if (_shown > _poseSeconds) {
      _shown = 0;
      setState(() => _pose = (_pose + 1) % _poses.length);
      debugPrint('TINY_CITIES_POSE $_pose');
    }
    _motion.lookFrom(_poses[_pose].$1);
    _scene!.update(time: _poseTime, yaw: _motion.yaw);
  }

  @override
  Widget build(BuildContext context) {
    final scene = _scene;
    final (_, zoom, shift) = _showPoses ? _poses[_pose] : (0, 1.0, 0.0);
    final light = LightSetting.of(City.kit.colors, DayTime.day);
    return Scaffold(
      backgroundColor: Color(0xff000000 | light.backdrop),
      body: Stack(
        fit: StackFit.expand,
        children: [
          if (scene != null)
            CityView(
              scene: scene,
              motion: _motion,
              onTick: _onTick,
              touch: !_showPoses,
              zoom: zoom,
              shift: shift,
            )
          else
            Center(
              child: Text(
                _error == null ? 'Building…' : 'Could not start: $_error',
              ),
            ),
          // Never part of the released app.
          if (!kReleaseMode && !_showPoses)
            SafeArea(
              child: Align(
                alignment: Alignment.bottomCenter,
                child: TextButton(
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const BenchScreen(),
                    ),
                  ),
                  child: const Text('Speed test'),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
