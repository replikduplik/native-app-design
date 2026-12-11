// Template: capture Flutter widgets as PNGs, including frame-by-frame motion of a press.
// Copy to test/design_capture_test.dart, replace the widgets, then run (Linux or Mac):
//
//   flutter test --update-goldens test/design_capture_test.dart
//
// PNGs land in test/goldens/. Then: contact_sheet.py --frames test/goldens/press_*.png --out sheet.png
//
// Fonts: flutter test renders text with the "Ahem" box font unless real fonts are loaded.
// Load the app's fonts (declared in pubspec.yaml) with FontLoader as below, or use
// golden_toolkit's loadAppFonts().

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:my_app/main.dart'; // <- your widgets / theme

Future<void> loadFont(String family, List<String> assetPaths) async {
  final loader = FontLoader(family);
  for (final p in assetPaths) {
    loader.addFont(rootBundle.load(p));
  }
  await loader.load();
}

Widget harness(Widget child, {Brightness brightness = Brightness.light, double textScale = 1}) {
  return MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: ThemeData(brightness: brightness), // <- replace with the app theme
    home: MediaQuery(
      data: MediaQueryData(textScaler: TextScaler.linear(textScale)),
      child: Scaffold(body: Center(child: RepaintBoundary(key: const Key('cap'), child: child))),
    ),
  );
}

void main() {
  setUpAll(() async {
    // await loadFont('Inter', ['assets/fonts/Inter-Regular.ttf', 'assets/fonts/Inter-SemiBold.ttf']);
  });

  final cases = <String, Widget>{
    'primary_button': ElevatedButton(onPressed: () {}, child: const Text('Kaydet')), // <- replace
  };

  for (final entry in cases.entries) {
    for (final b in Brightness.values) {
      for (final scale in [1.0, 1.6]) {
        testWidgets('${entry.key} ${b.name} x$scale', (tester) async {
          await tester.binding.setSurfaceSize(const Size(420, 300));
          await tester.pumpWidget(harness(entry.value, brightness: b, textScale: scale));
          await tester.pumpAndSettle();
          await expectLater(find.byKey(const Key('cap')),
              matchesGoldenFile('goldens/${entry.key}_${b.name}_x$scale.png'));
        });
      }
    }
  }

  // Motion: hold a press, then release, saving a frame every 16 ms.
  testWidgets('press motion', (tester) async {
    await tester.binding.setSurfaceSize(const Size(420, 300));
    await tester.pumpWidget(harness(cases.values.first));
    await tester.pumpAndSettle();
    final target = find.byKey(const Key('cap'));
    var i = 0;
    Future<void> frame() async => expectLater(
        target, matchesGoldenFile('goldens/press_${(i++).toString().padLeft(3, '0')}.png'));

    final gesture = await tester.startGesture(tester.getCenter(target));
    for (var t = 0; t < 10; t++) {
      await tester.pump(const Duration(milliseconds: 16));
      await frame();
    }
    await gesture.up();
    for (var t = 0; t < 40; t++) {
      await tester.pump(const Duration(milliseconds: 16));
      await frame();
    }
  });
}
