import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../model/store.dart';
import 'job_menu.dart';
import 'job_page.dart';
import 'job_row.dart';
import 'theme.dart';
import 'widgets.dart';

/// The second tab: every download, sorted by kind, with Add and Paste at the top.
class DownloadsPage extends StatelessWidget {
  const DownloadsPage({super.key, required this.store, required this.onAdd, required this.onPaste});
  final Store store;
  final VoidCallback onAdd, onPaste;

  static const _filters = [
    (Filter.all, 'inbox', 'All'),
    (Filter.active, 'hourglass', 'Active'),
    (Filter.done, 'done', 'Done'),
    (Filter.video, 'videos', 'Videos'),
    (Filter.music, 'music', 'Music'),
    (Filter.other, 'documents', 'Other'),
  ];

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: store,
    builder: (context, _) {
      final s = store;
      final anyPaused = s.jobs.any((j) => j.paused || j.failed);
      final anyRunning = s.jobs.any((j) => j.running || j.waiting);
      return CustomScrollView(slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
          sliver: SliverToBoxAdapter(
            child: Row(children: [
              Expanded(
                child: Material(
                  color: Rc.sunk,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14), side: BorderSide(color: Rc.lineStrong)),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(14),
                    onTap: onPaste,
                    child: Tooltip(
                      message: 'Paste link  ${key('Mod+V')}',
                      child: SizedBox(
                        height: 48,
                        child: Row(children: [
                          const SizedBox(width: 14),
                          const Glyph('paste', size: 18),
                          const SizedBox(width: 10),
                          Expanded(child: Text('Paste a link to download', style: txt(13.5, color: Rc.muted), maxLines: 1)),
                        ]),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              NeonButton(label: 'Add', tip: 'Add a download  ${key('Mod+N')}', onTap: onAdd, height: 48),
            ]),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
          sliver: SliverGrid.count(
            crossAxisCount: 3,
            mainAxisSpacing: 8,
            crossAxisSpacing: 8,
            childAspectRatio: 1.75,
            children: [for (final (flt, icon, label) in _filters) _FilterTile(icon: icon, label: label, count: s.count(flt), on: s.filter == flt, onTap: () => s.setFilter(flt))],
          ),
        ),
        if (anyRunning || anyPaused)
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 6),
            sliver: SliverToBoxAdapter(
              child: Row(children: [
                Text('${s.visible.length} ${s.visible.length == 1 ? 'download' : 'downloads'}', style: txt(12.5, color: Rc.soft)),
                const Spacer(),
                if (anyRunning)
                  IconPill(icon: 'pause', label: 'Pause all', tip: 'Pause all  ${key('Mod+Shift+P')}', onTap: s.pauseAll, size: 34, tint: Rc.amber, filled: true)
                else
                  IconPill(icon: 'resume', label: 'Resume all', tip: 'Resume all  ${key('Mod+Shift+R')}', onTap: s.resumeAll, size: 34, tint: Rc.n1, filled: true),
              ]),
            ),
          ),
        if (s.visible.isEmpty)
          SliverFillRemaining(
            hasScrollBody: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(32, 30, 32, 60),
              child: Column(children: [
                Text(s.filter == Filter.all ? 'Nothing here yet' : 'Nothing in this list', style: txt(15, weight: FontWeight.w600)),
                const SizedBox(height: 6),
                Text(s.filter == Filter.all ? 'Paste a link or share one from any app. Hold a download for every option.' : 'Downloads of this kind show up here.',
                    textAlign: TextAlign.center, style: txt(12.5, color: Rc.soft)),
              ]),
            ),
          )
        else
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(2, 0, 2, 24),
            sliver: SliverList.builder(
              itemCount: s.visible.length,
              itemBuilder: (_, i) {
                final j = s.visible[i];
                return JobRow(
                  key: ValueKey(j.key),
                  job: j,
                  networks: s.networks,
                  onTap: () => go(context, JobPage(store: s, jobKey: j.key)),
                  onHold: () {
                    HapticFeedback.selectionClick();
                    openJobMenu(context, s, j);
                  },
                );
              },
            ),
          ),
      ]);
    },
  );
}

/// One filter: its own icon, its name and how many downloads it holds; the chosen one lit.
class _FilterTile extends StatelessWidget {
  const _FilterTile({required this.icon, required this.label, required this.count, required this.on, required this.onTap});
  final String icon, label;
  final int count;
  final bool on;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: () {
      HapticFeedback.selectionClick();
      onTap();
    },
    child: AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOutCubic,
      padding: const EdgeInsets.fromLTRB(11, 9, 11, 9),
      decoration: BoxDecoration(
        color: on ? Rc.n2.withValues(alpha: 0.07) : Rc.card,
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: on ? Rc.n2.withValues(alpha: 0.55) : Rc.line),
        boxShadow: on ? [BoxShadow(color: Rc.n3.withValues(alpha: 0.12), blurRadius: 14)] : null,
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        Row(children: [
          Glyph(icon, size: 18, dim: !on),
          const Spacer(),
          Text('$count', style: fig(13, weight: FontWeight.w700, color: on ? Rc.n2 : Rc.soft)),
        ]),
        Text(label, style: txt(12.5, weight: on ? FontWeight.w600 : FontWeight.w500, color: on ? Rc.text : Rc.soft)),
      ]),
    ),
  );
}
