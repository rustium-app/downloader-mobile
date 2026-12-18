import 'package:flutter/material.dart';

import '../format.dart' as f;
import '../model/store.dart';
import '../platform/native.dart';
import 'theme.dart';
import 'widgets.dart';

Future<void> openAddSheet(BuildContext context, Store store, {String? initial}) =>
    showSheet(context, (_) => _AddSheet(store: store, initial: initial));

class _AddSheet extends StatefulWidget {
  const _AddSheet({required this.store, this.initial});
  final Store store;
  final String? initial;

  @override
  State<_AddSheet> createState() => _AddSheetState();
}

class _AddSheetState extends State<_AddSheet> {
  late final TextEditingController _text = TextEditingController(text: widget.initial ?? '');
  f.LinkKind _kind = f.LinkKind.none;
  bool _busy = false;
  String? _error;
  Map<String, dynamic>? _video;
  String _format = 'best';

  @override
  void initState() {
    super.initState();
    _text.addListener(_changed);
    _changed();
  }

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _changed() {
    final k = f.linkKind(_text.text);
    if (k != _kind) {
      setState(() {
        _kind = k;
        _video = null;
        _error = null;
      });
      if (k == f.LinkKind.video && widget.store.videoSites) _lookUp();
    }
  }

  Future<void> _lookUp() async {
    final url = _text.text.trim();
    setState(() => _busy = true);
    try {
      final info = await NativeJobs.videoInfo(url);
      if (mounted && _text.text.trim() == url) setState(() => _video = info);
    } catch (e) {
      if (mounted) setState(() => _error = 'Could not read this video: ${_short(e)}');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  String _short(Object e) {
    final t = '$e'.replaceFirst(RegExp(r'^PlatformException\([^,]*, '), '').replaceAll(RegExp(r', null.*$'), '');
    return t.length > 160 ? '${t.substring(0, 160)}...' : t;
  }

  Future<void> _go() async {
    final url = _text.text.trim();
    final s = widget.store;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      if (_kind == f.LinkKind.video && s.videoSites) {
        final v = _video;
        await s.addVideo(url: url, format: _format, title: (v?['title'] as String?) ?? 'Video', audioOnly: _format == 'audio');
      } else {
        await s.add(url);
      }
      if (mounted) Navigator.of(context).pop();
    } catch (e) {
      if (mounted) setState(() => _error = _short(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _torrentFile() async {
    final path = await Native.pickTorrent();
    if (path == null) return;
    try {
      await widget.store.addTorrentFile(path);
      if (mounted) Navigator.of(context).pop();
    } catch (e) {
      if (mounted) setState(() => _error = _short(e));
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.store;
    final canGo = !_busy &&
        switch (_kind) {
          f.LinkKind.web => true,
          f.LinkKind.magnet => s.torrents,
          f.LinkKind.video => s.videoSites ? _video != null : true,
          f.LinkKind.none => false,
        };
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 0, 18, 18),
      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
        const SheetHead(title: 'Add link'),
        const SizedBox(height: 14),
        Container(
          decoration: BoxDecoration(color: Rc.sunk, borderRadius: BorderRadius.circular(12), border: Border.all(color: Rc.lineStrong)),
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Row(children: [
            Glyph(_kind == f.LinkKind.magnet ? 'magnet' : (_kind == f.LinkKind.video ? 'stream' : 'link'), size: 18),
            const SizedBox(width: 10),
            Expanded(
              child: TextField(
                controller: _text,
                autofocus: widget.initial == null,
                minLines: 1,
                maxLines: 3,
                keyboardType: TextInputType.url,
                style: const TextStyle(fontSize: 13.5),
                decoration: InputDecoration(
                  border: InputBorder.none,
                  hintText: s.torrents ? 'Paste a web or magnet link' : 'Paste a web link',
                  hintStyle: const TextStyle(color: Rc.muted),
                ),
                onSubmitted: (_) => canGo ? _go() : null,
              ),
            ),
            if (_text.text.isNotEmpty)
              IconButton(tooltip: 'Clear', icon: const Glyph('close', size: 16), onPressed: () => _text.clear())
            else
              IconPill(
                icon: 'paste',
                tip: 'Paste link  ${key('Mod+V')}',
                size: 30,
                onTap: () async {
                  final t = await Native.clipboardLink();
                  if (t != null) _text.text = f.firstLink(t) ?? t.trim();
                },
              ),
          ]),
        ),
        const SizedBox(height: 10),
        _what(),
        if (_video != null) ...[const SizedBox(height: 12), _videoPanel()],
        if (_error != null) ...[
          const SizedBox(height: 10),
          Text(_error!, style: const TextStyle(color: Rc.red, fontSize: 12)),
        ],
        const SizedBox(height: 16),
        Row(children: [
          if (s.torrents)
            IconPill(icon: 'magnet', label: '.torrent file', tip: 'Open .torrent file  ${key('Mod+O')}', onTap: _torrentFile, size: 42),
          const Spacer(),
          NeonButton(label: _busy ? 'Working' : 'Download', icon: 'download', tip: 'Download  Enter', onTap: canGo ? _go : null, height: 42),
        ]),
      ]),
    );
  }

  Widget _what() {
    final s = widget.store;
    final (icon, text, color) = switch (_kind) {
      f.LinkKind.web => ('download', 'A file on the web. It downloads over several connections at once.', Rc.soft),
      f.LinkKind.magnet => s.torrents
          ? ('magnet', 'A torrent. It downloads from other people sharing it.', Rc.soft)
          : ('warning', 'Torrents are not in this edition.', Rc.amber),
      f.LinkKind.video => s.videoSites
          ? ('stream', _busy && _video == null ? 'Reading the video' : 'A video page. Pick a quality below.', Rc.soft)
          : ('warning', 'This is a page, not a file. It will save the page itself.', Rc.amber),
      f.LinkKind.none => ('info', 'Links start with https:// ${s.torrents ? 'or magnet:' : ''}', Rc.muted),
    };
    return Row(children: [
      Glyph(icon, size: 14),
      const SizedBox(width: 8),
      Expanded(child: Text(text, style: TextStyle(fontSize: 12, color: color))),
      if (_busy && _kind == f.LinkKind.video && _video == null)
        const SizedBox(width: 60, child: _Searching()),
    ]);
  }

  Widget _videoPanel() {
    final v = _video!;
    final formats = (v['formats'] as List? ?? const []).map((e) => Map<String, dynamic>.from(e as Map)).toList();
    final choices = <(String, String, String)>[
      ('best', 'Best', 'Highest quality'),
      for (final fm in formats) (fm['id'] as String, fm['label'] as String, (fm['size'] as num?) != null ? f.size(fm['size'] as num) : ''),
      ('audio', 'Audio only', 'Sound, no picture'),
    ];
    return Panel(
      padding: const EdgeInsets.all(12),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text((v['title'] as String?) ?? 'Video', maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600)),
        const SizedBox(height: 2),
        Text(
          [if (v['uploader'] != null) v['uploader'], if (v['duration'] != null) f.eta(v['duration'] as num)].join('  ·  '),
          style: const TextStyle(fontSize: 11.5, color: Rc.soft),
        ),
        const SizedBox(height: 10),
        Wrap(spacing: 6, runSpacing: 6, children: [
          for (final c in choices)
            GestureDetector(
              onTap: () => setState(() => _format = c.$1),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                decoration: BoxDecoration(
                  color: _format == c.$1 ? Rc.n2.withValues(alpha: 0.10) : Rc.raised,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: _format == c.$1 ? Rc.n2.withValues(alpha: 0.6) : Rc.line),
                ),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
                  Text(c.$2, style: fig(12, color: _format == c.$1 ? Rc.text : Rc.soft)),
                  if (c.$3.isNotEmpty) Text(c.$3, style: const TextStyle(fontSize: 10, color: Rc.muted)),
                ]),
              ),
            ),
        ]),
      ]),
    );
  }
}

class _Searching extends StatelessWidget {
  const _Searching();

  @override
  Widget build(BuildContext context) => const FlowBar(value: 0, indeterminate: true, height: 2);
}
