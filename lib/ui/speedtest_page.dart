import 'dart:async';

import 'package:flutter/material.dart';

import '../format.dart' as f;
import '../model/store.dart';
import '../platform/native.dart';
import 'gauge.dart';
import 'share_card.dart';
import 'speed_chart.dart';
import 'theme.dart';
import 'widgets.dart';

/// What one network measured.
class NetResult {
  NetResult(this.id, this.name, this.kind);
  final String id, name, kind;
  int ping = 0;
  int down = 0;
  int up = 0;
  final List<double> samples = [];
}

/// The speed test: how fast Wi-Fi, mobile data and Ethernet each are, then all of them at once
/// the way Rustium downloads. The result can be shared as a picture.
class SpeedTestPage extends StatefulWidget {
  const SpeedTestPage({super.key, required this.store});
  final Store store;

  @override
  State<SpeedTestPage> createState() => _SpeedTestPageState();
}

class _SpeedTestPageState extends State<SpeedTestPage> {
  List<Map<String, dynamic>> _nets = const [];
  final Set<String> _picked = {};
  final Map<String, NetResult> _results = {};
  StreamSubscription<Map<String, dynamic>>? _sub;
  bool _running = false;
  String _phase = '';
  String _now = '';
  double _live = 0;
  String? _error;

  @override
  void initState() {
    super.initState();
    _sub = SpeedTest.events().listen(_event);
    _load();
  }

  Future<void> _load() async {
    final nets = await SpeedTest.networks();
    if (!mounted) return;
    setState(() {
      _nets = nets;
      // Mobile data costs money: it is picked only when the user asks.
      _picked
        ..clear()
        ..addAll(nets.where((n) => n['kind'] != 'cell').map((n) => n['id'] as String));
      if (_picked.isEmpty && nets.isNotEmpty) _picked.add(nets.first['id'] as String);
    });
  }

  void _event(Map<String, dynamic> e) {
    final phase = e['phase'] as String? ?? '';
    final id = e['network'] as String? ?? '';
    final bps = (e['bps'] as num?)?.toInt() ?? 0;
    setState(() {
      if (phase == 'done') {
        _running = false;
        _phase = '';
        _live = 0;
        return;
      }
      if (phase == 'error') {
        _error = e['message'] as String?;
        return;
      }
      _phase = phase;
      _now = id;
      final r = _results.putIfAbsent(id, () => NetResult(id, _nameOf(id), _kindOf(id)));
      if (phase == 'ping') r.ping = (e['ping'] as num?)?.toInt() ?? r.ping;
      if (phase == 'down') {
        _live = bps * 8 / 1e6;
        r.samples.add(bps.toDouble());
        if (e['final'] == true) r.down = bps;
      }
      if (phase == 'up') {
        _live = bps * 8 / 1e6;
        if (e['final'] == true) r.up = bps;
      }
    });
  }

  String _nameOf(String id) => id == 'all' ? 'All together' : (_nets.where((n) => n['id'] == id).firstOrNull?['name'] as String? ?? id);
  String _kindOf(String id) => id == 'all' ? 'all' : (_nets.where((n) => n['id'] == id).firstOrNull?['kind'] as String? ?? 'other');

  Future<void> _start() async {
    setState(() {
      _results.clear();
      _error = null;
      _running = true;
    });
    await SpeedTest.start(
      networks: [
        for (final n in _nets)
          if (_picked.contains(n['id'])) n['id'] as String,
      ],
      upload: true,
    );
  }

