import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../format.dart' as f;
import '../l10n/l10n.dart';
import '../model/store.dart';
import 'theme.dart';
import 'tv_page.dart';
import 'widgets.dart';

/// Picks keep the order they were made in: a tap adds a file at the end, a second tap takes
/// it out and the ones after it move up a number (the computer's stream_picker::toggle).
void togglePick(List<String> pick, String key) => pick.contains(key) ? pick.remove(key) : pick.add(key);

/// A file's place in the order, counted from 1, or null when it is not picked.
int? pickNumber(List<String> pick, String key) {
  final i = pick.indexOf(key);
  return i < 0 ? null : i + 1;
}

/// What can be streamed: finished videos, songs and photos still on the phone.
bool canStream(Job j) => j.finished && const {'video', 'music', 'image'}.contains(j.kind) && j.path.isNotEmpty && File(j.path).existsSync();

/// Choose what to stream, as on the computer: tap files in the order they should play, and
/// they play on a TV or in any browser one after another. Back or Cancel leaves and forgets
/// the picks.
class StreamPickPage extends StatefulWidget {
  const StreamPickPage({super.key, required this.store});
  final Store store;

  @override
  State<StreamPickPage> createState() => _StreamPickPageState();
}

class _StreamPickPageState extends State<StreamPickPage> {
  final List<String> _pick = [];

  List<Job> get _files => widget.store.jobs.where(canStream).toList();

  void _toggle(Job j) {
    HapticFeedback.selectionClick();
    setState(() => togglePick(_pick, j.key));
  }

  void _stream() {
    final jobs = [for (final k in _pick) widget.store.byKey(k)].whereType<Job>().toList();
    if (jobs.isEmpty) return;
    // The picker closes as the TV page opens: Back from there returns to the list.
    Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => TvPage(job: jobs.first, jobs: jobs)));
  }

  @override
  Widget build(BuildContext context) => CallbackShortcuts(
    bindings: {const SingleActivator(LogicalKeyboardKey.escape): () => Navigator.maybePop(context)},
    child: ListenableBuilder(
      listenable: widget.store,
      builder: (context, _) {
        final l = context.l;
        final files = _files;
        _pick.removeWhere((k) => !files.any((j) => j.key == k));
        return PageFrame(
          title: l.streamPickTitle,
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 2, 16, 10),
                child: Text(l.streamPickHint, style: txt(12.5, color: Rc.soft)),
              ),
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.fromLTRB(8, 0, 8, 12),
                  itemCount: files.length,
                  itemBuilder: (_, i) => _row(files[i]),
                ),
              ),
              _bar(context, files),
            ],
          ),
        );
      },
    ),
  );

  Widget _row(Job j) {
    final n = pickNumber(_pick, j.key);
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: () => _toggle(j),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 7),
        child: Row(
          children: [
            PickBadge(number: n),
            const SizedBox(width: 10),
            FileTile(name: j.name, kind: j.kind, path: j.path, done: true, size: 44),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(j.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: txt(13.5, weight: FontWeight.w500)),
                  const SizedBox(height: 2),
                  Text(f.size(j.total ?? j.done), style: fig(11.5, color: Rc.soft, weight: FontWeight.w400)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// The bar under the list: what is picked, Cancel and Stream, in the computer's words.
  Widget _bar(BuildContext context, List<Job> files) {
    final l = context.l;
    final picked = [for (final k in _pick) files.firstWhere((j) => j.key == k)];
    final photos = picked.isNotEmpty && picked.every((j) => j.kind == 'image');
    final (String line, String button) = switch (picked.length) {
      0 => (l.streamPickNone, l.streamStart),
      1 when photos => (l.streamSelectedPhotos(1), l.streamStartPhotos(1)),
      1 => switch (picked.first.kind) {
        'video' => (l.streamSelectedVideo, l.streamStartVideo),
        'music' => (l.streamSelectedSong, l.streamStartSong),
        _ => (l.streamSelectedFile, l.streamStartFile),
      },
      final n when photos => (l.streamSelectedPhotos(n), l.streamStartPhotos(n)),
      final n => (l.streamPicked(n), l.streamStartAll(n)),
    };
    return Container(
      padding: EdgeInsets.fromLTRB(16, 10, 16, 10 + MediaQuery.paddingOf(context).bottom),
      decoration: BoxDecoration(color: Rc.card, border: Border(top: BorderSide(color: Rc.line))),
      // The words get their own line, so they fit on small phones and in long languages.
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(line, style: txt(12.5, color: picked.isEmpty ? Rc.muted : Rc.soft)),
          const SizedBox(height: 8),
          // Wraps rather than overflows when a language's words run long.
          Wrap(
            alignment: WrapAlignment.end,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 4,
            runSpacing: 6,
            children: [
              TextButton(
                onPressed: () => Navigator.maybePop(context),
                child: Tooltip(message: '${l.streamCancelTip}  Esc', child: Text(l.streamCancel, style: txt(13.5, color: Rc.soft))),
              ),
              NeonButton(label: button, icon: 'stream', tip: l.streamStartTip, height: 42, onTap: picked.isEmpty ? null : _stream),
            ],
          ),
        ],
      ),
    );
  }
}

/// The number at the start of a row, as on the computer: a 22 px lavender disc with a soft
/// lavender glow and the number in dark ink, or an empty ring when the file is not picked.
class PickBadge extends StatelessWidget {
  const PickBadge({super.key, this.number});
  final int? number;

  static const lavender = Color(0xFFA99BFF);
  static const ink = Color(0xFF1B1535);

  @override
  Widget build(BuildContext context) {
    final n = number;
    return SizedBox.square(
      dimension: 22,
      child: n == null
          ? DecoratedBox(decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: Rc.lineStrong, width: 2)))
          : DecoratedBox(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: lavender,
                boxShadow: [BoxShadow(color: lavender.withValues(alpha: 0.45), blurRadius: 8)],
              ),
              child: Center(
                child: Text(
                  '$n',
                  style: TextStyle(fontSize: n >= 10 ? 10.5 : 12, fontWeight: FontWeight.w600, color: ink, height: 1, fontFeatures: const [FontFeature.tabularFigures()]),
                ),
              ),
            ),
    );
  }
}
