import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:intl/intl.dart' show DateFormat;

import '../format.dart' as f;
import '../l10n/l10n.dart';
import '../platform/native.dart';
import 'speedtest_page.dart';
import 'theme.dart';
import 'widgets.dart';

/// Picture shapes for social media: a story (1080 x 1920) and a square post (1080 x 1080).
enum CardFormat {
  story(360, 640),
  square(360, 360);

  const CardFormat(this.width, this.height);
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
      if (mounted) toast(context, context.l.shareFailed('$e'));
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
    final l = context.l;
    final singles = widget.results.where((r) => r.id != 'all').toList();
    final hasAll = widget.results.any((r) => r.id == 'all');
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(18, 0, 18, 18),
      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
        SheetHead(title: l.shareTitle, subtitle: l.shareSubtitle),
        const SizedBox(height: 12),
        Center(
          child: SizedBox(
            height: 380,
            child: FittedBox(
              child: RepaintBoundary(key: _key, child: SpeedCard(results: _shown, format: _format, device: _device)),
            ),
          ),
        ),
        const SizedBox(height: 14),
        Text(l.shareShape, style: txt(12, color: Rc.soft)),
        const SizedBox(height: 6),
        Wrap(spacing: 6, children: [
          _chip(l.shareStory, _format == CardFormat.story, () => setState(() => _format = CardFormat.story)),
          _chip(l.shareSquare, _format == CardFormat.square, () => setState(() => _format = CardFormat.square)),
        ]),
        const SizedBox(height: 12),
        Text(l.shareResults, style: txt(12, color: Rc.soft)),
        const SizedBox(height: 6),
        Wrap(spacing: 6, runSpacing: 6, children: [
          if (widget.results.length > 1) _chip(l.shareEvery, _pick == 'every', () => setState(() => _pick = 'every')),
          for (final r in singles) _chip(netName(context, r), _pick == r.id, () => setState(() => _pick = r.id)),
          if (hasAll) _chip(l.shareAllTogether, _pick == 'all', () => setState(() => _pick = 'all')),
        ]),
        const SizedBox(height: 16),
        NeonButton(label: _busy ? l.shareMaking : l.commonShare, icon: 'upload', expand: true, tip: l.shareButtonTip, onTap: _busy ? null : _send),
      ]),
    );
  }
}

/// A result's network in the app's language (never the Wi-Fi's own name).
String netName(BuildContext context, NetResult r) => switch (r.kind) {
  'all' => context.l.shareAllTogether,
  'cell' => context.l.commonMobileData,
  'ethernet' => context.l.commonEthernet,
  _ => context.l.commonWifi,
};

/// The card, drawn to the brand's design (rustium-brand/share-cards): one centred column, the
/// important part inside the middle of a story where social apps leave it uncovered. Always on
/// black whatever the app's theme.
class SpeedCard extends StatelessWidget {
  const SpeedCard({super.key, required this.results, this.format = CardFormat.story, this.device = ''});
  final List<NetResult> results;
  final CardFormat format;

  /// The phone's model, for example "Google Pixel 9". Never its name, address or location.
  final String device;

  static const _text = Color(0xFFF5F5F7), _soft = Color(0xFFA1A1A8), _muted = Color(0xFF8A8A92), _row = Color(0xFF08080A), _line = Color(0x14FFFFFF);

  static String _mbps(int bytesPerSecond) => f.decimal((bytesPerSecond * 8 / 1e6).toStringAsFixed(1));

  static String _icon(NetResult r) => switch (r.kind) {
    'all' => 'flow',
    'cell' => 'phone',
    'ethernet' => 'ethernet',
    _ => 'wifi',
  };

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final all = results.where((r) => r.id == 'all').firstOrNull;
    final singles = results.where((r) => r.id != 'all').toList();
    final hero = all ?? (singles.length == 1 ? singles.first : singles.fold<NetResult?>(null, (b, r) => (b == null || r.down > b.down) ? r : b));
    final label = all != null ? l.shareAllNetworks : (hero == null ? l.shareSpeedTest : netName(context, hero));
    final rows = results.length > 1 ? [...singles, ?all] : const <NetResult>[];
    final top = rows.fold<int>(1, (m, r) => math.max(m, r.down));
    final story = format == CardFormat.story;
    final date = DateFormat.MMMMd(l.localeName).format(DateTime.now());

