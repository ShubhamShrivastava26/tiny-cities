import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tiny_cities/core/city.dart';
import 'package:tiny_cities/core/city_change.dart';
import 'package:tiny_cities/ui/city_picker.dart';

void main() {
  final chosen = <City>[];

  Future<void> show(
    WidgetTester tester,
    CityChange change, {
    Size size = const Size(393, 826),
    double text = 1,
  }) {
    tester.view
      ..physicalSize = size
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    chosen.clear();
    return tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: TextScaler.linear(text)),
            child: Scaffold(
              body: Align(
                alignment: Alignment.bottomCenter,
                child: CityPicker(
                  change: change,
                  ink: Colors.black,
                  onChoose: chosen.add,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Rect marker(WidgetTester tester) => tester.getRect(
    find.byWidgetPredicate(
      (w) => w is DecoratedBox && w.decoration is ShapeDecoration,
    ),
  );

  testWidgets('every name can be tapped', (tester) async {
    await show(tester, CityChange(City.kolkata));
    for (final city in City.all) {
      await tester.tap(find.text(city.name));
    }
    expect(chosen, City.all);
  });

  testWidgets('the marker lies behind the chosen name and slides', (
    tester,
  ) async {
    final change = CityChange(City.kolkata);
    for (var i = 0; i < 300; i++) {
      change.step(1 / 60);
    }
    await show(tester, change, size: const Size(900, 826));
    final first = tester.getRect(find.text('Kolkata'));
    expect(marker(tester).center.dx, closeTo(first.center.dx, 1));
    expect(marker(tester).height, 44);

    change.choose(City.shimla);
    for (var i = 0; i < 4; i++) {
      change.step(1 / 60);
    }
    await show(tester, change, size: const Size(900, 826));
    final last = tester.getRect(find.text('Shimla'));
    expect(
      marker(tester).center.dx,
      inExclusiveRange(first.center.dx, last.center.dx),
    );
    for (var i = 0; i < 40; i++) {
      change.step(1 / 60);
    }
    await show(tester, change, size: const Size(900, 826));
    expect(marker(tester).center.dx, closeTo(last.center.dx, 1));
  });

  testWidgets('fits a narrow screen with very large text', (tester) async {
    await show(
      tester,
      CityChange(City.kolkata),
      size: const Size(320, 640),
      text: 3,
    );
    expect(tester.takeException(), isNull);
    expect(tester.getRect(find.text('Kolkata')).left, greaterThan(0));
    expect(tester.getRect(find.text('Shimla')).right, lessThan(320));
  });
}
