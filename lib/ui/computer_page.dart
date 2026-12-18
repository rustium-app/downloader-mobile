import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';

import '../format.dart' as f;
import '../model/store.dart';
import '../platform/native.dart';
import '../src/rust/api/computer.dart' as pc;
import 'theme.dart';
import 'widgets.dart';

/// Your computer: send a link from the phone to Rustium Downloader on a computer on the same
/// Wi-Fi, and watch what it is downloading.
class ComputerPage extends StatefulWidget {
  const ComputerPage({super.key, required this.store, this.pairLink});
  final Store store;
  final String? pairLink;

  @override
  State<ComputerPage> createState() => _ComputerPageState();
}

class _ComputerPageState extends State<ComputerPage> {
  pc.Computer? _pc;
  pc.RemoteStatus? _status;
  String? _error;
  bool _sending = false;
  Timer? _t;
  final _link = TextEditingController();
  final _pair = TextEditingController();

  File get _file => File('${widget.store.dataDir}/computer.json');

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    if (widget.pairLink != null) {
      await _pairWith(widget.pairLink!);
      return;
    }
    try {
      if (await _file.exists()) {
        final m = jsonDecode(await _file.readAsString()) as Map<String, dynamic>;
        setState(() => _pc = pc.Computer(host: m['host'] as String, key: m['key'] as String, name: m['name'] as String));
        _watch();
      }
    } catch (_) {}
  }

  Future<void> _pairWith(String link) async {
    try {
      final c = await pc.computerFromLink(link: link);
      await _file.writeAsString(jsonEncode({'host': c.host, 'key': c.key, 'name': c.name}));
      setState(() {
        _pc = c;
        _error = null;
      });
      _watch();
    } catch (e) {
      setState(() => _error = _clean(e));
    }
  }

  void _watch() {
    _t?.cancel();
    _refresh();
    _t = Timer.periodic(const Duration(seconds: 2), (_) => _refresh());
  }

  Future<void> _refresh() async {
    final c = _pc;
    if (c == null) return;
    try {
      final s = await pc.computerStatus(computer: c);
      if (mounted) setState(() {
        _status = s;
        _error = null;
      });
    } catch (e) {
      if (mounted) setState(() => _error = _clean(e));
    }
  }

  String _clean(Object e) => '$e'.replaceFirst('AnyhowException(', '').replaceAll(RegExp(r'\)$'), '').split('\n').first;

  Future<void> _send() async {
    final c = _pc;
    final url = _link.text.trim();
    if (c == null || url.isEmpty) return;
    setState(() => _sending = true);
    try {
      await pc.computerSend(computer: c, url: url);
      _link.clear();
      if (mounted) toast(context, 'Sent to ${c.name}');
      _refresh();
    } catch (e) {
      if (mounted) toast(context, _clean(e));
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  Future<void> _forget() async {
    _t?.cancel();
    if (await _file.exists()) await _file.delete();
    setState(() {
      _pc = null;
      _status = null;
    });
  }

  @override
  void dispose() {
    _t?.cancel();
    _link.dispose();
    _pair.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
          backgroundColor: Rc.page,
          surfaceTintColor: Colors.transparent,
          leading: IconButton(tooltip: 'Back  Esc', icon: const Glyph('left', size: 18), onPressed: () => Navigator.pop(context)),
          title: const Text('Your computer', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
          actions: [
            if (_pc != null) Padding(padding: const EdgeInsets.only(right: 10), child: IconPill(icon: 'close', tip: 'Forget this computer', onTap: _forget)),
          ],
        ),
        body: _pc == null ? _pairView() : _linkedView(),
      );

  Widget _pairView() => ListView(padding: const EdgeInsets.fromLTRB(18, 8, 18, 30), children: [
        Panel(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Row(children: [Glyph('screens', size: 18), SizedBox(width: 10), Text('Pair with your computer', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600))]),
            const SizedBox(height: 10),
            for (final (i, t) in const [
              'Open Rustium Downloader on the computer.',
              'Choose Phone in the menu, then Show code.',
              'Scan the code with this phone\'s camera.',
            ].indexed)
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  SizedBox(width: 18, child: Text('${i + 1}', style: fig(12, color: Rc.n2))),
                  Expanded(child: Text(t, style: const TextStyle(fontSize: 12.5, color: Rc.soft))),
                ]),
              ),
            const SizedBox(height: 4),
            const Text('Both must be on the same Wi-Fi. Nothing goes through the internet.', style: TextStyle(fontSize: 11.5, color: Rc.muted)),
          ]),
        ),
        const SizedBox(height: 14),
        const Text('Or paste the pairing link', style: TextStyle(fontSize: 12.5, color: Rc.soft)),
        const SizedBox(height: 8),
        _field(_pair, 'rustium://pair?...', 'link', () => _pairWith(_pair.text)),
        if (_error != null) Padding(padding: const EdgeInsets.only(top: 10), child: Text(_error!, style: const TextStyle(color: Rc.red, fontSize: 12))),
        const SizedBox(height: 14),
        Align(alignment: Alignment.centerRight, child: NeonButton(label: 'Pair', icon: 'link', tip: 'Pair  Enter', height: 42, onTap: () => _pairWith(_pair.text))),
      ]);

  Widget _linkedView() {
    final s = _status;
    return ListView(padding: const EdgeInsets.fromLTRB(18, 8, 18, 30), children: [
      Panel(
        glow: _error == null && s != null ? Rc.n2 : null,
        child: Row(children: [
          const Glyph('screens', size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(s?.name ?? _pc!.name, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
              const SizedBox(height: 2),
              Text(_error ?? (s == null ? 'Connecting' : '${s.items.where((i) => i.state == 'downloading').length} downloading'),
                  style: TextStyle(fontSize: 11.5, color: _error == null ? Rc.soft : Rc.amber)),
            ]),
          ),
          if (s != null) Text(f.speed(s.down), style: fig(14, color: Rc.n2)),
        ]),
      ),
      const SizedBox(height: 14),
      _field(_link, 'Send a link to the computer', 'upload', _send),
      const SizedBox(height: 10),
      Row(children: [
        IconPill(icon: 'paste', label: 'Paste', tip: 'Paste link  ${key('Mod+V')}', size: 38, onTap: () async {
          final t = await Native.clipboardLink();
          if (t != null) _link.text = f.firstLink(t) ?? t.trim();
        }),
        const Spacer(),
        NeonButton(label: _sending ? 'Sending' : 'Send', icon: 'upload', tip: 'Send to computer  Enter', height: 40, onTap: _sending ? null : _send),
      ]),
      const SizedBox(height: 18),
      if (s != null && s.items.isNotEmpty) ...[
        const Text('On the computer', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600)),
        const SizedBox(height: 8),
        for (final i in s.items.take(50))
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 7),
            child: Row(children: [
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(i.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
                  if (i.state != 'done') ...[
                    const SizedBox(height: 3),
                    FlowBar(value: (i.total ?? 0) == 0 ? 0 : i.done / i.total!, live: i.state == 'downloading', height: 2),
                  ],
                  Text(
                    i.state == 'done'
                        ? f.size(i.total ?? i.done)
                        : [i.total == null ? f.size(i.done) : '${f.size(i.done)} of ${f.size(i.total)}', if (i.state == 'downloading') f.speed(i.speed), if (i.eta != null) '${f.eta(i.eta)} left'].join('  ·  '),
                    style: fig(11, color: Rc.soft, weight: FontWeight.w400),
                  ),
                ]),
              ),
              const SizedBox(width: 8),
              if (i.state == 'downloading' || i.state == 'queued')
                IconPill(icon: 'pause', tip: 'Pause on the computer', size: 30, onTap: () => pc.computerPause(computer: _pc!, id: i.id).then((_) => _refresh()))
              else if (i.state == 'paused' || i.state == 'failed')
                IconPill(icon: 'resume', tip: 'Resume on the computer', size: 30, onTap: () => pc.computerResume(computer: _pc!, id: i.id).then((_) => _refresh())),
            ]),
          ),
      ],
    ]);
  }

  Widget _field(TextEditingController c, String hint, String icon, VoidCallback onGo) => Container(
        decoration: BoxDecoration(color: Rc.sunk, borderRadius: BorderRadius.circular(12), border: Border.all(color: Rc.lineStrong)),
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: Row(children: [
          Glyph(icon, size: 18),
          const SizedBox(width: 10),
          Expanded(
            child: TextField(
              controller: c,
              keyboardType: TextInputType.url,
              style: const TextStyle(fontSize: 13.5),
              decoration: InputDecoration(border: InputBorder.none, hintText: hint, hintStyle: const TextStyle(color: Rc.muted)),
              onSubmitted: (_) => onGo(),
            ),
          ),
        ]),
      );
}