  @override
  void dispose() {
    _sub?.cancel();
    if (_running) SpeedTest.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final best = _results.values.fold<NetResult?>(null, (b, r) => (b == null || r.down > b.down) ? r : b);
    final shown = _running ? _live : (best?.down ?? 0) * 8 / 1e6;
    final phaseText = switch (_phase) {
      'ping' => 'Ping  ·  ${_nameOf(_now)}',
      'down' => 'Download  ·  ${_nameOf(_now)}',
      'up' => 'Upload  ·  ${_nameOf(_now)}',
      _ => best == null ? 'Tap Start to measure' : 'Fastest: ${best.name}',
    };
    return PageFrame(
      title: 'Speed test',
      subtitle: 'How fast each network really is',
      actions: [
        if (!_running && _results.isNotEmpty)
          IconPill(icon: 'upload', tip: 'Share the result', onTap: () => openShareCard(context, _results.values.toList())),
      ],
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 40),
        children: [
          Panel(
            padding: const EdgeInsets.fromLTRB(12, 16, 12, 16),
            child: Column(
              children: [
                Center(
                  child: SpeedGauge(
                    mbps: shown,
                    label: shown >= 100 ? shown.toStringAsFixed(0) : shown.toStringAsFixed(1),
                    unit: 'Mbps',
                    caption: shown > 0 ? '${f.speed(shown * 1e6 / 8)} for downloads' : null,
                    live: _running,
                  ),
                ),
                Text(phaseText, style: txt(13, color: Rc.soft)),
                const SizedBox(height: 14),
                Wrap(spacing: 6, runSpacing: 6, alignment: WrapAlignment.center, children: [for (final n in _nets) _netChip(n)]),
                if (_picked.contains(_nets.where((n) => n['kind'] == 'cell').firstOrNull?['id'])) ...[
                  const SizedBox(height: 8),
                  Text('Testing mobile data uses up to 150 MB of your plan.', style: txt(11.5, color: Rc.amber)),
                ],
                const SizedBox(height: 14),
                _running
                    ? IconPill(icon: 'close', label: 'Stop', tip: 'Stop the test  Esc', size: 44, onTap: () => SpeedTest.stop())
                    : NeonButton(
                        label: _results.isEmpty ? 'Start' : 'Test again',
                        icon: 'speed',
                        tip: 'Start the test  Enter',
                        onTap: _picked.isEmpty ? null : _start,
                      ),
              ],
            ),
          ),
          if (_error != null)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Text(_error!, style: txt(12.5, color: Rc.red)),
            ),
          const SizedBox(height: 14),
          for (final r in _results.values) _resultCard(r, best),
          const SizedBox(height: 10),
          Text(
            'Measured against Cloudflare\'s speed test servers. Results depend on the phone, its storage and the time of day.',
            style: txt(11, color: Rc.faint),
          ),
        ],
      ),
    );
  }

  Widget _netChip(Map<String, dynamic> n) {
    final id = n['id'] as String;
    final on = _picked.contains(id);
    final icon = switch (n['kind']) {
      'cell' => 'phone',
      'ethernet' => 'ethernet',
      _ => 'wifi',
    };
    return GestureDetector(
      onTap: _running ? null : () => setState(() => on ? _picked.remove(id) : _picked.add(id)),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: on ? Rc.network(n['kind'] as String).withValues(alpha: 0.12) : Rc.raised,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: on ? Rc.network(n['kind'] as String).withValues(alpha: 0.6) : Rc.line),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Glyph(icon, size: 16, dim: !on),
            const SizedBox(width: 7),
            Text(
              n['name'] as String,
              style: txt(13, weight: FontWeight.w500, color: on ? Rc.text : Rc.soft),
            ),
          ],
        ),
      ),
    );
  }

  Widget _resultCard(NetResult r, NetResult? best) {
    final isAll = r.id == 'all';
    final single = _results.values.where((x) => x.id != 'all').fold<int>(0, (m, x) => x.down > m ? x.down : m);
    final boost = isAll && single > 0 && r.down > 0 ? r.down / single : null;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Panel(
        glow: isAll ? Rc.n2 : null,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(r.name, style: txt(14.5, weight: FontWeight.w600)),
                const Spacer(),
                if (boost != null && boost > 1.05) Text('${boost.toStringAsFixed(1)}x faster', style: fig(12.5, color: Rc.n1)),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                _value('Download', r.down == 0 ? '...' : (r.down * 8 / 1e6).toStringAsFixed(1), 'Mbps'),
                if (!isAll) _value('Upload', r.up == 0 ? '...' : (r.up * 8 / 1e6).toStringAsFixed(1), 'Mbps'),
                if (!isAll) _value('Ping', r.ping == 0 ? '...' : '${r.ping}', 'ms'),
              ],
            ),
            if (r.samples.length > 3) ...[const SizedBox(height: 8), SpeedChart(down: r.samples, height: 40, live: false)],
          ],
        ),
      ),
    );
  }

  Widget _value(String label, String v, String unit) => Expanded(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: txt(11, color: Rc.muted)),
        const SizedBox(height: 2),
        Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Text(v, style: fig(20, weight: FontWeight.w700)),
            const SizedBox(width: 3),
            Text(unit, style: fig(10, color: Rc.soft)),
          ],
        ),
      ],
    ),
  );
}
