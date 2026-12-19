import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../format.dart' as f;
import '../../l10n/l10n.dart';
import '../../src/rust/api/dash.dart';
import '../theme.dart';
import '../widgets.dart';

/// One figure of the dashboard, like the desktop's tiles: icon, label, value, a short note and,
/// when there is one, the last 24 hours as a small line.
class DashTile extends StatelessWidget {
  const DashTile({super.key, required this.icon, required this.label, required this.value, required this.note, required this.color, this.trend = const []});
  final String icon, label, value, note;
  final Color color;
  final List<double> trend;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.fromLTRB(12, 11, 12, 10),
    decoration: BoxDecoration(color: Rc.card, borderRadius: BorderRadius.circular(14), border: Border.all(color: Rc.line)),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
        Glyph(icon, size: 15),
        const SizedBox(width: 7),
        Expanded(child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: txt(11.5, color: Rc.soft))),
      ]),
      const SizedBox(height: 8),
      Text(value, maxLines: 1, overflow: TextOverflow.ellipsis, style: fig(19, weight: FontWeight.w700)),
      const SizedBox(height: 2),
      Text(note, maxLines: 1, overflow: TextOverflow.ellipsis, style: txt(10.5, color: Rc.muted)),
      if (trend.any((v) => v > 0)) ...[
        const SizedBox(height: 6),
        SizedBox(height: 16, width: double.infinity, child: CustomPaint(painter: _Trend(trend, color))),
      ],
    ]),
  );
}

class _Trend extends CustomPainter {
  _Trend(this.values, this.color);
  final List<double> values;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final top = values.fold<double>(1, math.max);
    final path = Path();
    for (var i = 0; i < values.length; i++) {
      final x = size.width * i / math.max(1, values.length - 1);
      final y = size.height - values[i] / top * size.height;
      i == 0 ? path.moveTo(x, y) : path.lineTo(x, y);
    }
    canvas.drawPath(path, Paint()..style = PaintingStyle.stroke..strokeWidth = 1.3..color = color);
  }

  @override
  bool shouldRepaint(_Trend old) => true;
}

/// The twelve figures, two to a row, as on the computer.
List<Widget> dashTiles(BuildContext context, Dash d, int listed) {
  final l = context.l;
  final hours = d.last24Hours;
  List<double> trend(double Function(DashTotals) of) => [for (final h in hours) of(h.totals)];
  final busiest = hours.where((h) => h.totals.down > 0).fold<DashBar?>(null, (b, h) => b == null || h.totals.down > b.totals.down ? h : b);
  final running = d.active - d.waiting;
  final each = d.connections > 0 ? l.dashEach(f.speed(d.speedBps ~/ d.connections)) : l.dashNoneOpen;
  return [
    DashTile(icon: 'today', label: l.dashToday, value: f.size(d.today.down), note: l.dashIn(f.eta(d.today.movingMs ~/ 1000)), color: Rc.n1, trend: trend((t) => t.down.toDouble())),
    DashTile(icon: 'week', label: l.dashLast7Days, value: f.size(d.week.down), note: l.dashOnDays(d.weekDaysUsed), color: Rc.n2, trend: [for (final b in d.last7Days) b.totals.down.toDouble()]),
    DashTile(icon: 'ridge', label: l.dashAverageSpeed, value: f.speed(d.today.averageBps), note: l.dashWhileBusy, color: Rc.n3, trend: trend((t) => t.averageBps.toDouble())),
    DashTile(icon: 'peak', label: l.dashPeakSpeed, value: f.speed(d.today.peakBps), note: l.dashFastestToday, color: Rc.n4, trend: trend((t) => t.peakBps.toDouble())),
    DashTile(
      icon: 'left',
      label: l.dashTimeLeft,
      value: d.etaSecs == null ? l.dashNone : f.eta(d.etaSecs!),
      note: running == 0 && d.waiting == 0 ? l.dashNothingRunning : (d.waiting == 0 ? l.dashRunning(running) : '${l.dashRunning(running)}, ${l.dashWaiting(d.waiting)}'),
      color: Rc.n5,
    ),
    DashTile(icon: 'saved', label: l.dashSavedAtMost, value: f.eta(d.today.savedMs ~/ 1000).isEmpty ? '0' : f.eta(d.today.savedMs ~/ 1000), note: l.dashBySplitting, color: Rc.amber),
    DashTile(icon: 'pieces', label: l.dashConnections, value: '${d.connections}', note: each, color: Rc.n2),
    DashTile(icon: 'peers', label: l.dashTorrentPeers, value: '${d.peers}', note: d.torrentsRunning == 0 ? l.dashNoTorrent : l.dashInTorrents(d.torrentsRunning), color: Rc.pink),
    DashTile(icon: 'upload', label: l.dashUploadedToday, value: f.size(d.today.up), note: l.dashToPeers, color: Rc.amber, trend: trend((t) => t.up.toDouble())),
    DashTile(icon: 'retry', label: l.dashShareRatio, value: d.today.ratio == null ? l.dashNone : f.decimal(d.today.ratio!.toStringAsFixed(2)), note: l.dashSentPerReceived, color: Rc.pink),
    DashTile(
      icon: 'moon',
      label: l.dashBusiestHour,
      value: busiest == null ? l.dashNone : '${busiest.at.toString().padLeft(2, '0')}:00',
      note: busiest == null ? l.dashIn24Hours : f.size(busiest.totals.down),
      color: Rc.n5,
    ),
    DashTile(icon: 'added', label: l.dashAddedToday, value: '${d.addedToday}', note: l.dashInTheList(listed), color: Rc.n1, trend: [for (final a in d.added) (a.video + a.music + a.document + a.archive + a.program + a.image + a.other + a.torrent).toDouble()]),
  ];
}

/// Two figures stacked with a bar each: share of the whole (Results, Downloaded and left).
class DashPair extends StatelessWidget {
  const DashPair({super.key, required this.title, required this.a, required this.aLabel, required this.aShare, required this.b, required this.bLabel, required this.bShare, required this.note});
  final String title, a, aLabel, b, bLabel, note;
  final double aShare, bShare;

  Widget _row(String value, String label, double share, List<Color> colors) => Padding(
    padding: const EdgeInsets.only(top: 10),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(crossAxisAlignment: CrossAxisAlignment.baseline, textBaseline: TextBaseline.alphabetic, children: [
        Flexible(child: Text(value, maxLines: 1, overflow: TextOverflow.ellipsis, style: fig(17, weight: FontWeight.w700))),
        const SizedBox(width: 6),
        Flexible(child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: txt(10.5, color: Rc.muted))),
      ]),
      const SizedBox(height: 5),
      ClipRRect(
        borderRadius: BorderRadius.circular(2),
        child: SizedBox(
          height: 4,
          child: Stack(children: [
            Container(color: Rc.track),
            FractionallySizedBox(widthFactor: share.clamp(0.0, 1.0), child: Container(decoration: BoxDecoration(gradient: LinearGradient(colors: colors)))),
          ]),
        ),
      ),
    ]),
  );

  @override
  Widget build(BuildContext context) => Panel(
    padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(title, style: txt(13, weight: FontWeight.w600)),
      _row(a, aLabel, aShare, [Rc.n1, Rc.n2, Rc.n3]),
      _row(b, bLabel, bShare, [Rc.amber, Rc.pink]),
      const SizedBox(height: 8),
      Text(note, maxLines: 2, style: txt(10.5, color: Rc.soft)),
    ]),
  );
}
