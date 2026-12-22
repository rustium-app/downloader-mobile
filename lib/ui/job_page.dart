import 'dart:async';
import 'dart:io' show Platform;
import 'dart:ui' show PlatformDispatcher;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../format.dart' as f;
import '../l10n/l10n.dart';
import '../model/geo.dart';
import '../model/store.dart';
import '../platform/native.dart';
import '../src/rust/api/engine.dart' as rust;
import 'globe.dart';
import 'history.dart';
import 'job_menu.dart';
import 'job_parts.dart';
import 'speed_chart.dart';
import 'speed_picker.dart';
import 'theme.dart';
import 'tv_page.dart';
import 'wheel.dart';
import 'widgets.dart';

/// One download on its own screen: progress, live speed (tap it for the big graph), limits,
/// and for torrents the peers on a turning globe.
class JobPage extends StatefulWidget {
  const JobPage({super.key, required this.store, required this.jobKey});
  final Store store;
  final String jobKey;

  @override
  State<JobPage> createState() => _JobPageState();
}

class _JobPageState extends State<JobPage> {
  rust.Details? _d;
  Timer? _t;
  bool _bigChart = false;
  Geo? _geo;
  Country? _home;

  @override
  void initState() {
    super.initState();
    _poll();
    _t = Timer.periodic(const Duration(milliseconds: 800), (_) => _poll());
    Geo.load().then((g) {
      if (!mounted) return;
      final code = PlatformDispatcher.instance.locale.countryCode;
      setState(() {
        _geo = g;
        _home = code == null ? null : g.byCode(code);
      });
    });
  }

  void _poll() {
    final j = widget.store.byKey(widget.jobKey);
    if (j?.engineId != null) {
      final d = rust.details(id: j!.engineId!);
      if (mounted) setState(() => _d = d);
    }
  }

