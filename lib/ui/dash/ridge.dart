import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../format.dart' as f;
import '../../l10n/l10n.dart';
import '../theme.dart';
import '../widgets.dart';

/// "Speed over the last 10 minutes": one ridge per minute, oldest at the back. Each ridge shows
/// how long that minute spent at each speed, so a steady download is one tall peak.
class RidgeCard extends StatelessWidget {
  const RidgeCard({super.key, required this.history});

  /// Download speed of each of the last 600 seconds, bytes per second, oldest first.
  final List<double> history;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final moving = history.any((v) => v > 0);
    final top = history.fold<double>(0, math.max);
    return Panel(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(l.dashRidgeTitle, style: txt(14, weight: FontWeight.w600)),
        const SizedBox(height: 2),
        Text(moving ? l.dashRidgeNote : l.dashRidgeEmpty, style: txt(11, color: Rc.muted)),
        const SizedBox(height: 10),
        AspectRatio(aspectRatio: 1.7, child: CustomPaint(painter: _Ridges(history, Rc.page))),
        Row(children: [
          Text('0', style: fig(10, color: Rc.muted)),
          const Spacer(),
          Text(f.speed(top), style: fig(10, color: Rc.muted)),
        ]),
      ]),
    );
  }
}

class _Ridges extends CustomPainter {
  _Ridges(this.history, this.page);
  final List<double> history;
  final Color page;

  static const rows = 10, bins = 48;

  @override
  void paint(Canvas canvas, Size size) {
    final top = history.fold<double>(0, math.max);
    final per = (history.length / rows).floor();
    final gap = size.height * 0.6 / rows;
    final peak = size.height * 0.42;
    for (var r = 0; r < rows; r++) {
      final slice = per == 0 ? <double>[] : history.sublist(r * per, math.min(history.length, (r + 1) * per));
      final counts = List<double>.filled(bins, 0);
      if (top > 0) {
        for (final v in slice) {
          if (v <= 0) continue;
          counts[((v / top) * (bins - 1)).round().clamp(0, bins - 1)] += 1;
        }
      }
      // A little smoothing, so each ridge reads as a hill rather than a comb.
      final smooth = List<double>.generate(bins, (i) {
        var s = 0.0, w = 0.0;
        for (var d = -2; d <= 2; d++) {
          final j = i + d;
          if (j < 0 || j >= bins) continue;
          final k = 3.0 - d.abs();
          s += counts[j] * k;
          w += k;
        }
        return s / w;
      });
      final most = math.max(1.0, smooth.fold<double>(0, math.max));
      final base = size.height * 0.4 + r * gap;
      final inset = (rows - 1 - r) * size.width * 0.012;
      final path = Path()..moveTo(inset, base);
      for (var i = 0; i < bins; i++) {
        final x = inset + (size.width - 2 * inset) * i / (bins - 1);
        path.lineTo(x, base - smooth[i] / most * peak * (slice.isEmpty ? 0 : 1));
      }
      path.lineTo(size.width - inset, base);
      final fill = Path.from(path)..close();
      // Each ridge hides the ones behind it, as on the computer.
      canvas.drawPath(fill, Paint()..color = page);
      final c = Color.lerp(Rc.n4, Rc.n1, r / (rows - 1))!;
      canvas.drawPath(fill, Paint()..shader = LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [c.withValues(alpha: 0.22), c.withValues(alpha: 0)]).createShader(Rect.fromLTWH(0, base - peak, size.width, peak)));
      canvas.drawPath(path, Paint()..style = PaintingStyle.stroke..strokeWidth = 1.2..color = c.withValues(alpha: 0.4 + 0.6 * r / (rows - 1)));
    }
  }

  @override
  bool shouldRepaint(_Ridges old) => true;
}
