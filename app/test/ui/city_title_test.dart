import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tiny_cities/core/city.dart';
import 'package:tiny_cities/ui/city_title.dart';

void main() {
  Future<void> show(WidgetTester tester, Size size, {double text = 1}) {
    tester.view
      ..physicalSize = size
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    return tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: TextScaler.linear(text)),
            child: Scaffold(
              body: Align(
                alignment: Alignment.topCenter,
                child: CityTitle(
                  name: City.kolkata.name,
                  tagline: City.kolkata.tagline,
                  color: Colors.brown,
                  ink: Colors.black,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// The words on each line of the tagline as it is really drawn.
  List<double> lineWidths(WidgetTester tester) {
    final text = tester.renderObject<RenderParagraph>(
      find.text(City.kolkata.tagline),
    );
    final widths = <double, double>{};
    for (final box in text.getBoxesForSelection(
      TextSelection(baseOffset: 0, extentOffset: City.kolkata.tagline.length),
    )) {
      widths[box.top] = (widths[box.top] ?? 0) + box.right - box.left;
    }
    return widths.values.toList();
  }

  testWidgets('no word of the tagline is left alone on a line', (tester) async {
    for (final width in [360.0, 393.0, 430.0]) {
      await show(tester, Size(width, 826));
      final lines = lineWidths(tester);
      expect(lines.length, greaterThan(1));
      expect(lines.last, greaterThan(lines.first * 0.6));
    }
  });

  testWidgets('a wide window needs only one line', (tester) async {
    await show(tester, const Size(1280, 800));
    expect(lineWidths(tester), hasLength(1));
  });

  testWidgets('the name fits the screen with very large text', (tester) async {
    await show(tester, const Size(320, 640), text: 3);
    expect(tester.takeException(), isNull);
    final name = tester.getRect(find.text('KOLKATA'));
    expect(name.left, greaterThanOrEqualTo(0));
    expect(name.right, lessThanOrEqualTo(320));
  });
}
