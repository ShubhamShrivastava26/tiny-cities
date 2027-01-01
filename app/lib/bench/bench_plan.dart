import '../render/city_scene.dart';

/// One step of the speed test.
class BenchStep {
  const BenchStep(
    this.name, {
    required this.seconds,
    this.turning = true,
    this.measured = true,
    this.changing = false,
    this.options = const RenderOptions(),
  });

  final String name;
  final int seconds;
  final bool turning;
  final bool measured;

  /// Whether to go from city to city all the time.
  final bool changing;
  final RenderOptions options;
}

/// Seconds from one city to the next while they are changing: long enough for
/// each to finish growing.
const changeEvery = 4.0;

/// The first city while the others are prepared, standing still and turning,
/// then turning again once the phone has been busy for five minutes, and last
/// the way from city to city.
const benchPlan = [
  BenchStep('Preparing the others', seconds: 20, turning: false),
  BenchStep('Warm-up', seconds: 10, measured: false),
  BenchStep('Still', seconds: 60, turning: false),
  BenchStep('Turning', seconds: 60),
  BenchStep('Keeping warm', seconds: 150, measured: false),
  BenchStep('Turning, after 5 minutes', seconds: 60),
  BenchStep('Changing city', seconds: 60, turning: false, changing: true),
];

/// Only the way from city to city, over and over, to see whether the memory
/// in use grows.
const changePlan = [
  BenchStep('Preparing the others', seconds: 20, turning: false),
  BenchStep('Changing city', seconds: 60, turning: false, changing: true),
  BenchStep('Changing city', seconds: 60, turning: false, changing: true),
  BenchStep('Changing city', seconds: 60, turning: false, changing: true),
];

/// Smaller shadow maps and simpler edges, one after the other.
const comparePlan = [
  BenchStep('Warm-up', seconds: 6, measured: false),
  BenchStep('As it is', seconds: 10),
  BenchStep(
    'Shadow map 1024',
    seconds: 10,
    options: RenderOptions(shadowSize: 1024),
  ),
  BenchStep(
    'Simpler edges',
    seconds: 10,
    options: RenderOptions(fineEdges: false),
  ),
  BenchStep('No shadows', seconds: 10, options: RenderOptions(shadows: false)),
  BenchStep('75% resolution', seconds: 10, options: RenderOptions(scale: 0.75)),
];

/// The test passes when both turning runs hold a steady 60.
const decidingRuns = ['Turning', 'Turning, after 5 minutes'];
