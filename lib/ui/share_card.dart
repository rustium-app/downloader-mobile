import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../platform/native.dart';
import 'speed_chart.dart';
import 'speedtest_page.dart';
import 'theme.dart';
import 'widgets.dart';

/// Picture shapes for social media: a story (1080 x 1920) and a square post (1080 x 1080).
enum CardFormat {
  story('Story', 360, 640),
  square('Square', 360, 360);

  const CardFormat(this.label, this.width, this.height);
  final String label;
  final double width, height;
}

/// Opens the share sheet for a speed test: pick the shape and which result, see it, share it.
Future<void> openShareCard(BuildContext context, List<NetResult> results) => showSheet(context, (_) => _Share(results: results));

class _Share extends StatefulWidget {
  const _Share({required this.results});
  final List<NetResult> results;

  @override
  State<_Share> createState() => _ShareState();
}

class _ShareState extends State<_Share> {
  final _key = GlobalKey();
  CardFormat _format = CardFormat.story;

  /// 'every' for all results on one card, or one result's id (wifi, cell, ethernet, all).
  String _pick = 'every';
  bool _busy = false;
  String _device = '';

  @override
  void initState() {
    super.initState();
    Native.deviceModel().then((d) {
      if (mounted) setState(() => _device = d);
    });
  }

  List<NetResult> get _shown => _pick == 'every' ? widget.results : widget.results.where((r) => r.id == _pick).toList();

  Future<void> _send() async {
    setState(() => _busy = true);
    try {
      final boundary = _key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final image = await boundary.toImage(pixelRatio: 1080 / _format.width);
      final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
      await Native.shareImage(bytes!.buffer.asUint8List(), 'rustium-speed-${_format.name}.png');
    } catch (e) {
      if (mounted) toast(context, 'Could not make the picture: $e');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Widget _chip(String label, bool on, VoidCallback tap) => GestureDetector(
    onTap: () {
      HapticFeedback.selectionClick();
      tap();
    },
    child: AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: on ? Rc.n2.withValues(alpha: 0.09) : Rc.raised,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: on ? Rc.n2.withValues(alpha: 0.6) : Rc.line),
      ),
      child: Text(label, style: txt(12.5, weight: FontWeight.w500, color: on ? Rc.text : Rc.soft)),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final singles = widget.results.where((r) => r.id != 'all').toList();
    final hasAll = widget.results.any((r) => r.id == 'all');
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(18, 0, 18, 18),
      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
        const SheetHead(title: 'Share your speed', subtitle: 'A picture for your story or feed'),
        const SizedBox(height: 12),
        Center(
          child: SizedBox(
            height: 360,
            child: FittedBox(
              child: RepaintBoundary(key: _key, child: SpeedCard(results: _shown, format: _format, device: _device)),
            ),
          ),
        ),
        const SizedBox(height: 14),
        Text('Shape', style: txt(12, color: Rc.soft)),
        const SizedBox(height: 6),
        Wrap(spacing: 6, children: [for (final f in CardFormat.values) _chip(f.label, _format == f, () => setState(() => _format = f))]),
        const SizedBox(height: 12),
        Text('Results on the card', style: txt(12, color: Rc.soft)),
        const SizedBox(height: 6),
        Wrap(spacing: 6, runSpacing: 6, children: [
          if (widget.results.length > 1) _chip('Every result', _pick == 'every', () => setState(() => _pick = 'every')),
          for (final r in singles) _chip(r.name, _pick == r.id, () => setState(() => _pick = r.id)),
          if (hasAll) _chip('All together', _pick == 'all', () => setState(() => _pick = 'all')),
        ]),
        const SizedBox(height: 16),
        NeonButton(label: _busy ? 'Making the picture' : 'Share', icon: 'upload', expand: true, tip: 'Share to social media or a chat', onTap: _busy ? null : _send),
      ]),
    );
  }
}

/// The card itself, always drawn on black whatever the app's theme. The brand team's design
/// replaces this look; the shapes, the results and the share flow stay.
class SpeedCard extends StatelessWidget {
  const SpeedCard({super.key, required this.results, this.format = CardFormat.story, this.device = ''});
  final List<NetResult> results;
  final CardFormat format;

  /// The phone's model, for example "Google Pixel 9". Never its name, address or location.
  final String device;

  static const _white = Color(0xFFF5F5F7), _soft = Color(0xFFA1A1A8), _faint = Color(0xFF5C5C63);

