import 'dart:async';
import 'dart:io' show Platform;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../format.dart' as f;
import '../model/store.dart';
import '../platform/native.dart';
import 'add_page.dart';
import 'computer_page.dart';
import 'flow_card.dart';
import 'job_menu.dart';
import 'job_page.dart';
import 'job_row.dart';
import 'settings_page.dart';
import 'speedtest_page.dart';
import 'theme.dart';
import 'widgets.dart';

class Home extends StatefulWidget {
  const Home({super.key, required this.store});
  final Store store;

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> with WidgetsBindingObserver {
  StreamSubscription<String>? _links;
  bool _addOpen = false;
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
    await _openAdd(link);
  }

  Future<void> _openAdd([String? link]) async {
    if (_addOpen) return;
    _addOpen = true;
    await go(context, AddPage(store: s, initial: link));
    _addOpen = false;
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
        if (mounted) toast(context, 'Torrent added');
      } catch (e) {
        if (mounted) toast(context, '$e');
      }
      return;
    }
    final link = f.firstLink(text) ?? text;
    s.settings.lastClipboard = link;
    await _openAdd(link);
  }

  Future<void> _paste() async {
    final t = await Native.clipboardLink();
    if (!mounted) return;
    await _openAdd(t == null ? null : f.firstLink(t));
  }

  @override
  Widget build(BuildContext context) {
    final mod = !Platform.isIOS;
    return CallbackShortcuts(
      bindings: {
        SingleActivator(LogicalKeyboardKey.keyN, control: mod, meta: !mod): _openAdd,
        SingleActivator(LogicalKeyboardKey.keyV, control: mod, meta: !mod): _paste,
        SingleActivator(LogicalKeyboardKey.keyP, control: mod, meta: !mod, shift: true): s.pauseAll,
        SingleActivator(LogicalKeyboardKey.keyR, control: mod, meta: !mod, shift: true): s.resumeAll,
        SingleActivator(LogicalKeyboardKey.comma, control: mod, meta: !mod): () => go(context, SettingsPage(store: s)),
        SingleActivator(LogicalKeyboardKey.keyT, control: mod, meta: !mod, shift: true): () => go(context, SpeedTestPage(store: s)),
      },
      child: Focus(
        autofocus: true,
        child: AnnotatedRegion<SystemUiOverlayStyle>(
          value: overlayStyle,
          child: Scaffold(
            body: SafeArea(
              bottom: false,
              child: ListenableBuilder(
                listenable: s,
                builder: (context, _) => Stack(
                  children: [
                    CustomScrollView(
                      slivers: [
                        SliverToBoxAdapter(child: _header()),
                        SliverPadding(
                          padding: const EdgeInsets.fromLTRB(16, 2, 16, 12),
                          sliver: SliverToBoxAdapter(child: FlowCard(store: s)),
                        ),
                        SliverToBoxAdapter(child: _tabs()),
                        if (s.startError != null)
                          SliverToBoxAdapter(
                            child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: Panel(
                                glow: Rc.red,
                                child: Text('The engine did not start: ${s.startError}', style: txt(12.5, color: Rc.red)),
                              ),
                            ),
                          ),
                        if (s.visible.isEmpty)
                          SliverFillRemaining(hasScrollBody: false, child: _empty())
                        else
                          SliverPadding(
                            padding: const EdgeInsets.fromLTRB(2, 2, 2, 120),
                            sliver: SliverList.builder(
                              itemCount: s.visible.length,
                              itemBuilder: (_, i) {
                                final j = s.visible[i];
                                return _Appear(
                                  key: ValueKey(j.key),
                                  child: JobRow(
                                    job: j,
                                    networks: s.networks,
                                    onTap: () => go(context, JobPage(store: s, jobKey: j.key)),
                                    onHold: () {
                                      HapticFeedback.selectionClick();
                                      openJobMenu(context, s, j);
                                    },
                                  ),
                                );
                              },
                            ),
                          ),
                      ],
                    ),
                    Positioned(left: 0, right: 0, bottom: 0, child: _bottomBar()),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _header() => Padding(
    padding: const EdgeInsets.fromLTRB(18, 14, 12, 14),
    child: Row(
      children: [
        Expanded(
          child: Align(
            alignment: Alignment.centerLeft,
            child: SvgPicture.asset('assets/brand/downloader-wordmark.svg', height: 21, semanticsLabel: 'Rustium Downloader'),
          ),
        ),
        IconPill(
          icon: 'dashboard',
          tip: 'Speed test  ${key('Mod+Shift+T')}',
          onTap: () => go(context, SpeedTestPage(store: s)),
          size: 40,
        ),
        const SizedBox(width: 8),
        IconPill(
          icon: 'control',
          tip: 'Settings  ${key('Mod+,')}',
          onTap: () => go(context, SettingsPage(store: s)),
          size: 40,
        ),
      ],
    ),
  );

  Widget _tabs() {
    Widget t(String label, Filter flt) => Padding(
      padding: const EdgeInsets.only(right: 4),
      child: Tab2(label: label, count: s.count(flt), on: s.filter == flt, onTap: () => s.setFilter(flt)),
    );
    final anyPaused = s.jobs.any((j) => j.paused || j.failed);
    final anyRunning = s.jobs.any((j) => j.running || j.waiting);
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 0, 12, 6),
      child: Row(
        children: [
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  t('All', Filter.all),
                  t('Active', Filter.active),
                  t('Done', Filter.done),
                  t('Videos', Filter.video),
                  t('Music', Filter.music),
                  t('Other', Filter.other),
                ],
              ),
            ),
          ),
          const SizedBox(width: 6),
          if (anyRunning)
            IconPill(icon: 'pause', tip: 'Pause all  ${key('Mod+Shift+P')}', onTap: s.pauseAll, size: 34, tint: Rc.amber, filled: true)
          else if (anyPaused)
            IconPill(icon: 'resume', tip: 'Resume all  ${key('Mod+Shift+R')}', onTap: s.resumeAll, size: 34, tint: Rc.n1, filled: true),
        ],
      ),
    );
  }

  Widget _empty() => Padding(
    padding: const EdgeInsets.fromLTRB(32, 20, 32, 140),
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Image.asset('assets/brand/downloader-512.png', width: 60, height: 60),
        const SizedBox(height: 16),
        Text(s.filter == Filter.all ? 'Nothing here yet' : 'Nothing in this list', style: txt(16, weight: FontWeight.w600)),
        const SizedBox(height: 6),
        Text(
          s.filter == Filter.all
              ? (s.torrents
                    ? 'Paste a link, share one from any app, or open a magnet link. Hold a download for every option.'
                    : 'Paste a link or share one from any app.')
              : 'Downloads of this kind show up here.',
          textAlign: TextAlign.center,
          style: txt(13, color: Rc.soft),
        ),
      ],
    ),
  );

  Widget _bottomBar() => Container(
    padding: EdgeInsets.fromLTRB(16, 18, 16, 12 + MediaQuery.of(context).padding.bottom),
    decoration: BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Rc.page.withValues(alpha: 0), Rc.page.withValues(alpha: 0.9), Rc.page],
        stops: const [0, 0.35, 1],
      ),
    ),
    child: Row(
      children: [
        Expanded(
          child: NeonButton(label: 'Add', tip: 'Add a download  ${key('Mod+N')}', expand: true, onTap: _openAdd),
        ),
        const SizedBox(width: 8),
        IconPill(icon: 'paste', tip: 'Paste link  ${key('Mod+V')}', label: 'Paste', onTap: _paste, size: 48),
      ],
    ),
  );
}

/// New rows fade in and rise a few pixels, once.
class _Appear extends StatefulWidget {
  const _Appear({super.key, required this.child});
  final Widget child;

  @override
  State<_Appear> createState() => _AppearState();
}

class _AppearState extends State<_Appear> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 320))..forward();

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
        builder: (_, child) => Transform.translate(offset: Offset(0, 6 * (1 - a.value)), child: child),
        child: widget.child,
      ),
    );
  }
}
