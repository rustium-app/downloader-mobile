import 'dart:async';
import 'dart:io' show Platform;

import 'package:flutter/material.dart';

import '../format.dart' as f;
import '../model/store.dart';
import '../platform/native.dart';
import '../src/rust/api/engine.dart' as rust;
import 'theme.dart';
import 'tv_sheet.dart';
import 'widgets.dart';

Future<void> openDetails(BuildContext context, Store store, String key) =>
    showSheet(context, (_) => _Details(store: store, jobKey: key));

class _Details extends StatefulWidget {
  const _Details({required this.store, required this.jobKey});
  final Store store;
  final String jobKey;

  @override
  State<_Details> createState() => _DetailsState();
}

class _DetailsState extends State<_Details> {
  rust.Details? _d;
  Timer? _t;

  @override
  void initState() {
    super.initState();
    _poll();
    _t = Timer.periodic(const Duration(milliseconds: 700), (_) => _poll());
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
          if (j == null) return const SizedBox(height: 120, child: Center(child: Text('This download is gone', style: TextStyle(color: Rc.soft))));
          return ConstrainedBox(
            constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.86),
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(18, 0, 18, 22),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                SheetHead(title: j.name, subtitle: _stateText(j)),
                const SizedBox(height: 14),
                if (!j.finished && _d != null && _d!.cells.isNotEmpty) ...[_ChunkMap(cells: _d!.cells), const SizedBox(height: 6), _legend(j), const SizedBox(height: 14)],
                if (!j.finished && (_d == null || _d!.cells.isEmpty)) ...[FlowBar(value: j.share, live: j.running, indeterminate: j.running && j.total == null), const SizedBox(height: 14)],
                _grid(j),
                if (_d != null && _d!.connections.isNotEmpty && j.source == 'web') ...[const SizedBox(height: 16), _connections(_d!.connections)],
                if (_d != null && _d!.files.length > 1) ...[const SizedBox(height: 16), _files(_d!.files)],
                const SizedBox(height: 18),
                _actions(context, j),
                if (j.runner == Runner.engine && j.source == 'web' && !j.finished) ...[const SizedBox(height: 16), _connectionPicker(j)],
              ]),
            ),
          );
        },
      );

  String _stateText(Job j) => switch (j.state) {
        'done' => 'Finished  ·  ${f.size(j.total ?? j.done)}',
        'failed' => 'Stopped: ${j.error ?? 'unknown error'}',
        'paused' => 'Paused at ${f.percent(j.share)}',
        'queued' => 'Waiting',
        'checking' => 'Checking',
        _ => 'Downloading  ·  ${f.percent(j.share)}',
      };

  Widget _legend(Job j) => Row(children: [
        _dot(Rc.n3, 'Done'),
        _dot(Rc.n1, 'Arriving now'),
        _dot(const Color(0xFF2A2A2E), 'Not yet'),
        const Spacer(),
        Text(j.source == 'torrent' ? '${_d!.peers} peers' : 'Split across ${j.connections} connections', style: const TextStyle(fontSize: 11, color: Rc.muted)),
      ]);

  Widget _dot(Color c, String label) => Padding(
        padding: const EdgeInsets.only(right: 12),
        child: Row(children: [
          Container(width: 7, height: 7, decoration: BoxDecoration(color: c, borderRadius: BorderRadius.circular(2))),
          const SizedBox(width: 5),
          Text(label, style: const TextStyle(fontSize: 11, color: Rc.soft)),
        ]),
      );

  Widget _grid(Job j) {
    final d = _d;
    final usedNets = j.shares.where((s) => s.bytes > 0).map((s) => widget.store.networks.where((n) => n.id == s.network).firstOrNull?.name ?? s.network).toList();
    final cells = <(String, String, String)>[
      ('download', 'Downloaded', j.total == null ? f.size(j.done) : '${f.size(j.done)} of ${f.size(j.total)}'),
      if (!j.finished) ('speed', 'Speed', f.speed(j.speed)),
      if (!j.finished) ('hourglass', 'Time left', j.eta == null ? 'Working it out' : f.eta(j.eta)),
      if (j.source == 'torrent') ('peers', 'Peers', '${d?.peers ?? j.peers} of ${d?.knownPeers ?? 0} known'),
      if (j.source == 'torrent' && (d?.uploaded ?? 0) > 0) ('upload', 'Shared back', f.size(d!.uploaded)),
      if (j.source == 'web') ('connections', 'Connections', '${j.connections}'),
      if (j.source != 'video') ('wifi', 'Networks', usedNets.isEmpty ? 'None yet' : usedNets.join(' + ')),
      if (d?.host != null) ('globe', 'Server', d!.host!),
      if (j.source == 'web') ('resume', 'Pause and resume', j.resumable ? 'Supported' : 'Starts again'),
      ('added', 'Added', f.ago(j.addedAt)),
    ];
    return Panel(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 4),
      child: Wrap(children: [
        for (final c in cells)
          FractionallySizedBox(
            widthFactor: 0.5,
            child: Padding(
              padding: const EdgeInsets.only(bottom: 12, right: 8),
              child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Padding(padding: const EdgeInsets.only(top: 1), child: Glyph(c.$1, size: 14)),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(c.$2, style: const TextStyle(fontSize: 11, color: Rc.muted)),
                    const SizedBox(height: 2),
                    Text(c.$3, style: fig(12.5), maxLines: 2, overflow: TextOverflow.ellipsis),
                  ]),
                ),
              ]),
            ),
          ),
      ]),
    );
  }

  Widget _connections(List<rust.Conn> conns) {
    final nets = widget.store.networks;
    final peak = conns.fold<int>(1, (m, c) => c.bytes > m ? c.bytes : m);
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Text('Connections', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600)),
      const SizedBox(height: 8),
      for (final c in conns.take(16))
        Padding(
          padding: const EdgeInsets.only(bottom: 5),
          child: Row(children: [
            SizedBox(width: 20, child: Text('${c.number}', style: fig(11, color: Rc.muted))),
            Expanded(
              child: FlowBar(
                value: c.bytes / peak,
                live: c.open && c.speed > 0,
                height: 2,
                colors: [Rc.network(nets.where((n) => n.id == c.network).firstOrNull?.kind ?? 'other'), Rc.n3],
              ),
            ),
            const SizedBox(width: 10),
            SizedBox(width: 76, child: Text(c.open ? f.speed(c.speed) : f.size(c.bytes), textAlign: TextAlign.right, style: fig(11, color: c.open ? Rc.text : Rc.muted))),
          ]),
        ),
    ]);
  }

  Widget _files(List<rust.TorrentFile> files) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('Files  ${files.length}', style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600)),
        const SizedBox(height: 8),
        for (final file in files.take(40))
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Row(children: [
              Expanded(child: Text(file.name.split('/').last, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12))),
              const SizedBox(width: 8),
              Text('${f.size(file.done)} of ${f.size(file.size)}', style: fig(11, color: Rc.soft)),
            ]),
          ),
      ]);

  Widget _actions(BuildContext context, Job j) {
    final s = widget.store;
    final canTv = j.finished && !Platform.isIOS && (j.kind == 'video' || j.kind == 'music' || j.kind == 'image');
    return Wrap(spacing: 8, runSpacing: 8, children: [
      if (j.finished) ...[
        IconPill(icon: 'open', label: Platform.isIOS ? 'Play' : 'Open', tip: 'Open  ${key('Mod+O')}', size: 38, onTap: () => Platform.isIOS ? Native.play(j.path) : Native.open(j.path)),
        if (canTv) IconPill(icon: 'tv', label: 'On TV', tip: 'Play on TV  ${key('Mod+T')}', size: 38, onTap: () => openTv(context, s, j)),
        IconPill(icon: 'upload', label: 'Share', tip: 'Share  ${key('Mod+Shift+S')}', size: 38, onTap: () => Native.share(j.path)),
      ] else if (j.running || j.state == 'queued')
        IconPill(icon: 'pause', label: 'Pause', tip: 'Pause  Space', size: 38, tint: Rc.amber, filled: true, onTap: () => s.pause(j))
      else
        IconPill(icon: j.failed ? 'retry' : 'resume', label: j.failed ? 'Try again' : 'Resume', tip: 'Resume  Space', size: 38, tint: Rc.n1, filled: true, onTap: () => s.resume(j)),
      if (j.runner == Runner.engine && j.state == 'queued')
        IconPill(icon: 'force', label: 'Start now', tip: 'Start now  ${key('Mod+Enter')}', size: 38, onTap: () => rust.forceStart(id: j.engineId!)),
      if (j.runner == Runner.engine && j.source == 'torrent' && !j.finished)
        IconPill(icon: 'reconnect', label: 'Find peers', tip: 'Find peers again  ${key('Mod+R')}', size: 38, onTap: () => rust.reconnect(id: j.engineId!)),
      IconPill(icon: 'trash', label: 'Remove', tip: 'Remove  Delete', size: 38, onTap: () => _confirmRemove(context, j)),
    ]);
  }

  Widget _connectionPicker(Job j) => Row(children: [
        const Glyph('connections', size: 14),
        const SizedBox(width: 8),
        const Expanded(child: Text('Connections for this file', style: TextStyle(fontSize: 12.5))),
        for (final n in const [0, 2, 4, 6, 8])
          Padding(
            padding: const EdgeInsets.only(left: 4),
            child: Tooltip(
              message: n == 0 ? 'Automatic' : '$n connections',
              child: GestureDetector(
                onTap: () => rust.setConnections(id: j.engineId!, connections: n),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  width: 34,
                  height: 28,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: (j.connectionsLimit ?? 0) == n ? Rc.n2.withValues(alpha: 0.12) : Rc.raised,
                    borderRadius: BorderRadius.circular(7),
                    border: Border.all(color: (j.connectionsLimit ?? 0) == n ? Rc.n2.withValues(alpha: 0.6) : Rc.line),
                  ),
                  child: Text(n == 0 ? 'Auto' : '$n', style: fig(n == 0 ? 10 : 12)),
                ),
              ),
            ),
          ),
      ]);

  Future<void> _confirmRemove(BuildContext context, Job j) async {
    final choice = await showDialog<int>(
      context: context,
      builder: (c) => AlertDialog(
        backgroundColor: Rc.raised,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14), side: const BorderSide(color: Rc.lineStrong)),
        title: const Text('Remove this download?', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
        content: Text(j.finished ? 'Keep the file on the phone, or delete it too.' : 'The part downloaded so far is deleted.', style: const TextStyle(color: Rc.soft, fontSize: 13)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, 0), child: const Text('Cancel', style: TextStyle(color: Rc.soft))),
          if (j.finished) TextButton(onPressed: () => Navigator.pop(c, 1), child: const Text('Keep file', style: TextStyle(color: Rc.text))),
          TextButton(onPressed: () => Navigator.pop(c, 2), child: Text(j.finished ? 'Delete file' : 'Remove', style: const TextStyle(color: Rc.red))),
        ],
      ),
    );
    if (choice == null || choice == 0) return;
    await widget.store.remove(j, deleteFile: choice == 2);
    if (context.mounted) Navigator.of(context).pop();
  }
}

