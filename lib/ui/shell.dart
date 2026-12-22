import 'dart:async';
import 'dart:io' show Platform;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../format.dart' as f;
import '../l10n/l10n.dart';
import '../model/store.dart';
import '../platform/native.dart';
import 'add_page.dart';
import 'ask/ask_sheet.dart';
import 'computer_page.dart';
import 'dashboard_page.dart';
import 'downloads_page.dart';
import 'settings_page.dart';
import 'speedtest_page.dart';
import 'theme.dart';
import 'widgets.dart';

/// The app's frame: a tab bar at the bottom (Dashboard, Downloads, Speed test) and Settings
/// as the gear at the top, like the apps people already know.
class Shell extends StatefulWidget {
  const Shell({super.key, required this.store});
  final Store store;

  @override
  State<Shell> createState() => _ShellState();
}

class _ShellState extends State<Shell> with WidgetsBindingObserver {
  StreamSubscription<String>? _links;
  bool _addOpen = false;
  int _tab = 0;
  Store get s => widget.store;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final opened = await Native.takeLinks();
      for (final l in opened) {
        if (mounted) await _incoming(l);
      }
      _links = Native.links().listen(_incoming);
      if (Platform.isAndroid && !await Native.notificationsAllowed()) await Native.askNotifications();
      if (opened.isEmpty) await _offerClipboard();
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _links?.cancel();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _offerClipboard();
  }

  /// A link the user copied in another app opens Add, filled in, once.
  Future<void> _offerClipboard() async {
    if (!s.settings.useClipboard || _addOpen || !mounted) return;
    final t = await Native.clipboardLink();
    final link = t == null ? null : f.firstLink(t);
    if (link == null || link == s.settings.lastClipboard) return;
    if (f.linkKind(link) == f.LinkKind.none) return;
    s.settings.lastClipboard = link;
    s.settings.save();
    if (s.jobs.any((j) => j.url == link)) return;
    await openAdd(link);
  }

  Future<void> openAdd([String? link]) async {
    if (_addOpen) return;
    _addOpen = true;
    await go(context, AddPage(store: s, initial: link));
    _addOpen = false;
  }

  Future<void> paste() async {
    final t = await Native.clipboardLink();
    if (!mounted) return;
    await openAdd(t == null ? null : f.firstLink(t));
  }

  /// A link shared from another app, a magnet link, a .torrent file or a pairing code.
  Future<void> _incoming(String text) async {
    if (!mounted) return;
    if (text.startsWith('rustium://pair')) {
      await go(context, ComputerPage(store: s, pairLink: text));
      return;
    }
    if (text.startsWith('file:') || text.toLowerCase().endsWith('.torrent')) {
      try {
        await s.addTorrentFile(text.replaceFirst('file://', ''));
        if (mounted) toast(context, context.l.shellTorrentAdded);
      } catch (e) {
        if (mounted) toast(context, '$e');
      }
      return;
    }
    final link = f.firstLink(text) ?? text;
    s.settings.lastClipboard = link;
    await openAdd(link);
  }

  /// Just ask: type or say a command.
  void _ask() => openAsk(context, s, showDownloads: () => _select(1), openAdd: openAdd);

  void _select(int i) {
    if (i == _tab) return;
    HapticFeedback.selectionClick();
    setState(() => _tab = i);
  }

  @override
  Widget build(BuildContext context) {
    final mod = !Platform.isIOS;
    final pages = [
      DashboardPage(store: s, onAdd: openAdd, onPaste: paste, onSeeAll: () => _select(1)),
      DownloadsPage(store: s, onAdd: openAdd, onPaste: paste),
      SpeedTestBody(store: s),
    ];
    return CallbackShortcuts(
      bindings: {
        SingleActivator(LogicalKeyboardKey.keyN, control: mod, meta: !mod): openAdd,
        SingleActivator(LogicalKeyboardKey.keyV, control: mod, meta: !mod): paste,
        SingleActivator(LogicalKeyboardKey.keyP, control: mod, meta: !mod, shift: true): s.pauseAll,
        SingleActivator(LogicalKeyboardKey.keyR, control: mod, meta: !mod, shift: true): s.resumeAll,
        SingleActivator(LogicalKeyboardKey.comma, control: mod, meta: !mod): () => go(context, SettingsPage(store: s)),
        SingleActivator(LogicalKeyboardKey.keyK, control: mod, meta: !mod): _ask,
        SingleActivator(LogicalKeyboardKey.digit1, control: mod, meta: !mod): () => _select(0),
        SingleActivator(LogicalKeyboardKey.digit2, control: mod, meta: !mod): () => _select(1),
        SingleActivator(LogicalKeyboardKey.digit3, control: mod, meta: !mod): () => _select(2),
      },
      child: Focus(
        autofocus: true,
        child: AnnotatedRegion<SystemUiOverlayStyle>(
          value: overlayStyle,
          child: Scaffold(
            body: SafeArea(
              bottom: false,
              child: Column(children: [
                _top(),
                // Every tab stays alive (a speed test keeps running, lists keep their place);
                // only the open one is shown, faded in.
                Expanded(
                  child: Stack(children: [
                    for (var i = 0; i < pages.length; i++)
                      IgnorePointer(
                        ignoring: i != _tab,
                        child: ExcludeSemantics(
                          excluding: i != _tab,
                          child: AnimatedOpacity(
                            opacity: i == _tab ? 1 : 0,
                            duration: const Duration(milliseconds: 200),
                            curve: Curves.easeOutCubic,
                            child: TickerMode(enabled: i == _tab, child: pages[i]),
                          ),
                        ),
                      ),
                  ]),
                ),
              ]),
            ),
            bottomNavigationBar: _TabBar(index: _tab, onSelect: _select),
          ),
        ),
      ),
    );
  }

  Widget _top() => Padding(
    padding: const EdgeInsets.fromLTRB(18, 8, 6, 4),
    child: Row(children: [
      Expanded(
        child: _tab == 0
            // The real lockup from the logo files (mark and wordmark), scaled evenly by height.
            ? Align(
                alignment: Alignment.centerLeft,
                child: SvgPicture.asset(
                  s.settings.theme == 'light' ? 'assets/brand/rustium-downloader-logo.svg' : 'assets/brand/rustium-downloader-logo-on-dark.svg',
                  height: 26,
                  fit: BoxFit.contain,
                  semanticsLabel: 'Rustium Downloader',
                ),
              )
            : Text(_tab == 1 ? context.l.shellTabDownloads : context.l.shellTabSpeedTest, style: txt(24, weight: FontWeight.w700)),
      ),
      AskButton(onTap: _ask),
      TopIcon(icon: 'control', tip: '${context.l.commonSettings}  ${key('Mod+,')}', onTap: () => go(context, SettingsPage(store: s))),
    ]),
  );
}

