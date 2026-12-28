import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'bench/bench_screen.dart';
import 'ui/city_screen.dart';

void main() {
  LicenseRegistry.addLicense(() async* {
    final text = await rootBundle.loadString('assets/fonts/OFL.txt');
    yield LicenseEntryWithLineBreaks(const ['Montserrat'], text);
  });
  runApp(const TinyCitiesApp());
}

class TinyCitiesApp extends StatelessWidget {
  const TinyCitiesApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Tiny Cities',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        fontFamily: 'Montserrat',
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xff9a7145)),
      ),
      home: !kReleaseMode && BenchScreen.startsAlone
          ? const BenchScreen()
          : const CityScreen(),
    );
  }
}
