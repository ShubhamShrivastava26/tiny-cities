import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';
import 'package:material_ui/material_ui.dart';

import '../core/city.dart';
import '../core/frame_stats.dart';
import '../render/city_scene.dart';
import '../ui/city_display.dart';
import '../ui/city_show.dart';
import 'bench_plan.dart';

/// Starts the speed test on launch, so it can be run without touching the
/// phone: `--dart-define=AUTO_BENCH=true`.
const _autoStart = bool.fromEnvironment('AUTO_BENCH');

/// Shortens every step, to check the test itself.
const _quick = bool.fromEnvironment('QUICK_BENCH');

/// Compares a few settings instead of running the full test.
const _compare = bool.fromEnvironment('COMPARE_BENCH');

/// Only goes from city to city.
const _changing = bool.fromEnvironment('CHANGE_BENCH');
const _plan = _compare
    ? comparePlan
    : _changing
    ? changePlan
    : benchPlan;

class BenchScreen extends StatefulWidget {
  const BenchScreen({super.key});

  /// Whether the test should run by itself as soon as the app opens.
  static const startsAlone = _autoStart;

  @override
  State<BenchScreen> createState() => _BenchScreenState();
}

class _BenchScreenState extends State<BenchScreen> {
  /// Until a city that was changed to has finished growing.
  static const _settleSeconds = 4.0;

  final CityShow _show = CityShow(null);
  double _sinceChange = 0;

  /// When each late frame of this step came, in seconds since the last change
  /// or since the step began.
  final List<double> _lateAt = [];
  double _lastTick = 0;
  Object? _error;

  RenderOptions _options = const RenderOptions();
  int? _step;
  double _stepTime = 0;
  FrameRecorder? _recorder;
  final List<RunResult> _results = [];
  bool _done = false;

  @override
  void initState() {
    super.initState();
    SchedulerBinding.instance.addTimingsCallback(_onTimings);
    CityScene.load(City.first).then(
      (scene) {
        if (!mounted) return scene.dispose();
        setState(() => _show.scene = scene);
        scene.prepareAll(City.all).ignore();
        if (_autoStart) _startBench();
      },
      onError: (Object error, StackTrace stack) {
        debugPrint('Could not load the scene: $error\n$stack');
        if (mounted) setState(() => _error = error);
      },
    );
  }

  @override
  void dispose() {
    SchedulerBinding.instance.removeTimingsCallback(_onTimings);
    _show.dispose();
    super.dispose();
  }

  void _onTimings(List<FrameTiming> timings) {
    for (final t in timings) {
      _recorder?.timing(
        t.buildDuration.inMicroseconds / 1000,
        t.rasterDuration.inMicroseconds / 1000,
      );
    }
  }

  void _startBench() {
    setState(() {
      _results.clear();
      _done = false;
      _enterStep(0);
    });
  }

  void _enterStep(int index) {
    _sinceChange = 0;
    _step = index;
    _stepTime = 0;
    _lateAt.clear();
    _recorder = null;
    _setOptions(_plan[index].options);
  }

  void _stopBench() {
    setState(() {
      _step = null;
      _recorder = null;
      _show.motion.rest();
      _setOptions(const RenderOptions());
    });
  }

  void _setOptions(RenderOptions options) {
    _options = options;
    _show.scene?.apply(options);
  }

  void _onTick(Duration elapsed, double dt) {
    final now = elapsed.inMicroseconds / 1000;
    final late = now - _lastTick > RunResult.longestGap;
    _lastTick = now;
    final index = _step;
    final step = index == null ? null : _plan[index];
    if (step != null) {
      _stepTime += dt;
      // Skip the first moments of a step, while new shaders load.
      if (step.measured && _stepTime > _settleSeconds) {
        (_recorder ??= FrameRecorder()).tick(now, _show.scene!.repeatedImages);
        if (late) _lateAt.add(step.changing ? _sinceChange : _stepTime);
      }
    }
    if (step != null && step.changing) {
      _sinceChange += dt;
      if (_sinceChange > changeEvery) {
        _sinceChange = 0;
        final next = City.all.indexOf(_show.change.chosen) + 1;
        _show.choose(City.all[next % City.all.length]);
      }
    }
    _show.advance(
      dt.clamp(0, 0.06),
      spin: (step?.turning ?? false) ? 0.5 : null,
    );
    // Last, so that nothing above still acts on the finished step.
    if (step != null) {
      final seconds = _quick ? 5 : step.seconds;
      if (_stepTime >= seconds + _settleSeconds) _finishStep(step);
    }
  }

  void _finishStep(BenchStep step) {
    final recorder = _recorder;
    if (recorder != null) {
      final result = recorder.finish(
        '${_show.change.shown.name}: ${step.name}',
        details: {
          ..._show.scene!.describe(),
          'lateAt': [for (final at in _lateAt) at.toStringAsFixed(2)],
        },
      );
      _results.add(result);
      debugPrint('TINY_CITIES_RUN ${jsonEncode(result.toJson())}');
    }
    final next = _step! + 1;
    if (next < _plan.length) {
      // The step label changes on the next build.
      setState(() => _enterStep(next));
      return;
    }
    debugPrint('TINY_CITIES_DONE $_heading');
    _stopBench();
    setState(() => _done = true);
  }

  String get _heading {
    if (_compare) return 'Settings compared';
    return _passed ? 'Passed: steady 60' : 'Did not hold 60';
  }

  bool get _passed => _results
      .where((r) => decidingRuns.any(r.name.endsWith))
      .every((r) => r.steady60);

  @override
  Widget build(BuildContext context) {
    if (_show.scene == null) {
      return Scaffold(
        backgroundColor: Color(0xff000000 | City.first.colors.backdrop),
        body: Center(
          child: Text(
            _error == null ? 'Building…' : 'Could not start: $_error',
          ),
        ),
      );
    }
    return CityDisplay(
      show: _show,
      onTick: _onTick,
      touch: _step == null,
      children: [
        SafeArea(child: _controls()),
        if (_done) SafeArea(child: _report()),
      ],
    );
  }

  Widget _controls() {
    final step = _step;
    return Align(
      alignment: Alignment.bottomCenter,
      child: Padding(
        // Above the picker.
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 90),
        child: step != null
            ? Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '${step + 1} of ${_plan.length}: '
                    '${_plan[step].name}',
                  ),
                  TextButton(onPressed: _stopBench, child: const Text('Stop')),
                ],
              )
            : Wrap(
                alignment: WrapAlignment.center,
                spacing: 8,
                children: [
                  FilterChip(
                    label: const Text('Shadows'),
                    selected: _options.shadows,
                    onSelected: (on) =>
                        setState(() => _setOptions(RenderOptions(shadows: on))),
                  ),
                  FilledButton(
                    onPressed: _startBench,
                    child: const Text('Run speed test'),
                  ),
                ],
              ),
      ),
    );
  }

  Widget _report() {
    return Align(
      alignment: Alignment.topCenter,
      child: Card(
        margin: const EdgeInsets.all(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(_heading, style: Theme.of(context).textTheme.titleMedium),
              if (!kProfileMode && !kReleaseMode)
                const Text('Debug build: these numbers mean nothing.'),
              for (final r in _results)
                Text(
                  '${r.name}: ${r.framesPerSecond.toStringAsFixed(1)} fps, '
                  '99% within ${r.gap99.toStringAsFixed(1)} ms',
                ),
              TextButton(
                onPressed: () => setState(() => _done = false),
                child: const Text('Close'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
