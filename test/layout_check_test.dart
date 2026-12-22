// Looks for cut-off icons and text: every icon is drawn without clipping to see whether it
// spills past its own box, and the shared buttons and tiles are laid out at normal and large
// text sizes. Run: flutter test test/layout_check_test.dart
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rustium_downloader/l10n/l10n.dart';
import 'package:rustium_downloader/ui/dash/tiles.dart';
import 'package:rustium_downloader/ui/rows.dart';
import 'package:rustium_downloader/ui/theme.dart';
import 'package:rustium_downloader/ui/widgets.dart';

Future<void> _font(String family, List<String> files) async {
  final loader = FontLoader(family);
  for (final f in files) {
    loader.addFont(rootBundle.load('assets/fonts/$f'));
  }
  await loader.load();
}

Widget _app(Widget child, double scale) => MaterialApp(
  debugShowCheckedModeBanner: false,
  theme: rustiumTheme(),
  localizationsDelegates: const [AppLocalizations.delegate, GlobalMaterialLocalizations.delegate, GlobalWidgetsLocalizations.delegate],
  supportedLocales: AppLocalizations.supportedLocales,
  home: Builder(builder: (context) {
    useWords(AppLocalizations.of(context));
    return MediaQuery(
      data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(scale)),
      child: Material(color: Colors.black, child: child),
    );
  }),
);

void main() {
  setUpAll(() async {
    await _font('Inter', ['Inter-Regular.ttf', 'Inter-Medium.ttf', 'Inter-SemiBold.ttf', 'Inter-Bold.ttf']);
    await _font('RustiumBlock', ['rustium-block-regular.ttf', 'rustium-block-medium.ttf', 'rustium-block-bold.ttf']);
  });

  testWidgets('no icon draws past its own box', (tester) async {
    final names = Directory('assets/icons').listSync().whereType<File>().where((f) => f.path.endsWith('.svg')).map((f) => f.uri.pathSegments.last.replaceAll('.svg', '')).toList()..sort();
    final spill = <String>[];
    for (final name in names) {
      final key = GlobalKey();
      await tester.pumpWidget(Directionality(
        textDirection: TextDirection.ltr,
        child: Center(
          child: RepaintBoundary(
            key: key,
            child: Container(
              color: Colors.black,
              width: 140,
              height: 140,
              alignment: Alignment.center,
              child: SvgPicture.asset('assets/icons/$name.svg', width: 100, height: 100, clipBehavior: Clip.none),
            ),
          ),
        ),
      ));
      for (var i = 0; i < 3; i++) {
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 60)));
        await tester.pump();
      }
      final outside = await tester.runAsync(() async {
        final image = await (key.currentContext!.findRenderObject()! as RenderRepaintBoundary).toImage();
        final bytes = (await image.toByteData(format: ui.ImageByteFormat.rawRgba))!;
        var count = 0;
        for (var y = 0; y < 140; y++) {
          for (var x = 0; x < 140; x++) {
            if (x >= 20 && x < 120 && y >= 20 && y < 120) continue;
            final o = (y * 140 + x) * 4;
            if (bytes.getUint8(o) + bytes.getUint8(o + 1) + bytes.getUint8(o + 2) > 60) count++;
          }
        }
        return count;
      });
      if ((outside ?? 0) > 0) spill.add('$name ($outside px)');
    }
    // ignore: avoid_print
    print('ICONS SPILLING PAST THEIR BOX: ${spill.isEmpty ? 'none' : spill.join(', ')}');
  });

  for (final scale in [1.0, 1.3, 1.6]) {
    testWidgets('buttons and tiles fit at text size $scale', (tester) async {
      tester.view.physicalSize = const Size(411 * 3, 900 * 3);
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      final shot = GlobalKey();
      await tester.pumpWidget(_app(
        RepaintBoundary(key: shot, child: ColoredBox(color: Colors.black, child: ListView(padding: const EdgeInsets.all(16), children: [
          Wrap(spacing: 6, runSpacing: 6, children: [
            IconPill(icon: 'play', label: 'Open', tip: 'Open', onTap: () {}),
            IconPill(icon: 'upload', label: 'Send', tip: 'Send', onTap: () {}),
            IconPill(icon: 'trash', label: 'Remove', tip: 'Remove', onTap: () {}),
            IconPill(icon: 'pause', label: 'Pause all', tip: 'Pause all', onTap: () {}, tint: Rc.amber, filled: true),
          ]),
          const SizedBox(height: 8),
          NeonButton(label: 'Add', onTap: () {}, expand: true, height: 46),
          const SizedBox(height: 8),
          SettingGroup(children: [
            SettingRow(icon: 'folder', title: 'Download folder', value: 'Android/data/app.rustium.downloader/files/Download', onTap: () {}),
            SettingRow(icon: 'speed', title: 'Speed limit', value: '5 MB/s for all downloads', onTap: () {}),
          ]),
          const SizedBox(height: 8),
          // One row with history (both tiles draw their line) and one before any (no line, no gap).
          DashGrid(tiles: [
            DashTile(icon: 'today', label: 'Today', value: '1.21 GB', note: 'In 2 min', color: Rc.n1, trend: const [1, 3, 2, 5, 4]),
            DashTile(icon: 'peak', label: 'Peak speed', value: '63.0 MB/s', note: 'Fastest today', color: Rc.n4, trend: const [0, 0, 0, 0, 0]),
            DashTile(icon: 'left', label: 'Time left', value: 'None', note: 'Nothing running', color: Rc.n5),
            DashTile(icon: 'pieces', label: 'Connections', value: '0', note: 'None open', color: Rc.n2),
          ]),
        ]))),
        scale,
      ));
      for (var i = 0; i < 4; i++) {
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 80)));
        await tester.pump(const Duration(milliseconds: 100));
      }
      expect(tester.takeException(), isNull);
      final out = Platform.environment['RUSTIUM_SHOTS'];
      if (out != null) {
        await tester.runAsync(() async {
          final image = await (shot.currentContext!.findRenderObject()! as RenderRepaintBoundary).toImage(pixelRatio: 3);
          final png = await image.toByteData(format: ui.ImageByteFormat.png);
          File('$out/phone-flat-buttons-text-${(scale * 100).round()}-b18.png').writeAsBytesSync(png!.buffer.asUint8List());
        });
      }
    });
  }
}
