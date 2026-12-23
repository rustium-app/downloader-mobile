// Draws Just ask's face (Glim) in each mood, so a change to the drawing is checked without a
// phone. With RUSTIUM_SHOTS=<folder> it also saves glim-<mood>.png there.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rustium_downloader/ui/ask/ask_orb.dart';

void main() {
  for (final mood in OrbMood.values) {
    testWidgets('Glim draws while ${mood.name}', (tester) async {
      final shot = GlobalKey();
      await tester.pumpWidget(MaterialApp(
        home: ColoredBox(
          color: Colors.black,
          child: Center(child: RepaintBoundary(key: shot, child: ColoredBox(color: Colors.black, child: AskOrb(size: 240, mood: mood, level: 0.6)))),
        ),
      ));
      // Long enough for the mood to settle (the face eases into it).
      for (var i = 0; i < 40; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }
      expect(tester.takeException(), isNull);
      final out = Platform.environment['RUSTIUM_SHOTS'];
      if (out != null) {
        await tester.runAsync(() async {
          final image = await (shot.currentContext!.findRenderObject()! as RenderRepaintBoundary).toImage(pixelRatio: 2);
          final png = await image.toByteData(format: ui.ImageByteFormat.png);
          File('$out/glim-${mood.name}.png').writeAsBytesSync(png!.buffer.asUint8List());
        });
      }
    });
  }

  testWidgets('the top bar draws Glim still', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: Center(child: AskOrb(size: 30, still: true))));
    await tester.pump(const Duration(milliseconds: 100));
    expect(tester.takeException(), isNull);
  });
}
