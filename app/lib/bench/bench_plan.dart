import '../render/city_scene.dart';

/// One step of the speed test.
class BenchStep {
  const BenchStep(
    this.name, {
    required this.seconds,
    this.turning = true,
    this.measured = true,
    this.options = const RenderOptions(),
  });

  final String name;
  final int seconds;
  final bool turning;
  final bool measured;
  final RenderOptions options;
}

/// Warm up, measure standing still and turning, then turn again once the phone
/// has been busy for five minutes.
const benchPlan = [
  BenchStep('Warm-up', seconds: 30, measured: false),
  BenchStep('Still', seconds: 60, turning: false),
  BenchStep('Turning', seconds: 60),
  BenchStep('Keeping warm', seconds: 150, measured: false),
  BenchStep('Turning, after 5 minutes', seconds: 60),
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
