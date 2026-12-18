import 'package:flutter/material.dart';

import '../format.dart' as f;
import '../model/store.dart';
import '../platform/native.dart';
import '../src/rust/api/engine.dart' as rust;
import 'theme.dart';
import 'widgets.dart';

Future<void> openSettings(BuildContext context, Store store) => showSheet(context, (_) => _Settings(store: store));

class _Settings extends StatefulWidget {
  const _Settings({required this.store});
  final Store store;

  @override
  State<_Settings> createState() => _SettingsState();
}

class _SettingsState extends State<_Settings> {
  int _limit = 0;
  String _version = '';
  String? _videoNote;
  bool _updating = false;

  static const _limits = [0, 1000000, 2000000, 5000000, 10000000, 25000000];

  @override
  void initState() {
    super.initState();
    if (widget.store.hasEngine) _limit = rust.speedLimit().first.toInt();
    Native.version().then((v) => mounted ? setState(() => _version = v) : null);
  }

  Future<void> _updateVideo() async {
    setState(() => _updating = true);
    try {
      final r = await NativeJobs.updateVideoSupport();
      setState(() => _videoNote = r.isEmpty ? 'Video support is up to date' : r);
    } catch (e) {
      setState(() => _videoNote = 'Could not update: $e');
    } finally {
      if (mounted) setState(() => _updating = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.store;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(18, 0, 18, 24),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const SheetHead(title: 'Settings'),
        const SizedBox(height: 14),
        if (s.hasEngine) ...[
          const Row(children: [Glyph('speed', size: 16), SizedBox(width: 8), Text('Download speed limit', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600))]),
          const SizedBox(height: 10),
          Wrap(spacing: 6, runSpacing: 6, children: [
            for (final l in _limits)
              GestureDetector(
                onTap: () {
                  rust.setSpeedLimit(down: l, up: rust.speedLimit().last.toInt());
                  setState(() => _limit = l);
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
                  decoration: BoxDecoration(
                    color: _limit == l ? Rc.n2.withValues(alpha: 0.10) : Rc.raised,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: _limit == l ? Rc.n2.withValues(alpha: 0.6) : Rc.line),
                  ),
                  child: Text(l == 0 ? 'No limit' : f.speed(l), style: fig(12, color: _limit == l ? Rc.text : Rc.soft)),
                ),
              ),
          ]),
          const SizedBox(height: 18),
        ],
        _row('folder', 'Files go to', s.downloadsDir.isEmpty ? 'This phone' : s.downloadsDir.replaceFirst('/storage/emulated/0/', '')),
        _row('chip', 'Edition', switch (s.edition) {
          'full' => 'Full: web, torrents and video sites',
          'play' => 'Google Play: web and torrents',
          _ => 'iPhone: web downloads, your computer, AirPlay',
        }),
        if (s.videoSites) ...[
          const SizedBox(height: 4),
          Row(children: [
            const Expanded(child: Text('Video sites change often. Update the video reader when a site stops working.', style: TextStyle(fontSize: 11.5, color: Rc.soft))),
            const SizedBox(width: 10),
            IconPill(icon: 'retry', label: _updating ? 'Updating' : 'Update', tip: 'Update video support', size: 34, onTap: _updating ? null : _updateVideo),
          ]),
          if (_videoNote != null) Padding(padding: const EdgeInsets.only(top: 6), child: Text(_videoNote!, style: const TextStyle(fontSize: 11.5, color: Rc.n2))),
          const SizedBox(height: 10),
        ],
        _row('info', 'Version', _version),
        _row('code', 'Free and open source', 'Apache-2.0. Nothing about you is collected or sent anywhere.'),
      ]),
    );
  }

  Widget _row(String icon, String label, String value) => Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Padding(padding: const EdgeInsets.only(top: 1), child: Glyph(icon, size: 16)),
          const SizedBox(width: 10),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(label, style: const TextStyle(fontSize: 11.5, color: Rc.muted)),
              const SizedBox(height: 2),
              Text(value, style: const TextStyle(fontSize: 13)),
            ]),
          ),
        ]),
      );
}
