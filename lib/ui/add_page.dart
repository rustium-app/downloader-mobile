import 'dart:io' show Platform;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../format.dart' as f;
import '../model/store.dart';
import '../platform/native.dart';
import 'theme.dart';
import 'widgets.dart';

enum AddWay { link, magnet, file }

/// Add a download on its own screen: a web link (or a video page), a magnet link, or a
/// .torrent file. Opened filled in when the app starts with a link on the clipboard.
class AddPage extends StatefulWidget {
  const AddPage({super.key, required this.store, this.initial});
  final Store store;
  final String? initial;

  @override
  State<AddPage> createState() => _AddPageState();
}

class _AddPageState extends State<AddPage> {
  late final TextEditingController _text = TextEditingController(text: widget.initial ?? '');
  late AddWay _way = (widget.initial ?? '').startsWith('magnet:') ? AddWay.magnet : AddWay.link;
  f.LinkKind _kind = f.LinkKind.none;
  bool _busy = false;
  String? _error;
  Map<String, dynamic>? _video;
  String _format = 'best';

  Store get s => widget.store;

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
    if (k == f.LinkKind.magnet && _way == AddWay.link) setState(() => _way = AddWay.magnet);
    if (k != _kind) {
      setState(() {
        _kind = k;
        _video = null;
        _error = null;
      });
      if (k == f.LinkKind.video && s.videoSites) _lookUp();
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
    final t = '$e'.replaceFirst(RegExp(r'^PlatformException\([^,]*, '), '').replaceAll(RegExp(r', null.*$'), '').replaceFirst('AnyhowException(', '');
    return t.length > 160 ? '${t.substring(0, 160)}...' : t;
  }

  bool get _canGo =>
      !_busy &&
      switch (_way) {
        AddWay.magnet => _kind == f.LinkKind.magnet && s.torrents,
        AddWay.link => _kind == f.LinkKind.web || (_kind == f.LinkKind.video && (!s.videoSites || _video != null)),
        AddWay.file => false,
      };

