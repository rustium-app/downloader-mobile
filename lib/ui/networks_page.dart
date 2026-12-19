import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../format.dart' as f;
import '../l10n/l10n.dart';
import '../model/store.dart';
import 'theme.dart';
import 'widgets.dart';

/// Every network at once: Wi-Fi, mobile data and Ethernet carry the same download together.
class NetworksPage extends StatelessWidget {
  const NetworksPage({super.key, required this.store});
  final Store store;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: store,
    builder: (context, _) {
      final nets = store.networks.where((n) => n.id != 'system').toList();
      final total = nets.fold<int>(0, (s, n) => s + (n.enabled ? n.speed : 0));
      bool has(String kind) => nets.any((n) => n.kind == kind);
      final wifi = nets.where((n) => n.kind == 'wifi').firstOrNull;
      final cell = nets.where((n) => n.kind == 'phone').firstOrNull;
      final eth = nets.where((n) => n.kind == 'ethernet').firstOrNull;
      return PageFrame(
        title: context.l.settingsNetworks,
        subtitle: context.l.networksSubtitle,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 40),
          children: [
            Panel(
              padding: const EdgeInsets.fromLTRB(14, 16, 14, 14),
              child: Column(
                children: [
                  SizedBox(
                    height: 150,
                    child: _Merge(
                      sources: [
                        (context.l.commonWifi, Rc.n2, has('wifi') && (wifi?.enabled ?? false), wifi?.speed ?? 0),
                        (context.l.commonMobileData, Rc.n5, has('phone') && (cell?.enabled ?? false), cell?.speed ?? 0),
                        (context.l.commonEthernet, Rc.n1, has('ethernet') && (eth?.enabled ?? false), eth?.speed ?? 0),
                      ],
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Text(
                        f.speedParts(total).$1,
                        style: fig(28, weight: FontWeight.w700, color: total > 0 ? Rc.n2 : Rc.soft),
                      ),
                      const SizedBox(width: 4),
                      Text(f.speedParts(total).$2, style: fig(12, color: Rc.soft)),
                    ],
                  ),
                  Text(context.l.networksTotalCaption, style: txt(12, color: Rc.muted)),
                ],
              ),
            ),
            const SizedBox(height: 14),
            Panel(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Column(
                children: [
                  _row(
                    context,
                    'wifi',
                    context.l.commonWifi,
                    wifi == null ? context.l.networksNotConnected : null,
                    wifi?.speed,
                    total,
                    wifi == null ? null : (v) => store.setNetwork(wifi, v),
                    wifi?.enabled ?? false,
                    Rc.n2,
                  ),
                  Divider(height: 1, indent: 50, color: Rc.line),
                  _row(
                    context,
                    'signal',
                    context.l.commonMobileData,
                    cell == null ? (store.mobileDataOn ? context.l.networksStarting : context.l.networksMobileOff) : null,
                    cell?.speed,
                    total,
                    cell == null ? null : (v) => store.setNetwork(cell, v),
                    cell?.enabled ?? false,
                    Rc.n5,
                  ),
                  Divider(height: 1, indent: 50, color: Rc.line),
                  _row(
                    context,
                    'ethernet',
                    context.l.commonEthernet,
                    eth == null ? context.l.networksEthernetHint : null,
                    eth?.speed,
                    total,
                    eth == null ? null : (v) => store.setNetwork(eth, v),
                    eth?.enabled ?? false,
                    Rc.n1,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            Panel(
              padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(context.l.networksMobileWithWifi, style: txt(14.5, weight: FontWeight.w500)),
                        const SizedBox(height: 3),
                        Text(
                          store.mobileDataAvailable
                              ? context.l.networksMobileWithWifiBody
                              : context.l.networksNoMobileData,
                          style: txt(12, color: Rc.soft),
                        ),
                      ],
                    ),
                  ),
                  Tooltip(
                    message: store.mobileDataOn ? context.l.networksStopMobile : context.l.networksUseMobileToo,
                    child: Switch(value: store.mobileDataOn, onChanged: store.mobileDataAvailable ? store.setMobileData : null),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Text(
              context.l.networksFootnote,
              style: txt(11.5, color: Rc.faint),
            ),
          ],
        ),
      );
    },
  );

