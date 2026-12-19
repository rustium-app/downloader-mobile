import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:intl/intl.dart' show DateFormat;

import '../../format.dart' as f;
import '../../l10n/l10n.dart';
import '../../src/rust/api/dash.dart';
import '../theme.dart';
import '../widgets.dart';

Widget _title(String text, [String? note]) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
  Text(text, style: txt(14, weight: FontWeight.w600)),
  if (note != null) ...[const SizedBox(height: 2), Text(note, style: txt(11, color: Rc.muted))],
]);

String _dayName(String locale, int day) => DateFormat.E(locale).format(DateTime.fromMillisecondsSinceEpoch(day * 86400000, isUtc: true));

/// "Downloaded over time": the last 24 hours or the last 7 days, as bars.
class OverTimeCard extends StatefulWidget {
  const OverTimeCard({super.key, required this.dash});
  final Dash dash;

  @override
  State<OverTimeCard> createState() => _OverTimeCardState();
}

class _OverTimeCardState extends State<OverTimeCard> {
  bool _week = false;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final bars = _week ? widget.dash.last7Days : widget.dash.last24Hours;
    final total = bars.fold<int>(0, (s, b) => s + b.totals.down);
    final labels = [for (final b in bars) _week ? _dayName(l.localeName, b.at) : (b.at % 6 == 0 ? '${b.at.toString().padLeft(2, '0')}:00' : '')];
    Widget pick(bool week, String label) => GestureDetector(
      onTap: () => setState(() => _week = week),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: _week == week ? Rc.n2.withValues(alpha: 0.1) : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: _week == week ? Rc.n2.withValues(alpha: 0.5) : Rc.line),
        ),
        child: Text(label, style: txt(11, color: _week == week ? Rc.text : Rc.soft)),
      ),
    );
    return Panel(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Expanded(child: _title(l.dashOverTime, _week ? l.dashLastDays(f.size(total)) : l.dashLastHours(f.size(total)))),
          pick(false, l.dashRange24Hours),
          const SizedBox(width: 6),
          pick(true, l.dashRange7Days),
        ]),
        const SizedBox(height: 12),
        SizedBox(height: 120, width: double.infinity, child: CustomPaint(painter: _Bars([for (final b in bars) b.totals.down.toDouble()], labels, Rc.muted))),
      ]),
    );
  }
}

class _Bars extends CustomPainter {
  _Bars(this.values, this.labels, this.labelColor);
  final List<double> values;
  final List<String> labels;
  final Color labelColor;

  @override
  void paint(Canvas canvas, Size size) {
    if (values.isEmpty) return;
    final top = values.fold<double>(1, math.max);
    final h = size.height - 16;
    final w = size.width / values.length;
    for (var i = 0; i < values.length; i++) {
      final v = values[i] / top;
      final r = Rect.fromLTWH(i * w + w * 0.18, h - math.max(2, v * h), w * 0.64, math.max(2, v * h));
      canvas.drawRRect(
        RRect.fromRectAndRadius(r, const Radius.circular(2)),
        Paint()..shader = LinearGradient(begin: Alignment.bottomCenter, end: Alignment.topCenter, colors: v > 0 ? [Rc.n3, Rc.n1] : [Rc.track, Rc.track]).createShader(r),
      );
      if (labels[i].isNotEmpty) {
        final tp = TextPainter(text: TextSpan(text: labels[i], style: TextStyle(fontSize: 9, color: labelColor)), textDirection: TextDirection.ltr)..layout();
        tp.paint(canvas, Offset((i * w + w / 2 - tp.width / 2).clamp(0, size.width - tp.width), size.height - tp.height));
      }
    }
  }

  @override
  bool shouldRepaint(_Bars old) => true;
}

/// "Added each day": the last 7 days, each bar split by kind.
class AddedCard extends StatelessWidget {
  const AddedCard({super.key, required this.dash});
  final Dash dash;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final series = <(String, Color, int Function(DashAdded))>[
      (l.dashKindVideo, Rc.kind('video'), (a) => a.video),
      (l.dashKindMusic, Rc.kind('music'), (a) => a.music),
      (l.dashKindDocument, Rc.kind('document'), (a) => a.document),
      (l.dashKindArchive, Rc.kind('archive'), (a) => a.archive),
      (l.dashKindProgram, Rc.kind('program'), (a) => a.program),
      (l.dashKindImage, Rc.kind('image'), (a) => a.image),
      (l.dashKindTorrent, Rc.n5, (a) => a.torrent),
      (l.dashKindOther, Rc.muted, (a) => a.rest),
    ].where((s) => dash.added.any((a) => s.$3(a) > 0)).toList();
    return Panel(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        _title(l.dashAddedEachDay),
        const SizedBox(height: 12),
        SizedBox(
          height: 110,
          width: double.infinity,
          child: CustomPaint(painter: _Stacks(dash.added, series, [for (final a in dash.added) _dayName(l.localeName, a.day)], Rc.muted)),
        ),
        if (series.isNotEmpty) ...[
          const SizedBox(height: 10),
          Wrap(spacing: 12, runSpacing: 6, children: [
            for (final s in series)
              Row(mainAxisSize: MainAxisSize.min, children: [
                Container(width: 8, height: 8, decoration: BoxDecoration(color: s.$2, borderRadius: BorderRadius.circular(2))),
                const SizedBox(width: 5),
                Text(s.$1, style: txt(11, color: Rc.soft)),
              ]),
          ]),
        ] else
          Padding(padding: const EdgeInsets.only(top: 6), child: Text(l.dashNothingAdded, style: txt(11.5, color: Rc.muted))),
      ]),
    );
  }
}

