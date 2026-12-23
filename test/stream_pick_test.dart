// The stream picker, as the computer's stream_picker.rs: picks keep their order, a second tap
// takes one out and the rest move up, and the page draws in dark and light at small phone
// sizes. With RUSTIUM_SHOTS=<folder> it saves pictures of the page.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rustium_downloader/l10n/l10n.dart';
import 'package:rustium_downloader/model/store.dart';
import 'package:rustium_downloader/ui/stream_pick_page.dart';
import 'package:rustium_downloader/ui/theme.dart';

void main() {
  test('picks keep the order they were made in', () {
    final pick = <String>[];
    for (final k in ['e7', 'e2', 'n9', 'e4']) {
      togglePick(pick, k);
    }
    expect(pick, ['e7', 'e2', 'n9', 'e4']);
    expect(pickNumber(pick, 'n9'), 3);
    // Taking one out moves the ones after it up a number.
    togglePick(pick, 'e2');
    expect(pickNumber(pick, 'n9'), 2);
    expect(pickNumber(pick, 'e2'), isNull);
    // Picking it again adds it at the end.
    togglePick(pick, 'e2');
    expect(pick, ['e7', 'n9', 'e4', 'e2']);
  });

  late Directory dir;
  setUpAll(() async {
    // The page draws with the app's fonts, as on the phone.
    for (final (family, files) in [
      ('Inter', ['Inter-Regular.ttf', 'Inter-Medium.ttf', 'Inter-SemiBold.ttf']),
      ('RustiumBlock', ['rustium-block-regular.ttf', 'rustium-block-medium.ttf', 'rustium-block-bold.ttf']),
    ]) {
      final loader = FontLoader(family);
      for (final f in files) {
        final file = File('assets/fonts/$f');
        if (file.existsSync()) loader.addFont(Future.value(ByteData.view(file.readAsBytesSync().buffer)));
      }
      await loader.load();
    }
    dir = Directory.systemTemp.createTempSync('rustium-stream');
  });
  tearDownAll(() {
    try {
      dir.deleteSync(recursive: true);
    } catch (_) {}
  });

  Job job(String key, String name, String kind) {
    final f = File('${dir.path}/$name')..writeAsBytesSync(List.filled(16, 0));
    return Job(key: key, runner: Runner.engine, name: name, url: 'https://example.com/$name', path: f.path, kind: kind, source: 'web', state: 'done', total: 734003200, done: 734003200);
  }

  for (final (light, lang) in [(false, 'en'), (true, 'en'), (false, 'ta'), (false, 'de')]) {
    testWidgets('the picker numbers taps and draws ${light ? 'light' : 'dark'} in $lang at 360 by 640', (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      Rc.apply(light: light);
      final store = Store('full')
        ..jobs = [
          job('e1', 'Big Buck Bunny 1080p.mp4', 'video'),
          job('e2', 'lofi beats vol 2.mp3', 'music'),
          job('e3', 'Holiday 2026 beach.jpg', 'image'),
          job('e4', 'Sintel.2010.720p.mkv', 'video'),
          job('e5', 'manual.pdf', 'document'),
        ];
      final shot = GlobalKey();
      await tester.pumpWidget(RepaintBoundary(
        key: shot,
        child: MaterialApp(
          theme: rustiumTheme(),
          localizationsDelegates: const [AppLocalizations.delegate, GlobalMaterialLocalizations.delegate, GlobalWidgetsLocalizations.delegate, GlobalCupertinoLocalizations.delegate],
          supportedLocales: AppLocalizations.supportedLocales,
          locale: Locale(lang),
          builder: (context, child) {
            useWords(AppLocalizations.of(context));
            return child!;
          },
          home: StreamPickPage(store: store),
        ),
      ));
      await tester.pumpAndSettle();
      // Documents are left out; videos, songs and photos are listed.
      expect(find.text('manual.pdf'), findsNothing);
      if (lang == 'en') expect(find.text('Nothing picked yet'), findsOneWidget);
      await tester.tap(find.text('Sintel.2010.720p.mkv'));
      await tester.tap(find.text('Holiday 2026 beach.jpg'));
      await tester.tap(find.text('Big Buck Bunny 1080p.mp4'));
      await tester.pumpAndSettle();
      if (lang == 'en') {
        expect(find.text('3 files picked, played in this order'), findsOneWidget);
        expect(find.text('Stream 3 files'), findsOneWidget);
      }
      // A second tap takes one out; the rest move up.
      await tester.tap(find.text('Holiday 2026 beach.jpg'));
      await tester.pumpAndSettle();
      if (lang == 'en') expect(find.text('2 files picked, played in this order'), findsOneWidget);
      expect(find.text('1'), findsOneWidget);
      expect(find.text('2'), findsOneWidget);
      expect(tester.takeException(), isNull);
      final out = Platform.environment['RUSTIUM_SHOTS'];
      if (out != null) {
        await tester.runAsync(() async {
          final image = await (shot.currentContext!.findRenderObject()! as RenderRepaintBoundary).toImage(pixelRatio: 3);
          final png = await image.toByteData(format: ui.ImageByteFormat.png);
          File('$out/stream-pick-$lang-${light ? 'light' : 'dark'}.png').writeAsBytesSync(png!.buffer.asUint8List());
        });
      }
      Rc.apply(light: false);
    });
  }
}
