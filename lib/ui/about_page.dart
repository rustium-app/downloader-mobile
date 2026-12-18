import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../model/store.dart';
import '../platform/native.dart';
import 'theme.dart';
import 'widgets.dart';

/// About: version, edition, licences, the website and what comes next.
class AboutPage extends StatelessWidget {
  const AboutPage({super.key, required this.store});
  final Store store;

  @override
  Widget build(BuildContext context) => PageFrame(
    title: 'About',
    child: FutureBuilder<String>(
      future: Native.version(),
      builder: (context, v) => ListView(padding: const EdgeInsets.only(top: 6, bottom: 30), children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 14),
          child: NeonButton(label: 'Visit rustium.app', icon: 'open', expand: true, tip: 'Opens rustium.app in your browser', onTap: () => Native.openWeb('https://rustium.app')),
        ),
        const Padding(padding: EdgeInsets.fromLTRB(16, 0, 16, 6), child: _NextCard()),
        SettingGroup(children: [
          SettingRow(icon: 'info', title: 'Version', value: v.data ?? ''),
          SettingRow(
            icon: 'chip',
            title: 'Edition',
            value: switch (store.edition) {
              'full' => 'Full: web, torrents and video sites',
              'play' => 'Google Play: web and torrents',
              _ => 'iPhone: web downloads, your computer, AirPlay',
            },
          ),
          SettingRow(icon: 'code', title: 'Free and open source', value: 'Apache-2.0. Built in Rust.'),
          SettingRow(icon: 'saved', title: 'Private', value: 'Nothing about you is collected or sent anywhere.'),
          SettingRow(icon: 'globe', title: 'Peer countries', value: 'IP to Country Lite by DB-IP (db-ip.com), CC BY 4.0'),
          SettingRow(
            icon: 'documents',
            title: 'Open source licences',
            onTap: () => showLicensePage(context: context, applicationName: 'Rustium Downloader', applicationVersion: v.data),
          ),
        ]),
      ]),
    ),
  );
}

/// "Coming next": the browser, shown as light, not as a made-up screenshot.
class _NextCard extends StatelessWidget {
  const _NextCard();

  @override
  Widget build(BuildContext context) => Panel(
    padding: EdgeInsets.zero,
    glow: Rc.n4,
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      ClipRRect(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(14)),
        child: const SizedBox(height: 132, width: double.infinity, child: _NextArt()),
      ),
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Coming next', style: txt(12, color: Rc.n2, weight: FontWeight.w600)),
          const SizedBox(height: 3),
          Text('Rustium Browser', style: txt(18, weight: FontWeight.w700)),
          const SizedBox(height: 4),
          Text('The next app in the family. Follow along at rustium.app.', style: txt(12.5, color: Rc.soft)),
        ]),
      ),
    ]),
  );
}

/// Slow strands of light running through an empty frame.
class _NextArt extends StatefulWidget {
  const _NextArt();

  @override
  State<_NextArt> createState() => _NextArtState();
}

class _NextArtState extends State<_NextArt> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(seconds: 9))..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: AnimatedBuilder(animation: _c, builder: (context, _) => CustomPaint(painter: _ArtPainter(_c.value, Rc.page))),
  );
}

class _ArtPainter extends CustomPainter {
  _ArtPainter(this.t, this.bg);
  final double t;
  final Color bg;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = bg);
    final w = size.width, h = size.height;
    // A soft frame, like a window with nothing in it yet.
    final frame = RRect.fromRectAndRadius(Rect.fromLTWH(w * 0.18, h * 0.16, w * 0.64, h * 0.68), const Radius.circular(12));
    final shader = LinearGradient(colors: Rc.ramp).createShader(frame.outerRect);
    canvas.drawRRect(frame, Paint()..style = PaintingStyle.stroke..strokeWidth = 1.2..shader = shader..color = Colors.white.withValues(alpha: 0.5));
    canvas.drawLine(Offset(frame.left, frame.top + 18), Offset(frame.right, frame.top + 18), Paint()..strokeWidth = 0.8..color = Rc.n3.withValues(alpha: 0.25));
    for (var i = 0; i < 3; i++) {
      canvas.drawCircle(Offset(frame.left + 12 + i * 9.0, frame.top + 9), 2, Paint()..color = Rc.ramp[i * 2].withValues(alpha: 0.6));
    }
    // Strands of light flowing across.
    for (var k = 0; k < 5; k++) {
      final path = Path();
      final phase = t * math.pi * 2 + k * 0.9;
      final base = h * (0.3 + k * 0.1);
      for (var x = 0.0; x <= w; x += 4) {
        final y = base + math.sin(x / w * math.pi * 2 + phase) * h * 0.08 + math.sin(x / w * math.pi * 5 - phase) * h * 0.02;
        x == 0 ? path.moveTo(x, y) : path.lineTo(x, y);
      }
      final c = Rc.ramp[k % Rc.ramp.length];
      canvas.drawPath(path, Paint()..style = PaintingStyle.stroke..strokeWidth = 5..color = c.withValues(alpha: 0.07)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6));
      canvas.drawPath(path, Paint()..style = PaintingStyle.stroke..strokeWidth = 1..color = c.withValues(alpha: 0.55));
    }
  }

  @override
  bool shouldRepaint(_ArtPainter old) => old.t != t || old.bg != bg;
}