/// The bottom bar: three places, the open one lit with the neon light.
class _TabBar extends StatelessWidget {
  const _TabBar({required this.index, required this.onSelect});
  final int index;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final items = [
      ('dashboard', context.l.shellTabDashboard, '1'),
      ('download', context.l.shellTabDownloads, '2'),
      ('speed', context.l.shellTabSpeedTest, '3'),
    ];
    return Container(
      decoration: BoxDecoration(color: Rc.page, border: Border(top: BorderSide(color: Rc.line))),
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).padding.bottom),
      child: SizedBox(
        height: 64,
        child: Row(children: [
          for (var i = 0; i < items.length; i++)
            Expanded(
              child: Tooltip(
                message: '${items[i].$2}  ${key('Mod+${items[i].$3}')}',
                child: InkWell(
                  onTap: () => onSelect(i),
                  child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 240),
                      curve: Curves.easeOutCubic,
                      width: index == i ? 26 : 0,
                      height: 2,
                      margin: const EdgeInsets.only(bottom: 7),
                      decoration: BoxDecoration(
                        gradient: Rc.rampGradient(),
                        borderRadius: BorderRadius.circular(2),
                        boxShadow: [BoxShadow(color: Rc.n3.withValues(alpha: 0.5), blurRadius: 8)],
                      ),
                    ),
                    AnimatedOpacity(duration: const Duration(milliseconds: 200), opacity: index == i ? 1 : 0.5, child: Glyph(items[i].$1, size: 22)),
                    const SizedBox(height: 4),
                    Text(items[i].$2, style: txt(11, weight: index == i ? FontWeight.w600 : FontWeight.w500, color: index == i ? Rc.text : Rc.muted)),
                  ]),
                ),
              ),
            ),
        ]),
      ),
    );
  }
}
