import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../format.dart' as f;
import '../l10n/l10n.dart';
import '../model/store.dart';
import '../src/rust/api/dash.dart';
import 'dash/charts.dart';
import 'dash/ridge.dart';
import 'dash/tiles.dart';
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
          Text(now.isEmpty ? context.l.dashboardNothingRunning : (now.any((j) => j.running) ? context.l.dashboardRunningNow : context.l.dashboardNotFinished), style: txt(15, weight: FontWeight.w600)),
          const Spacer(),
          if (store.jobs.isNotEmpty)
            TextButton(
              onPressed: onSeeAll,
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                Text(context.l.dashboardAllDownloads, style: txt(13, color: Rc.n2)),
                Icon(Icons.chevron_right_rounded, size: 18, color: Rc.n2),
              ]),
            ),
        ]),
        if (now.isEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 4, bottom: 8),
            child: Text(store.jobs.isEmpty ? context.l.dashboardEmptyNoDownloads : context.l.dashboardAllFinished, style: txt(12.5, color: Rc.soft)),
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
        // The same cards as the computer's dashboard, one under the other.
        if (store.dash case final d?) ...[
          GridView(
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 8,
              crossAxisSpacing: 8,
              // Grows with the phone's text size, so no tile is cut off.
              mainAxisExtent: 108 + 64 * (MediaQuery.textScalerOf(context).scale(100) / 100 - 1).clamp(0.0, 2.0),
            ),
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            padding: EdgeInsets.zero,
            children: dashTiles(context, d, store.jobs.length),
          ),
          const SizedBox(height: 12),
          OverTimeCard(dash: d),
          const SizedBox(height: 12),
          IntrinsicHeight(
            child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Expanded(child: _results(context, d)),
              const SizedBox(width: 8),
              Expanded(child: _left(context, d)),
            ]),
          ),
          const SizedBox(height: 12),
          AddedCard(dash: d),
          const SizedBox(height: 12),
          HeatCard(dash: d),
          const SizedBox(height: 12),
          RidgeCard(history: [for (final v in d.downHistory) v.toDouble()]),
          const SizedBox(height: 12),
          SharesCard(title: context.l.dashWhereFrom, items: d.sites, empty: context.l.dashSitesEmpty),
          const SizedBox(height: 12),
          SharesCard(title: context.l.dashByNetwork, items: [for (final n in d.networks) DashShare(name: netLabel(n.name), bytes: n.bytes)], empty: context.l.dashNoNetwork, more: d.biggest, moreTitle: context.l.dashBiggest),
          const SizedBox(height: 12),
        ],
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
      Text(context.l.dashboardAddTitle, style: txt(15, weight: FontWeight.w600)),
      const SizedBox(height: 3),
      Text(context.l.dashboardAddSubtitle, style: txt(12, color: Rc.soft)),
      const SizedBox(height: 12),
      Row(children: [
        Expanded(child: NeonButton(label: context.l.commonAdd, tip: '${context.l.dashboardAddTitle}  ${key('Mod+N')}', expand: true, onTap: onAdd, height: 46)),
        const SizedBox(width: 8),
        IconPill(icon: 'paste', label: context.l.commonPaste, tip: '${context.l.dashboardPasteLinkTip}  ${key('Mod+V')}', onTap: onPaste, size: 46),
      ]),
    ]),
  );
}

/// "Results": finished against failed or stuck, as on the computer.
Widget _results(BuildContext context, Dash d) {
  final l = context.l;
  final bad = d.failed + d.stalled;
  final all = (d.finishedAll + bad).clamp(1, 1 << 31);
  return DashPair(
    title: l.dashResults,
    a: '${d.finishedAll}',
    aLabel: l.dashFinished,
    aShare: d.finishedAll / all,
    b: '$bad',
    bLabel: l.dashFailedOrStuck,
    bShare: bad / all,
    note: d.finishedAll == 0 && bad == 0 ? l.dashNothingFinished : (bad == 0 ? l.dashNothingStuck : l.dashSomeStuck),
  );
}

/// "Downloaded and left".
Widget _left(BuildContext context, Dash d) {
  final l = context.l;
  final all = (d.downloadedAll + d.leftAll).clamp(1, 1 << 62);
  return DashPair(
    title: l.dashDownloadedAndLeft,
    a: f.size(d.downloadedAll),
    aLabel: l.dashDownloaded,
    aShare: d.downloadedAll / all,
    b: f.size(d.leftAll),
    bLabel: l.dashLeftToGo,
    bShare: d.leftAll / all,
    note: d.leftAll == 0 ? l.dashNothingLeft : (d.speedBps == 0 ? l.dashWaitingForData : l.dashAboutLeft(f.eta(d.leftAll ~/ d.speedBps))),
  );
}
