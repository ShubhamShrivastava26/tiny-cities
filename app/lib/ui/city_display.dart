import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../core/city.dart';
import '../core/city_change.dart';
import '../core/time_of_day.dart';
import '../render/city_view.dart';
import 'city_picker.dart';
import 'city_show.dart';
import 'city_title.dart';

/// The whole picture: the backdrop, the city's name, the city in front of it
/// and the picker. The screen and the speed test both show it.
class CityDisplay extends StatelessWidget {
  const CityDisplay({
    super.key,
    required this.show,
    required this.onTick,
    this.onTap,
    this.touch = true,
    this.children = const [],
  });

  final CityShow show;
  final void Function(Duration elapsed, double dt) onTick;
  final TapIntoCity? onTap;
  final bool touch;

  /// What else is on the screen, in front of the city.
  final List<Widget> children;

  CityChange get _change => show.change;

  /// How clearly the city shows, in the steps a screen can show. Never quite 0,
  /// or the city would not be drawn at all, and the first picture of a new one
  /// takes the longest.
  double get _strength => math.max(1, (_change.opacity * 255).round()) / 255;

  static Color _color(int hex) => Color(0xff000000 | hex);

  @override
  Widget build(BuildContext context) {
    final scene = show.scene;
    final ink = _color(LightSetting.of(City.first.colors, DayTime.day).ink);
    final view = scene == null
        ? null
        : CityView(
            scene: scene,
            motion: show.motion,
            cameraDistance: () => _change.cameraDistance,
            onTick: onTick,
            onTap: onTap,
            touch: touch,
          );
    return Material(
      type: MaterialType.transparency,
      child: Stack(
        fit: StackFit.expand,
        children: [
          _Watch(
            changes: show,
            value: () => (
              _change.shown,
              _change.backdrop,
              _change.title,
              _change.titleOpacity,
            ),
            builder: (context) => _backdrop(ink),
          ),
          if (view != null)
            _Watch(
              changes: show,
              value: () => _strength,
              builder: (context) => Opacity(opacity: _strength, child: view),
            ),
          ...children,
          Align(
            alignment: Alignment.bottomCenter,
            child: Padding(
              padding: EdgeInsets.only(bottom: CityPicker.bottomOf(context)),
              child: _Watch(
                changes: show,
                value: () => (
                  _change.chosen,
                  _change.before,
                  _change.markerShare,
                  _change.labelShare,
                ),
                builder: (context) => CityPicker(
                  change: _change,
                  ink: ink,
                  onChoose: show.choose,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _backdrop(Color ink) {
    final backdrop = _color(_change.backdrop);
    // The phone's own bars take the colour of the backdrop.
    return AnnotatedRegion(
      value: SystemUiOverlayStyle.dark.copyWith(
        statusBarColor: Colors.transparent,
        systemNavigationBarColor: backdrop,
        systemNavigationBarIconBrightness: Brightness.dark,
      ),
      child: ColoredBox(
        color: backdrop,
        child: Align(
          alignment: Alignment.topCenter,
          child: CityTitle(
            name: _change.shown.name,
            tagline: _change.shown.tagline,
            color: _color(_change.title),
            ink: ink,
            opacity: _change.titleOpacity,
          ),
        ),
      ),
    );
  }
}

/// Builds its part of the picture again only when its [value] is a new one.
/// Rebuilding everything for as long as anything moves costs late frames.
class _Watch extends StatefulWidget {
  const _Watch({
    required this.changes,
    required this.value,
    required this.builder,
  });

  final Listenable changes;
  final Object Function() value;
  final WidgetBuilder builder;

  @override
  State<_Watch> createState() => _WatchState();
}

class _WatchState extends State<_Watch> {
  late Object _shown = widget.value();

  @override
  void initState() {
    super.initState();
    widget.changes.addListener(_look);
  }

  @override
  void didUpdateWidget(_Watch old) {
    super.didUpdateWidget(old);
    if (old.changes != widget.changes) {
      old.changes.removeListener(_look);
      widget.changes.addListener(_look);
    }
    _shown = widget.value();
  }

  @override
  void dispose() {
    widget.changes.removeListener(_look);
    super.dispose();
  }

  void _look() {
    final now = widget.value();
    if (now != _shown) setState(() => _shown = now);
  }

  @override
  Widget build(BuildContext context) => widget.builder(context);
}
