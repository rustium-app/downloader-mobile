import 'dart:async';
import 'dart:io' show Platform;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../format.dart' as f;
import '../model/store.dart';
import '../platform/native.dart';
import 'add_sheet.dart';
import 'computer_page.dart';
import 'details_sheet.dart';
import 'flow_card.dart';
import 'job_row.dart';
import 'networks_sheet.dart';
import 'settings_sheet.dart';
import 'theme.dart';
import 'widgets.dart';

class Home extends StatefulWidget {
  const Home({super.key, required this.store});
  final Store store;

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  StreamSubscription<String>? _links;
  Store get s => widget.store;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      for (final l in await Native.takeLinks()) {
        if (mounted) await _incoming(l);
      }
      _links = Native.links().listen(_incoming);
      if (Platform.isAndroid && !await Native.notificationsAllowed()) await Native.askNotifications();
    });
  }

  @override
  void dispose() {
    _links?.cancel();
    super.dispose();
  }

  /// A link shared from another app, a magnet link, a .torrent file or a pairing code.
  Future<void> _incoming(String text) async {
    if (!mounted) return;
    if (text.startsWith('rustium://pair')) {
      await Navigator.of(context).push(MaterialPageRoute(builder: (_) => ComputerPage(store: s, pairLink: text)));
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
    await openAddSheet(context, s, initial: f.firstLink(text) ?? text);
  }

  void _toggle(Job j) {
    if (j.running || j.state == 'queued') {
      s.pause(j);
    } else {
      s.resume(j);
    }
  }

  Future<void> _open(Job j) async {
    if (Platform.isIOS) {
      await Native.play(j.path);
    } else if (!await Native.open(j.path) && mounted) {
      toast(context, 'No app here opens this kind of file');
    }
  }

  @override
  Widget build(BuildContext context) {
    return CallbackShortcuts(
      bindings: {
        SingleActivator(LogicalKeyboardKey.keyN, control: !Platform.isIOS, meta: Platform.isIOS): () => openAddSheet(context, s),
        SingleActivator(LogicalKeyboardKey.keyV, control: !Platform.isIOS, meta: Platform.isIOS): () => _paste(),
        SingleActivator(LogicalKeyboardKey.keyP, control: !Platform.isIOS, meta: Platform.isIOS, shift: true): s.pauseAll,
        SingleActivator(LogicalKeyboardKey.keyR, control: !Platform.isIOS, meta: Platform.isIOS, shift: true): s.resumeAll,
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
                builder: (context, _) => Stack(children: [
                  CustomScrollView(slivers: [
                    SliverToBoxAdapter(child: _header()),
                    SliverPadding(padding: const EdgeInsets.fromLTRB(16, 4, 16, 10), sliver: SliverToBoxAdapter(child: FlowCard(store: s))),
                    SliverToBoxAdapter(child: _tabs()),
                    if (s.startError != null)
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Panel(glow: Rc.red, child: Text('The engine did not start: ${s.startError}', style: const TextStyle(color: Rc.red, fontSize: 12.5))),
                        ),
                      ),
                    if (s.visible.isEmpty)
                      SliverFillRemaining(hasScrollBody: false, child: _empty())
                    else
                      SliverPadding(
                        padding: const EdgeInsets.fromLTRB(4, 2, 4, 120),
                        sliver: SliverList.builder(
                          itemCount: s.visible.length,
                          itemBuilder: (_, i) {
                            final j = s.visible[i];
                            return _Appear(
                              key: ValueKey(j.key),
                              child: JobRow(
                                job: j,
                                networks: s.networks,
                                onTap: () => openDetails(context, s, j.key),
                                onToggle: () => _toggle(j),
                                onOpen: () => _open(j),
                              ),
                            );
                          },
                        ),
                      ),
                  ]),
                  Positioned(left: 0, right: 0, bottom: 0, child: _bottomBar()),
                ]),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _paste() async {
    final t = await Native.clipboardLink();
    if (!mounted) return;
    final link = t == null ? null : f.firstLink(t);
    await openAddSheet(context, s, initial: link);
  }

  Widget _header() => Padding(
        padding: const EdgeInsets.fromLTRB(16, 10, 10, 12),
        child: Row(children: [
          Image.asset('assets/brand/downloader-512.png', width: 28, height: 28, filterQuality: FilterQuality.medium),
          const SizedBox(width: 10),
          Expanded(
            child: Align(
              alignment: Alignment.centerLeft,
              child: SvgPicture.asset('assets/brand/rustium-downloader-logo-on-dark.svg', height: 15, semanticsLabel: 'Rustium Downloader'),
            ),
          ),
          if (s.hasEngine)
            IconPill(icon: 'wifi', tip: 'Networks  ${key('Mod+Shift+N')}', onTap: () => openNetworks(context, s)),
          const SizedBox(width: 6),
          IconPill(icon: 'screens', tip: 'Your computer  ${key('Mod+Shift+C')}', onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => ComputerPage(store: s)))),
          const SizedBox(width: 6),
          IconPill(icon: 'control', tip: 'Settings  ${key('Mod+,')}', onTap: () => openSettings(context, s)),
        ]),
      );

  Widget _tabs() {
    Widget t(String label, Filter flt) => Padding(
          padding: const EdgeInsets.only(right: 4),
          child: Tab2(label: label, count: s.count(flt), on: s.filter == flt, onTap: () => s.setFilter(flt)),
        );
    final anyPaused = s.jobs.any((j) => j.paused || j.failed);
    final anyRunning = s.jobs.any((j) => j.running || j.state == 'queued');
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 0, 12, 6),
      child: Row(children: [
        Expanded(
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(children: [
              t('All', Filter.all),
              t('Active', Filter.active),
              t('Done', Filter.done),
              t('Videos', Filter.video),
              t('Music', Filter.music),
              t('Other', Filter.other),
            ]),
          ),
        ),
        const SizedBox(width: 6),
        if (anyRunning)
          IconPill(icon: 'pause', tip: 'Pause all  ${key('Mod+Shift+P')}', onTap: s.pauseAll, size: 30, tint: Rc.amber, filled: true)
        else if (anyPaused)
          IconPill(icon: 'resume', tip: 'Resume all  ${key('Mod+Shift+R')}', onTap: s.resumeAll, size: 30, tint: Rc.n1, filled: true),
      ]),
    );
  }

  Widget _empty() => Padding(
        padding: const EdgeInsets.fromLTRB(32, 20, 32, 140),
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Opacity(opacity: 0.9, child: Image.asset('assets/brand/downloader-512.png', width: 56, height: 56)),
          const SizedBox(height: 16),
          Text(s.filter == Filter.all ? 'Nothing here yet' : 'Nothing in this list', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 6),
          Text(
            s.filter == Filter.all
                ? (s.torrents ? 'Paste a link, share one from any app, or open a magnet link.' : 'Paste a link or share one from any app.')
                : 'Downloads of this kind show up here.',
            textAlign: TextAlign.center,
            style: const TextStyle(color: Rc.soft, fontSize: 13),
          ),
        ]),
      );

  Widget _bottomBar() => Container(
        padding: EdgeInsets.fromLTRB(16, 18, 16, 12 + MediaQuery.of(context).padding.bottom),
        decoration: const BoxDecoration(
          gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0x00000000), Color(0xE6000000), Color(0xFF000000)], stops: [0, 0.35, 1]),
        ),
        child: Row(children: [
          Expanded(child: NeonButton(label: 'Add link', tip: 'Add link  ${key('Mod+N')}', expand: true, onTap: () => openAddSheet(context, s))),
          const SizedBox(width: 8),
          IconPill(icon: 'paste', tip: 'Paste link  ${key('Mod+V')}', label: 'Paste', onTap: _paste, size: 46),
        ]),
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
      child: AnimatedBuilder(animation: a, builder: (_, child) => Transform.translate(offset: Offset(0, 6 * (1 - a.value)), child: child), child: widget.child),
    );
  }
}