  Widget _row(
    BuildContext context,
    String icon,
    String name,
    String? note,
    int? speed,
    int total,
    ValueChanged<bool>? onToggle,
    bool on,
    Color color,
  ) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 10, 8, 10),
    child: Row(
      children: [
        Glyph(icon, size: 20, dim: onToggle == null),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                name,
                style: txt(14.5, weight: FontWeight.w500, color: onToggle == null ? Rc.soft : Rc.text),
              ),
              const SizedBox(height: 4),
              if (note != null)
                Text(note, style: txt(11.5, color: Rc.muted))
              else
                SizedBox(
                  width: 150,
                  child: FlowBar(value: total == 0 ? 0 : (speed ?? 0) / total, live: (speed ?? 0) > 0, height: 2, colors: [color, Rc.n3]),
                ),
            ],
          ),
        ),
        if (note == null) Text(f.speed(speed ?? 0), style: fig(12, color: on ? Rc.text : Rc.muted)),
        if (onToggle != null)
          Tooltip(
            message: on ? context.l.networksStopUsing(name) : context.l.networksUse(name),
            child: Switch(value: on, onChanged: onToggle),
          ),
      ],
    ),
  );
}

/// Three strands of light (Wi-Fi, mobile data, Ethernet) that weave into one download.
class _Merge extends StatefulWidget {
  const _Merge({required this.sources});
  final List<(String, Color, bool, int)> sources;

  @override
  State<_Merge> createState() => _MergeState();
}

class _MergeState extends State<_Merge> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(seconds: 6))..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: AnimatedBuilder(
      animation: _c,
      builder: (_, _) => CustomPaint(size: Size.infinite, painter: _MergePainter(widget.sources, _c.value, Rc.soft, Rc.faint)),
    ),
  );
}

class _MergePainter extends CustomPainter {
  _MergePainter(this.sources, this.t, this.label, this.off);
  final List<(String, Color, bool, int)> sources;
  final double t;
  final Color label, off;

  @override
  void paint(Canvas canvas, Size size) {
    final n = sources.length;
    final join = size.width * 0.62;
    final out = Offset(size.width - 8, size.height / 2);
    for (var b = 0; b < n; b++) {
      final (name, color, on, _) = sources[b];
      final y0 = size.height * (b + 0.5) / n;
      final tp = TextPainter(
        text: TextSpan(
          text: name,
          style: TextStyle(fontSize: 10.5, color: on ? label : off),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset(0, y0 - tp.height - 4));
      for (var k = 0; k < 6; k++) {
        final path = Path();
        for (var i = 0; i <= 60; i++) {
          final x = size.width * i / 60;
          final s = 1 - _smooth(size.width * 0.08, join, x);
          final wave = math.sin(i / 60 * math.pi * 2.2 + t * math.pi * 2 + k * 0.8 + b) * (2 + 3 * s);
          final y = out.dy + s * (y0 - out.dy) + wave + (k - 2.5) * (1.4 + 1.6 * s);
          i == 0 ? path.moveTo(x, y) : path.lineTo(x, y);
        }
        final alpha = on ? (0.75 - (k - 2.5).abs() * 0.12) : 0.08;
        if (on && k == 2) {
          canvas.drawPath(
            path,
            Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = 4
              ..color = color.withValues(alpha: 0.3)
              ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5),
          );
        }
        canvas.drawPath(
          path,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 0.8
            ..color = color.withValues(alpha: alpha),
        );
      }
      // Pieces riding the strands.
      if (on) {
        for (var k = 0; k < 3; k++) {
          final p = (k / 3 + t * (0.9 + b * 0.15)) % 1;
          final x = p * size.width;
          final s = 1 - _smooth(size.width * 0.08, join, x);
          final y = out.dy + s * (y0 - out.dy);
          canvas.drawRect(
            Rect.fromCenter(center: Offset(x, y), width: 3, height: 3),
            Paint()..color = Colors.white.withValues(alpha: 0.85 * math.min(1, math.min(p * 8, (1 - p) * 8))),
          );
        }
      }
    }
  }

  double _smooth(double a, double b, double x) {
    final t = ((x - a) / (b - a)).clamp(0.0, 1.0);
    return t * t * (3 - 2 * t);
  }

  @override
  bool shouldRepaint(_MergePainter o) => true;
}
