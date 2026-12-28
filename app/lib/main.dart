import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import 'bench/bench_screen.dart';
import 'ui/kit_screen.dart';

void main() => runApp(const TinyCitiesApp());

class TinyCitiesApp extends StatelessWidget {
  const TinyCitiesApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Tiny Cities',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xff9a7145)),
      ),
      home: !kReleaseMode && BenchScreen.startsAlone
          ? const BenchScreen()
          : const KitScreen(),
    );
  }
}