    final logo = SvgPicture.asset('assets/brand/rustium-downloader-logo-on-dark.svg', height: story ? 30 : 20);
    final chip = Container(
      height: story ? 26 : 24,
      padding: const EdgeInsets.only(left: 8, right: 10),
      decoration: BoxDecoration(color: const Color(0xFF121214), borderRadius: BorderRadius.circular(13), border: Border.all(color: _line)),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        const Glyph('speed', size: 14),
        const SizedBox(width: 6),
        Text(l.shareSpeedTest, style: const TextStyle(color: _text, fontSize: 12, fontWeight: FontWeight.w500)),
      ]),
    );
    final figure = Row(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.baseline, textBaseline: TextBaseline.alphabetic, children: [
      NeonText(_mbps(hero?.down ?? 0), style: fig(story ? 76 : 56, weight: FontWeight.w700).copyWith(height: 1.0)),
      const SizedBox(width: 10),
      Text(l.unitMbps, style: TextStyle(color: _text, fontSize: story ? 20 : 16, fontWeight: FontWeight.w600)),
    ]);
    final url = Row(mainAxisSize: MainAxisSize.min, children: [
      SvgPicture.asset('assets/brand/rustium-app-icon.svg', width: 20, height: 20),
      const SizedBox(width: 8),
      const Text('rustium.app', style: TextStyle(color: _text, fontSize: 15, fontWeight: FontWeight.w600)),
    ]);
    final light = SizedBox(
      height: story ? 50 : 64,
      width: double.infinity,
      child: CustomPaint(painter: _Streams([for (final r in singles) Rc.network(r.kind == 'cell' ? 'phone' : r.kind)])),
    );

    Widget storyRow(NetResult r) => Container(
      margin: const EdgeInsets.only(bottom: 6),
      padding: const EdgeInsets.fromLTRB(8, 7, 14, 8),
      decoration: BoxDecoration(color: _row, borderRadius: BorderRadius.circular(16), border: Border.all(color: r.id == 'all' ? const Color(0x29FFFFFF) : _line)),
      child: Row(children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(color: Colors.black, borderRadius: BorderRadius.circular(12), border: Border.all(color: _line)),
          child: Center(child: Glyph(_icon(r), size: 18)),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(crossAxisAlignment: CrossAxisAlignment.baseline, textBaseline: TextBaseline.alphabetic, children: [
              Expanded(child: Text(netName(context, r), style: const TextStyle(color: _text, fontSize: 14, fontWeight: FontWeight.w600))),
              r.id == 'all' ? NeonText(_mbps(r.down), style: fig(22, weight: FontWeight.w700)) : Text(_mbps(r.down), style: fig(22, color: _text)),
              const SizedBox(width: 6),
              Text(l.unitMbps, style: const TextStyle(color: _muted, fontSize: 11)),
            ]),
            const SizedBox(height: 5),
            ClipRRect(
              borderRadius: BorderRadius.circular(2),
              child: SizedBox(
                height: 4,
                child: Stack(children: [
                  Container(color: const Color(0xFF1B1B1F)),
                  FractionallySizedBox(widthFactor: (r.down / top).clamp(0.02, 1.0), child: Container(decoration: BoxDecoration(gradient: Rc.rampGradient()))),
                ]),
              ),
            ),
          ]),
        ),
      ]),
    );

    Widget squareTile(NetResult r) => Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(color: _row, borderRadius: BorderRadius.circular(12), border: Border.all(color: r.id == 'all' ? const Color(0x29FFFFFF) : _line)),
      child: Row(children: [
        Glyph(_icon(r), size: 14),
        const SizedBox(width: 6),
        Expanded(child: Text(netName(context, r), maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: _soft, fontSize: 11, fontWeight: FontWeight.w500))),
        r.id == 'all' ? NeonText(_mbps(r.down), style: fig(16, weight: FontWeight.w700)) : Text(_mbps(r.down), style: fig(16, color: _text)),
      ]),
    );

    final details = Text([if (device.isNotEmpty) device, date].join('  ·  '), style: const TextStyle(color: _muted, fontSize: 11));

    return Container(
      width: format.width,
      height: format.height,
      color: Colors.black,
      child: story
          ? Stack(children: [
              // 84 px of the top and 114 px of the bottom stay clear for the social app's own buttons.
              Positioned(
                left: 24,
                right: 24,
                top: 84,
                bottom: 114,
                child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                  logo,
                  const SizedBox(height: 12),
                  chip,
                  Padding(padding: const EdgeInsets.only(top: 4), child: SizedBox(height: 50, child: OverflowBox(minWidth: format.width, maxWidth: format.width, child: light))),
                  Text(label, style: const TextStyle(color: _soft, fontSize: 14)),
                  const SizedBox(height: 2),
                  figure,
                  if (rows.isNotEmpty) ...[const SizedBox(height: 12), for (final r in rows) storyRow(r)],
                  const SizedBox(height: 10),
                  url,
                ]),
              ),
              Positioned(left: 0, right: 0, bottom: 40, child: Center(child: details)),
            ])
          : Padding(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 16),
              child: Column(children: [
                logo,
                const SizedBox(height: 8),
                chip,
                SizedBox(height: 64, child: OverflowBox(minWidth: format.width, maxWidth: format.width, child: light)),
                Text(label, style: const TextStyle(color: _soft, fontSize: 12)),
                figure,
                if (rows.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  // Two tiles to a row; an odd last one (all together) takes the whole row.
                  for (var i = 0; i < rows.length; i += 2)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: SizedBox(
                        height: 38,
                        child: Row(children: [
                          Expanded(child: squareTile(rows[i])),
                          if (i + 1 < rows.length) ...[const SizedBox(width: 6), Expanded(child: squareTile(rows[i + 1]))],
                        ]),
                      ),
                    ),
                ],
                const Spacer(),
                url,
              ]),
            ),
    );
  }
}

