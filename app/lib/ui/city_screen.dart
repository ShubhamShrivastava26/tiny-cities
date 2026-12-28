import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../bench/bench_screen.dart';
import '../core/city.dart';
import '../core/motion.dart';
import '../core/spot.dart';
import '../core/time_of_day.dart';
import '../render/city_scene.dart';
import '../render/city_view.dart';
import 'city_title.dart';

/// Steps through fixed views on its own, to compare with the concept:
/// `--dart-define=FIXED_VIEWS=true`.
const _fixedViews = bool.fromEnvironment('FIXED_VIEWS');

/// Quarter turns, zoom and shift of each fixed view.
const _views = [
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
const _viewSeconds = 4.0;

/// The moment the traffic stands still at in a fixed view.
const _viewTime = 12.0;

/// The one screen: a city on its slab, with its name behind it.
class CityScreen extends StatefulWidget {
  const CityScreen({super.key});

  @override
  State<CityScreen> createState() => _CityScreenState();
}

class _CityScreenState extends State<CityScreen> {
  final City _city = City.kolkata;
  final CityMotion _motion = CityMotion()..open();
  CityScene? _scene;
  Object? _error;
  double _time = 0;
  bool _showHint = true;

  int _view = 0;
  double _viewed = 0;

  @override
  void initState() {
    super.initState();
    CityScene.load(_city).then(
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
    if (_fixedViews) return _showView(dt);
    // After a pause the city carries on where it was.
    final step = dt.clamp(0.0, 0.06);
    _time += step;
    _motion.step(step);
    _scene!.update(time: _time, yaw: _motion.yaw, grown: _time);
    if (_showHint && _motion.discovered) setState(() => _showHint = false);
  }

  void _showView(double dt) {
    _viewed += dt;
    if (_viewed > _viewSeconds) {
      _viewed = 0;
      _view = (_view + 1) % _views.length;
      debugPrint('TINY_CITIES_VIEW $_view');
    }
    final (quarters, zoom, shift) = _views[_view];
    _motion.holdView(quarters, zoom: zoom, shift: shift);
    _scene!.update(time: _viewTime, yaw: _motion.yaw);
  }

  void _onTap((double, double, double) from, (double, double, double) towards) {
    final spot = Spot.firstHit(_city.spots, from, towards);
    if (spot != null) _scene!.bounce(spot, _time);
  }

  void _openSpeedTest() =>
      Navigator.of(context)
          .push(MaterialPageRoute<void>(builder: (_) => const BenchScreen()));

  @override
  Widget build(BuildContext context) {
    final scene = _scene;
    final light = LightSetting.of(_city.colors, DayTime.day);
    final ink = Color(0xff000000 | light.ink);
    final backdrop = Color(0xff000000 | light.backdrop);
    final screen = Scaffold(
      backgroundColor: backdrop,
      body: Stack(
        fit: StackFit.expand,
        children: [
          Align(
            alignment: Alignment.topCenter,
            child: CityTitle(
              name: _city.name,
              tagline: _city.tagline,
              color: Color(0xff000000 | light.title),
              ink: ink,
            ),
          ),
          if (scene != null)
            CityView(
              scene: scene,
              motion: _motion,
              onTick: _onTick,
              onTap: _onTap,
              touch: !_fixedViews,
            )
          else if (_error != null)
            Center(
              child: Text(
                'This city could not be drawn on this device.',
                style: TextStyle(color: ink),
              ),
            ),
          if (scene != null && !_fixedViews) _hint(ink),
          // Never part of the released app.
          if (!kReleaseMode && !_fixedViews)
            SafeArea(
              child: Align(
                alignment: Alignment.bottomCenter,
                child: TextButton(
                  onPressed: _openSpeedTest,
                  child: const Text('Speed test'),
                ),
              ),
            ),
        ],
      ),
    );
    // The phone's own bars take the colour of the backdrop.
    return AnnotatedRegion(
      value: SystemUiOverlayStyle.dark.copyWith(
        statusBarColor: Colors.transparent,
        systemNavigationBarColor: backdrop,
        systemNavigationBarIconBrightness: Brightness.dark,
      ),
      child: screen,
    );
  }

  Widget _hint(Color ink) {
    final touch = switch (defaultTargetPlatform) {
      TargetPlatform.android || TargetPlatform.iOS => true,
      _ => false,
    };
    return Align(
      alignment: Alignment.bottomCenter,
      child: IgnorePointer(
        child: Padding(
          padding: const EdgeInsets.only(bottom: 92),
          child: AnimatedOpacity(
            opacity: _showHint ? 0.8 : 0,
            duration: const Duration(milliseconds: 700),
            curve: Curves.ease,
            child: Text(
              touch
                  ? 'Drag to turn, pinch to zoom'
                  : 'Drag to turn, double-click to zoom',
              style: TextStyle(
                fontSize: 14,
                letterSpacing: 0,
                height: 1.6,
                fontWeight: FontWeight.w500,
                color: ink,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
