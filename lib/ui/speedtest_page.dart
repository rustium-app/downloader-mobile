import 'dart:async';
import 'dart:io' show Platform;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../format.dart' as f;
import '../l10n/l10n.dart';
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

/// The speed test as its own page (opened from Settings).
class SpeedTestPage extends StatelessWidget {
  const SpeedTestPage({super.key, required this.store});
  final Store store;

  @override
  Widget build(BuildContext context) => PageFrame(title: context.l.speedTestTitle, subtitle: context.l.speedTestSubtitle, child: SpeedTestBody(store: store));
}

/// The speed test: the user picks all networks together, the way Rustium downloads, or one
/// network alone; the result can be shared as a picture.
class SpeedTestBody extends StatefulWidget {
  const SpeedTestBody({super.key, required this.store});
  final Store store;

  @override
  State<SpeedTestBody> createState() => _SpeedTestBodyState();
}

class _SpeedTestBodyState extends State<SpeedTestBody> {
  List<Map<String, dynamic>> _nets = const [];
  bool _together = true;
  String? _alone;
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
      _alone = nets.where((n) => n['kind'] != 'cell').firstOrNull?['id'] as String? ?? (nets.isEmpty ? null : nets.first['id'] as String);
      // One network only (an iPhone, or a phone on Wi-Fi alone): nothing to put together.
      if (nets.length < 2) _together = false;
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
        HapticFeedback.mediumImpact();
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

  String _nameOf(String id) {
    if (id == 'all') return context.l.speedTestAllTogether;
    final n = _nets.where((n) => n['id'] == id).firstOrNull;
    return n == null ? id : _netName(n);
  }

  /// The phone names its networks in English: show them in the app's language, by kind.
  String _netName(Map<String, dynamic> n) => switch (n['kind']) {
    'wifi' => context.l.commonWifi,
    'cell' => context.l.commonMobileData,
    'ethernet' => context.l.commonEthernet,
    _ => n['name'] as String? ?? n['id'] as String,
  };

  String _kindOf(String id) => id == 'all' ? 'all' : (_nets.where((n) => n['id'] == id).firstOrNull?['kind'] as String? ?? 'other');

  Future<void> _start() async {
    final ids = _together ? [for (final n in _nets) n['id'] as String] : [?_alone];
    if (ids.isEmpty) return;
    setState(() {
      _results.clear();
      _error = null;
      _running = true;
    });
    await SpeedTest.start(networks: ids, upload: true, together: _together);
  }

  @override
  void dispose() {
    _sub?.cancel();
    if (_running) SpeedTest.stop();
    super.dispose();
  }

  bool get _usesCell => _together ? _nets.any((n) => n['kind'] == 'cell') : _kindOf(_alone ?? '') == 'cell';

  @override
  Widget build(BuildContext context) {
    final best = _results.values.fold<NetResult?>(null, (b, r) => (b == null || r.down > b.down) ? r : b);
    final shown = _running ? _live : (best?.down ?? 0) * 8 / 1e6;
    final l = context.l;
    final phaseText = switch (_phase) {
      'ping' => '${l.commonPing}  ·  ${_nameOf(_now)}',
      'down' => '${l.commonDownload}  ·  ${_nameOf(_now)}',
      'up' => '${l.commonUpload}  ·  ${_nameOf(_now)}',
      _ => best == null ? (_nets.length > 1 ? l.speedTestChooseHow : l.speedTestTapStart) : l.speedTestResult(best.name),
    };
    return ListView(padding: const EdgeInsets.fromLTRB(16, 4, 16, 30), children: [
      Panel(
        padding: const EdgeInsets.fromLTRB(12, 16, 12, 16),
        child: Column(children: [
          Center(
            child: SpeedGauge(
              mbps: shown,
              label: shown >= 100 ? shown.toStringAsFixed(0) : shown.toStringAsFixed(1),
              unit: l.unitMbps,
              caption: shown > 0 ? l.speedTestSpeedForDownloads(f.speed(shown * 1e6 / 8)) : null,
              live: _running,
            ),
          ),
          Text(phaseText, style: txt(13, color: Rc.soft)),
          const SizedBox(height: 14),
          if (!Platform.isIOS && _nets.length > 1) _modeSwitch(),
          if (!_together && _nets.length > 1) ...[
            const SizedBox(height: 10),
            Wrap(spacing: 6, runSpacing: 6, alignment: WrapAlignment.center, children: [for (final n in _nets) _netChip(n)]),
          ],
          if (_usesCell) ...[
            const SizedBox(height: 8),
            Text(l.speedTestMobileDataUse(_together ? 400 : 180), style: txt(11.5, color: Rc.amber)),
          ],
          const SizedBox(height: 14),
          _running
              ? IconPill(icon: 'close', label: l.speedTestStop, tip: '${l.speedTestStopTip}  Esc', size: 44, onTap: () => SpeedTest.stop())
              : NeonButton(label: _results.isEmpty ? l.speedTestStart : l.speedTestAgain, icon: 'flow', tip: '${l.speedTestStartTip}  Enter', onTap: _nets.isEmpty ? null : _start),
        ]),
      ),
      if (_error != null) Padding(padding: const EdgeInsets.only(top: 12), child: Text(_error!, style: txt(12.5, color: Rc.red))),
      const SizedBox(height: 14),
      for (final r in _results.values) _resultCard(r),
      if (!_running && _results.isNotEmpty) ...[
        const SizedBox(height: 4),
        NeonButton(
          label: l.speedTestShare,
          icon: 'upload',
          expand: true,
          tip: l.speedTestShareTip,
          // Only results that measured something go on the card.
          onTap: _results.values.any((r) => r.down > 0) ? () => openShareCard(context, _results.values.where((r) => r.down > 0).toList()) : null,
        ),
      ],
      const SizedBox(height: 12),
      Text(l.speedTestFootnote, style: txt(11, color: Rc.faint)),
    ]);
  }