  Future<void> _go() async {
    final url = _text.text.trim();
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      if (_kind == f.LinkKind.video && s.videoSites) {
        await s.addVideo(url: url, format: _format, title: (_video?['title'] as String?) ?? 'Video', audioOnly: _format == 'audio');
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

  Future<void> _pickFile() async {
    final path = await Native.pickTorrent();
    if (path == null) return;
    try {
      await s.addTorrentFile(path);
      if (mounted) Navigator.of(context).pop();
    } catch (e) {
      if (mounted) setState(() => _error = _short(e));
    }
  }

  Future<void> _paste() async {
    final t = await Native.clipboardLink();
    if (t != null) _text.text = f.firstLink(t) ?? t.trim();
  }

  @override
  Widget build(BuildContext context) => CallbackShortcuts(
    bindings: {
      const SingleActivator(LogicalKeyboardKey.escape): () => Navigator.maybePop(context),
      if (s.torrents) SingleActivator(LogicalKeyboardKey.keyO, control: !Platform.isIOS, meta: Platform.isIOS): _pickFile,
    },
    child: PageFrame(
      title: 'Add a download',
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 40),
        children: [
          if (s.torrents) _ways(),
          const SizedBox(height: 16),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 220),
            switchInCurve: Curves.easeOutCubic,
            child: KeyedSubtree(key: ValueKey(_way), child: _way == AddWay.file ? _fileView() : _linkView()),
          ),
          if (_error != null)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Text(_error!, style: txt(12.5, color: Rc.red)),
            ),
        ],
      ),
    ),
  );

  Widget _ways() {
    Widget way(AddWay w, String icon, String label, String sub) {
      final on = _way == w;
      return Expanded(
        child: GestureDetector(
          onTap: () => setState(() => _way = w),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOutCubic,
            padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
            decoration: BoxDecoration(
              color: on ? Rc.n2.withValues(alpha: 0.08) : Rc.card,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: on ? Rc.n2.withValues(alpha: 0.6) : Rc.line),
            ),
            child: Column(
              children: [
                Glyph(icon, size: 24, dim: !on),
                const SizedBox(height: 8),
                Text(
                  label,
                  style: txt(13.5, weight: FontWeight.w600, color: on ? Rc.text : Rc.soft),
                ),
                const SizedBox(height: 2),
                Text(
                  sub,
                  textAlign: TextAlign.center,
                  style: txt(10.5, color: Rc.muted),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Row(
      children: [
        way(AddWay.link, 'link', 'Link', s.videoSites ? 'Files and videos' : 'Any file'),
        const SizedBox(width: 8),
        way(AddWay.magnet, 'magnet', 'Magnet', 'magnet:?...'),
        const SizedBox(width: 8),
        way(AddWay.file, 'folder', 'Torrent file', '.torrent'),
      ],
    );
  }

  Widget _linkView() {
    final magnet = _way == AddWay.magnet;
    final (icon, text, color) = magnet
        ? (_kind == f.LinkKind.magnet
              ? ('peers', 'A torrent. It downloads from people sharing it.', Rc.soft)
              : ('info', 'Paste a link that starts with magnet:', Rc.muted))
        : switch (_kind) {
            f.LinkKind.web => ('connections', 'A file on the web. It downloads over several connections at once.', Rc.soft),
            f.LinkKind.video =>
              s.videoSites
                  ? ('stream', _busy && _video == null ? 'Reading the video' : 'A video page. Pick a quality below.', Rc.soft)
                  : ('warning', 'This is a page, not a file. It will save the page itself.', Rc.amber),
            f.LinkKind.magnet => ('peers', 'That is a magnet link: it moved to Magnet.', Rc.soft),
            f.LinkKind.none => ('info', 'Links start with https://', Rc.muted),
          };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          decoration: BoxDecoration(
            color: Rc.sunk,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: Rc.lineStrong),
          ),
          padding: const EdgeInsets.fromLTRB(14, 4, 6, 4),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _text,
                  autofocus: widget.initial == null,
                  minLines: 2,
                  maxLines: 5,
                  keyboardType: TextInputType.url,
                  style: txt(14),
                  decoration: InputDecoration(
                    border: InputBorder.none,
                    hintText: magnet ? 'magnet:?xt=urn:btih:...' : 'https://',
                    hintStyle: txt(14, color: Rc.muted),
                  ),
                  onSubmitted: (_) => _canGo ? _go() : null,
                ),
              ),
              if (_text.text.isNotEmpty)
                IconButton(tooltip: 'Clear', icon: const Glyph('close', size: 16), onPressed: () => _text.clear())
              else
                IconPill(icon: 'paste', tip: 'Paste link  ${key('Mod+V')}', label: 'Paste', size: 36, onTap: _paste),
            ],
          ),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Glyph(icon, size: 14),
            const SizedBox(width: 8),
            Expanded(
              child: Text(text, style: txt(12.5, color: color)),
            ),
            if (_busy && _kind == f.LinkKind.video && _video == null)
              const SizedBox(width: 60, child: FlowBar(value: 0, indeterminate: true, height: 2)),
          ],
        ),
        if (_video != null && !magnet) ...[const SizedBox(height: 14), _videoPanel()],
        const SizedBox(height: 22),
        NeonButton(label: _busy ? 'Working' : 'Download', icon: 'download', tip: 'Download  Enter', expand: true, onTap: _canGo ? _go : null),
      ],
    );
  }

  Widget _fileView() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Panel(
        onTap: _pickFile,
        padding: const EdgeInsets.symmetric(vertical: 34, horizontal: 16),
        child: Center(
          child: Column(
            children: [
              const Glyph('open', size: 30),
              const SizedBox(height: 12),
              Text('Choose a .torrent file', style: txt(15, weight: FontWeight.w600)),
              const SizedBox(height: 4),
              Text('From Downloads, Files or any app that keeps files', style: txt(12, color: Rc.soft)),
            ],
          ),
        ),
      ),
      const SizedBox(height: 12),
      Text('You can also open a .torrent file from another app: Rustium is offered there.', style: txt(12, color: Rc.muted)),
    ],
  );

  Widget _videoPanel() {
    final v = _video!;
    final formats = (v['formats'] as List? ?? const []).map((e) => Map<String, dynamic>.from(e as Map)).toList();
    final choices = <(String, String, String)>[
      ('best', 'Best', 'Highest quality'),
      for (final fm in formats) (fm['id'] as String, fm['label'] as String, (fm['size'] as num?) != null ? f.size(fm['size'] as num) : ''),
      ('audio', 'Audio only', 'Sound, no picture'),
    ];
    return Panel(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            (v['title'] as String?) ?? 'Video',
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: txt(14, weight: FontWeight.w600),
          ),
          const SizedBox(height: 2),
          Text(
            [if (v['uploader'] != null) v['uploader'], if (v['duration'] != null) f.eta(v['duration'] as num)].join('  ·  '),
            style: txt(12, color: Rc.soft),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final c in choices)
                GestureDetector(
                  onTap: () => setState(() => _format = c.$1),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
                    decoration: BoxDecoration(
                      color: _format == c.$1 ? Rc.n2.withValues(alpha: 0.10) : Rc.raised,
                      borderRadius: BorderRadius.circular(9),
                      border: Border.all(color: _format == c.$1 ? Rc.n2.withValues(alpha: 0.6) : Rc.line),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(c.$2, style: fig(12.5, color: _format == c.$1 ? Rc.text : Rc.soft)),
                        if (c.$3.isNotEmpty) Text(c.$3, style: txt(10, color: Rc.muted)),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
