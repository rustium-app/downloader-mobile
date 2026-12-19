// Renders the share card (Story and Square) to PNG files with the real fonts, to look at the
// layout without a phone. Run: flutter test test/share_card_render_test.dart
// Pictures go to the folder in RUSTIUM_SHOTS (default: build/share-cards). The phone and date are
// invented, like the brand's samples, so the pictures never show anyone's own phone.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rustium_downloader/l10n/l10n.dart';
import 'package:rustium_downloader/ui/share_card.dart';
import 'package:rustium_downloader/ui/speedtest_page.dart';
import 'package:rustium_downloader/ui/theme.dart';

Future<void> _font(String family, List<String> files) async {
  final loader = FontLoader(family);
  for (final f in files) {
    loader.addFont(rootBundle.load('assets/fonts/$f'));
  }
  await loader.load();
}

NetResult _r(String id, String kind, double mbps) => NetResult(id, id, kind)..down = (mbps * 1e6 / 8).round();

void main() {
  final out = Platform.environment['RUSTIUM_SHOTS'] ?? 'build/share-cards';

  setUpAll(() async {
    await _font('Inter', ['Inter-Regular.ttf', 'Inter-Medium.ttf', 'Inter-SemiBold.ttf', 'Inter-Bold.ttf']);
    await _font('RustiumBlock', ['rustium-block-regular.ttf', 'rustium-block-medium.ttf', 'rustium-block-bold.ttf']);
    Directory(out).createSync(recursive: true);
  });

  final results = [_r('wifi', 'wifi', 142.6), _r('cell', 'cell', 168.4), _r('all', 'all', 294.6)];

  for (final format in CardFormat.values) {
    testWidgets('share card ${format.name}', (tester) async {
      final key = GlobalKey();
      tester.view.physicalSize = Size(format.width * 3, format.height * 3);
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: rustiumTheme(),
        localizationsDelegates: const [AppLocalizations.delegate, GlobalMaterialLocalizations.delegate, GlobalWidgetsLocalizations.delegate],
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(builder: (context) {
          useWords(AppLocalizations.of(context));
          return Material(
            color: Colors.black,
            child: Center(child: RepaintBoundary(key: key, child: SpeedCard(results: results, format: format, device: 'Pixel 9 Pro', date: DateTime(2026, 6, 14)))),
          );
        }),
      ));
      // Let the SVG logos load.
      for (var i = 0; i < 5; i++) {
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 200)));
        await tester.pump();
      }
      final problem = tester.takeException();
      await tester.runAsync(() async {
        final boundary = key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
        final image = await boundary.toImage(pixelRatio: 3);
        final png = await image.toByteData(format: ui.ImageByteFormat.png);
        File('$out/share-${format.name}-sample.png').writeAsBytesSync(png!.buffer.asUint8List());
      });
      expect(problem, isNull);
      expect(Rc.page, isNotNull);
    });
  }
}