class _Stacks extends CustomPainter {
  _Stacks(this.days, this.series, this.labels, this.labelColor);
  final List<DashAdded> days;
  final List<(String, Color, int Function(DashAdded))> series;
  final List<String> labels;
  final Color labelColor;

  @override
  void paint(Canvas canvas, Size size) {
    if (days.isEmpty) return;
    final totals = [for (final d in days) series.fold<int>(0, (s, x) => s + x.$3(d))];
    final top = math.max(1, totals.fold<int>(0, math.max));
    final h = size.height - 16;
    final w = size.width / days.length;
    for (var i = 0; i < days.length; i++) {
      var y = h;
      for (final s in series) {
        final n = s.$3(days[i]);
        if (n == 0) continue;
        final bh = n / top * h;
        canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(i * w + w * 0.2, y - bh, w * 0.6, bh - 1), const Radius.circular(2)), Paint()..color = s.$2);
        y -= bh;
      }
      if (totals[i] == 0) canvas.drawRect(Rect.fromLTWH(i * w + w * 0.2, h - 2, w * 0.6, 2), Paint()..color = Rc.track);
      final tp = TextPainter(text: TextSpan(text: labels[i], style: TextStyle(fontSize: 9, color: labelColor)), textDirection: TextDirection.ltr)..layout();
      tp.paint(canvas, Offset(i * w + w / 2 - tp.width / 2, size.height - tp.height));
    }
  }

  @override
  bool shouldRepaint(_Stacks old) => true;
}

/// "When you download": the hours of the last 7 days, brighter where more data moved.
class HeatCard extends StatelessWidget {
  const HeatCard({super.key, required this.dash});
  final Dash dash;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final today = DateTime.now();
    final days = [for (var i = 6; i >= 0; i--) DateFormat.E(l.localeName).format(today.subtract(Duration(days: i)))];
    return Panel(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        _title(l.dashWhenYouDownload, l.dashBrighterHours),
        const SizedBox(height: 12),
        AspectRatio(aspectRatio: 2.4, child: CustomPaint(painter: _Heat([for (final r in dash.heat) [for (final v in r) v.toInt()]], days, Rc.muted))),
      ]),
    );
  }
}

class _Heat extends CustomPainter {
  _Heat(this.heat, this.days, this.labelColor);
  final List<List<int>> heat;
  final List<String> days;
  final Color labelColor;

  @override
  void paint(Canvas canvas, Size size) {
    if (heat.isEmpty) return;
    const left = 30.0, bottom = 14.0;
    final top = math.max(1, heat.expand((d) => d).fold<int>(0, math.max));
    final cw = (size.width - left) / 24, ch = (size.height - bottom) / heat.length;
    for (var d = 0; d < heat.length; d++) {
      final tp = TextPainter(text: TextSpan(text: days[d], style: TextStyle(fontSize: 9, color: labelColor)), textDirection: TextDirection.ltr)..layout(maxWidth: left - 4);
      tp.paint(canvas, Offset(0, d * ch + ch / 2 - tp.height / 2));
      for (var h = 0; h < 24; h++) {
        final v = h < heat[d].length ? heat[d][h] / top : 0.0;
        final c = v == 0 ? Rc.track : Color.lerp(Rc.n4, Rc.n1, v)!.withValues(alpha: 0.25 + 0.75 * math.sqrt(v));
        canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(left + h * cw + 1, d * ch + 1, cw - 2, ch - 2), const Radius.circular(2)), Paint()..color = c);
      }
    }
    for (final h in [0, 6, 12, 18]) {
      final tp = TextPainter(text: TextSpan(text: '${h.toString().padLeft(2, '0')}:00', style: TextStyle(fontSize: 9, color: labelColor)), textDirection: TextDirection.ltr)..layout();
      tp.paint(canvas, Offset(left + h * cw, size.height - tp.height));
    }
  }

  @override
  bool shouldRepaint(_Heat old) => true;
}

/// "Where it came from", "By network" and "Biggest downloads": names with a bar of their share.
class SharesCard extends StatelessWidget {
  const SharesCard({super.key, required this.title, required this.items, required this.empty, this.subtitle, this.more = const [], this.moreTitle});
  final String title, empty;
  final String? subtitle, moreTitle;
  final List<DashShare> items, more;

  Widget _list(List<DashShare> list) {
    final top = list.fold<int>(1, (m, s) => math.max(m, s.bytes));
    return Column(children: [
      for (final s in list)
        Padding(
          padding: const EdgeInsets.only(top: 9),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Expanded(child: Text(s.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: txt(12))),
              const SizedBox(width: 8),
              Text(f.size(s.bytes), style: fig(11.5, color: Rc.soft)),
            ]),
            const SizedBox(height: 4),
            FlowBar(value: s.bytes / top, height: 3),
          ]),
        ),
    ]);
  }

  @override
  Widget build(BuildContext context) => Panel(
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      _title(title, subtitle),
      if (items.isEmpty) Padding(padding: const EdgeInsets.only(top: 8), child: Text(empty, style: txt(11.5, color: Rc.muted))) else _list(items),
      if (more.isNotEmpty && moreTitle != null) ...[const SizedBox(height: 14), _title(moreTitle!), _list(more)],
    ]),
  );
}