  @override
  void dispose() {
    _t?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: widget.store,
    builder: (context, _) {
      final j = widget.store.byKey(widget.jobKey);
      if (j == null)
        return PageFrame(
          title: context.l.commonDownload,
          child: Center(child: Text(context.l.jobPageGone)),
        );
      return CallbackShortcuts(
        bindings: _keys(j),
        child: Focus(
          autofocus: true,
          child: PageFrame(
            title: j.name,
            subtitle: _state(j),
            actions: [TopIcon(icon: 'kinds', tip: '${context.l.jobPageMoreTip}  ${key('Mod+M')}', onTap: () => openJobMenu(context, widget.store, j))],
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 40),
              children: [
                _hero(j),
                const SizedBox(height: 12),
                _figures(j),
                const SizedBox(height: 12),
                _actions(j),
                if (j.runner == Runner.engine && !j.finished) ...[const SizedBox(height: 18), _limits(j)],
                if (j.source == 'torrent' && _d != null) ...[const SizedBox(height: 18), _peers(j, _d!)],
                if (j.source == 'web' && (_d?.connections.isNotEmpty ?? false)) ...[const SizedBox(height: 18), ConnList(conns: _d!.connections, networks: widget.store.networks)],
                if ((_d?.files.length ?? 0) > 1) ...[const SizedBox(height: 18), FileList(files: _d!.files)],
                if (j.error != null) ...[
                  const SizedBox(height: 18),
                  Panel(
                    glow: Rc.red,
                    child: Text(j.error!, style: txt(13, color: Rc.red)),
                  ),
                ],
              ],
            ),
          ),
        ),
      );
    },
  );

  Map<ShortcutActivator, VoidCallback> _keys(Job j) {
    final mod = !Platform.isIOS;
    final s = widget.store;
    return {
      const SingleActivator(LogicalKeyboardKey.escape): () => Navigator.maybePop(context),
      const SingleActivator(LogicalKeyboardKey.space): () => (j.running || j.waiting) ? s.pause(j) : (j.finished ? null : s.resume(j)),
      SingleActivator(LogicalKeyboardKey.enter, control: mod, meta: !mod): () => s.forceStart(j),
      SingleActivator(LogicalKeyboardKey.keyL, control: mod, meta: !mod): () => openLimits(context, s, j),
      SingleActivator(LogicalKeyboardKey.keyM, control: mod, meta: !mod): () => openJobMenu(context, s, j),
      const SingleActivator(LogicalKeyboardKey.delete): () => confirmRemove(context, s, j, leave: true),
    };
  }

  String _state(Job j) => switch (j.state) {
    'done' => '${context.l.jobPageFinished}  ·  ${f.size(j.total ?? j.done)}',
    'failed' => context.l.jobPageStopped,
    'paused' => context.l.jobPagePausedAt(f.percent(j.share)),
    'queued' => context.l.jobPageWaitingSlot,
    'checking' => context.l.jobPageChecking,
    'connecting' => j.source == 'torrent' ? context.l.jobPageLookingForPeers : context.l.jobPageConnecting,
    _ => j.source == 'torrent' && j.peers == 0 ? context.l.jobPageLookingForPeers : context.l.jobPageDownloading,
  };

  Widget _hero(Job j) {
    final (num, unit) = f.speedParts(j.speed);
    final history = widget.store.jobHistory[j.key]?.toList() ?? const <double>[];
    final trace = widget.store.speedLog.traces[j.key];
    final whole = trace != null && trace.total.length >= 2 && (_bigChart || !j.running);
    return Panel(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              FileTile(name: j.name, kind: j.kind, path: j.path, done: j.finished, progress: j.share, live: j.running, size: 54),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(f.percent(j.share), style: fig(30, weight: FontWeight.w700)),
                    const SizedBox(height: 2),
                    Text(j.total == null ? f.size(j.done) : context.l.jobPageDoneOfTotal(f.size(j.done), f.size(j.total)), style: fig(12.5, color: Rc.soft)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          FlowBar(value: j.share, live: j.running, indeterminate: j.running && j.total == null, height: 4),
          const SizedBox(height: 10),
          // Tap the speed to see the big graph.
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => setState(() => _bigChart = !_bigChart),
            child: Tooltip(
              message: _bigChart ? context.l.jobPageSmallerGraph : context.l.jobPageBiggerGraph,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Text(
                        num,
                        style: fig(_bigChart ? 26 : 18, weight: FontWeight.w700, color: j.running ? Rc.n2 : Rc.soft),
                      ),
                      const SizedBox(width: 4),
                      Text(unit, style: fig(11, color: Rc.soft)),
                      const Spacer(),
                      Text(
                        _bigChart ? (whole ? context.l.jobPageWholeDownload : context.l.jobPageLastMinute) : context.l.jobPageTapForGraph,
                        style: txt(11, color: Rc.faint),
                      ),
                    ],
                  ),
                  AnimatedSize(
                    duration: const Duration(milliseconds: 320),
                    curve: Curves.easeOutCubic,
                    child: whole
                        ? Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            TraceChart(trace: trace, height: _bigChart ? 190 : 46, labels: _bigChart),
                            if (_bigChart) TraceLegend(trace: trace),
                          ])
                        : SpeedChart(down: history, height: _bigChart ? 190 : 46, labels: _bigChart, live: j.running),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _figures(Job j) {
    final d = _d;
    final nets = j.shares
        .where((s) => s.bytes > 0)
        .map((s) => netLabel(widget.store.networks.where((n) => n.id == s.network).firstOrNull?.name ?? s.network))
        .toList();
    final l = context.l;
    final cells = <(String, String, String)>[
      if (!j.finished) ('hourglass', l.jobPageTimeLeft, j.eta == null ? (j.running ? l.jobPageWorkingItOut : l.jobPageNotRunning) : f.eta(j.eta)),
      ('saved', l.jobPageSize, f.size(j.total)),
      if (j.source == 'torrent') ('curves', l.commonUpload, f.speed(j.upload)),
      // While running: how many are open. Once finished: how many it used (iOS uses one per file);
      // otherwise the choice for this download.
      if (j.source == 'web')
        (
          'connections',
          l.jobPageConnections,
          j.running
              ? l.jobPageConnectionsOpen(j.connections)
              : j.runner == Runner.ios
              ? '1'
              : j.finished && (d?.connections.isNotEmpty ?? false)
              ? '${d!.connections.length}'
              : '${j.connectionsLimit ?? l.commonAuto}',
        ),
      // Torrents do not report which network each byte came over: show it only when known.
      if (j.source == 'web' || nets.isNotEmpty) ('wifi', l.jobPageNetworks, nets.isEmpty ? l.jobPageNoneYet : nets.join(' + ')),
      if (d?.host != null) ('globe', l.jobPageServer, d!.host!),
      if (j.source == 'web') ('recheck', l.jobPagePauseResume, j.resumable ? l.jobPageSupported : l.jobPageStartsAgain),
      if (j.downLimit > 0 || j.upLimit > 0)
        ('peak', l.jobPageLimit, [if (j.downLimit > 0) l.jobPageLimitDown(f.speed(j.downLimit)), if (j.upLimit > 0) l.jobPageLimitUp(f.speed(j.upLimit))].join(', ')),
      ('added', l.jobPageAdded, f.ago(j.addedAt)),
    ];
    return Panel(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 2),
      child: Wrap(
        children: [
          for (final c in cells)
            FractionallySizedBox(
              widthFactor: 0.5,
              child: Padding(
                padding: const EdgeInsets.only(bottom: 12, right: 8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(padding: const EdgeInsets.only(top: 1), child: Glyph(c.$1, size: 14)),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(c.$2, style: txt(11, color: Rc.muted)),
                          const SizedBox(height: 2),
                          Text(c.$3, style: fig(12.5), maxLines: 2, overflow: TextOverflow.ellipsis),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _actions(Job j) {
    final s = widget.store;
    final l = context.l;
    final media = j.kind == 'video' || j.kind == 'music' || j.kind == 'image';
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        if (j.finished) ...[
          IconPill(
            icon: 'play',
            label: media ? l.jobPagePlay : l.commonOpen,
            tip: '${l.commonOpen}  ${key('Mod+O')}',
            size: 40,
            onTap: () => Platform.isIOS ? Native.play(j.path) : Native.open(j.path),
          ),
          if (media && !Platform.isIOS)
            IconPill(
              icon: 'tv',
              label: l.jobPageOnTv,
              tip: '${l.jobPageSendToTv}  ${key('Mod+T')}',
              size: 40,
              onTap: () => go(context, TvPage(job: j)),
            ),
          IconPill(icon: 'upload', label: l.commonSend, tip: '${l.jobPageSendTip}  ${key('Mod+Shift+S')}', size: 40, onTap: () => Native.share(j.path)),
        ] else ...[
          if (j.running || j.waiting)
            IconPill(icon: 'pause', label: l.commonPause, tip: '${l.commonPause}  Space', size: 40, tint: Rc.amber, filled: true, onTap: () => s.pause(j))
          else
            IconPill(
              icon: j.failed ? 'retry' : 'resume',
              label: j.failed ? l.jobPageTryAgain : l.commonResume,
              tip: '${l.commonResume}  Space',
              size: 40,
              tint: Rc.n1,
              filled: true,
              onTap: () => s.resume(j),
            ),
          if (!j.forced)
            IconPill(icon: 'force', label: l.jobPageForceStart, tip: '${l.jobPageForceStart}  ${key('Mod+Enter')}', size: 40, onTap: () => s.forceStart(j)),
          if (j.source == 'torrent')
            IconPill(
              icon: 'reconnect',
              label: l.jobPageFindPeers,
              tip: '${l.jobPageFindPeersTip}  ${key('Mod+R')}',
              size: 40,
              onTap: () => rust.reconnect(id: j.engineId!),
            ),
        ],
        IconPill(
          icon: 'trash',
          label: j.finished ? l.commonRemove : l.commonCancel,
          tip: '${l.commonRemove}  Delete',
          size: 40,
          onTap: () => confirmRemove(context, s, j, leave: true),
        ),
      ],
    );
  }

  Widget _limits(Job j) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      _heading('speed', context.l.jobPageSpeedLimitTitle),
      const SizedBox(height: 10),
      WheelCard(
        icon: 'download',
        title: context.l.jobPageDownloadLimit,
        note: context.l.jobPageDownloadLimitNote,
        child: SpeedPicker(value: j.downLimit, onChanged: (v) => widget.store.setLimits(j, down: v, up: j.upLimit)),
      ),
      if (j.source == 'torrent') ...[
        const SizedBox(height: 10),
        WheelCard(
          icon: 'upload',
          title: context.l.jobPageUploadLimit,
          note: context.l.jobPageUploadLimitNote,
          child: SpeedPicker(value: j.upLimit, fallback: 500000, onChanged: (v) => widget.store.setLimits(j, down: j.downLimit, up: v)),
        ),
      ],
      if (j.source == 'web') ...[
        const SizedBox(height: 10),
        WheelCard(
          icon: 'connections',
          title: context.l.jobPageConnections,
          note: context.l.jobPageConnectionsNote,
          child: IntWheel(
            min: 1,
            max: 16,
            auto: context.l.commonAuto,
            value: j.connectionsLimit ?? 0,
            title: context.l.jobPageConnectionsWheel,
            onChanged: (v) => widget.store.setConnections(j, v),
          ),
        ),
      ],
    ],
  );

  Widget _heading(String icon, String text) => Row(
    children: [
      Glyph(icon, size: 16),
      const SizedBox(width: 8),
      Text(text, style: txt(14, weight: FontWeight.w600)),
    ],
  );

  Widget _peers(Job j, rust.Details d) {
    final spots = <String, (Country, int, int)>{};
    final g = _geo;
    if (g != null) {
      for (final p in d.peerFlow) {
        final c = g.lookup(p.addr);
        if (c == null) continue;
        final old = spots[c.code];
        spots[c.code] = (c, (old?.$2 ?? 0) + 1, (old?.$3 ?? 0) + p.down);
      }
    }
    final list = spots.values.toList()..sort((a, b) => b.$2.compareTo(a.$2));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _heading('peers', context.l.jobPagePeopleSharing),
        const SizedBox(height: 10),
        Panel(
          padding: const EdgeInsets.fromLTRB(12, 14, 12, 14),
          child: Column(
            children: [
              Row(
                children: [
                  _stat('${d.peers}', context.l.jobPageConnected),
                  _stat('${d.seeds}', context.l.jobPageHaveItAll),
                  _stat('${d.knownPeers}', context.l.jobPageKnown),
                  _stat('${list.length}', context.l.jobPageCountries(list.length)),
                ],
              ),
              const SizedBox(height: 8),
              Center(
                child: PeerGlobe(spots: [for (final s in list) PeerSpot(s.$1, s.$2, s.$3)], home: _home, size: 250),
              ),
              for (final s in list.take(8))
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    children: [
                      Expanded(child: Text(s.$1.name, style: txt(13))),
                      Text(context.l.jobRowPeers(s.$2), style: fig(11.5, color: Rc.soft)),
                      const SizedBox(width: 12),
                      SizedBox(
                        width: 74,
                        child: Text(
                          f.speed(s.$3),
                          textAlign: TextAlign.right,
                          style: fig(11.5, color: Rc.n2),
                        ),
                      ),
                    ],
                  ),
                ),
              if (g != null && list.isEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(context.l.jobPageNoOneYet, style: txt(12.5, color: Rc.soft)),
                ),
              const SizedBox(height: 4),
              Text(context.l.jobPageGeoNote, style: txt(10, color: Rc.faint)),
            ],
          ),
        ),
        if (d.trackers.isNotEmpty) ...[
          const SizedBox(height: 14),
          Theme(
            data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
            child: ExpansionTile(
              tilePadding: const EdgeInsets.symmetric(horizontal: 4),
              leading: const Glyph('globe', size: 16),
              title: Text(context.l.jobPageTrackers(d.trackers.length), style: txt(13.5, weight: FontWeight.w600)),
              children: [
                for (final t in d.trackers)
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(32, 3, 4, 3),
                      child: Text(t, style: txt(12, color: Rc.soft)),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _stat(String v, String label) => Expanded(
    child: Column(
      children: [
        Text(v, style: fig(17, weight: FontWeight.w700)),
        const SizedBox(height: 2),
        Text(label, style: txt(10.5, color: Rc.muted)),
      ],
    ),
  );
}
