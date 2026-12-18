import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'model/store.dart';
import 'platform/native.dart';
import 'src/rust/frb_generated.dart';
import 'ui/home.dart';
import 'ui/theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(overlayStyle);
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  await RustLib.init();
  final store = Store(await Native.edition());
  await store.start();
  runApp(RustiumApp(store: store));
}

class RustiumApp extends StatelessWidget {
  const RustiumApp({super.key, required this.store});
  final Store store;

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'Rustium Downloader',
        debugShowCheckedModeBanner: false,
        theme: rustiumTheme(),
        darkTheme: rustiumTheme(),
        themeMode: ThemeMode.dark,
        home: _Reveal(child: Home(store: store)),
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
      child: AnimatedBuilder(animation: a, builder: (_, child) => Transform.translate(offset: Offset(0, 10 * (1 - a.value)), child: child), child: widget.child),
    );
  }
}
