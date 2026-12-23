import 'dart:io' show Platform;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../l10n/l10n.dart';
import '../model/store.dart';
import 'job_menu.dart';
import 'job_page.dart';
import 'job_row.dart';
import 'stream_pick_page.dart';
import 'theme.dart';
import 'widgets.dart';

/// The second tab: every download, sorted by kind, with Add and Paste at the top.
class DownloadsPage extends StatelessWidget {
  const DownloadsPage({super.key, required this.store, required this.onAdd, required this.onPaste});
  final Store store;
  final VoidCallback onAdd, onPaste;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: store,
    builder: (context, _) {
      final s = store;
      final l = context.l;
      final filters = [
        (Filter.all, 'inbox', l.downloadsFilterAll),
        (Filter.active, 'hourglass', l.downloadsFilterActive),
        (Filter.done, 'done', l.downloadsFilterDone),
        (Filter.video, 'videos', l.downloadsFilterVideos),
        (Filter.music, 'music', l.downloadsFilterMusic),
        (Filter.other, 'documents', l.downloadsFilterOther),
      ];
      final anyPaused = s.jobs.any((j) => j.paused || j.failed);
      final anyRunning = s.jobs.any((j) => j.running || j.waiting);
      // Stream picks finished videos, songs and photos to play on a TV or another screen.
      final canPick = !Platform.isIOS && s.jobs.any((j) => j.finished && const {'video', 'music', 'image'}.contains(j.kind));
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
                      message: '${l.downloadsPasteLinkTip}  ${key('Mod+V')}',
                      child: SizedBox(
                        height: 48,
                        child: Row(children: [
                          const SizedBox(width: 14),
                          const Glyph('paste', size: 18),
                          const SizedBox(width: 10),
                          Expanded(child: Text(l.downloadsPasteHint, style: txt(13.5, color: Rc.muted), maxLines: 1)),
                        ]),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              // A flat page button, as on the computer (no pill behind it).
              IconPill(icon: 'plus', label: l.commonAdd, tip: '${l.downloadsAddTip}  ${key('Mod+N')}', onTap: onAdd, size: 48, tint: Rc.n2, filled: true),
            ]),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
          // The tiles grow with the phone's text size, so nothing in them is cut off.
          sliver: SliverGrid(
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              mainAxisSpacing: 8,
              crossAxisSpacing: 8,
              mainAxisExtent: 70 + 30 * (MediaQuery.textScalerOf(context).scale(100) / 100 - 1).clamp(0.0, 2.0),
            ),
            delegate: SliverChildListDelegate([
              for (final (flt, icon, label) in filters) _FilterTile(icon: icon, label: label, count: s.count(flt), on: s.filter == flt, onTap: () => s.setFilter(flt)),
            ]),
          ),
        ),
        if (anyRunning || anyPaused || canPick)
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 6),
            sliver: SliverToBoxAdapter(
              child: Row(children: [
                Text(l.downloadsCount(s.visible.length), style: txt(12.5, color: Rc.soft)),
                const Spacer(),
                if (canPick)
                  IconPill(icon: 'stream', label: l.streamStart, tip: l.streamStartTip, onTap: () => go(context, StreamPickPage(store: s)), size: 34, tint: Rc.n4),
                if (canPick && (anyRunning || anyPaused)) const SizedBox(width: 8),
                if (anyRunning)
                  IconPill(icon: 'pause', label: l.downloadsPauseAll, tip: '${l.downloadsPauseAll}  ${key('Mod+Shift+P')}', onTap: s.pauseAll, size: 34, tint: Rc.amber, filled: true)
                else if (anyPaused)
                  IconPill(icon: 'resume', label: l.downloadsResumeAll, tip: '${l.downloadsResumeAll}  ${key('Mod+Shift+R')}', onTap: s.resumeAll, size: 34, tint: Rc.n1, filled: true),
              ]),
            ),
          ),
        if (s.visible.isEmpty)
          SliverFillRemaining(
            hasScrollBody: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(32, 30, 32, 60),
              child: Column(children: [
                Text(s.filter == Filter.all ? l.downloadsEmptyTitle : l.downloadsEmptyFilteredTitle, style: txt(15, weight: FontWeight.w600)),
                const SizedBox(height: 6),
                Text(s.filter == Filter.all ? l.downloadsEmptyBody : l.downloadsEmptyFilteredBody,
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
