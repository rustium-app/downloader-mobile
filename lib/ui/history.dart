import 'package:flutter/material.dart';

import '../format.dart' as f;
import '../l10n/l10n.dart';
import '../model/speed_log.dart';
import '../model/store.dart';
import 'job_page.dart';
import 'speed_chart.dart';
import 'theme.dart';
import 'widgets.dart';

/// "12 s", "4 min", "1 h 5 min".
String elapsed(int seconds) {
  if (seconds < 60) return t.durationSeconds(seconds);
  if (seconds < 3600) return t.durationMinutes((seconds / 60).round());
  final h = seconds ~/ 3600, m = (seconds % 3600) ~/ 60;
  return m == 0 ? t.durationHours(h) : t.durationHoursMinutes(h, m);
}

/// A download's whole life as a graph: the total in flowing light, each network as a thin line.
class TraceChart extends StatelessWidget {
  const TraceChart({super.key, required this.trace, this.height = 46, this.labels = false});
  final SpeedTrace trace;
  final double height;
  final bool labels;

  @override
  Widget build(BuildContext context) {
    final total = [for (final v in trace.total) v.toDouble()];
    final multi = trace.nets.values.where((l) => l.any((v) => v > 0)).length > 1;
    return SpeedChart(
      down: total,
      height: height,
      labels: labels,
      live: false,
      times: (context.l.historyStart, elapsed(trace.seconds ~/ 2), elapsed(trace.seconds)),
      lines: multi ? [for (final e in trace.nets.entries) (Rc.network(trace.kinds[e.key] ?? 'other'), [for (final v in e.value) v.toDouble()])] : const [],
    );
  }
}

/// Under a big graph: each network's colour, name and fastest moment.
class TraceLegend extends StatelessWidget {
  const TraceLegend({super.key, required this.trace});
  final SpeedTrace trace;

  @override
  Widget build(BuildContext context) {
    final used = trace.nets.entries.where((e) => e.value.any((v) => v > 0)).toList();
    Widget item(Color c, String name, int peak) => Row(mainAxisSize: MainAxisSize.min, children: [
      Container(width: 10, height: 2, decoration: BoxDecoration(color: c, borderRadius: BorderRadius.circular(1))),
      const SizedBox(width: 6),
      Text(name, style: txt(11, color: Rc.soft)),
      const SizedBox(width: 5),
      Text(f.speed(peak), style: fig(11, color: Rc.text)),
    ]);
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Wrap(spacing: 14, runSpacing: 6, children: [
        item(Rc.text, context.l.historyFastest, trace.peak),
        if (used.length > 1)
          for (final e in used) item(Rc.network(trace.kinds[e.key] ?? 'other'), netLabel(trace.names[e.key] ?? e.key), e.value.fold(0, (m, v) => v > m ? v : m)),
        Text(context.l.historyRan(elapsed(trace.seconds)), style: txt(11, color: Rc.muted)),
      ]),
    );
  }
}

/// On the Dashboard: the latest downloads, each with the shape of its speed.
class HistoryCard extends StatelessWidget {
  const HistoryCard({super.key, required this.store});
  final Store store;

  @override
  Widget build(BuildContext context) {
    final byKey = {for (final j in store.jobs) j.key: j};
    final recent = store.speedLog.traces.entries.where((e) => byKey.containsKey(e.key) && e.value.total.length >= 2).toList()
      ..sort((a, b) => b.value.start.compareTo(a.value.start));
    if (recent.isEmpty) return const SizedBox.shrink();
    return Panel(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 6),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          const Glyph('curves', size: 16),
          const SizedBox(width: 8),
          Text(context.l.historyTitle, style: txt(14.5, weight: FontWeight.w600)),
          const Spacer(),
          Text(context.l.historyTapOne, style: txt(11, color: Rc.faint)),
        ]),
        const SizedBox(height: 8),
        for (final e in recent.take(4))
          InkWell(
            borderRadius: BorderRadius.circular(10),
            onTap: () => go(context, JobPage(store: store, jobKey: e.key)),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Row(children: [
                Expanded(
                  flex: 5,
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(byKey[e.key]!.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: txt(12.5, weight: FontWeight.w500)),
                    const SizedBox(height: 2),
                    Text('${context.l.historyAtBest(f.speed(e.value.peak))}  ·  ${elapsed(e.value.seconds)}', style: fig(10.5, color: Rc.muted)),
                  ]),
                ),
                const SizedBox(width: 10),
                Expanded(flex: 4, child: TraceChart(trace: e.value, height: 30)),
              ]),
            ),
          ),
      ]),
    );
  }
}