/// The file as equal slices: lit where it is on disk, brighter where data is arriving.
class _ChunkMap extends StatelessWidget {
  const _ChunkMap({required this.cells});
  final List<rust.Cell> cells;

  @override
  Widget build(BuildContext context) => SizedBox(
        height: 30,
        child: CustomPaint(painter: _MapPainter(cells), size: const Size(double.infinity, 30)),
      );
}

class _MapPainter extends CustomPainter {
  _MapPainter(this.cells);
  final List<rust.Cell> cells;

  @override
  void paint(Canvas canvas, Size size) {
    const rows = 2;
    final perRow = (cells.length / rows).ceil();
    final w = size.width / perRow;
    final h = (size.height - 4) / rows;
    for (var i = 0; i < cells.length; i++) {
      final c = cells[i];
      final r = Rect.fromLTWH((i % perRow) * w + 0.6, (i ~/ perRow) * (h + 4), w - 1.2, h);
      final color = c.stalled
          ? Rc.amber
          : c.active
              ? Rc.n1
              : Color.lerp(const Color(0xFF2A2A2E), Rc.n3, c.done)!;
      if (c.active) {
        canvas.drawRRect(RRect.fromRectAndRadius(r.inflate(1), const Radius.circular(2)), Paint()
          ..color = Rc.n1.withValues(alpha: 0.5)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3));
      }
      canvas.drawRRect(RRect.fromRectAndRadius(r, const Radius.circular(1.5)), Paint()..color = color);
    }
  }

  @override
  bool shouldRepaint(_MapPainter o) => true;
}