  static String _mbps(int bytesPerSecond) {
    final v = bytesPerSecond * 8 / 1e6;
    return v >= 100 ? v.toStringAsFixed(0) : v.toStringAsFixed(1);
  }

  @override
  Widget build(BuildContext context) {
    final all = results.where((r) => r.id == 'all').firstOrNull;
    final singles = results.where((r) => r.id != 'all').toList();
    final best = all ?? singles.fold<NetResult?>(null, (b, r) => (b == null || r.down > b.down) ? r : b);
    final fastestSingle = singles.fold<int>(0, (m, r) => r.down > m ? r.down : m);
    final boost = all != null && fastestSingle > 0 ? all.down / fastestSingle : null;
    final story = format == CardFormat.story;
    final title = all != null ? (singles.isEmpty ? 'All my networks at once' : 'Every network, then all at once') : (singles.length == 1 ? singles.first.name : 'Speed test');
    final now = DateTime.now();
    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];

    Widget row(NetResult r) => Padding(
      padding: EdgeInsets.only(bottom: story ? 10 : 6),
      child: Row(children: [
        Glyph(r.id == 'all' ? 'connections' : (r.kind == 'cell' ? 'phone' : (r.kind == 'ethernet' ? 'ethernet' : 'wifi')), size: 15),
        const SizedBox(width: 8),
        Expanded(child: Text(r.id == 'all' ? 'All together' : r.name, style: TextStyle(color: _white, fontSize: 12.5, fontWeight: r.id == 'all' ? FontWeight.w600 : FontWeight.w400))),
        Text('${_mbps(r.down)} down', style: fig(11.5, color: r.id == 'all' ? const Color(0xFF22F0E6) : _white)),
        if (r.id != 'all') ...[
          const SizedBox(width: 10),
          Text('${_mbps(r.up)} up', style: fig(11.5, color: _soft)),
          const SizedBox(width: 10),
          Text('${r.ping} ms', style: fig(11.5, color: _soft)),
        ],
      ]),
    );

    return Container(
      width: format.width,
      height: format.height,
      decoration: BoxDecoration(color: Colors.black, borderRadius: BorderRadius.circular(18), border: Border.all(color: const Color(0x24FFFFFF))),
      clipBehavior: Clip.antiAlias,
      child: Stack(children: [
        Positioned(
          left: 0,
          right: 0,
          bottom: story ? 210 : 96,
          child: SpeedChart(down: (best?.samples.length ?? 0) > 2 ? best!.samples : const [0, 0], height: story ? 170 : 90, live: true),
        ),
        Padding(
          padding: EdgeInsets.fromLTRB(22, story ? 34 : 20, 22, 18),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            SvgPicture.asset('assets/brand/rustium-downloader-logo-on-dark.svg', height: story ? 18 : 14),
            SizedBox(height: story ? 64 : 18),
            Text(title, style: const TextStyle(color: _soft, fontSize: 13, fontWeight: FontWeight.w500)),
            const SizedBox(height: 4),
            Row(crossAxisAlignment: CrossAxisAlignment.baseline, textBaseline: TextBaseline.alphabetic, children: [
              NeonText(_mbps(best?.down ?? 0), style: fig(story ? 84 : 58, weight: FontWeight.w700)),
              const SizedBox(width: 6),
              Text('Mbps', style: fig(16, color: _soft)),
            ]),
            if (boost != null && boost > 1.05)
              Row(crossAxisAlignment: CrossAxisAlignment.baseline, textBaseline: TextBaseline.alphabetic, children: [
                Text('+${((boost - 1) * 100).round()}%', style: fig(22, weight: FontWeight.w700, color: const Color(0xFF3DF5A7))),
                const SizedBox(width: 8),
                const Text('over the fastest network alone', style: TextStyle(color: _soft, fontSize: 12)),
              ]),
            const Spacer(),
            if (results.length > 1) ...[for (final r in singles) row(r), if (all != null) row(all)],
            const SizedBox(height: 8),
            Container(height: 1, color: const Color(0x1AFFFFFF)),
            const SizedBox(height: 10),
            Row(children: [
              Expanded(
                child: Text([if (device.isNotEmpty) device, '${now.day} ${months[now.month - 1]} ${now.year}'].join('  ·  '), style: fig(11, color: _faint), maxLines: 1, overflow: TextOverflow.ellipsis),
              ),
              Text('rustium.app', style: fig(12, color: _white)),
            ]),
          ]),
        ),
      ]),
    );
  }
}
