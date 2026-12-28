import 'dart:math' as math;

import 'palette.dart';

/// A glowing panel in the room around the city, facing its centre.
class LightPanel {
  const LightPanel(this.position, this.width, this.height, this.brightness);

  final List<double> position;
  final double width, height, brightness;
}

/// The room that lights the city from all sides: a soft gradient from ceiling
/// to floor with a few bright panels. It stands still while the city turns.
class StudioRoom {
  StudioRoom({
    required int top,
    required int horizon,
    required int low,
    required this.panels,
    int panelColor = 0xffffff,
  }) : _top = linearRgb(top),
       _horizon = linearRgb(horizon),
       _low = linearRgb(low),
       _panelColor = linearRgb(panelColor);

  /// Daylight for a city with this backdrop and slab colour.
  StudioRoom.day({required int backdrop, required int slabTop})
    : this(
        top: 0xffffff,
        horizon: backdrop,
        low: slabTop,
        panels: const [
          LightPanel([-12, 9, 6], 9, 9, 3.2),
          LightPanel([12, 6, 9], 5, 12, 1.6),
        ],
      );

  final List<double> _top, _horizon, _low, _panelColor;

  /// Linear RGB from the ceiling, the middle and the floor.
  List<double> get top => _top;
  List<double> get horizon => _horizon;
  List<double> get low => _low;
  List<double> get panelColor => _panelColor;
  final List<LightPanel> panels;

  /// The light arriving from direction ([x], [y], [z]), which has length 1.
  List<double> radiance(double x, double y, double z) {
    for (final panel in panels) {
      if (_hits(panel, x, y, z)) {
        return [for (final c in _panelColor) c * panel.brightness];
      }
    }
    final end = y > 0 ? _top : _low;
    final t = math.pow(y.abs(), y > 0 ? 0.55 : 0.4);
    return [
      for (var i = 0; i < 3; i++) _horizon[i] + (end[i] - _horizon[i]) * t,
    ];
  }

  static bool _hits(LightPanel panel, double x, double y, double z) {
    final [px, py, pz] = panel.position;
    final away = math.sqrt(px * px + py * py + pz * pz);
    final facing = (x * px + y * py + z * pz) / away;
    if (facing <= 0) return false;
    final t = away / facing;
    // The panel's own axes: level across, and up at right angles to it.
    final level = math.sqrt(px * px + pz * pz);
    final (ax, az) = (-pz / level, px / level);
    final across = t * (x * ax + z * az);
    final up =
        t * (-x * px * py + y * level * level - z * pz * py) / (away * level);
    return across.abs() <= panel.width / 2 && up.abs() <= panel.height / 2;
  }
}

/// Everything that lights a surface except the sun, boiled down to nine
/// colours. Weighting them by the direction a surface faces gives its light,
/// so the shader needs no reflection textures.
class AmbientLight {
  const AmbientLight(this.terms);

  /// Combines the [room] with a sky light that fades from [sky] above to
  /// [ground] below.
  factory AmbientLight.from(
    StudioRoom room, {
    required double roomStrength,
    required int sky,
    required int ground,
    required double skyStrength,
    int samples = 20000,
  }) {
    final terms = [
      for (var i = 0; i < 9; i++) [0.0, 0.0, 0.0],
    ];
    final golden = math.pi * (3 - math.sqrt(5));
    for (var i = 0; i < samples; i++) {
      final y = 1 - (2 * i + 1) / samples;
      final r = math.sqrt(1 - y * y);
      final x = math.cos(golden * i) * r, z = math.sin(golden * i) * r;
      final light = room.radiance(x, y, z);
      final basis = weights(x, y, z);
      for (var t = 0; t < 9; t++) {
        for (var c = 0; c < 3; c++) {
          terms[t][c] +=
              basis[t] * _spread[t] * light[c] * roomStrength / samples;
        }
      }
    }
    final above = linearRgb(sky), below = linearRgb(ground);
    for (var c = 0; c < 3; c++) {
      terms[0][c] += (above[c] + below[c]) / 2 * skyStrength / math.pi;
      terms[2][c] += (above[c] - below[c]) / 2 * skyStrength / math.pi;
    }
    return AmbientLight(terms);
  }

  /// Nine linear RGB colours, in the order of [weights].
  final List<List<double>> terms;

  /// How far a matte surface spreads each kind of variation, folded together
  /// with the scale of the matching weight.
  static const _spread = [
    1.0, 2.0, 2.0, 2.0, 3.75, 3.75, 3.75, 0.3125, 0.9375, //
  ];

  /// The shader uses the same nine weights.
  static List<double> weights(double x, double y, double z) => [
    1, x, y, z, x * y, y * z, z * x, 3 * y * y - 1, x * x - z * z, //
  ];

  /// Light on a white matte surface facing ([x], [y], [z]).
  List<double> facing(double x, double y, double z) {
    final w = weights(x, y, z);
    return [
      for (var c = 0; c < 3; c++)
        [for (var t = 0; t < 9; t++) terms[t][c] * w[t]]
            .reduce((a, b) => a + b),
    ];
  }
}
