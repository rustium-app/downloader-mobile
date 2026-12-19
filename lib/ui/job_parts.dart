import 'package:flutter/material.dart';

import '../format.dart' as f;
import '../l10n/l10n.dart';
import '../src/rust/api/engine.dart' as rust;
import 'theme.dart';
import 'widgets.dart';

/// A section title on a download's screen.
class PartHeading extends StatelessWidget {
  const PartHeading({super.key, required this.icon, required this.text});
  final String icon, text;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Glyph(icon, size: 16),
      const SizedBox(width: 8),
      Text(text, style: txt(14, weight: FontWeight.w600)),
    ],
  );
}

/// Every connection of a web download: its network, how much it fetched, its speed now.
class ConnList extends StatelessWidget {
  const ConnList({super.key, required this.conns, required this.networks});
  final List<rust.Conn> conns;
  final List<rust.Net> networks;

  @override
  Widget build(BuildContext context) {
    final nets = networks;
    final peak = conns.fold<int>(1, (m, c) => c.bytes > m ? c.bytes : m);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        PartHeading(icon: 'flow', text: context.l.jobPageConnections),
        const SizedBox(height: 10),
        for (final c in conns.take(16))
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Row(
              children: [
                SizedBox(
                  width: 22,
                  child: Text('${c.number}', style: fig(11, color: Rc.muted)),
                ),
                SizedBox(
                  width: 70,
                  child: Text(netLabel(nets.where((n) => n.id == c.network).firstOrNull?.name ?? context.l.jobPartsPhone), style: txt(11, color: Rc.soft), maxLines: 1),
                ),
                Expanded(
                  child: FlowBar(
                    value: c.bytes / peak,
                    live: c.open && c.speed > 0,
                    height: 2,
                    colors: [Rc.network(nets.where((n) => n.id == c.network).firstOrNull?.kind ?? 'other'), Rc.n3],
                  ),
                ),
                const SizedBox(width: 10),
                SizedBox(
                  width: 76,
                  child: Text(
                    c.open ? f.speed(c.speed) : f.size(c.bytes),
                    textAlign: TextAlign.right,
                    style: fig(11, color: c.open ? Rc.text : Rc.muted),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

/// The files inside a torrent and how far each one is.
class FileList extends StatelessWidget {
  const FileList({super.key, required this.files});
  final List<rust.TorrentFile> files;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      PartHeading(icon: 'documents', text: context.l.jobPartsFiles(files.length)),
      const SizedBox(height: 10),
      for (final file in files.take(60))
        Padding(
          padding: const EdgeInsets.only(bottom: 7),
          child: Row(
            children: [
              Expanded(
                child: Text(file.name.split('/').last, maxLines: 1, overflow: TextOverflow.ellipsis, style: txt(12.5)),
              ),
              const SizedBox(width: 8),
              Text(context.l.jobPageDoneOfTotal(f.size(file.done), f.size(file.size)), style: fig(11, color: Rc.soft)),
            ],
          ),
        ),
    ],
  );
}