/// One stream of light for each network, joining into one (the brand's drawing).
class _Streams extends CustomPainter {
  _Streams(this.colors);
  final List<Color> colors;

  @override
  void paint(Canvas canvas, Size size) {
    final n = colors.isEmpty ? 1 : colors.length;
    final mid = size.height / 2;
    final join = size.width * 0.62;
    final dot = Paint()..color = Colors.white.withValues(alpha: 0.85);
    for (var i = 0; i < n; i++) {
      final c = colors.isEmpty ? Rc.n2 : colors[i];
      final start = n == 1 ? mid : size.height * (0.18 + 0.64 * i / (n - 1));
      final path = Path()
        ..moveTo(0, start)
        ..cubicTo(size.width * 0.3, start, size.width * 0.45, mid, join, mid)
        ..lineTo(size.width, mid);
      canvas.drawPath(path, Paint()..style = PaintingStyle.stroke..strokeWidth = 6..color = c.withValues(alpha: 0.18)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6));
      canvas.drawPath(path, Paint()..style = PaintingStyle.stroke..strokeWidth = 1.6..color = c);
      // Packets travelling along each stream.
      for (final m in path.computeMetrics()) {
        for (var k = 0; k < 6; k++) {
          final p = m.getTangentForOffset(m.length * ((k * 0.17 + i * 0.07) % 1))?.position;
          if (p != null) canvas.drawRect(Rect.fromCenter(center: p, width: 2.4, height: 2.4), dot);
        }
      }
    }
    canvas.drawCircle(Offset(join, mid), 22, Paint()..color = Rc.n3.withValues(alpha: 0.10)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 18));
  }

  @override
  bool shouldRepaint(_Streams old) => old.colors.length != colors.length;
}
