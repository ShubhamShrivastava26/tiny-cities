import 'dart:math' as math;
import 'dart:ui' show ImageFilter, lerpDouble;

import 'package:material_ui/material_ui.dart';

import '../core/city.dart';
import '../core/city_change.dart';

/// The row of city names at the bottom, with a marker behind the chosen one.
class CityPicker extends StatelessWidget {
  const CityPicker({
    super.key,
    required this.change,
    required this.ink,
    required this.onChoose,
  });

  /// Says which city is marked, and how far the marker has slid.
  final CityChange change;
  final Color ink;
  final ValueChanged<City> onChoose;

  static const height = 52.0;
  static const _card = Color(0xa8ffffff), _chosenLabel = Color(0xffffffff);

  /// The gap round the marker.
  static const _edge = 4.0;

  /// Space from the bottom of the screen, clear of the phone's own bar.
  static double bottomOf(BuildContext context) =>
      math.max(26, MediaQuery.paddingOf(context).bottom + 10);

  /// Softens what is behind and makes its colours a little stronger.
  static final _frost = ImageFilter.compose(
    outer: ColorFilter.matrix(_saturate(1.3)),
    inner: ImageFilter.blur(sigmaX: 14, sigmaY: 14, tileMode: TileMode.mirror),
  );

  static List<double> _saturate(double s) {
    const r = 0.213, g = 0.715, b = 0.072;
    return [
      r + (1 - r) * s, g - g * s, b - b * s, 0, 0, //
      r - r * s, g + (1 - g) * s, b - b * s, 0, 0, //
      r - r * s, g - g * s, b + (1 - b) * s, 0, 0, //
      0, 0, 0, 1, 0, //
    ];
  }

  @override
  Widget build(BuildContext context) {
    final small = MediaQuery.sizeOf(context).width <= 480;
    final style = DefaultTextStyle.of(context).style.copyWith(
      fontSize: small ? 13.5 : 14.5,
      fontWeight: FontWeight.w600,
      letterSpacing: 0,
      height: 1.6,
      leadingDistribution: TextLeadingDistribution.even,
    );
    final scaler = MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.4);
    final widths = [
      for (final city in City.all)
        _widthOf(city.name, style, scaler) + (small ? 10.5 : 16) * 2,
    ];
    final share = change.markerShare;
    final from = City.all.indexOf(change.before);
    final to = City.all.indexOf(change.chosen);
    double startOf(int i) => widths.take(i).fold(_edge, (sum, w) => sum + w);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(height / 2),
          child: BackdropFilter(
            filter: _frost,
            child: Container(
              color: _card,
              height: height,
              width: startOf(widths.length) + _edge,
              child: Stack(
                children: [
                  Positioned(
                    left: lerpDouble(
                      startOf(from).roundToDouble(),
                      startOf(to).roundToDouble(),
                      share,
                    ),
                    width: lerpDouble(
                      widths[from].roundToDouble(),
                      widths[to].roundToDouble(),
                      share,
                    ),
                    top: _edge,
                    bottom: _edge,
                    child: DecoratedBox(
                      decoration: ShapeDecoration(
                        color: ink,
                        shape: const StadiumBorder(),
                      ),
                    ),
                  ),
                  for (final (i, city) in City.all.indexed)
                    Positioned(
                      left: startOf(i),
                      width: widths[i],
                      top: 0,
                      bottom: 0,
                      child: _button(city, style, scaler),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _button(City city, TextStyle style, TextScaler scaler) {
    final share = change.labelShare;
    final marked = city == change.chosen
        ? (city == change.before ? 1.0 : share)
        : (city == change.before ? 1 - share : 0.0);
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => onChoose(city),
        child: Center(
          // Tinted afterwards, so that the text is not laid out again for every
          // frame of a change.
          child: ColorFiltered(
            colorFilter: ColorFilter.mode(
              Color.lerp(ink, _chosenLabel, marked)!,
              BlendMode.srcIn,
            ),
            child: Text(
              city.name,
              softWrap: false,
              overflow: TextOverflow.visible,
              textScaler: scaler,
              style: style.copyWith(color: Colors.white),
            ),
          ),
        ),
      ),
    );
  }

  static final Map<(String, double), double> _widths = {};

  /// The exact width of [name], which a laid out text rounds up.
  static double _widthOf(String name, TextStyle style, TextScaler scaler) =>
      _widths[(name, scaler.scale(style.fontSize!))] ??= _measure(
        name,
        style,
        scaler,
      );

  static double _measure(String name, TextStyle style, TextScaler scaler) {
    final painter = TextPainter(
      text: TextSpan(text: name, style: style),
      textDirection: TextDirection.ltr,
      textScaler: scaler,
    )..layout();
    final width = painter.computeLineMetrics().first.width;
    painter.dispose();
    return width;
  }
}
