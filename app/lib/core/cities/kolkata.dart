import 'dart:math' as math;

import '../affine.dart';
import '../kit/streets.dart';
import '../kit/vehicles.dart';
import '../mesh_builder.dart';
import '../motion.dart';
import '../mover.dart';
import '../outline.dart';
import '../palette.dart';
import '../slab.dart';
import '../time_of_day.dart';
import '../traffic.dart';

const _h = slabHalf;

/// The river's two banks.
const _west = -6.0, _east = 0.2;

/// The avenue's place on z, the cross street's on x, and how wide both are.
const _avenue = -1.6, _street = 2.0, _road = 2.3;

/// Kolkata: trams, yellow taxis and the Hooghly.
abstract final class Kolkata {
  static const colors = CityColors.kolkata;

  /// The slab cut by the river, with its roads and pavements.
  static void ground(MeshBuilder k) {
    const edge = 0.12, kerb = _road / 2;
    k.slab(
      colors,
      base: squareSlab(),
      land: [
        roundCorners(const [
          [-_h, -_h],
          [_west, -_h, 0.02],
          [_west, _h, 0.02],
          [-_h, _h],
        ], 1.1),
        roundCorners(const [
          [_east, -_h, 0.02],
          [_h, -_h],
          [_h, _h],
          [_east, _h, 0.02],
        ], 1.1),
      ],
    );
    for (final (x0, x1) in const [(-_h, _west), (_east, _h)]) {
      k.plate(
        roundedRect(x0 + edge, -_h + edge, x1 - edge, _h - edge, 1),
        0.004,
        Palette.road,
      );
    }
    for (final (x0, x1, radius) in const [
      (-_h + 0.35, _west - 0.2, 0.7),
      (_east + 0.2, _street - kerb, 0.12),
      (_street + kerb, _h - 0.35, 0.6),
    ]) {
      k
        ..block(roundedRect(x0, -_h + 0.35, x1, _avenue - kerb, radius))
        ..block(roundedRect(x0, _avenue + kerb, x1, _h - 0.35, radius));
    }
    k
      ..roadLines(_avenue, _road, -_h + edge, _west - edge, alongX: true)
      ..roadLines(_avenue, _road, _street + kerb + 0.6, _h - edge, alongX: true)
      ..roadLines(
        _street,
        _road,
        -_h + edge,
        _avenue - kerb - 0.6,
        alongX: false,
      )
      ..roadLines(
        _street,
        _road,
        _avenue + kerb + 0.6,
        _h - edge,
        alongX: false,
      )
      ..zebra(_street + kerb + 0.55, _avenue, _road - 0.3, alongX: false)
      ..zebra(_street, _avenue + kerb + 0.55, _road - 0.3, alongX: true)
      ..zebra(_street, _avenue - kerb - 0.55, _road - 0.3, alongX: true);
  }

  static void river(MeshBuilder k) => k.waterBody(
    roundedRect(_west - 0.02, -_h, _east + 0.02, _h, 0.01),
    colors,
  );

  /// The tram, twelve road vehicles and four boats.
  static List<Mover> movers() => [
    Mover((k) => k.tram(), (time) {
      final x = 6.4 + (17 - 6.4) * shuttle(time + 4, 26, 0.12);
      return _placed(x, 0.11, 0.32, scale: 0.8, turn: math.pi / 2);
    }),
    for (final (lane, vehicles) in _traffic)
      for (final (i, draw) in vehicles.indexed)
        Mover.inLane((k) => draw(k, i), lane, i),
    for (final (i, (x, direction, speed, color, start)) in _boats.indexed)
      Mover(
        (k) => color == null ? k.ferry() : k.nouka(color),
        (time) => _placed(
          x,
          (color == null ? -0.74 : -0.72) +
              0.018 * math.sin(time * 0.9 + i * 2),
          ((start + time * speed) % 34 - 17) * direction,
          scale: color == null ? 0.72 : 0.82,
          turn: direction > 0 ? 0 : math.pi,
          roll: 0.022 * math.sin(time * 0.7 + i),
        ),
      ),
  ];

  static const _traffic = [
    (
      Lane(
        alongX: true,
        offset: _avenue - 0.55,
        direction: 1,
        phase: 0,
        junction: _street,
      ),
      [_taxi, _bus, _taxi],
    ),
    (
      Lane(
        alongX: true,
        offset: _avenue + 0.55,
        direction: -1,
        phase: 0.16,
        junction: _street,
      ),
      [_taxi, _car, _taxi],
    ),
    (
      Lane(
        alongX: false,
        offset: _street - 0.55,
        direction: -1,
        phase: 0.5,
        junction: _avenue,
      ),
      [_taxi, _minibus, _taxi],
    ),
    (
      Lane(
        alongX: false,
        offset: _street + 0.55,
        direction: 1,
        phase: 0.66,
        junction: _avenue,
      ),
      [_taxi, _taxi, _car],
    ),
  ];

  /// Place on x, direction, speed, colour (none for the ferry) and where it
  /// starts.
  static const _boats = [
    (-4.7, 1, 0.42, Palette.brick, 0.0),
    (-3.0, -1, 0.5, null, 9.0),
    (-1.3, 1, 0.42, Palette.teal, 20.0),
    (-4.4, 1, 0.42, Palette.wood, 19.0),
  ];

  static void _taxi(MeshBuilder k, int i) => k.ambassador();
  static void _bus(MeshBuilder k, int i) => k.bus();
  static void _minibus(MeshBuilder k, int i) => k.bus(Palette.teal);
  static void _car(MeshBuilder k, int i) => k.car(i);
}

Affine _placed(
  double x,
  double y,
  double z, {
  required double scale,
  double turn = 0,
  double roll = 0,
}) => Affine.place(
  x,
  y,
  z,
  turn: turn,
  roll: roll,
  scaleX: scale,
  scaleY: scale,
  scaleZ: scale,
);
