import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../format.dart' as f;
import '../l10n/l10n.dart';
import '../model/store.dart';
import 'networks_page.dart';
import 'speed_chart.dart';
import 'theme.dart';
import 'widgets.dart';

/// The top card: overall speed in our own figures over a live chart of filaments, with small
/// facts underneath. Tap the speed for the big graph; tap Networks for Wi-Fi and mobile data.
class FlowCard extends StatefulWidget {
  const FlowCard({super.key, required this.store});
  final Store store;

  @override
  State<FlowCard> createState() => _FlowCardState();
}

class _FlowCardState extends State<FlowCard> {
  bool _big = false;

  @override
  Widget build(BuildContext context) {
    final s = widget.store;
    final l = context.l;
    final (num, unit) = f.speedParts(s.downSpeed);
    final active = s.activeCount;
    final queued = s.queuedCount;
    final eta = s.etaAll;
    final line = active == 0
        ? (s.jobs.isEmpty ? l.flowCardReady : (queued > 0 ? l.flowCardWaiting(queued) : l.flowCardIdle))
        : [
            l.flowCardDownloading(active),
            if (queued > 0) l.flowCardWaiting(queued),
            if (eta != null) l.flowCardTimeLeft(f.eta(eta)),
            if (s.upSpeed > 0) l.flowCardUp(f.speed(s.upSpeed)),
          ].join('  ·  ');
    final nets = s.networks.where((n) => n.enabled && n.id != 'system').toList();
    return Panel(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => setState(() => _big = !_big),
            child: Tooltip(
              message: _big ? l.jobPageSmallerGraph : l.jobPageBiggerGraph,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Glyph('flow', size: 16),
                      const SizedBox(width: 7),
                      Text(l.flowCardSpeed, style: txt(13, weight: FontWeight.w600)),
                      const Spacer(),
                      _Ring(value: s.overallShare, live: active > 0),
                    ],
                  ),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      active > 0
                          ? NeonText(num, style: fig(40, weight: FontWeight.w700))
                          : Text(
                              num,
                              style: fig(40, weight: FontWeight.w700, color: Rc.soft),
                            ),
                      const SizedBox(width: 5),
                      Text(unit, style: fig(14, color: Rc.soft)),
                    ],
                  ),
                  const SizedBox(height: 3),
                  Text(
                    line,
                    style: txt(12.5, color: Rc.soft),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  AnimatedSize(
                    duration: const Duration(milliseconds: 320),
                    curve: Curves.easeOutCubic,
                    child: SpeedChart(down: s.history.toList(), up: s.upHistory.toList(), height: _big ? 180 : 54, labels: _big, live: active > 0),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              _Fact(icon: 'connections', value: '${s.jobs.fold<int>(0, (a, j) => a + (j.running ? j.connections : 0))}', label: l.jobPageConnections),
              _Fact(icon: 'hourglass', value: f.size(s.leftBytes), label: l.flowCardLeftToGet),
              _Fact(
                icon: nets.any((n) => n.kind == 'phone') ? 'signal' : 'wifi',
                value: nets.isEmpty ? '1' : '${nets.length}',
                label: l.flowCardNetworks(nets.isEmpty ? 1 : nets.length),
                onTap: s.hasEngine ? () => go(context, NetworksPage(store: s)) : null,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Fact extends StatelessWidget {
  const _Fact({required this.icon, required this.value, required this.label, this.onTap});
  final String icon, value, label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Expanded(
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Row(
        children: [
          Glyph(icon, size: 14),
          const SizedBox(width: 6),
          Flexible(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(value, style: fig(13), maxLines: 1, overflow: TextOverflow.ellipsis),
                Text(label, style: txt(10.5, color: Rc.muted), maxLines: 1),
              ],
            ),
          ),
          if (onTap != null) Icon(Icons.chevron_right_rounded, size: 16, color: Rc.faint),
        ],
      ),
    ),
  );
}

/// Overall progress as a thin lit ring with the share in the middle. It eases forward as data
/// arrives; when a new batch starts (the share drops) it jumps there at once rather than
/// sliding backwards through numbers that are no longer true.
class _Ring extends StatefulWidget {
  const _Ring({required this.value, required this.live});
  final double value;
  final bool live;

  @override
  State<_Ring> createState() => _RingState();
}

class _RingState extends State<_Ring> {
  int _epoch = 0;

  @override
  void didUpdateWidget(_Ring old) {
    super.didUpdateWidget(old);
    if (widget.value < old.value - 0.001) _epoch++;
  }

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    key: ValueKey(_epoch),
    tween: Tween(begin: widget.value, end: widget.value),
    duration: const Duration(milliseconds: 600),
    curve: Curves.easeOutCubic,
    builder: (_, v, _) => SizedBox(
      width: 40,
      height: 40,
      child: CustomPaint(
        painter: _RingPainter(v, widget.live, Rc.track),
        child: Center(
          child: Text(f.percent(v), style: fig(10, color: widget.live ? Rc.text : Rc.soft)),
        ),
      ),
    ),
  );
}

class _RingPainter extends CustomPainter {
  _RingPainter(this.v, this.live, this.track);
  final double v;
  final bool live;
  final Color track;

  @override
  void paint(Canvas canvas, Size size) {
    final r = Rect.fromLTWH(2, 2, size.width - 4, size.height - 4);
    canvas.drawArc(
      r,
      0,
      math.pi * 2,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = track,
    );
    if (v <= 0) return;
    final shader = SweepGradient(colors: [...Rc.ramp, Rc.ramp.first], transform: const GradientRotation(-math.pi / 2)).createShader(r);
    if (live) {
      canvas.drawArc(
        r,
        -math.pi / 2,
        math.pi * 2 * v,
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 4
          ..shader = shader
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3),
      );
    }
    canvas.drawArc(
      r,
      -math.pi / 2,
      math.pi * 2 * v,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..strokeCap = StrokeCap.round
        ..shader = shader,
    );
  }

  @override
  bool shouldRepaint(_RingPainter o) => o.v != v || o.live != live;
}
