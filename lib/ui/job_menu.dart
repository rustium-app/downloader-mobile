import 'dart:io' show Platform;

import 'package:flutter/material.dart';

import '../format.dart' as f;
import '../model/store.dart';
import '../platform/native.dart';
import 'job_page.dart';
import 'theme.dart';
import 'tv_page.dart';
import 'widgets.dart';

/// Hold a download: every action for it in one place.
Future<void> openJobMenu(BuildContext context, Store store, Job job) => showSheet(context, (_) => _Menu(store: store, job: job, parent: context));

class _Menu extends StatelessWidget {
  const _Menu({required this.store, required this.job, required this.parent});
  final Store store;
  final Job job;

  /// The screen the menu was opened from: actions run there once the menu has closed.
  final BuildContext parent;

  @override
  Widget build(BuildContext sheet) {
    final context = parent;
    final j = job;
    final engine = j.runner == Runner.engine;
    final media = j.kind == 'video' || j.kind == 'music' || j.kind == 'image';
    void close() => Navigator.of(sheet).pop();
    final items = <(String, String, String?, VoidCallback)>[
      if (j.running || j.waiting) ('pause', 'Pause', 'Space', () => store.pause(j)),
      if (j.paused || j.failed) (j.failed ? 'retry' : 'resume', j.failed ? 'Try again' : 'Resume', 'Space', () => store.resume(j)),
      if (!j.finished && !j.forced) ('force', 'Force start', key('Mod+Enter'), () => store.forceStart(j)),
      if (engine && !j.finished) ('speed', 'Speed limit', key('Mod+L'), () => openLimits(context, store, j)),
      if (j.finished && media && Platform.isIOS) ('play', 'Play', key('Mod+P'), () => Native.play(j.path)),
      if (j.finished && !Platform.isIOS) ('open', media ? 'Play or open' : 'Open', key('Mod+O'), () => Native.open(j.path)),
      if (j.finished) ('upload', 'Share', key('Mod+Shift+S'), () => Native.share(j.path)),
      if (j.finished && media && !Platform.isIOS) ('tv', 'Send to TV or computer', key('Mod+T'), () => go(context, TvPage(job: j))),
      if (j.url.isNotEmpty)
        (
          'link',
          'Copy link',
          key('Mod+C'),
          () {
            Native.copy(j.url);
            toast(context, 'Link copied');
          },
        ),
      ('info', 'Details', 'Enter', () => go(context, JobPage(store: store, jobKey: j.key))),
      ('trash', 'Remove', 'Delete', () => confirmRemove(context, store, j)),
    ];
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 0, 18, 18),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SheetHead(
            title: j.name,
            subtitle: j.finished
                ? f.size(j.total ?? j.done)
                : '${f.percent(j.share)}  ·  ${j.total == null ? f.size(j.done) : '${f.size(j.done)} of ${f.size(j.total)}'}',
          ),
          const SizedBox(height: 10),
          for (final (icon, label, shortcut, action) in items)
            InkWell(
              borderRadius: BorderRadius.circular(10),
              onTap: () {
                // Pages and sheets open over the menu after it closes.
                close();
                action();
              },
              child: Tooltip(
                message: shortcut == null ? label : '$label  $shortcut',
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 4),
                  child: Row(
                    children: [
                      Glyph(icon, size: 19),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Text(
                          label,
                          style: txt(14.5, weight: FontWeight.w500, color: icon == 'trash' ? Rc.red : Rc.text),
                        ),
                      ),
                      if (shortcut != null) Text(shortcut, style: txt(11.5, color: Rc.faint)),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Download and upload limits for one download.
Future<void> openLimits(BuildContext context, Store store, Job job) => showSheet(context, (_) => _Limits(store: store, jobKey: job.key));

const limitSteps = [0, 250000, 500000, 1000000, 2000000, 5000000, 10000000, 25000000];

class _Limits extends StatelessWidget {
  const _Limits({required this.store, required this.jobKey});
  final Store store;
  final String jobKey;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: store,
    builder: (context, _) {
      final j = store.byKey(jobKey);
      if (j == null) return const SizedBox(height: 80);
      String label(int v) => v == 0 ? 'No limit' : f.speed(v);
      return Padding(
        padding: const EdgeInsets.fromLTRB(18, 0, 18, 22),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SheetHead(title: 'Speed limit', subtitle: j.name),
            const SizedBox(height: 16),
            Row(
              children: [
                const Glyph('download', size: 16),
                const SizedBox(width: 8),
                Text('Download', style: txt(13.5, weight: FontWeight.w600)),
              ],
            ),
            const SizedBox(height: 10),
            Choices<int>(
              values: limitSteps,
              selected: j.downLimit,
              label: label,
              onPick: (v) => store.setLimits(j, down: v, up: j.upLimit),
            ),
            if (j.source == 'torrent') ...[
              const SizedBox(height: 18),
              Row(
                children: [
                  const Glyph('upload', size: 16),
                  const SizedBox(width: 8),
                  Text('Upload to other people', style: txt(13.5, weight: FontWeight.w600)),
                ],
              ),
              const SizedBox(height: 10),
              Choices<int>(
                values: limitSteps,
                selected: j.upLimit,
                label: label,
                onPick: (v) => store.setLimits(j, down: j.downLimit, up: v),
              ),
            ],
          ],
        ),
      );
    },
  );
}

Future<void> confirmRemove(BuildContext context, Store store, Job j, {bool leave = false}) async {
  final choice = await showDialog<int>(
    context: context,
    builder: (c) => AlertDialog(
      backgroundColor: Rc.raised,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: Rc.lineStrong),
      ),
      title: Text('Remove this download?', style: txt(16, weight: FontWeight.w600)),
      content: Text(
        j.finished ? 'Keep the file on the phone, or delete it too.' : 'The part downloaded so far is deleted.',
        style: txt(13, color: Rc.soft),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(c, 0),
          child: Text('Cancel', style: txt(14, color: Rc.soft)),
        ),
        if (j.finished)
          TextButton(
            onPressed: () => Navigator.pop(c, 1),
            child: Text('Keep file', style: txt(14)),
          ),
        TextButton(
          onPressed: () => Navigator.pop(c, 2),
          child: Text(j.finished ? 'Delete file' : 'Remove', style: txt(14, color: Rc.red)),
        ),
      ],
    ),
  );
  if (choice == null || choice == 0) return;
  await store.remove(j, deleteFile: choice == 2);
  if (leave && context.mounted) Navigator.of(context).maybePop();
}
