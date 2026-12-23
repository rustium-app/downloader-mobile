import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'l10n/l10n.dart';
import 'model/store.dart';
import 'platform/native.dart';
import 'src/rust/frb_generated.dart';
import 'ui/shell.dart';
import 'ui/theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  LicenseRegistry.addLicense(_licences);
  await RustLib.init();
  final store = Store(await Native.edition());
  await store.start();
  Rc.apply(light: store.settings.theme == 'light');
  SystemChrome.setSystemUIOverlayStyle(overlayStyle);
  runApp(RustiumApp(store: store));
}

Stream<LicenseEntry> _licences() async* {
  final ofl = await rootBundle.loadString('assets/fonts/OFL.txt');
  yield LicenseEntryWithLineBreaks(['Rustium Block font', 'Inter font'], ofl);
  final geo = await rootBundle.loadString('assets/geo/SOURCES.txt');
  yield LicenseEntryWithLineBreaks(['DB-IP IP to Country Lite', 'Country centre points'], geo);
  // The Rust core's crates, each with its own licence files (made by mobile-tools/rust_licences.py).
  final crates = await rootBundle.loadString('assets/licences/rust-crates.txt');
  yield LicenseEntryWithLineBreaks(['Rust crates'], crates);
  // Video sites: only the full Android edition holds these.
  if (await Native.edition() == 'full') {
    // This edition as a whole is under GPL-3.0 (it includes youtubedl-android); the source offer.
    final offer = await rootBundle.loadString('assets/licences/full-edition.txt');
    final gpl = await rootBundle.loadString('assets/licences/LICENSE-GPL-3.0.txt');
    yield LicenseEntryWithLineBreaks(['Rustium Downloader, full edition'], '$offer$gpl');
    final video = await rootBundle.loadString('assets/licences/video-tools.txt');
    yield LicenseEntryWithLineBreaks(['youtubedl-android', 'yt-dlp', 'FFmpeg', 'Python', 'QuickJS'], video);
  }
}

class RustiumApp extends StatelessWidget {
  const RustiumApp({super.key, required this.store});
  final Store store;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<int>(
    valueListenable: store.themeVersion,
    builder: (context, version, _) {
      SystemChrome.setSystemUIOverlayStyle(overlayStyle);
      final lang = store.settings.language;
      return MaterialApp(
        title: 'Rustium Downloader',
        debugShowCheckedModeBanner: false,
        theme: rustiumTheme(),
        locale: lang.isEmpty ? null : Locale(lang),
        localizationsDelegates: const [AppLocalizations.delegate, GlobalMaterialLocalizations.delegate, GlobalWidgetsLocalizations.delegate, GlobalCupertinoLocalizations.delegate],
        supportedLocales: AppLocalizations.supportedLocales,
        // Code with no BuildContext (formats, the store, notifications) reads the same words.
        builder: (context, child) {
          useWords(AppLocalizations.of(context));
          store.wordsChanged();
          return child!;
        },
        home: _Reveal(child: Shell(store: store)),
      );
    },
  );
}

/// The first frame rises out of a soft fade, once, with no overshoot.
class _Reveal extends StatefulWidget {
  const _Reveal({required this.child});
  final Widget child;

  @override
  State<_Reveal> createState() => _RevealState();
}

class _RevealState extends State<_Reveal> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 520))..forward();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final a = CurvedAnimation(parent: _c, curve: Curves.easeOutCubic);
    return FadeTransition(
      opacity: a,
      child: AnimatedBuilder(
        animation: a,
        builder: (_, child) => Transform.translate(offset: Offset(0, 10 * (1 - a.value)), child: child),
        child: widget.child,
      ),
    );
  }
}
