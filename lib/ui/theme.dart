import 'dart:io' show Platform;

import 'package:flutter/cupertino.dart' show CupertinoPageTransitionsBuilder;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// The Rustium palette: pure black, neutral greys and the neon light of the website.
/// Settings can switch to a light page; the neon stays the same family.
class Rc {
  static bool light = false;

  static Color page = const Color(0xFF000000);
  static Color card = const Color(0xFF08080A);
  static Color raised = const Color(0xFF121214);
  static Color sunk = const Color(0xFF050506);
  static Color text = const Color(0xFFF5F5F7);
  static Color soft = const Color(0xFFA1A1A8);
  static Color muted = const Color(0xFF8A8A92);
  static Color faint = const Color(0xFF5C5C63);
  static Color line = const Color(0x14FFFFFF);
  static Color lineStrong = const Color(0x24FFFFFF);
  static Color track = const Color(0x1AFFFFFF);

  static Color n1 = const Color(0xFF3DF5A7);
  static Color n2 = const Color(0xFF22F0E6);
  static Color n3 = const Color(0xFF22B8FF);
  static Color n4 = const Color(0xFF4D6BFF);
  static Color n5 = const Color(0xFF8B5CFF);
  static Color pink = const Color(0xFFFF3DA6);
  static Color amber = const Color(0xFFFFB020);
  static Color red = const Color(0xFFFF4D6A);

  static void apply({required bool light}) {
    Rc.light = light;
    page = light ? const Color(0xFFF5F5F7) : const Color(0xFF000000);
    card = light ? const Color(0xFFFFFFFF) : const Color(0xFF08080A);
    raised = light ? const Color(0xFFEDEDF0) : const Color(0xFF121214);
    sunk = light ? const Color(0xFFFAFAFB) : const Color(0xFF050506);
    text = light ? const Color(0xFF0B0B0D) : const Color(0xFFF5F5F7);
    soft = light ? const Color(0xFF55555C) : const Color(0xFFA1A1A8);
    muted = light ? const Color(0xFF6E6E76) : const Color(0xFF8A8A92);
    faint = light ? const Color(0xFFA1A1A8) : const Color(0xFF5C5C63);
    line = light ? const Color(0x14000000) : const Color(0x14FFFFFF);
    lineStrong = light ? const Color(0x26000000) : const Color(0x24FFFFFF);
    track = light ? const Color(0x14000000) : const Color(0x1AFFFFFF);
    n1 = light ? const Color(0xFF00B774) : const Color(0xFF3DF5A7);
    n2 = light ? const Color(0xFF00A9A2) : const Color(0xFF22F0E6);
    n3 = light ? const Color(0xFF0A84FF) : const Color(0xFF22B8FF);
    n4 = light ? const Color(0xFF3A57F0) : const Color(0xFF4D6BFF);
    n5 = light ? const Color(0xFF7B3FF2) : const Color(0xFF8B5CFF);
    pink = light ? const Color(0xFFE0247F) : const Color(0xFFFF3DA6);
    amber = light ? const Color(0xFFC77D00) : const Color(0xFFFFB020);
    red = light ? const Color(0xFFE5304F) : const Color(0xFFFF4D6A);
  }

  /// The light of the film, left to right (always the bright neon, on black or white).
  static const ramp = [Color(0xFF3DF5A7), Color(0xFF22F0E6), Color(0xFF22B8FF), Color(0xFF4D6BFF), Color(0xFF8B5CFF)];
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
TextStyle fig(double size, {Color? color, FontWeight weight = FontWeight.w500}) => TextStyle(
  fontFamily: 'RustiumBlock',
  fontSize: size,
  color: color ?? Rc.text,
  fontWeight: weight,
  height: 1.1,
  letterSpacing: 0,
  fontFeatures: const [FontFeature.tabularFigures()],
);

/// Plain text in the main font.
TextStyle txt(double size, {Color? color, FontWeight weight = FontWeight.w400, double? height}) =>
    TextStyle(fontSize: size, color: color ?? Rc.text, fontWeight: weight, height: height, letterSpacing: size >= 18 ? -0.4 : -0.1);

/// The main font: Apple's system font on the iPhone, Inter elsewhere.
String? get mainFont => Platform.isIOS ? null : 'Inter';

/// Shortcut key label: Cmd on Apple devices, Ctrl elsewhere.
String key(String combo) => combo.replaceAll('Mod', Platform.isIOS || Platform.isMacOS ? 'Cmd' : 'Ctrl');

ThemeData rustiumTheme() {
  final base = Rc.light ? ThemeData.light(useMaterial3: true) : ThemeData.dark(useMaterial3: true);
  final text = base.textTheme.apply(fontFamily: mainFont, bodyColor: Rc.text, displayColor: Rc.text);
  return base.copyWith(
    scaffoldBackgroundColor: Rc.page,
    canvasColor: Rc.page,
    colorScheme: (Rc.light ? const ColorScheme.light() : const ColorScheme.dark()).copyWith(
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
    highlightColor: Rc.text.withValues(alpha: 0.03),
    splashColor: Rc.text.withValues(alpha: 0.04),
    tooltipTheme: TooltipThemeData(
      decoration: BoxDecoration(
        color: Rc.raised,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: Rc.lineStrong),
      ),
      textStyle: TextStyle(fontFamily: mainFont, fontSize: 12, color: Rc.text),
      waitDuration: const Duration(milliseconds: 400),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: Rc.card,
      surfaceTintColor: Colors.transparent,
      modalBarrierColor: Rc.light ? const Color(0x66000000) : const Color(0xB3000000),
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: Rc.raised,
      contentTextStyle: TextStyle(fontFamily: mainFont, color: Rc.text, fontSize: 13),
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: BorderSide(color: Rc.lineStrong),
      ),
    ),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? Rc.page : Rc.soft),
      trackColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? Rc.n2 : Rc.raised),
      trackOutlineColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? Rc.n2 : Rc.lineStrong),
    ),
    textSelectionTheme: TextSelectionThemeData(cursorColor: Rc.n2, selectionColor: Rc.n3.withValues(alpha: 0.33), selectionHandleColor: Rc.n2),
    dividerColor: Rc.line,
    appBarTheme: AppBarTheme(
      backgroundColor: Rc.page,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      foregroundColor: Rc.text,
      titleTextStyle: TextStyle(fontFamily: mainFont, fontSize: 17, fontWeight: FontWeight.w600, color: Rc.text, letterSpacing: -0.3),
    ),
    pageTransitionsTheme: const PageTransitionsTheme(
      builders: {TargetPlatform.android: FadeForwardsPageTransitionsBuilder(), TargetPlatform.iOS: CupertinoPageTransitionsBuilder()},
    ),
  );
}

SystemUiOverlayStyle get overlayStyle => SystemUiOverlayStyle(
  statusBarColor: Colors.transparent,
  statusBarIconBrightness: Rc.light ? Brightness.dark : Brightness.light,
  statusBarBrightness: Rc.light ? Brightness.light : Brightness.dark,
  systemNavigationBarColor: Rc.page,
  systemNavigationBarIconBrightness: Rc.light ? Brightness.dark : Brightness.light,
);
