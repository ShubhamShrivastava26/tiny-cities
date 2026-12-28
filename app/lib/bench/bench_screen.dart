import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';
import 'package:material_ui/material_ui.dart';

import '../core/city.dart';
import '../core/frame_stats.dart';
import '../core/motion.dart';
import '../core/palette.dart';
import '../render/city_scene.dart';
import '../render/city_view.dart';
import 'bench_plan.dart';

/// Starts the speed test on launch, so it can be run without touching the
/// phone: `--dart-define=AUTO_BENCH=true`.
const _autoStart = bool.fromEnvironment('AUTO_BENCH');

/// Shortens every step, to check the test itself.
const _quick = bool.fromEnvironment('QUICK_BENCH');

/// Compares a few settings instead of running the full test.
const _compare = bool.fromEnvironment('COMPARE_BENCH');
const _plan = _compare ? comparePlan : benchPlan;

class BenchScreen extends StatefulWidget {
  const BenchScreen({super.key});

  /// Whether the test should run by itself as soon as the app opens.
  static const startsAlone = _autoStart;

  @override
  State<BenchScreen> createState() => _BenchScreenState();
}

class _BenchScreenState extends State<BenchScreen> {
  static const _settleSeconds = 2.0;

  final TurnMotion _motion = TurnMotion();
  CityScene? _scene;
  Object? _error;
  double _time = 0;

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
    CityScene.load(City.speed).then(
      (scene) {
        if (!mounted) return scene.dispose();
        setState(() => _scene = scene);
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
    _scene?.dispose();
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
    _step = index;
    _stepTime = 0;
    _recorder = null;
    _setOptions(_plan[index].options);
  }

  void _stopBench() {
    setState(() {
      _step = null;
      _recorder = null;
      _motion.release(stopped: true);
      _setOptions(const RenderOptions());
    });
  }

  void _setOptions(RenderOptions options) {
    _options = options;
    _scene?.apply(options);
  }

  void _onTick(Duration elapsed, double dt) {
    final scene = _scene!;
    _time += dt;
    final index = _step;
    final step = index == null ? null : _plan[index];
    if (step != null) {
      _stepTime += dt;
      // Skip the first moments of a step, while new shaders load.
      if (step.measured && _stepTime > _settleSeconds) {
        (_recorder ??= FrameRecorder()).tick(
          elapsed.inMicroseconds / 1000,
          scene.repeatedImages,
        );
      }
    }
    if (step?.turning ?? false) {
      _motion.spin(0.5, dt);
    } else {
      _motion.step(dt.clamp(0, 0.06));
    }
    scene.update(time: _time, yaw: _motion.yaw);
    // Last, so that nothing above still acts on the finished step.
    if (step != null) {
      final seconds = _quick ? 5 : step.seconds;
      if (_stepTime >= seconds + _settleSeconds) _finishStep(step);
    }
  }

  void _finishStep(BenchStep step) {
    final recorder = _recorder;
    if (recorder != null) {
      final result = recorder.finish(step.name, details: _scene!.describe());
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
      .where((r) => decidingRuns.contains(r.name))
      .every((r) => r.steady60);

  @override
  Widget build(BuildContext context) {
    final scene = _scene;
    return Scaffold(
      backgroundColor: const Color(0xff000000 | Palette.backdrop),
      body: Stack(
        fit: StackFit.expand,
        children: [
          if (scene != null)
            CityView(
              scene: scene,
              motion: _motion,
              onTick: _onTick,
              touch: _step == null,
            )
          else
            Center(
              child: Text(
                _error == null ? 'Building…' : 'Could not start: $_error',
              ),
            ),
          if (scene != null) SafeArea(child: _controls()),
          if (_done) SafeArea(child: _report()),
        ],
      ),
    );
  }

  Widget _controls() {
    final step = _step;
    return Align(
      alignment: Alignment.bottomCenter,
      child: Padding(
        padding: const EdgeInsets.all(16),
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
