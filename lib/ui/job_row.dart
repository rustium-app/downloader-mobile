import 'package:flutter/material.dart';

import '../format.dart' as f;
import '../model/store.dart';
import '../src/rust/api/engine.dart' as rust;
import 'theme.dart';
import 'widgets.dart';

/// One download in the list: kind tile, name, a line of light for progress, and the facts in
/// one short line. Tap for details, the button to pause or resume.
class JobRow extends StatelessWidget {
  const JobRow({super.key, required this.job, required this.networks, required this.onTap, required this.onToggle, required this.onOpen});
  final Job job;
  final List<rust.Net> networks;
  final VoidCallback onTap, onToggle, onOpen;

  @override
  Widget build(BuildContext context) {
    final j = job;
    final colors = _flowColors(j, networks);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
        child: Row(children: [
          KindTile(kind: j.kind, source: j.source, progress: j.share, live: j.running),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                if (j.source == 'torrent') const Padding(padding: EdgeInsets.only(right: 5), child: Glyph('magnet', size: 12)),
                if (j.source == 'video') const Padding(padding: EdgeInsets.only(right: 5), child: Glyph('stream', size: 12)),
                Expanded(
                  child: Text(j.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600, letterSpacing: -0.2)),
                ),
              ]),
              if (!j.finished) ...[
                const SizedBox(height: 3),
                FlowBar(value: j.share, live: j.running, indeterminate: j.running && j.total == null, colors: colors),
              ] else
                const SizedBox(height: 4),
              _Meta(job: j, networks: networks),
            ]),
          ),
          const SizedBox(width: 8),
          if (j.finished)
            IconPill(icon: 'open', tip: 'Open  ${key('Mod+O')}', onTap: onOpen, size: 32)
          else if (j.running || j.state == 'queued')
            IconPill(icon: 'pause', tip: 'Pause  Space', onTap: onToggle, size: 32)
          else
            IconPill(icon: j.failed ? 'retry' : 'resume', tip: j.failed ? 'Try again  Space' : 'Resume  Space', onTap: onToggle, size: 32),
        ]),
      ),
    );
  }

  /// The line of light takes the colours of the networks carrying the download.
  static List<Color> _flowColors(Job j, List<rust.Net> nets) {
    final used = j.shares.where((s) => s.speed > 0).map((s) => nets.where((n) => n.id == s.network).firstOrNull?.kind ?? 'other').toSet();
    if (j.source == 'torrent') return const [Rc.n4, Rc.n5];
    if (j.source == 'video') return const [Rc.n5, Rc.pink];
    if (used.length > 1) return [for (final k in used) Rc.network(k)];
    if (used.length == 1) return [Rc.network(used.first), Rc.n3];
    return const [Rc.n2, Rc.n3];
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
      if (parts.isNotEmpty) parts.add(const TextSpan(text: '  ·  ', style: TextStyle(color: Rc.faint)));
      parts.add(TextSpan(text: text, style: figure ? fig(11, color: color ?? Rc.soft, weight: FontWeight.w400) : TextStyle(color: color ?? Rc.soft)));
    }

    switch (j.state) {
      case 'done':
        add(f.size(j.total ?? j.done), figure: true);
        add(f.ago(j.addedAt));
        if (j.source == 'torrent') add('Torrent');
      case 'failed':
        add(j.error ?? 'Stopped', color: Rc.red);
      case 'queued':
        add('Waiting for a free slot');
        if (j.total != null) add(f.size(j.total), figure: true);
      case 'paused':
        add(j.total == null ? f.size(j.done) : '${f.size(j.done)} of ${f.size(j.total)}', figure: true);
        add('Paused', color: Rc.amber);
      case 'checking':
        add('Checking what is on disk');
      case 'connecting':
        add('Connecting');
      default:
        add(j.total == null ? f.size(j.done) : '${f.size(j.done)} of ${f.size(j.total)}', figure: true);
        add(f.speed(j.speed), color: Rc.text, figure: true);
        if (j.eta != null) add('${f.eta(j.eta)} left');
        if (j.source == 'torrent') {
          add('${j.peers} peers');
        } else {
          final live = j.shares.where((s) => s.speed > 0).map((s) => networks.where((n) => n.id == s.network).firstOrNull?.name).whereType<String>().toList();
          if (live.length > 1) add(live.join(' + '), color: Rc.n2);
        }
    }
    return Text.rich(TextSpan(children: parts), maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 11.5));
  }
}
