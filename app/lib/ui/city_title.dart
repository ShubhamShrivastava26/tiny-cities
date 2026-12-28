import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// The city's name in large letters behind the slab, with its tagline.
class CityTitle extends StatelessWidget {
  const CityTitle({
    super.key,
    required this.name,
    required this.tagline,
    required this.color,
    required this.ink,
  });

  final String name, tagline;
  final Color color, ink;

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final Size(:width, :height) = media.size;
    final top = math.max(
      (height * 0.062).clamp(26.0, 64.0),
      media.padding.top + 16,
    );
    final style = DefaultTextStyle.of(context).style.copyWith(
      fontSize: (height * 0.019).clamp(14.0, 17.0),
      height: 1.6,
      letterSpacing: 0,
      fontWeight: FontWeight.w500,
      color: ink.withValues(alpha: 0.72),
    );
    final scaler = media.textScaler.clamp(maxScaleFactor: 1.4);
    return Padding(
      padding: EdgeInsets.only(top: top),
      child: Column(
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              name.toUpperCase(),
              semanticsLabel: name,
              textScaler: TextScaler.noScaling,
              style: TextStyle(
                fontSize: [width * 0.16, height * 0.12, 122.0].reduce(math.min),
                height: 0.95,
                letterSpacing: -0.005 * width * 0.16,
                fontWeight: FontWeight.w800,
                color: color,
              ),
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: _evenWidth(tagline, style, scaler, width * 0.88),
            child: Text(
              tagline,
              textAlign: TextAlign.center,
              textScaler: scaler,
              style: style,
            ),
          ),
        ],
      ),
    );
  }

  /// The narrowest width that needs no more lines than [widest] does, so that
  /// no word is left alone on the last line.
  static double _evenWidth(
    String text,
    TextStyle style,
    TextScaler scaler,
    double widest,
  ) {
    final painter = TextPainter(
      text: TextSpan(text: text, style: style),
      textDirection: TextDirection.ltr,
      textScaler: scaler,
    );
    int lines(double width) {
      painter.layout(maxWidth: width);
      return painter.computeLineMetrics().length;
    }

    final fewest = lines(widest);
    var (low, high) = (widest / 3, widest);
    while (high - low > 1) {
      final middle = (low + high) / 2;
      lines(middle) > fewest ? low = middle : high = middle;
    }
    painter.dispose();
    return math.min(high + 1, widest);
  }
}
