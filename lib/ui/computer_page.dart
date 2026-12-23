import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../format.dart' as f;
import '../l10n/l10n.dart';
import '../model/store.dart';
import '../platform/native.dart';
import '../src/rust/api/computer.dart' as pc;
import 'theme.dart';
import 'widgets.dart';

/// Your computer: send a link from the phone to Rustium Downloader on a computer on the same
/// Wi-Fi, and watch what it is downloading.

/// Settings shows "Your computer": the computer app answers the phone link (protocol v1 in
/// rust/src/api/computer.rs; the computer's side is rustium crates/phonelink).
const computerLinkReady = true;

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
    if (widget.pairLink != null) return _pairWith(widget.pairLink!);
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
      // The first call claims the code: from then on the computer knows this phone.
      final first = await pc.computerStatus(computer: c);
      await _file.writeAsString(jsonEncode({'host': c.host, 'key': c.key, 'name': c.name}));
      if (!mounted) return;
      setState(() {
        _pc = c;
        _status = first;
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
      if (mounted) {
        setState(() {
          _status = s;
          _error = null;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _error = _clean(e));
    }
  }

  /// The link's errors (rust/src/api/computer.rs) in the app's language; a computer's own
  /// explanation of a bad link stays as it said it.
  String _clean(Object e) {
    final t = '$e'.replaceFirst('AnyhowException(', '').replaceAll(RegExp(r'\)$'), '').split('\n').first;
    final l = context.l;
    if (t.contains('did not answer') || t.contains('Cannot find') || t.contains('os error')) return l.computerNoAnswer;
    if (t.contains('no longer knows this phone')) return l.computerForgotten;
    if (t.contains('Update Rustium Downloader on the computer')) return l.computerNeedsNewer;
    if (t.contains('Update Rustium Downloader on this phone')) return l.computerPhoneTooOld;
    if (t.contains('not a Rustium pairing code') || t.contains('The code has no')) return l.computerNotACode;
    return t;
  }

  Future<void> _send() async {
    final c = _pc;
    final url = _link.text.trim();
    if (c == null || url.isEmpty) return;
    setState(() => _sending = true);
    try {
      await pc.computerSend(computer: c, url: url);
      _link.clear();
      if (mounted) toast(context, context.l.computerSentTo(c.name));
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
  Widget build(BuildContext context) => CallbackShortcuts(
    bindings: {const SingleActivator(LogicalKeyboardKey.escape): () => Navigator.maybePop(context)},
    child: PageFrame(
      title: context.l.computerTitle,
      subtitle: context.l.computerSubtitle,
      actions: [if (_pc != null) TopIcon(icon: 'close', tip: context.l.computerForget, onTap: _forget)],
      child: _pc == null ? _pairView() : _linkedView(),
    ),
  );

  Widget _pairView() => ListView(
    padding: const EdgeInsets.fromLTRB(16, 4, 16, 40),
    children: [
      for (final (i, step) in [
        (context.l.computerStep1, context.l.computerStep1Sub),
        (context.l.computerStep2, context.l.computerStep2Sub),
        (context.l.computerStep3, context.l.computerStep3Sub),
      ].indexed)
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Panel(
            padding: EdgeInsets.zero,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  height: 150,
                  width: double.infinity,
                  child: ClipRRect(
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(14)),
                    child: CustomPaint(painter: _StepArt(i)),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${i + 1}',
                        style: fig(18, weight: FontWeight.w700, color: Rc.n2),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(step.$1, style: txt(14.5, weight: FontWeight.w600)),
                            const SizedBox(height: 3),
                            Text(step.$2, style: txt(12.5, color: Rc.soft)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      Text(context.l.computerRememberHint, style: txt(12, color: Rc.muted)),
      const SizedBox(height: 14),
      Text(context.l.computerPastePairingLink, style: txt(12.5, color: Rc.soft)),
      const SizedBox(height: 8),
      _field(_pair, 'rustium://pair?...', 'link', () => _pairWith(_pair.text)),
      if (_error != null)
        Padding(
          padding: const EdgeInsets.only(top: 10),
          child: Text(_error!, style: txt(12, color: Rc.red)),
        ),
      const SizedBox(height: 14),
      NeonButton(label: context.l.computerPair, icon: 'tick', tip: '${context.l.computerPair}  Enter', expand: true, onTap: () => _pairWith(_pair.text)),
    ],
  );

  Widget _linkedView() {
    final l = context.l;
    final s = _status;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 40),
      children: [
        Panel(
          glow: _error == null && s != null ? Rc.n2 : null,
          child: Row(
            children: [
              const Glyph('screens', size: 20),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(s?.name ?? _pc!.name, style: txt(14.5, weight: FontWeight.w600)),
                    const SizedBox(height: 2),
                    Text(
                      _error ?? (s == null ? l.computerConnecting : l.computerDownloadingCount(s.items.where((i) => i.state == 'downloading').length)),
                      style: txt(12, color: _error == null ? Rc.soft : Rc.amber),
                    ),
                  ],
                ),
              ),
              if (s != null) Text(f.speed(s.down), style: fig(14, color: Rc.n2)),
            ],
          ),
        ),
        const SizedBox(height: 14),
        _field(_link, l.computerSendLinkHint, 'upload', _send),
        const SizedBox(height: 10),
        Row(
          children: [
            IconPill(
              icon: 'paste',
              label: l.commonPaste,
              tip: '${l.computerPasteLink}  ${key('Mod+V')}',
              size: 40,
              onTap: () async {
                final t = await Native.clipboardLink();
                if (t != null) _link.text = f.firstLink(t) ?? t.trim();
              },
            ),
            const Spacer(),
            NeonButton(
              label: _sending ? l.computerSending : l.commonSend,
              icon: 'download',
              tip: '${l.computerSendTip}  Enter',
              height: 42,
              onTap: _sending ? null : _send,
            ),
          ],
        ),
        const SizedBox(height: 18),
        if (s != null && s.items.isNotEmpty) ...[
          Text(l.computerOnTheComputer, style: txt(13.5, weight: FontWeight.w600)),
          const SizedBox(height: 8),
          for (final i in s.items.take(50))
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 7),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          i.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: txt(13.5, weight: FontWeight.w500),
                        ),
                        if (i.state != 'done') ...[
                          const SizedBox(height: 3),
                          FlowBar(value: (i.total ?? 0) == 0 ? 0 : i.done / i.total!, live: i.state == 'downloading', height: 2),
                        ],
                        Text(
                          i.state == 'done'
                              ? f.size(i.total ?? i.done)
                              : [
                                  i.total == null ? f.size(i.done) : l.computerSizeOf(f.size(i.done), f.size(i.total)),
                                  if (i.state == 'downloading') f.speed(i.speed),
                                  if (i.eta != null) l.computerTimeLeft(f.eta(i.eta)),
                                ].join('  ·  '),
                          style: fig(11, color: Rc.soft, weight: FontWeight.w400),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  if (i.state == 'downloading' || i.state == 'queued')
                    IconPill(
                      icon: 'pause',
                      label: l.commonPause,
                      tip: l.computerPauseTip,
                      size: 32,
                      onTap: () => pc.computerPause(computer: _pc!, id: i.id).then((_) => _refresh()),
                    )
                  else if (i.state == 'paused' || i.state == 'failed')
                    IconPill(
                      icon: 'resume',
                      label: l.commonResume,
                      tip: l.computerResumeTip,
                      size: 32,
                      onTap: () => pc.computerResume(computer: _pc!, id: i.id).then((_) => _refresh()),
                    ),
                ],
              ),
            ),
        ],
      ],
    );
  }

  Widget _field(TextEditingController c, String hint, String icon, VoidCallback onGo) => Container(
    decoration: BoxDecoration(
      color: Rc.sunk,
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: Rc.lineStrong),
    ),
    padding: const EdgeInsets.symmetric(horizontal: 12),
    child: Row(
      children: [
        Glyph(icon, size: 18),
        const SizedBox(width: 10),
        Expanded(
          child: TextField(
            controller: c,
            keyboardType: TextInputType.url,
            style: txt(14),
            decoration: InputDecoration(
              border: InputBorder.none,
              hintText: hint,
              hintStyle: txt(14, color: Rc.muted),
            ),
            onSubmitted: (_) => onGo(),
          ),
        ),
      ],
    ),
  );
}

