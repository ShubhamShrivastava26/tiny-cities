import 'dart:math' as math;

/// The value below which [fraction] of [values] fall.
double percentile(List<double> values, double fraction) {
  if (values.isEmpty) return 0;
  final sorted = [...values]..sort();
  return sorted[((sorted.length - 1) * fraction).round()];
}

/// Collects one run of the speed test.
///
/// When the GPU falls behind, the renderer shows its previous image again and
/// the app keeps ticking on time, so counting ticks would hide a slow phone.
/// Only ticks that drew a new image count here.
class FrameRecorder {
  final List<double> _gaps = [];
  final List<double> builds = [];
  final List<double> rasters = [];
  double? _pendingTick;
  double? _lastNew;
  double? _firstNew;
  int? _repeats;
  int repeated = 0;

  /// Call at the start of every tick with its time in milliseconds and the
  /// renderer's running count of repeated images.
  void tick(double timeMs, int repeatCount) {
    final previous = _pendingTick;
    if (previous != null) {
      final repeatsSince = repeatCount - _repeats!;
      if (repeatsSince > 0) {
        repeated++;
      } else {
        final last = _lastNew;
        if (last != null) _gaps.add(previous - last);
        _firstNew ??= previous;
        _lastNew = previous;
      }
    }
    _pendingTick = timeMs;
    _repeats = repeatCount;
  }

  void timing(double buildMs, double rasterMs) {
    builds.add(buildMs);
    rasters.add(rasterMs);
  }

  RunResult finish(String name, {Map<String, Object?> details = const {}}) {
    final span = (_lastNew ?? 0) - (_firstNew ?? 0);
    return RunResult(
      name: name,
      framesPerSecond: span > 0 ? _gaps.length * 1000 / span : 0,
      gapMedian: percentile(_gaps, 0.5),
      gap95: percentile(_gaps, 0.95),
      gap99: percentile(_gaps, 0.99),
      longestGapSeen: _gaps.fold(0, math.max),
      lateFrames: _gaps.where((gap) => gap > RunResult.longestGap).length,
      buildMedian: percentile(builds, 0.5),
      build95: percentile(builds, 0.95),
      rasterMedian: percentile(rasters, 0.5),
      raster95: percentile(rasters, 0.95),
      newFrames: _gaps.length,
      repeatedFrames: repeated,
      details: details,
    );
  }
}

class RunResult {
  const RunResult({
    required this.name,
    required this.framesPerSecond,
    required this.gapMedian,
    required this.gap95,
    required this.gap99,
    required this.longestGapSeen,
    required this.lateFrames,
    required this.buildMedian,
    required this.build95,
    required this.rasterMedian,
    required this.raster95,
    required this.newFrames,
    required this.repeatedFrames,
    this.details = const {},
  });

  /// One 60 Hz frame plus a millisecond of timer noise.
  static const longestGap = 1000 / 60 + 1;

  final String name;
  final double framesPerSecond;
  final double gapMedian, gap95, gap99;

  /// The worst pause, and how many gaps ran over one frame. The 99% figure
  /// hides a few long pauses.
  final double longestGapSeen;
  final int lateFrames;
  final double buildMedian, build95;
  final double rasterMedian, raster95;
  final int newFrames, repeatedFrames;
  final Map<String, Object?> details;

  bool get steady60 =>
      newFrames > 0 && framesPerSecond >= 59 && gap99 <= longestGap;

  Map<String, Object?> toJson() {
    double round(double v) => (v * 100).roundToDouble() / 100;
    return {
      'run': name,
      'steady60': steady60,
      'fps': round(framesPerSecond),
      'gapMs': [round(gapMedian), round(gap95), round(gap99)],
      'buildMs': [round(buildMedian), round(build95)],
      'rasterMs': [round(rasterMedian), round(raster95)],
      'longestGapMs': round(longestGapSeen),
      'lateFrames': lateFrames,
      'newFrames': newFrames,
      'repeatedFrames': repeatedFrames,
      ...details,
    };
  }
}
