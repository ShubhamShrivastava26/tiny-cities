import 'package:flutter_scene/scene.dart' show DirectionalShadowFilter;

import '../render/test_scene.dart';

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

/// Warm up, four measured minutes, then the turning run again once the phone
/// has been busy for five minutes.
const benchPlan = [
  BenchStep('Warm-up', seconds: 30, measured: false),
  BenchStep('Still', seconds: 60, turning: false),
  BenchStep('Turning', seconds: 60),
  BenchStep(
    'Turning, no shadows',
    seconds: 60,
    options: RenderOptions(shadows: false),
  ),
  BenchStep(
    'Turning, 75% resolution',
    seconds: 60,
    options: RenderOptions(scale: 0.75),
  ),
  BenchStep('Keeping warm', seconds: 30, measured: false),
  BenchStep('Turning, after 5 minutes', seconds: 60),
];

/// Changes one thing at a time to show what each part of the picture costs.
const comparePlan = [
  BenchStep('Warm-up', seconds: 8, measured: false),
  BenchStep('Light material', seconds: 8),
  BenchStep(
    'One frame at a time',
    seconds: 8,
    options: RenderOptions(framesAhead: 1),
  ),
  BenchStep(
    'Renderer material, as first tested',
    seconds: 8,
    options: RenderOptions(
      look: Look.standard,
      floor: ShadowFloor.wholeScreen,
      shadowSize: 2048,
      shadowFilter: DirectionalShadowFilter.bilinearPcf,
    ),
  ),
  BenchStep(
    'No floor',
    seconds: 8,
    options: RenderOptions(floor: ShadowFloor.none),
  ),
  BenchStep(
    'Larger shadow map',
    seconds: 8,
    options: RenderOptions(shadowSize: 1536),
  ),
  BenchStep(
    'Every house on its own',
    seconds: 8,
    options: RenderOptions(merged: false),
  ),
  BenchStep('Half the houses', seconds: 8, options: RenderOptions(houses: 0.5)),
  BenchStep(
    'No edge smoothing',
    seconds: 8,
    options: RenderOptions(smoothEdges: false),
  ),
  BenchStep('85% resolution', seconds: 8, options: RenderOptions(scale: 0.85)),
  BenchStep('75% resolution', seconds: 8, options: RenderOptions(scale: 0.75)),
  BenchStep(
    'No shadows or floor',
    seconds: 8,
    options: RenderOptions(shadows: false, floor: ShadowFloor.none),
  ),
  BenchStep('Half resolution', seconds: 8, options: RenderOptions(scale: 0.5)),
];

/// The milestone passes when both plain turning runs hold a steady 60.
const decidingRuns = ['Turning', 'Turning, after 5 minutes'];
