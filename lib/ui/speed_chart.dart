import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../format.dart' as f;
import '../l10n/l10n.dart';
import 'theme.dart';

/// A speed history drawn as a bundle of thin glowing filaments (the flowing light of the
/// website). Optionally a second, warmer bundle for upload, and scale labels when large.
class SpeedChart extends StatefulWidget {
  const SpeedChart({super.key, required this.down, this.up, this.height = 64, this.labels = false, this.live = true, this.lines = const [], this.times});
  final List<double> down;
  final List<double>? up;
  final double height;
  final bool labels;
  final bool live;

  /// Thin single lines over the bundle, one per network (its colour and speeds).
  final List<(Color, List<double>)> lines;

  /// Labels under the left, middle and right edge; the default reads the last minute.
  final (String, String, String)? times;

  @override
  State<SpeedChart> createState() => _SpeedChartState();
}

class _SpeedChartState extends State<SpeedChart> with SingleTickerProviderStateMixin {
  late final AnimationController _drift = AnimationController(vsync: this, duration: const Duration(seconds: 9))..repeat();

  @override
  void dispose() {
    _drift.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SizedBox(
    height: widget.height,
    child: RepaintBoundary(
      child: AnimatedBuilder(
        animation: _drift,
        builder: (_, _) =>
            CustomPaint(
              size: Size.infinite,
              painter: FilamentPainter(widget.down, widget.up, _drift.value, widget.live, widget.labels, Rc.faint, lines: widget.lines, times: widget.times),
            ),
      ),
    ),
  );
}

class FilamentPainter extends CustomPainter {
  FilamentPainter(this.down, this.up, this.drift, this.live, this.labels, this.labelColor, {this.lines = const [], this.times});
  final List<(Color, List<double>)> lines;
  final (String, String, String)? times;
  final List<double> down;
  final List<double>? up;
  final double drift;
  final bool live, labels;
  final Color labelColor;

  @override
  void paint(Canvas canvas, Size size) {
    if (down.length < 2) return;
    final peak = math.max(down.fold<double>(1, math.max), (up ?? const [0.0]).fold<double>(1, math.max)) * 1.15;
    final left = labels ? 44.0 : 0.0;
    final area = Rect.fromLTRB(left, 6, size.width, size.height - (labels ? 16 : 4));
    if (labels) {
      final grid = Paint()..color = labelColor.withValues(alpha: 0.25);
      for (var k = 0; k <= 2; k++) {
        final y = area.bottom - area.height * k / 2;
        canvas.drawLine(Offset(left, y), Offset(size.width, y), grid..strokeWidth = 0.5);
        final tp = TextPainter(
          text: TextSpan(
            text: f.speed(peak * k / 2),
            style: fig(9, color: labelColor),
          ),
          textDirection: TextDirection.ltr,
        )..layout();
        tp.paint(canvas, Offset(0, y - tp.height / 2));
      }
      final (t0, t1, t2) = times ?? (t.agoMinutes(1), t.durationSeconds(30), t.chartNow);
      for (final (label, x) in [(t0, area.left), (t1, area.left + area.width / 2), (t2, area.right)]) {
        final tp = TextPainter(
          text: TextSpan(
            text: label,
            style: TextStyle(fontSize: 9, color: labelColor),
          ),
          textDirection: TextDirection.ltr,
        )..layout();
        tp.paint(canvas, Offset((x - tp.width / 2).clamp(left, size.width - tp.width), size.height - tp.height));
      }
    }
    canvas.saveLayer(Offset.zero & size, Paint());
    _bundle(canvas, area, down, peak, Rc.ramp, 9);
    if (up != null && up!.any((v) => v > 0)) _bundle(canvas, area, up!, peak, [Rc.amber, Rc.pink], 5);
    for (final (color, values) in lines) {
      if (values.length != down.length || !values.any((v) => v > 0)) continue;
      final path = Path();
      for (var i = 0; i < values.length; i++) {
        final x = area.left + area.width * i / (values.length - 1);
        final y = area.bottom - _smooth(values, i) / peak * area.height * 0.92;
        i == 0 ? path.moveTo(x, y) : path.lineTo(x, y);
      }
      canvas.drawPath(path, Paint()..style = PaintingStyle.stroke..strokeWidth = 1.4..color = color.withValues(alpha: 0.95));
    }
    // A whole download keeps its start; a live minute fades its oldest seconds out.
    if (times != null) {
      canvas.restore();
      return;
    }
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..blendMode = BlendMode.dstIn
        ..shader = LinearGradient(
          colors: const [Color(0x00FFFFFF), Color(0xFFFFFFFF)],
          stops: [0, labels ? 0.18 : 0.35],
        ).createShader(Offset.zero & size),
    );
    canvas.restore();
  }

  void _bundle(Canvas canvas, Rect area, List<double> h, double peak, List<Color> colors, int strands) {
    final n = h.length;
    final shader = LinearGradient(colors: colors.length == 1 ? [colors[0], colors[0]] : colors).createShader(area);
    for (var k = 0; k < strands; k++) {
      final spread = (k - strands / 2) / strands;
      final path = Path();
      for (var i = 0; i < n; i++) {
        final x = area.left + area.width * i / (n - 1);
        final v = _smooth(h, i) / peak;
        final wave = math.sin(i / n * math.pi * 3 + drift * math.pi * 2 + k * 0.7) * (1.5 + area.height * 0.03);
        final y = area.bottom - v * area.height * 0.92 + spread * (4 + v * 8) + wave * (live ? 1 : 0.4);
        i == 0 ? path.moveTo(x, y) : path.lineTo(x, y);
      }
      final alpha = (1 - spread.abs() * 1.6).clamp(0.15, 1.0) * (live ? 0.9 : 0.4);
      if (k == strands ~/ 2 && live) {
        canvas.drawPath(
          path,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 5
            ..shader = shader
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6),
        );
      }
      canvas.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.8
          ..shader = shader
          ..color = Colors.white.withValues(alpha: alpha),
      );
    }
  }

  double _smooth(List<double> h, int i) {
    var sum = 0.0, w = 0.0;
    for (var d = -3; d <= 3; d++) {
      final j = (i + d).clamp(0, h.length - 1);
      final k = 4.0 - d.abs();
      sum += h[j] * k;
      w += k;
    }
    return sum / w;
  }

  @override
  bool shouldRepaint(FilamentPainter o) => true;
}
