import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../bench/bench_screen.dart';
import '../core/city.dart';
import '../core/spot.dart';
import '../core/time_of_day.dart';
import '../render/city_scene.dart';
import 'city_display.dart';
import 'city_picker.dart';
import 'city_show.dart';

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

/// Steps through still moments of the change to the next city instead:
/// `--dart-define=FIXED_CHANGE=true`.
const _fixedChange = bool.fromEnvironment('FIXED_CHANGE');

/// Seconds since the next city was chosen.
const _moments = [
  0.0, 0.1, 0.2, 0.3, 0.4, 0.5, 0.7, 0.8, 1.0, 1.2, 1.5, 1.8, 2.4, 4.0, //
];
const _isFixed = _fixedViews || _fixedChange;

/// The moment the traffic stands still at in a fixed view.
const _viewTime = 12.0;

/// The one screen: a city on its slab, with its name behind it.
class CityScreen extends StatefulWidget {
  const CityScreen({super.key});

  @override
  State<CityScreen> createState() => _CityScreenState();
}

class _CityScreenState extends State<CityScreen> {
  late final CityShow _show = CityShow(null, onFailed: _fail);
  Object? _error;
  bool _showHint = true;

  int _view = 0;
  double _viewed = _viewSeconds;

  /// How long the first city has to itself before the others are prepared:
  /// until it has finished growing and turning.
  static const _calmAfter = 4.0;
  bool _preparing = false;

  @override
  void initState() {
    super.initState();
    CityScene.load(City.first).then(
      (scene) =>
          mounted ? setState(() => _show.scene = scene) : scene.dispose(),
      onError: _fail,
    );
  }

  @override
  void dispose() {
    _show.dispose();
    super.dispose();
  }

  void _fail(Object error, StackTrace stack) {
    debugPrint('Could not load the city: $error\n$stack');
    if (mounted) setState(() => _error = error);
  }

  void _onTick(Duration elapsed, double dt) {
    if (_isFixed) return _hold(dt);
    // After a pause the city carries on where it was.
    _show.advance(dt.clamp(0.0, 0.06));
    if (!_preparing && _show.time > _calmAfter) {
      _preparing = true;
      if (!kIsWeb) _prepareAll();
    }
    if (_showHint && _show.motion.discovered) setState(() => _showHint = false);
  }

  /// If one fails here, choosing it tries again.
  void _prepareAll() => _show.scene!
      .prepareAll(City.all)
      .catchError((Object error) => debugPrint('Not prepared: $error'));

  void _hold(double dt) {
    _viewed += dt;
    if (_viewed > _viewSeconds &&
        (_fixedViews || City.all.every(_show.scene!.isReady))) {
      _viewed = 0;
      debugPrint('TINY_CITIES_VIEW $_view');
      _fixedChange ? _holdMoment(_moments[_view]) : _holdView(_views[_view]);
      _view = (_view + 1) % (_fixedChange ? _moments : _views).length;
    } else if (!_preparing) {
      _preparing = true;
      _prepareAll();
    }
  }

  /// Opens the first city and lets it come to rest.
  void _rest() {
    _show.restart();
    while (_show.time < _viewTime) {
      _show.advance(1 / 60);
    }
  }

  void _holdView((int, double, double) view) {
    final (quarters, zoom, shift) = view;
    _rest();
    final motion = _show.motion..holdView(quarters, zoom: zoom, shift: shift);
    _show.scene!.update(time: _viewTime, yaw: motion.yaw);
    setState(() {});
  }

  void _holdMoment(double since) {
    _rest();
    _show.choose(City.all[(City.all.indexOf(City.first) + 1) % 4]);
    for (var i = 0; i < (since * 60).round(); i++) {
      _show.advance(1 / 60);
    }
    setState(() {});
  }

  void _onTap((double, double, double) from, (double, double, double) towards) {
    final spot = Spot.firstHit(_show.change.shown.spots, from, towards);
    if (spot != null) _show.scene!.bounce(spot, _show.time);
  }

  void _openSpeedTest() =>
      Navigator.of(context)
          .push(MaterialPageRoute<void>(builder: (_) => const BenchScreen()));

  @override
  Widget build(BuildContext context) {
    final ready = _show.scene != null;
    final ink = Color(
      0xff000000 | LightSetting.of(City.first.colors, DayTime.day).ink,
    );
    return CityDisplay(
      show: _show,
      onTick: _onTick,
      onTap: _onTap,
      touch: !_isFixed,
      children: [
        if (_error != null)
          Center(
            child: Text(
              'This city could not be drawn on this device.',
              style: TextStyle(color: ink),
            ),
          ),
        if (ready && !_isFixed) _hint(ink),
        // Never part of the released app.
        if (!kReleaseMode && !_isFixed)
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: _openSpeedTest,
              child: const Text('Speed test'),
            ),
          ),
      ],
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
          padding: EdgeInsets.only(
            // As far above the picker as in the concept.
            bottom: CityPicker.bottomOf(context) + CityPicker.height + 14,
          ),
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
