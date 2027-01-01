import 'dart:math' as math;

import 'city.dart';
import 'glide.dart';
import 'motion.dart';
import 'time_of_day.dart';

/// Takes the screen from one city to the next, as the concept does it.
///
/// The old buildings sink, then the picture and the title fade. While nothing
/// shows, the new city takes its place, and it grows as everything fades back
/// in. Until then, further choices are ignored.
class CityChange {
  /// Begins with [first] about to open.
  CityChange(City first)
    : _shown = first,
      _chosen = first,
      _before = first,
      _colors = Glide(_colorsOf(first), seconds: 0.9);

  /// Seconds from the choice until the fade, and until the new city opens.
  static const fadesAfter = 0.26, opensAfter = 0.66;

  /// By then the last tree of any city stands at its full height.
  static const grownAfter = 3.0;

  /// How fast the buildings sink, against growing at 1.
  static const _sinking = -3.4;

  /// By then every building is close to its full height.
  static const _mostlyGrown = 2.1;

  /// How much further away the camera is while nothing shows.
  static const _pullBack = 0.07;

  City _shown, _chosen, _before;
  double _sinceChoice = opensAfter;
  bool _busy = true;

  double _age = 0, _growth = 1;
  final Spring _picture = Spring(0);
  double _pictureTarget = 0;
  final Glide _title = Glide(const [1], seconds: 0.35);
  final Glide _colors;

  /// The city in the picture and the title.
  City get shown => _shown;

  /// The city marked in the picker, ahead of [shown] while the old one leaves.
  City get chosen => _chosen;

  /// The city marked before [chosen].
  City get before => _before;

  /// Whether a choice would be ignored.
  bool get busy => _busy;

  /// Whether the old city has gone and the new one may take its place.
  bool get empty => _busy && _sinceChoice >= opensAfter;

  /// Seconds since the city began to grow. Runs backwards while it sinks.
  double get grown => math.max(0, _age);

  /// How clearly the city shows, from 0 to 1.
  double get opacity => _picture.value.clamp(0, 1);

  double get titleOpacity => _title.values.first;

  /// How much further away than usual the camera is.
  double get cameraDistance => 1 + _pullBack * (1 - opacity);

  /// The marker's way from [before] to [chosen], from 0 to 1.
  double get markerShare => Pace.slide.at(_sinceChoice / 0.6);

  /// How far the labels of [before] and [chosen] have traded colours.
  double get labelShare => Pace.ease.at(_sinceChoice / 0.4);

  int get backdrop => _hex(_colors.values, 0);
  int get title => _hex(_colors.values, 3);

  /// Whether anything but the city itself is still moving.
  bool get moving =>
      _busy ||
      _title.moving ||
      _colors.moving ||
      _sinceChoice < opensAfter ||
      (_picture.value - _pictureTarget).abs() > 1e-4;

  /// Starts the change to [city]. Returns false if there is nothing to do, or
  /// one is still under way.
  bool choose(City city) {
    if (_busy || city == _shown) return false;
    _busy = true;
    _before = _chosen;
    _chosen = city;
    _sinceChoice = 0;
    _growth = _sinking;
    _age = math.min(_age, _mostlyGrown);
    return true;
  }

  /// Moves on by [dt] seconds. Returns true when [shown] has just become a new
  /// city, which waits until that is [ready].
  bool step(double dt, {bool ready = true}) {
    final fading = _sinceChoice >= fadesAfter;
    _sinceChoice += dt;
    _title.step(dt);
    _colors.step(dt);
    if (_busy && !fading && _sinceChoice >= fadesAfter) {
      _pictureTarget = 0;
      _title.to(const [0]);
    }
    final opens = empty && ready;
    if (opens) _takeOver();
    _picture.step(_pictureTarget, _pictureTarget > 0 ? 6 : 13, dt);
    _age += dt * _growth;
    if (opens) {
      // The new city is drawn once unseen before it fades in.
      _busy = false;
      _pictureTarget = 1;
      if (titleOpacity < 1) _title.to(const [1]);
    }
    return opens;
  }

  void _takeOver() {
    if (_shown != _chosen) {
      _shown = _chosen;
      _colors.to(_colorsOf(_shown));
    }
    _age = 0;
    _growth = 1;
    _picture.value = 0;
  }

  static List<double> _colorsOf(City city) {
    final light = LightSetting.of(city.colors, DayTime.day);
    return [
      for (final hex in [light.backdrop, light.title])
        for (final shift in const [16, 8, 0]) ((hex >> shift) & 0xff) * 1.0,
    ];
  }

  static int _hex(List<double> values, int first) =>
      values[first].round() << 16 |
      values[first + 1].round() << 8 |
      values[first + 2].round();
}
