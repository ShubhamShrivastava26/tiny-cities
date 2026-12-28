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
    'Turning, full look',
    seconds: 60,
    options: RenderOptions(fullLook: true),
  ),
  BenchStep('Keeping warm', seconds: 30, measured: false),
  BenchStep('Turning, after 5 minutes', seconds: 60),
];

/// Changes one thing at a time to show what each part of the picture costs.
const comparePlan = [
  BenchStep('Warm-up', seconds: 8, measured: false),
  BenchStep('As tested', seconds: 8, options: RenderOptions()),
  BenchStep(
    'Floor around the slab only',
    seconds: 8,
    options: RenderOptions(floor: ShadowFloor.aroundSlab),
  ),
  BenchStep(
    'No floor',
    seconds: 8,
    options: RenderOptions(floor: ShadowFloor.none),
  ),
  BenchStep(
    'Smaller shadow map',
    seconds: 8,
    options: RenderOptions(shadowSize: 1024),
  ),
  BenchStep(
    'Fixed shadow filter',
    seconds: 8,
    options: RenderOptions(shadowFilter: DirectionalShadowFilter.fixedPcf),
  ),
  BenchStep(
    'Variance shadow filter',
    seconds: 8,
    options: RenderOptions(shadowFilter: DirectionalShadowFilter.vsm),
  ),
  BenchStep('Half the houses', seconds: 8, options: RenderOptions(houses: 0.5)),
  BenchStep(
    'No edge smoothing',
    seconds: 8,
    options: RenderOptions(smoothEdges: false),
  ),
  BenchStep('75% resolution', seconds: 8, options: RenderOptions(scale: 0.75)),
  BenchStep(
    'Small floor, 75% resolution',
    seconds: 8,
    options: RenderOptions(floor: ShadowFloor.aroundSlab, scale: 0.75),
  ),
  BenchStep(
    'No shadows or floor',
    seconds: 8,
    options: RenderOptions(shadows: false, floor: ShadowFloor.none),
  ),
  BenchStep(
    'No shadows or floor, 75% resolution',
    seconds: 8,
    options: RenderOptions(
      shadows: false,
      floor: ShadowFloor.none,
      scale: 0.75,
    ),
  ),
];

/// The milestone passes when both plain turning runs hold a steady 60.
const decidingRuns = ['Turning', 'Turning, after 5 minutes'];
