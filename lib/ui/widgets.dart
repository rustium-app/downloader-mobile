import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'theme.dart';

/// One icon of the Rustium icon family (tinted fill, lit edge).
class Glyph extends StatelessWidget {
  const Glyph(this.name, {super.key, this.size = 18, this.dim = false});
  final String name;
  final double size;
  final bool dim;

  @override
  Widget build(BuildContext context) {
    final icon = SvgPicture.asset('assets/icons/$name.svg', width: size, height: size);
    return dim ? Opacity(opacity: 0.45, child: icon) : icon;
  }
}

/// Icon for a file kind, from the same family as the desktop sidebar.
String kindIcon(String kind, {String source = 'web'}) {
  if (source == 'torrent' && kind == 'other') return 'magnet';
  return switch (kind) {
    'video' => 'videos',
    'music' => 'music',
    'document' => 'documents',
    'archive' => 'archives',
    'program' => 'programs',
    'image' => 'images',
    _ => 'file',
  };
}

/// A dark card with a hairline edge.
class Panel extends StatelessWidget {
  const Panel({super.key, required this.child, this.padding = const EdgeInsets.all(14), this.radius = 14, this.glow});
  final Widget child;
  final EdgeInsets padding;
  final double radius;
  final Color? glow;

  @override
  Widget build(BuildContext context) => Container(
        padding: padding,
        decoration: BoxDecoration(
          color: Rc.card,
          borderRadius: BorderRadius.circular(radius),
          border: Border.all(color: glow?.withValues(alpha: 0.35) ?? Rc.line),
          boxShadow: glow == null ? null : [BoxShadow(color: glow!.withValues(alpha: 0.10), blurRadius: 24)],
        ),
        child: child,
      );
}

/// Text lit with the film's gradient.
class NeonText extends StatelessWidget {
  const NeonText(this.text, {super.key, required this.style});
  final String text;
  final TextStyle style;

  @override
  Widget build(BuildContext context) => ShaderMask(
        blendMode: BlendMode.srcIn,
        shaderCallback: (r) => Rc.rampGradient().createShader(r),
        child: Text(text, style: style),
      );
}

/// A progress line made of light: the done part glows in the network's colours and a soft
/// sheen travels along it while data arrives.
class FlowBar extends StatefulWidget {
  const FlowBar({super.key, required this.value, this.live = false, this.colors, this.height = 3, this.indeterminate = false});
  final double value;
  final bool live;
  final bool indeterminate;
  final List<Color>? colors;
  final double height;

  @override
  State<FlowBar> createState() => _FlowBarState();
}

