import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../platform/native.dart';
import 'speed_chart.dart';
import 'speedtest_page.dart';
import 'theme.dart';
import 'widgets.dart';

/// The picture people share after a speed test, sized for Instagram, WhatsApp and Snapchat
/// stories and posts (1080 x 1350).
Future<void> openShareCard(BuildContext context, List<NetResult> results) => showSheet(context, (_) => _Share(results: results));

class _Share extends StatefulWidget {
  const _Share({required this.results});
  final List<NetResult> results;

  @override
  State<_Share> createState() => _ShareState();
}

class _ShareState extends State<_Share> {
  final _key = GlobalKey();
  bool _busy = false;

  Future<void> _send() async {
    setState(() => _busy = true);
    try {
      final boundary = _key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final image = await boundary.toImage(pixelRatio: 1080 / 360);
      final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
      await Native.shareImage(bytes!.buffer.asUint8List(), 'rustium-speed-test.png');
    } catch (e) {
      if (mounted) toast(context, 'Could not make the picture: $e');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(18, 0, 18, 18),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const SheetHead(title: 'Share your speed'),
        const SizedBox(height: 14),
        FittedBox(
          child: RepaintBoundary(
            key: _key,
            child: FutureBuilder<String>(
              future: Native.deviceModel(),
              builder: (_, d) => SpeedCard(results: widget.results, device: d.data ?? ''),
            ),
          ),
        ),
        const SizedBox(height: 16),
        NeonButton(label: _busy ? 'Making the picture' : 'Share', icon: 'upload', expand: true, onTap: _busy ? null : _send),
      ],
    ),
  );
}

/// The card itself, always drawn on black whatever the app's theme.
class SpeedCard extends StatelessWidget {
  const SpeedCard({super.key, required this.results, this.device = ''});
  final List<NetResult> results;

  /// The phone's model, for example "Google Pixel 9". Never its name, address or location.
  final String device;

  @override
  Widget build(BuildContext context) {
    final all = results.where((r) => r.id == 'all').firstOrNull;
    final singles = results.where((r) => r.id != 'all').toList();
    final best = all ?? singles.fold<NetResult?>(null, (b, r) => (b == null || r.down > b.down) ? r : b);
    final mbps = (best?.down ?? 0) * 8 / 1e6;
    final fastestSingle = singles.fold<int>(0, (m, r) => r.down > m ? r.down : m);
    final boost = all != null && fastestSingle > 0 ? all.down / fastestSingle : null;
    final now = DateTime.now();
    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    const white = Color(0xFFF5F5F7), soft = Color(0xFFA1A1A8), faint = Color(0xFF5C5C63);
    return Container(
      width: 360,
      height: 450,
      decoration: BoxDecoration(
        color: Colors.black,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0x24FFFFFF)),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Positioned(left: 0, right: 0, bottom: 92, child: SpeedChart(down: best?.samples ?? const [0, 0], height: 120, live: true)),
          Padding(
            padding: const EdgeInsets.fromLTRB(22, 22, 22, 18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SvgPicture.asset('assets/brand/rustium-downloader-logo-on-dark.svg', height: 15),
                const SizedBox(height: 26),
                Text(
                  all != null ? 'Every network at once' : 'Speed test',
                  style: const TextStyle(color: soft, fontSize: 13, fontWeight: FontWeight.w500),
                ),
                const SizedBox(height: 4),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    NeonText(mbps >= 100 ? mbps.toStringAsFixed(0) : mbps.toStringAsFixed(1), style: fig(64, weight: FontWeight.w700)),
                    const SizedBox(width: 6),
                    Text('Mbps', style: fig(16, color: soft)),
                  ],
                ),
                if (boost != null && boost > 1.05)
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Text('+${((boost - 1) * 100).round()}%', style: fig(22, weight: FontWeight.w700, color: const Color(0xFF3DF5A7))),
                      const SizedBox(width: 8),
                      Text('over the fastest network alone', style: const TextStyle(color: soft, fontSize: 12)),
                    ],
                  ),
                const Spacer(),
                for (final r in singles)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 7),
                    child: Row(
                      children: [
                        Glyph(r.kind == 'cell' ? 'phone' : (r.kind == 'ethernet' ? 'ethernet' : 'wifi'), size: 15),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(r.name, style: const TextStyle(color: white, fontSize: 12.5)),
                        ),
                        Text('${(r.down * 8 / 1e6).toStringAsFixed(1)} down', style: fig(11.5, color: white)),
                        const SizedBox(width: 10),
                        Text('${(r.up * 8 / 1e6).toStringAsFixed(1)} up', style: fig(11.5, color: soft)),
                        const SizedBox(width: 10),
                        Text('${r.ping} ms', style: fig(11.5, color: soft)),
                      ],
                    ),
                  ),
                if (all != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 7),
                    child: Row(
                      children: [
                        const Glyph('connections', size: 15),
                        const SizedBox(width: 8),
                        const Expanded(
                          child: Text('All together', style: TextStyle(color: white, fontSize: 12.5, fontWeight: FontWeight.w600)),
                        ),
                        Text('${(all.down * 8 / 1e6).toStringAsFixed(1)} down', style: fig(11.5, color: const Color(0xFF22F0E6))),
                      ],
                    ),
                  ),
                const SizedBox(height: 8),
                Container(height: 1, color: const Color(0x1AFFFFFF)),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Text(
                      [if (device.isNotEmpty) device, '${now.day} ${months[now.month - 1]} ${now.year}'].join('  ·  '),
                      style: fig(11, color: faint),
                    ),
                    const Spacer(),
                    Text('rustium.app', style: fig(11.5, color: soft)),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
