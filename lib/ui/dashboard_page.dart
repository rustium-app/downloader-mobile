import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../format.dart' as f;
import '../model/store.dart';
import 'flow_card.dart';
import 'history.dart';
import 'job_menu.dart';
import 'job_page.dart';
import 'job_row.dart';
import 'theme.dart';
import 'widgets.dart';

/// The first tab: live speed, adding a download, what is running now and today's figures.
class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key, required this.store, required this.onAdd, required this.onPaste, required this.onSeeAll});
  final Store store;
  final VoidCallback onAdd, onPaste, onSeeAll;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: store,
    builder: (context, _) {
      final now = store.jobs.where((j) => !j.finished).take(3).toList();
      return ListView(padding: const EdgeInsets.fromLTRB(16, 4, 16, 24), children: [
        FlowCard(store: store),
        const SizedBox(height: 12),
        AddCard(onAdd: onAdd, onPaste: onPaste),
        const SizedBox(height: 18),
        Row(children: [
          Text(now.isEmpty ? 'Nothing running' : (now.any((j) => j.running) ? 'Running now' : 'Not finished yet'), style: txt(15, weight: FontWeight.w600)),
          const Spacer(),
          if (store.jobs.isNotEmpty)
            TextButton(
              onPressed: onSeeAll,
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                Text('All downloads', style: txt(13, color: Rc.n2)),
                Icon(Icons.chevron_right_rounded, size: 18, color: Rc.n2),
              ]),
            ),
        ]),
        if (now.isEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 4, bottom: 8),
            child: Text(store.jobs.isEmpty ? 'Add a link, share one from any app, or open a magnet link.' : 'Every download has finished.', style: txt(12.5, color: Rc.soft)),
          )
        else
          for (final j in now)
            JobRow(
              job: j,
              networks: store.networks,
              onTap: () => go(context, JobPage(store: store, jobKey: j.key)),
              onHold: () {
                HapticFeedback.selectionClick();
                openJobMenu(context, store, j);
              },
            ),
        const SizedBox(height: 14),
        _Today(store: store),
        const SizedBox(height: 12),
        HistoryCard(store: store),
      ]);
    },
  );
}

/// Add and Paste, built into the page.
class AddCard extends StatelessWidget {
  const AddCard({super.key, required this.onAdd, required this.onPaste});
  final VoidCallback onAdd, onPaste;

  @override
  Widget build(BuildContext context) => Panel(
    padding: const EdgeInsets.fromLTRB(16, 14, 14, 14),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('Add a download', style: txt(15, weight: FontWeight.w600)),
      const SizedBox(height: 3),
      Text('A link, a magnet link or a .torrent file', style: txt(12, color: Rc.soft)),
      const SizedBox(height: 12),
      Row(children: [
        Expanded(child: NeonButton(label: 'Add', tip: 'Add a download  ${key('Mod+N')}', expand: true, onTap: onAdd, height: 46)),
        const SizedBox(width: 8),
        IconPill(icon: 'paste', label: 'Paste', tip: 'Paste link  ${key('Mod+V')}', onTap: onPaste, size: 46),
      ]),
    ]),
  );
}

/// Today in three figures.
class _Today extends StatelessWidget {
  const _Today({required this.store});
  final Store store;

  @override
  Widget build(BuildContext context) {
    final midnight = DateTime.now().copyWith(hour: 0, minute: 0, second: 0, millisecond: 0).millisecondsSinceEpoch ~/ 1000;
    final today = store.jobs.where((j) => j.addedAt >= midnight).toList();
    final bytes = today.fold<int>(0, (s, j) => s + j.done);
    final finished = today.where((j) => j.finished).length;
    final peak = store.history.fold<double>(0, (m, v) => v > m ? v : m);
    Widget cell(String icon, String value, String label) => Expanded(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Glyph(icon, size: 16),
        const SizedBox(height: 8),
        Text(value, style: fig(17, weight: FontWeight.w700), maxLines: 1, overflow: TextOverflow.ellipsis),
        const SizedBox(height: 2),
        Text(label, style: txt(11, color: Rc.muted)),
      ]),
    );
    return Panel(
      child: Row(children: [
        cell('today', f.size(bytes), 'Downloaded today'),
        cell('tick', '$finished', finished == 1 ? 'File finished' : 'Files finished'),
        cell('peak', f.speed(peak), 'Fastest, last minute'),
      ]),
    );
  }
}