class _FlowBarState extends State<FlowBar> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 2400));

  @override
  void initState() {
    super.initState();
    _sync();
  }

  @override
  void didUpdateWidget(FlowBar old) {
    super.didUpdateWidget(old);
    _sync();
  }

  void _sync() {
    if (widget.live || widget.indeterminate) {
      if (!_c.isAnimating) _c.repeat();
    } else if (_c.isAnimating) {
      _c.stop();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SizedBox(
        height: widget.height + 6,
        child: TweenAnimationBuilder<double>(
          tween: Tween(end: widget.value.clamp(0, 1)),
          duration: const Duration(milliseconds: 450),
          curve: Curves.easeOutCubic,
          builder: (_, v, __) => AnimatedBuilder(
            animation: _c,
            builder: (_, __) => CustomPaint(
              painter: _FlowBarPainter(
                value: v,
                phase: _c.value,
                live: widget.live,
                indeterminate: widget.indeterminate,
                colors: widget.colors ?? Rc.ramp,
                thickness: widget.height,
              ),
            ),
          ),
        ),
      );
}

class _FlowBarPainter extends CustomPainter {
  _FlowBarPainter({required this.value, required this.phase, required this.live, required this.indeterminate, required this.colors, required this.thickness});
  final double value, phase, thickness;
  final bool live, indeterminate;
  final List<Color> colors;

  @override
  void paint(Canvas canvas, Size size) {
    final y = size.height / 2;
    final track = RRect.fromLTRBR(0, y - thickness / 2, size.width, y + thickness / 2, Radius.circular(thickness));
    canvas.drawRRect(track, Paint()..color = const Color(0x1AFFFFFF));
    double start = 0, end = size.width * value;
    if (indeterminate) {
      final w = size.width * 0.28;
      start = (size.width + w) * phase - w;
      end = start + w;
      start = start.clamp(0, size.width);
      end = end.clamp(0, size.width);
    }
    if (end - start < 0.5) return;
    final rect = Rect.fromLTRB(start, y - thickness / 2, end, y + thickness / 2);
    final shader = LinearGradient(colors: colors.length == 1 ? [colors[0], colors[0]] : colors).createShader(Rect.fromLTWH(0, 0, size.width, size.height));
    final fill = RRect.fromRectAndRadius(rect, Radius.circular(thickness));
    if (live) {
      canvas.drawRRect(fill.inflate(1.2), Paint()
        ..shader = shader
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3)
        ..color = const Color(0x66FFFFFF));
    }
    canvas.drawRRect(fill, Paint()..shader = shader);
    if (live && !indeterminate) {
      final w = math.min(60.0, rect.width);
      final x = rect.left + (rect.width + w) * phase - w;
      final sheen = Rect.fromLTWH(x, rect.top, w, rect.height);
      canvas.save();
      canvas.clipRRect(fill);
      canvas.drawRect(
        sheen,
        Paint()
          ..shader = const LinearGradient(colors: [Color(0x00FFFFFF), Color(0x99FFFFFF), Color(0x00FFFFFF)]).createShader(sheen),
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_FlowBarPainter o) => o.value != value || o.phase != phase || o.live != live;
}

/// The square tile at the left of a row: the kind's icon, and while downloading a fill of light
/// that rises with progress and a small arrow gliding down, as in the desktop list.
class KindTile extends StatefulWidget {
  const KindTile({super.key, required this.kind, required this.source, this.progress = 0, this.live = false, this.size = 40});
  final String kind, source;
  final double progress;
  final bool live;
  final double size;

  @override
  State<KindTile> createState() => _KindTileState();
}

class _KindTileState extends State<KindTile> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 1600));

  @override
  void initState() {
    super.initState();
    if (widget.live) _c.repeat();
  }

  @override
  void didUpdateWidget(KindTile old) {
    super.didUpdateWidget(old);
    if (widget.live && !_c.isAnimating) _c.repeat();
    if (!widget.live && _c.isAnimating) _c.stop();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tint = Rc.kind(widget.source == 'torrent' && widget.kind == 'other' ? 'torrent' : widget.kind);
    final s = widget.size;
    return Container(
      width: s,
      height: s,
      decoration: BoxDecoration(
        color: tint.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(s * 0.26),
        border: Border.all(color: tint.withValues(alpha: widget.live ? 0.45 : 0.22)),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(alignment: Alignment.center, children: [
        if (widget.live)
          Align(
            alignment: Alignment.bottomCenter,
            child: TweenAnimationBuilder<double>(
              tween: Tween(end: widget.progress.clamp(0.06, 1)),
              duration: const Duration(milliseconds: 500),
              curve: Curves.easeOutCubic,
              builder: (_, v, __) => Container(
                height: s * v,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [tint.withValues(alpha: 0.10), tint.withValues(alpha: 0.32)],
                  ),
                  border: Border(top: BorderSide(color: tint.withValues(alpha: 0.9), width: 1)),
                ),
              ),
            ),
          ),
        if (widget.live)
          AnimatedBuilder(
            animation: _c,
            builder: (_, child) {
              final t = Curves.easeInOutSine.transform(_c.value);
              return Transform.translate(
                offset: Offset(0, -s * 0.16 + t * s * 0.32),
                child: Opacity(opacity: math.sin(_c.value * math.pi).clamp(0, 1), child: child),
              );
            },
            child: Glyph('download', size: s * 0.45),
          )
        else
          Glyph(kindIcon(widget.kind, source: widget.source), size: s * 0.48),
      ]),
    );
  }
}

