import 'dart:async';
import 'dart:io' show Platform;
import 'dart:ui' show PlatformDispatcher;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../format.dart' as f;
import '../model/geo.dart';
import '../model/store.dart';
import '../platform/native.dart';
import '../src/rust/api/engine.dart' as rust;
import 'globe.dart';
import 'job_menu.dart';
import 'speed_chart.dart';
import 'theme.dart';
import 'tv_page.dart';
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
        return const PageFrame(
          title: 'Download',
          child: Center(child: Text('This download is gone')),
        );
      return CallbackShortcuts(
        bindings: _keys(j),
        child: Focus(
          autofocus: true,
          child: PageFrame(
            title: j.name,
            subtitle: _state(j),
            actions: [IconPill(icon: 'kinds', tip: 'More  ${key('Mod+M')}', onTap: () => openJobMenu(context, widget.store, j))],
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
                if (j.source == 'web' && (_d?.connections.isNotEmpty ?? false)) ...[const SizedBox(height: 18), _connections(_d!.connections)],
                if ((_d?.files.length ?? 0) > 1) ...[const SizedBox(height: 18), _files(_d!.files)],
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
    'done' => 'Finished  ·  ${f.size(j.total ?? j.done)}',
    'failed' => 'Stopped',
    'paused' => 'Paused at ${f.percent(j.share)}',
    'queued' => 'Waiting for a free slot',
    'checking' => 'Checking what is on disk',
    'connecting' => j.source == 'torrent' ? 'Looking for people sharing it' : 'Connecting',
    _ => j.source == 'torrent' && j.peers == 0 ? 'Looking for people sharing it' : 'Downloading',
  };

  Widget _hero(Job j) {
    final (num, unit) = f.speedParts(j.speed);
    final history = widget.store.jobHistory[j.key]?.toList() ?? const <double>[];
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
                    Text(j.total == null ? f.size(j.done) : '${f.size(j.done)} of ${f.size(j.total)}', style: fig(12.5, color: Rc.soft)),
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
              message: _bigChart ? 'Smaller graph' : 'Bigger graph',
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
                      Text(_bigChart ? 'Last minute' : 'Tap for the graph', style: txt(11, color: Rc.faint)),
                    ],
                  ),
                  AnimatedSize(
                    duration: const Duration(milliseconds: 320),
                    curve: Curves.easeOutCubic,
                    child: SpeedChart(down: history, height: _bigChart ? 190 : 46, labels: _bigChart, live: j.running),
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
        .map((s) => widget.store.networks.where((n) => n.id == s.network).firstOrNull?.name ?? s.network)
        .toList();
    final cells = <(String, String, String)>[
      if (!j.finished) ('hourglass', 'Time left', j.eta == null ? (j.running ? 'Working it out' : 'Not running') : f.eta(j.eta)),
      ('saved', 'Size', f.size(j.total)),
      if (j.source == 'torrent') ('curves', 'Upload', f.speed(j.upload)),
      if (j.source == 'web') ('connections', 'Connections', j.running ? '${j.connections} open' : '${j.connectionsLimit ?? 'Auto'}'),
      if (j.source != 'video') ('wifi', 'Networks', nets.isEmpty ? 'None yet' : nets.join(' + ')),
      if (d?.host != null) ('globe', 'Server', d!.host!),
      if (j.source == 'web') ('recheck', 'Pause and resume', j.resumable ? 'Supported' : 'Starts again'),
      if (j.downLimit > 0 || j.upLimit > 0)
        ('peak', 'Limit', [if (j.downLimit > 0) 'Down ${f.speed(j.downLimit)}', if (j.upLimit > 0) 'Up ${f.speed(j.upLimit)}'].join(', ')),
      ('added', 'Added', f.ago(j.addedAt)),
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
    final media = j.kind == 'video' || j.kind == 'music' || j.kind == 'image';
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        if (j.finished) ...[
          IconPill(
            icon: 'play',
            label: media ? 'Play' : 'Open',
            tip: 'Open  ${key('Mod+O')}',
            size: 40,
            onTap: () => Platform.isIOS ? Native.play(j.path) : Native.open(j.path),
          ),
          if (media && !Platform.isIOS)
            IconPill(
              icon: 'tv',
              label: 'On TV',
              tip: 'Send to TV or computer  ${key('Mod+T')}',
              size: 40,
              onTap: () => go(context, TvPage(job: j)),
            ),
          IconPill(icon: 'upload', label: 'Share', tip: 'Share  ${key('Mod+Shift+S')}', size: 40, onTap: () => Native.share(j.path)),
        ] else ...[
          if (j.running || j.waiting)
            IconPill(icon: 'pause', label: 'Pause', tip: 'Pause  Space', size: 40, tint: Rc.amber, filled: true, onTap: () => s.pause(j))
          else
            IconPill(
              icon: j.failed ? 'retry' : 'resume',
              label: j.failed ? 'Try again' : 'Resume',
              tip: 'Resume  Space',
              size: 40,
              tint: Rc.n1,
              filled: true,
              onTap: () => s.resume(j),
            ),
          if (!j.forced)
            IconPill(icon: 'force', label: 'Force start', tip: 'Force start  ${key('Mod+Enter')}', size: 40, onTap: () => s.forceStart(j)),
          if (j.source == 'torrent')
            IconPill(
              icon: 'reconnect',
              label: 'Find peers',
              tip: 'Find peers again  ${key('Mod+R')}',
              size: 40,
              onTap: () => rust.reconnect(id: j.engineId!),
            ),
        ],
        IconPill(
          icon: 'trash',
          label: j.finished ? 'Remove' : 'Cancel',
          tip: 'Remove  Delete',
          size: 40,
          onTap: () => confirmRemove(context, s, j, leave: true),
        ),
      ],
    );
  }

  Widget _limits(Job j) {
    String label(int v) => v == 0 ? 'None' : f.speed(v);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _heading('speed', 'Speed limit for this download'),
        const SizedBox(height: 10),
        Text('Download', style: txt(12, color: Rc.soft)),
        const SizedBox(height: 6),
        Choices<int>(
          values: limitSteps,
          selected: j.downLimit,
          label: label,
          onPick: (v) => widget.store.setLimits(j, down: v, up: j.upLimit),
        ),
        if (j.source == 'torrent') ...[
          const SizedBox(height: 12),
          Text('Upload to other people', style: txt(12, color: Rc.soft)),
          const SizedBox(height: 6),
          Choices<int>(
            values: limitSteps,
            selected: j.upLimit,
            label: label,
            onPick: (v) => widget.store.setLimits(j, down: j.downLimit, up: v),
          ),
        ],
        if (j.source == 'web') ...[
          const SizedBox(height: 12),
          Text('Connections', style: txt(12, color: Rc.soft)),
          const SizedBox(height: 6),
          Choices<int>(
            values: const [0, 2, 4, 6, 8],
            selected: j.connectionsLimit ?? 0,
            label: (v) => v == 0 ? 'Auto' : '$v',
            onPick: (v) => widget.store.setConnections(j, v),
          ),
        ],
      ],
    );
  }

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
        _heading('peers', 'People sharing it'),
        const SizedBox(height: 10),
        Panel(
          padding: const EdgeInsets.fromLTRB(12, 14, 12, 14),
          child: Column(
            children: [
              Row(
                children: [
                  _stat('${d.peers}', 'Connected'),
                  _stat('${d.seeds}', 'Have it all'),
                  _stat('${d.knownPeers}', 'Known'),
                  _stat('${list.length}', list.length == 1 ? 'Country' : 'Countries'),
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
                      Text('${s.$2} ${s.$2 == 1 ? 'peer' : 'peers'}', style: fig(11.5, color: Rc.soft)),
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
                  child: Text('No one connected yet', style: txt(12.5, color: Rc.soft)),
                ),
              const SizedBox(height: 4),
              Text('Countries from DB-IP, looked up on this phone', style: txt(10, color: Rc.faint)),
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
              title: Text('Trackers  ${d.trackers.length}', style: txt(13.5, weight: FontWeight.w600)),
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

  Widget _connections(List<rust.Conn> conns) {
    final nets = widget.store.networks;
    final peak = conns.fold<int>(1, (m, c) => c.bytes > m ? c.bytes : m);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _heading('flow', 'Connections'),
        const SizedBox(height: 10),
        for (final c in conns.take(16))
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Row(
              children: [
                SizedBox(
                  width: 22,
                  child: Text('${c.number}', style: fig(11, color: Rc.muted)),
                ),
                SizedBox(
                  width: 70,
                  child: Text(nets.where((n) => n.id == c.network).firstOrNull?.name ?? 'Phone', style: txt(11, color: Rc.soft), maxLines: 1),
                ),
                Expanded(
                  child: FlowBar(
                    value: c.bytes / peak,
                    live: c.open && c.speed > 0,
                    height: 2,
                    colors: [Rc.network(nets.where((n) => n.id == c.network).firstOrNull?.kind ?? 'other'), Rc.n3],
                  ),
                ),
                const SizedBox(width: 10),
                SizedBox(
                  width: 76,
                  child: Text(
                    c.open ? f.speed(c.speed) : f.size(c.bytes),
                    textAlign: TextAlign.right,
                    style: fig(11, color: c.open ? Rc.text : Rc.muted),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _files(List<rust.TorrentFile> files) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      _heading('documents', 'Files  ${files.length}'),
      const SizedBox(height: 10),
      for (final file in files.take(60))
        Padding(
          padding: const EdgeInsets.only(bottom: 7),
          child: Row(
            children: [
              Expanded(
                child: Text(file.name.split('/').last, maxLines: 1, overflow: TextOverflow.ellipsis, style: txt(12.5)),
              ),
              const SizedBox(width: 8),
              Text('${f.size(file.done)} of ${f.size(file.size)}', style: fig(11, color: Rc.soft)),
            ],
          ),
        ),
    ],
  );
}
