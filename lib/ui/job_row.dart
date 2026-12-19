import 'package:flutter/material.dart';

import '../format.dart' as f;
import '../l10n/l10n.dart';
import '../model/store.dart';
import '../src/rust/api/engine.dart' as rust;
import 'theme.dart';
import 'widgets.dart';

/// One download in the list: a picture of the file or its type, the name, a line of light for
/// progress and the facts in one short line. Tap for its screen, hold for every action.
class JobRow extends StatelessWidget {
  const JobRow({super.key, required this.job, required this.networks, required this.onTap, required this.onHold});
  final Job job;
  final List<rust.Net> networks;
  final VoidCallback onTap, onHold;

  @override
  Widget build(BuildContext context) {
    final j = job;
    return InkWell(
      onTap: onTap,
      onLongPress: onHold,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        child: Row(
          children: [
            FileTile(name: j.name, kind: j.kind, path: j.path, done: j.finished, progress: j.share, live: j.running),
            const SizedBox(width: 13),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    j.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: txt(14, weight: FontWeight.w600),
                  ),
                  if (!j.finished) ...[
                    const SizedBox(height: 4),
                    FlowBar(value: j.share, live: j.running, indeterminate: j.running && j.total == null, colors: _flowColors(j, networks)),
                  ] else
                    const SizedBox(height: 4),
                  _Meta(job: j, networks: networks),
                ],
              ),
            ),
            const SizedBox(width: 10),
            _Side(job: j),
          ],
        ),
      ),
    );
  }

  /// The line of light takes the colours of the networks carrying the download.
  static List<Color> _flowColors(Job j, List<rust.Net> nets) {
    final used = j.shares.where((s) => s.speed > 0).map((s) => nets.where((n) => n.id == s.network).firstOrNull?.kind ?? 'other').toSet();
    if (j.source == 'torrent') return [Rc.n4, Rc.n5];
    if (j.source == 'video') return [Rc.n5, Rc.pink];
    if (used.length > 1) return [for (final k in used) Rc.network(k)];
    if (used.length == 1) return [Rc.network(used.first), Rc.n3];
    return [Rc.n2, Rc.n3];
  }
}

/// The right side: the live percentage while downloading, a short state otherwise.
class _Side extends StatelessWidget {
  const _Side({required this.job});
  final Job job;

  @override
  Widget build(BuildContext context) {
    final j = job;
    if (j.finished) return Text(f.size(j.total ?? j.done), style: fig(11.5, color: Rc.soft));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Text(
          f.percent(j.share),
          style: fig(13, weight: FontWeight.w700, color: j.running ? Rc.text : Rc.soft),
        ),
        const SizedBox(height: 3),
        Text(switch (j.state) {
          'paused' => context.l.jobRowPaused,
          'failed' => context.l.jobPageStopped,
          'queued' => context.l.jobRowWaiting,
          _ => j.eta == null ? '' : f.eta(j.eta),
        }, style: txt(11, color: j.paused ? Rc.amber : (j.failed ? Rc.red : Rc.muted))),
      ],
    );
  }
}

class _Meta extends StatelessWidget {
  const _Meta({required this.job, required this.networks});
  final Job job;
  final List<rust.Net> networks;

  @override
  Widget build(BuildContext context) {
    final j = job;
    final parts = <InlineSpan>[];
    void add(String text, {Color? color, bool figure = false}) {
      if (parts.isNotEmpty)
        parts.add(
          TextSpan(
            text: '  ·  ',
            style: TextStyle(color: Rc.faint),
          ),
        );
      parts.add(
        TextSpan(
          text: text,
          style: figure ? fig(11, color: color ?? Rc.soft, weight: FontWeight.w400) : TextStyle(color: color ?? Rc.soft),
        ),
      );
    }

    final l = context.l;
    final what = switch (j.source) {
      'torrent' => l.jobRowTorrent,
      'video' => l.jobRowVideoSite,
      _ => null,
    };
    switch (j.state) {
      case 'done':
        add(f.ago(j.addedAt));
        if (what != null) add(what);
      case 'failed':
        add(j.error ?? l.jobPageStopped, color: Rc.red);
      case 'queued':
        add(l.jobPageWaitingSlot);
      case 'paused':
        add(j.total == null ? f.size(j.done) : l.jobPageDoneOfTotal(f.size(j.done), f.size(j.total)), figure: true);
        if (what != null) add(what);
      case 'checking':
        add(l.jobPageChecking);
      case 'connecting':
        add(j.source == 'torrent' ? l.jobPageLookingForPeers : l.jobPageConnecting);
      default:
        if (j.source == 'torrent' && j.peers == 0 && j.speed == 0) {
          add(j.total == null ? l.jobRowGettingDetails : l.jobPageLookingForPeers);
          break;
        }
        add(f.speed(j.speed), color: Rc.text, figure: true);
        add(j.total == null ? f.size(j.done) : l.jobPageDoneOfTotal(f.size(j.done), f.size(j.total)), figure: true);
        if (j.source == 'torrent') {
          add(l.jobRowPeers(j.peers));
        } else {
          final live = j.shares
              .where((s) => s.speed > 0)
              .map((s) => netLabel(networks.where((n) => n.id == s.network).firstOrNull?.name))
              .where((n) => n.isNotEmpty)
              .toList();
          if (live.length > 1) add(live.join(' + '), color: Rc.n2);
        }
    }
    return Text.rich(
      TextSpan(children: parts),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: const TextStyle(fontSize: 11.5),
    );
  }
}