/// The tutorial pictures, drawn in thin neon lines: a laptop with the Phone menu, the laptop
/// showing a code, a phone camera reading it.
class _StepArt extends CustomPainter {
  _StepArt(this.step);
  final int step;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = const Color(0xFF040406));
    final glow = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;
    final shader = Rc.rampGradient().createShader(Offset.zero & size);
    glow.shader = shader;
    line.shader = shader;
    void stroke(Path p) {
      canvas.drawPath(p, glow..color = Colors.white.withValues(alpha: 0.35));
      canvas.drawPath(p, line);
    }

    final cx = size.width / 2, cy = size.height / 2;
    if (step < 2) {
      // Laptop.
      final screen = RRect.fromRectAndRadius(Rect.fromCenter(center: Offset(cx, cy - 10), width: 170, height: 100), const Radius.circular(6));
      stroke(Path()..addRRect(screen));
      stroke(
        Path()
          ..moveTo(cx - 105, cy + 48)
          ..lineTo(cx + 105, cy + 48)
          ..lineTo(cx + 92, cy + 40)
          ..lineTo(cx - 92, cy + 40)
          ..close(),
      );
      if (step == 0) {
        // A menu with one lit row.
        final menu = RRect.fromRectAndRadius(Rect.fromLTWH(cx + 10, cy - 52, 64, 62), const Radius.circular(4));
        stroke(Path()..addRRect(menu));
        for (var k = 0; k < 4; k++) {
          canvas.drawRect(Rect.fromLTWH(cx + 18, cy - 44 + k * 14.0, k == 2 ? 46 : 36, 3), Paint()..color = k == 2 ? Rc.n2 : const Color(0x55FFFFFF));
        }
      } else {
        _qr(canvas, Offset(cx, cy - 10), 54);
      }
    } else {
      // Phone with a camera frame over a code.
      final phone = RRect.fromRectAndRadius(Rect.fromCenter(center: Offset(cx, cy), width: 76, height: 132), const Radius.circular(14));
      stroke(Path()..addRRect(phone));
      _qr(canvas, Offset(cx, cy), 40);
      final s = 30.0;
      final corners = Path();
      for (final (dx, dy) in [(-1.0, -1.0), (1.0, -1.0), (1.0, 1.0), (-1.0, 1.0)]) {
        final x = cx + dx * s, y = cy + dy * s;
        corners
          ..moveTo(x, y - dy * 10)
          ..lineTo(x, y)
          ..lineTo(x - dx * 10, y);
      }
      stroke(corners);
    }
  }

  void _qr(Canvas canvas, Offset c, double side) {
    final cell = side / 9;
    final p = Paint()..color = const Color(0xCCFFFFFF);
    const pattern = ['111101111', '100101001', '101111101', '111010111', '010111010', '111001101', '100110001', '101011101', '111101111'];
    for (var y = 0; y < 9; y++) {
      for (var x = 0; x < 9; x++) {
        if (pattern[y][x] == '1') canvas.drawRect(Rect.fromLTWH(c.dx - side / 2 + x * cell, c.dy - side / 2 + y * cell, cell * 0.9, cell * 0.9), p);
      }
    }
  }

  @override
  bool shouldRepaint(_StepArt o) => o.step != step;
}
