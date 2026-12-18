import 'dart:async';

import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../model/store.dart';
import '../platform/native.dart';
import '../src/rust/api/tv.dart' as tv;
import 'theme.dart';
import 'widgets.dart';

Future<void> openTv(BuildContext context, Store store, Job job) => showSheet(context, (_) => _Tv(job: job));

/// Play a finished file on a TV: TVs on the same Wi-Fi are listed, and any screen with a
/// browser can open the link or scan the code.
class _Tv extends StatefulWidget {
  const _Tv({required this.job});
  final Job job;

  @override
  State<_Tv> createState() => _TvState();
}

class _TvState extends State<_Tv> {
  tv.SharedFile? _file;
  List<tv.Screen> _screens = const [];
  String? _error;
  String? _playing;
  Timer? _t;

  @override
  void initState() {
    super.initState();
    _start();
  }

  Future<void> _start() async {
    try {
      await Native.tvListening(true);
      await tv.tvStart(deviceName: await Native.deviceName());
      final file = await tv.tvShare(path: widget.job.path, title: widget.job.name);
      if (!mounted) return;
      setState(() => _file = file);
      _t = Timer.periodic(const Duration(seconds: 1), (_) {
        if (mounted) setState(() => _screens = tv.tvScreens());
      });
    } catch (e) {
      if (mounted) setState(() => _error = '$e');
    }
  }

  @override
  void dispose() {
    _t?.cancel();
    Native.tvListening(false);
    super.dispose();
  }

  Future<void> _play(tv.Screen s) async {
    try {
      await tv.tvPlay(screenId: s.id, fileId: _file!.id);
      setState(() => _playing = s.id);
    } catch (e) {
      if (mounted) toast(context, 'That TV did not start: $e');
    }
  }

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(18, 0, 18, 22),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          SheetHead(title: 'Play on TV', subtitle: widget.job.name),
          const SizedBox(height: 14),
          if (_error != null) Text(_error!, style: const TextStyle(color: Rc.red, fontSize: 12.5)),
          Panel(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Column(children: [
              if (_screens.isEmpty)
                const Padding(
                  padding: EdgeInsets.fromLTRB(14, 10, 14, 12),
                  child: Row(children: [
                    Glyph('tv', size: 18),
                    SizedBox(width: 12),
                    Expanded(child: Text('Looking for TVs on this Wi-Fi', style: TextStyle(fontSize: 13, color: Rc.soft))),
                    SizedBox(width: 50, child: FlowBar(value: 0, indeterminate: true, height: 2)),
                  ]),
                ),
              for (final s in _screens)
                InkWell(
                  onTap: _file == null ? null : () => _play(s),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(14, 9, 10, 9),
                    child: Row(children: [
                      const Glyph('tv', size: 18),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text(s.name, style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w500)),
                          Text(s.model ?? s.ip, style: const TextStyle(fontSize: 11, color: Rc.muted)),
                        ]),
                      ),
                      if (_playing == s.id)
                        IconPill(icon: 'close', tip: 'Stop on this TV', label: 'Stop', size: 30, onTap: () {
                          tv.tvStop(screenId: s.id);
                          setState(() => _playing = null);
                        })
                      else
                        IconPill(icon: 'play', tip: 'Play on ${s.name}', label: 'Play', size: 30, onTap: _file == null ? null : () => _play(s)),
                    ]),
                  ),
                ),
            ]),
          ),
          if (_file != null) ...[
            const SizedBox(height: 14),
            Panel(
              child: Row(children: [
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(8)),
                  child: QrImageView(data: _file!.page, size: 92, padding: EdgeInsets.zero, backgroundColor: Colors.white),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    const Text('Any screen with a browser', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                    const SizedBox(height: 4),
                    const Text('Scan the code, or type the link on the TV.', style: TextStyle(fontSize: 11.5, color: Rc.soft)),
                    const SizedBox(height: 8),
                    SelectableText(_file!.page.replaceFirst('http://', ''), style: fig(12, color: Rc.n2)),
                  ]),
                ),
              ]),
            ),
          ],
        ]),
      );
}