  /// All networks together (the way Rustium downloads) or one network alone.
  Widget _modeSwitch() {
    Widget half(bool together, String icon, String label, String sub) {
      final on = _together == together;
      return Expanded(
        child: GestureDetector(
          onTap: _running
              ? null
              : () {
                  HapticFeedback.selectionClick();
                  setState(() => _together = together);
                },
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 10),
            decoration: BoxDecoration(
              color: on ? Rc.n2.withValues(alpha: 0.08) : Rc.raised,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: on ? Rc.n2.withValues(alpha: 0.55) : Rc.line),
            ),
            child: Row(children: [
              Glyph(icon, size: 18, dim: !on),
              const SizedBox(width: 9),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(label, style: txt(13, weight: FontWeight.w600, color: on ? Rc.text : Rc.soft)),
                  Text(sub, style: txt(10.5, color: Rc.muted)),
                ]),
              ),
            ]),
          ),
        ),
      );
    }

    return Row(children: [
      half(true, 'connections', context.l.speedTestEveryNetwork, context.l.speedTestEveryNetworkSub),
      const SizedBox(width: 8),
      half(false, 'wifi', context.l.speedTestOneNetwork, context.l.speedTestOneNetworkSub),
    ]);
  }

  Widget _netChip(Map<String, dynamic> n) {
    final id = n['id'] as String;
    final on = _alone == id;
    return GestureDetector(
      onTap: _running ? null : () => setState(() => _alone = id),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: on ? Rc.network(n['kind'] as String).withValues(alpha: 0.12) : Rc.raised,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: on ? Rc.network(n['kind'] as String).withValues(alpha: 0.6) : Rc.line),
        ),
        child: Text(_netName(n), style: txt(13, weight: FontWeight.w500, color: on ? Rc.text : Rc.soft)),
      ),
    );
  }

  Widget _resultCard(NetResult r) {
    final l = context.l;
    final isAll = r.id == 'all';
    final singles = _results.values.where((x) => x.id != 'all');
    final bestAlone = singles.fold<int>(0, (m, x) => x.down > m ? x.down : m);
    final jump = isAll && bestAlone > 0 && r.down > 0 ? ((r.down - bestAlone) * 100 / bestAlone).round() : null;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Panel(
        glow: isAll ? Rc.n2 : null,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Expanded(child: Text(isAll ? l.speedTestAllTogether : r.name, style: txt(14.5, weight: FontWeight.w600))),
            if (jump != null && jump > 0) NeonText(l.speedTestJump(jump), style: fig(12, weight: FontWeight.w700)),
          ]),
          const SizedBox(height: 10),
          Row(children: [
            _value(l.commonDownload, r.down == 0 ? '...' : (r.down * 8 / 1e6).toStringAsFixed(1), l.unitMbps),
            if (!isAll) _value(l.commonUpload, r.up == 0 ? '...' : (r.up * 8 / 1e6).toStringAsFixed(1), l.unitMbps),
            if (!isAll) _value(l.commonPing, r.ping == 0 ? '...' : '${r.ping}', l.unitMs),
            if (isAll) _value(l.speedTestForDownloads, r.down == 0 ? '...' : f.speedParts(r.down).$1, f.speedParts(r.down).$2),
          ]),
          if (!_running && r.down == 0) ...[const SizedBox(height: 6), Text(l.speedTestNoInternet, style: txt(12, color: Rc.amber))],
          if (r.samples.length > 3) ...[const SizedBox(height: 8), SpeedChart(down: r.samples, height: 40, live: false)],
        ]),
      ),
    );
  }

  Widget _value(String label, String v, String unit) => Expanded(
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label, style: txt(11, color: Rc.muted)),
      const SizedBox(height: 2),
      Row(crossAxisAlignment: CrossAxisAlignment.baseline, textBaseline: TextBaseline.alphabetic, children: [
        Text(v, style: fig(20, weight: FontWeight.w700)),
        const SizedBox(width: 3),
        Text(unit, style: fig(10, color: Rc.soft)),
      ]),
    ]),
  );
}