/// A small round or pill button with an icon and an optional label. Every one has a tooltip.
class IconPill extends StatelessWidget {
  const IconPill({super.key, required this.icon, required this.tip, required this.onTap, this.label, this.tint, this.size = 34, this.filled = false});
  final String icon, tip;
  final String? label;
  final VoidCallback? onTap;
  final Color? tint;
  final double size;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    final c = tint ?? Rc.text;
    return Tooltip(
      message: tip,
      child: Material(
        color: filled ? c.withValues(alpha: 0.12) : Rc.raised,
        shape: StadiumBorder(side: BorderSide(color: filled ? c.withValues(alpha: 0.4) : Rc.line)),
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: onTap,
          child: SizedBox(
            height: size,
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: label == null ? (size - 18) / 2 : 12),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                Glyph(icon, size: 18, dim: onTap == null),
                if (label != null) ...[
                  const SizedBox(width: 7),
                  Text(label!, style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w500, color: onTap == null ? Rc.faint : Rc.text)),
                ],
              ]),
            ),
          ),
        ),
      ),
    );
  }
}

/// The main action: a black pill with a lit neon rim, the same light as the logo.
class NeonButton extends StatelessWidget {
  const NeonButton({super.key, required this.label, required this.onTap, this.icon = 'plus', this.tip, this.expand = false, this.height = 46});
  final String label;
  final String icon;
  final String? tip;
  final VoidCallback? onTap;
  final bool expand;
  final double height;

  @override
  Widget build(BuildContext context) {
    final body = Container(
      height: height,
      padding: const EdgeInsets.all(1.2),
      decoration: BoxDecoration(
        gradient: Rc.rampGradient(),
        borderRadius: BorderRadius.circular(height / 2),
        boxShadow: onTap == null ? null : [BoxShadow(color: Rc.n3.withValues(alpha: 0.22), blurRadius: 18, offset: const Offset(0, 4))],
      ),
      child: Material(
        color: const Color(0xFF07090C),
        shape: const StadiumBorder(),
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18),
            child: Row(mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min, mainAxisAlignment: MainAxisAlignment.center, children: [
              Glyph(icon, size: 18),
              const SizedBox(width: 8),
              Text(label, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, letterSpacing: -0.2)),
            ]),
          ),
        ),
      ),
    );
    return Opacity(opacity: onTap == null ? 0.5 : 1, child: tip == null ? body : Tooltip(message: tip!, child: body));
  }
}

/// A filter tab: label and count, the active one lit.
class Tab2 extends StatelessWidget {
  const Tab2({super.key, required this.label, required this.count, required this.on, required this.onTap});
  final String label;
  final int count;
  final bool on;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOutCubic,
          padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
          decoration: BoxDecoration(
            color: on ? Rc.raised : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: on ? Rc.lineStrong : Colors.transparent),
          ),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Text(label, style: TextStyle(fontSize: 12.5, fontWeight: on ? FontWeight.w600 : FontWeight.w500, color: on ? Rc.text : Rc.soft)),
            const SizedBox(width: 6),
            Text('$count', style: fig(10.5, color: on ? Rc.n2 : Rc.muted)),
          ]),
        ),
      );
}

/// Grab handle and title row of a bottom sheet.
class SheetHead extends StatelessWidget {
  const SheetHead({super.key, required this.title, this.trailing, this.subtitle});
  final String title;
  final String? subtitle;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Center(
          child: Container(width: 34, height: 4, margin: const EdgeInsets.only(top: 8, bottom: 14), decoration: BoxDecoration(color: Rc.lineStrong, borderRadius: BorderRadius.circular(2))),
        ),
        Row(children: [
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title, style: Theme.of(context).textTheme.titleMedium, maxLines: 2, overflow: TextOverflow.ellipsis),
              if (subtitle != null) ...[const SizedBox(height: 2), Text(subtitle!, style: Theme.of(context).textTheme.bodySmall)],
            ]),
          ),
          if (trailing != null) trailing!,
        ]),
      ]);
}

/// Opens a dark sheet that slides up and fades in, with no overshoot.
Future<T?> showSheet<T>(BuildContext context, WidgetBuilder builder) => showModalBottomSheet<T>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Rc.card,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
        side: BorderSide(color: Rc.line),
      ),
      sheetAnimationStyle: const AnimationStyle(duration: Duration(milliseconds: 320), reverseDuration: Duration(milliseconds: 220), curve: Curves.easeOutCubic),
      builder: (c) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(c).viewInsets.bottom),
        child: builder(c),
      ),
    );

void toast(BuildContext context, String text) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(text), duration: const Duration(seconds: 3)));
}
