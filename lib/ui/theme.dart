import 'dart:io' show Platform;

import 'package:flutter/cupertino.dart' show CupertinoPageTransitionsBuilder;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// The Rustium palette: pure black, neutral greys, and the neon light of the website.
class Rc {
  static const page = Color(0xFF000000);
  static const card = Color(0xFF08080A);
  static const raised = Color(0xFF121214);
  static const sunk = Color(0xFF050506);
  static const text = Color(0xFFF5F5F7);
  static const soft = Color(0xFFA1A1A8);
  static const muted = Color(0xFF8A8A92);
  static const faint = Color(0xFF5C5C63);
  static const line = Color(0x14FFFFFF);
  static const lineStrong = Color(0x24FFFFFF);

  static const n1 = Color(0xFF3DF5A7);
  static const n2 = Color(0xFF22F0E6);
  static const n3 = Color(0xFF22B8FF);
  static const n4 = Color(0xFF4D6BFF);
  static const n5 = Color(0xFF8B5CFF);
  static const pink = Color(0xFFFF3DA6);
  static const amber = Color(0xFFFFB020);
  static const red = Color(0xFFFF4D6A);

  /// The light of the film, left to right.
  static const ramp = [n1, n2, n3, n4, n5];
  static const rampStops = [0.0, 0.24, 0.48, 0.74, 1.0];

  static LinearGradient rampGradient({Alignment begin = Alignment.centerLeft, Alignment end = Alignment.centerRight}) =>
      LinearGradient(colors: ramp, stops: rampStops, begin: begin, end: end);

  /// Each kind of file has its own light, as on the desktop.
  static Color kind(String kind) => switch (kind) {
        'video' => n5,
        'music' => pink,
        'document' => n3,
        'archive' => amber,
        'program' => n1,
        'image' => n2,
        'torrent' => n4,
        _ => soft,
      };

  /// Networks: Wi-Fi in cyan, mobile data in violet, Ethernet in green.
  static Color network(String kind) => switch (kind) {
        'wifi' => n2,
        'phone' || 'cell' => n5,
        'ethernet' => n1,
        _ => n3,
      };
}

/// Figures in our own font: digits share one width, so a changing number never jumps.
TextStyle fig(double size, {Color color = Rc.text, FontWeight weight = FontWeight.w500}) => TextStyle(
      fontFamily: 'RustiumBlock',
      fontSize: size,
      color: color,
      fontWeight: weight,
      height: 1.1,
      letterSpacing: 0,
      fontFeatures: const [FontFeature.tabularFigures()],
    );

/// The main font: Apple's system font on the iPhone, Inter elsewhere.
String? get mainFont => Platform.isIOS ? null : 'Inter';

/// Shortcut key label: Cmd on Apple devices, Ctrl elsewhere.
String key(String combo) => combo.replaceAll('Mod', Platform.isIOS || Platform.isMacOS ? 'Cmd' : 'Ctrl');

ThemeData rustiumTheme() {
  final base = ThemeData.dark(useMaterial3: true);
  final text = base.textTheme.apply(fontFamily: mainFont, bodyColor: Rc.text, displayColor: Rc.text);
  return base.copyWith(
    scaffoldBackgroundColor: Rc.page,
    canvasColor: Rc.page,
    colorScheme: const ColorScheme.dark(
      primary: Rc.n2,
      secondary: Rc.n5,
      surface: Rc.card,
      onSurface: Rc.text,
      error: Rc.red,
    ),
    textTheme: text.copyWith(
      bodyMedium: text.bodyMedium?.copyWith(fontSize: 13.5, letterSpacing: -0.1, height: 1.35),
      bodySmall: text.bodySmall?.copyWith(fontSize: 11.5, color: Rc.soft, letterSpacing: -0.05),
      titleMedium: text.titleMedium?.copyWith(fontSize: 15, fontWeight: FontWeight.w600, letterSpacing: -0.25),
      titleLarge: text.titleLarge?.copyWith(fontSize: 22, fontWeight: FontWeight.w600, letterSpacing: -0.5),
    ),
    splashFactory: InkSparkle.constantTurbulenceSeedSplashFactory,
    highlightColor: Colors.white.withValues(alpha: 0.03),
    splashColor: Colors.white.withValues(alpha: 0.04),
    tooltipTheme: TooltipThemeData(
      decoration: BoxDecoration(
        color: Rc.raised,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: Rc.lineStrong),
      ),
      textStyle: TextStyle(fontFamily: mainFont, fontSize: 12, color: Rc.text),
      waitDuration: const Duration(milliseconds: 400),
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: Rc.card,
      surfaceTintColor: Colors.transparent,
      modalBarrierColor: Color(0xB3000000),
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: Rc.raised,
      contentTextStyle: TextStyle(fontFamily: mainFont, color: Rc.text, fontSize: 13),
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10), side: const BorderSide(color: Rc.lineStrong)),
    ),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? Rc.page : Rc.soft),
      trackColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? Rc.n2 : Rc.raised),
      trackOutlineColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? Rc.n2 : Rc.lineStrong),
    ),
    textSelectionTheme: const TextSelectionThemeData(cursorColor: Rc.n2, selectionColor: Color(0x5522B8FF), selectionHandleColor: Rc.n2),
    dividerColor: Rc.line,
    pageTransitionsTheme: const PageTransitionsTheme(builders: {
      TargetPlatform.android: FadeForwardsPageTransitionsBuilder(),
      TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
    }),
  );
}

const overlayStyle = SystemUiOverlayStyle(
  statusBarColor: Colors.transparent,
  statusBarIconBrightness: Brightness.light,
  statusBarBrightness: Brightness.dark,
  systemNavigationBarColor: Rc.page,
  systemNavigationBarIconBrightness: Brightness.light,
);
