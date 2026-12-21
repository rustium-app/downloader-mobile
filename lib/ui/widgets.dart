import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../l10n/l10n.dart';
import '../platform/native.dart';
import 'theme.dart';

export 'rows.dart';

/// One icon of the Rustium icon family (tinted fill, lit edge).
class Glyph extends StatelessWidget {
  const Glyph(this.name, {super.key, this.size = 18, this.dim = false});
  final String name;
  final double size;
  final bool dim;

  @override
  Widget build(BuildContext context) {
    final icon = SvgPicture.asset('assets/icons/$name.svg', width: size, height: size, clipBehavior: Clip.none);
    return dim ? Opacity(opacity: 0.45, child: icon) : icon;
  }
}

/// A card with a hairline edge.
class Panel extends StatelessWidget {
  const Panel({super.key, required this.child, this.padding = const EdgeInsets.all(14), this.radius = 14, this.glow, this.onTap});
  final Widget child;
  final EdgeInsets padding;
  final double radius;
  final Color? glow;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final box = Container(
      padding: padding,
      decoration: BoxDecoration(
        color: Rc.card,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: glow?.withValues(alpha: 0.35) ?? Rc.line),
        boxShadow: glow == null ? null : [BoxShadow(color: glow!.withValues(alpha: 0.10), blurRadius: 24)],
      ),
      child: child,
    );
    if (onTap == null) return box;
    return Material(
      color: Colors.transparent,
      child: InkWell(borderRadius: BorderRadius.circular(radius), onTap: onTap, child: box),
    );
  }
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

/// A progress line made of light: the done part glows and a soft sheen travels along it while
/// data arrives.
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
      builder: (_, v, _) => AnimatedBuilder(
        animation: _c,
        builder: (_, _) => CustomPaint(
          painter: _FlowBarPainter(
            value: v,
            phase: _c.value,
            live: widget.live,
            indeterminate: widget.indeterminate,
            colors: widget.colors ?? Rc.ramp,
            thickness: widget.height,
            track: Rc.track,
          ),
        ),
      ),
    ),
  );
}

class _FlowBarPainter extends CustomPainter {
  _FlowBarPainter({
    required this.value,
    required this.phase,
    required this.live,
    required this.indeterminate,
    required this.colors,
    required this.thickness,
    required this.track,
  });
  final double value, phase, thickness;
  final bool live, indeterminate;
  final List<Color> colors;
  final Color track;

  @override
  void paint(Canvas canvas, Size size) {
    final y = size.height / 2;
    canvas.drawRRect(RRect.fromLTRBR(0, y - thickness / 2, size.width, y + thickness / 2, Radius.circular(thickness)), Paint()..color = track);
    double start = 0, end = size.width * value;
    if (indeterminate) {
      final w = size.width * 0.28;
      start = ((size.width + w) * phase - w).clamp(0, size.width);
      end = ((size.width + w) * phase).clamp(0, size.width);
    }
    if (end - start < 0.5) return;
    final rect = Rect.fromLTRB(start, y - thickness / 2, end, y + thickness / 2);
    final shader = LinearGradient(
      colors: colors.length == 1 ? [colors[0], colors[0]] : colors,
    ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));
    final fill = RRect.fromRectAndRadius(rect, Radius.circular(thickness));
    if (live) {
      canvas.drawRRect(
        fill.inflate(1.2),
        Paint()
          ..shader = shader
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3),
      );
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
        Paint()..shader = const LinearGradient(colors: [Color(0x00FFFFFF), Color(0x99FFFFFF), Color(0x00FFFFFF)]).createShader(sheen),
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_FlowBarPainter o) => o.value != value || o.phase != phase || o.live != live;
}

/// The tile at the left of a row: a real picture of the file when there is one (videos and
/// photos), otherwise its type in our own figures (MP4, ISO, ZIP), so no icon repeats down the
/// list. While downloading, light rises inside it with progress.
class FileTile extends StatelessWidget {
  const FileTile({
    super.key,
    required this.name,
    required this.kind,
    required this.path,
    this.done = false,
    this.progress = 0,
    this.live = false,
    this.size = 46,
  });
  final String name, kind, path;
  final bool done, live;
  final double progress;
  final double size;

  static final _thumbs = <String, Future<String?>>{};

  String _ext(BuildContext context) {
    final dot = name.lastIndexOf('.');
    if (dot < 0 || dot == name.length - 1) return kind == 'other' ? context.l.widgetsFileTag : kind.substring(0, math.min(3, kind.length)).toUpperCase();
    final e = name.substring(dot + 1).toUpperCase();
    return e.length > 4 ? e.substring(0, 4) : e;
  }

  @override
  Widget build(BuildContext context) {
    final tint = Rc.kind(kind);
    final s = size;
    final media = done && (kind == 'video' || kind == 'image') && path.isNotEmpty;
    Widget inner = Center(
      child: Text(
        _ext(context),
        // Part of the tile's picture: it keeps its size at any text size the phone uses.
        textScaler: TextScaler.noScaling,
        style: fig(s * 0.24, color: tint, weight: FontWeight.w700),
      ),
    );
    if (media) {
      inner = FutureBuilder<String?>(
        future: _thumbs.putIfAbsent(path, () => kind == 'image' ? Future.value(path) : Native.thumbnail(path)),
        builder: (_, snap) {
          final p = snap.data;
          if (p == null)
            return Center(
              child: Text(
                _ext(context),
                textScaler: TextScaler.noScaling,
                style: fig(s * 0.24, color: tint, weight: FontWeight.w700),
              ),
            );
          return Image.file(
            File(p),
            fit: BoxFit.cover,
            width: s,
            height: s,
            cacheWidth: (s * 3).round(),
            errorBuilder: (_, _, _) => const SizedBox(),
          );
        },
      );
    }
    return Container(
      width: s,
      height: s,
      decoration: BoxDecoration(
        color: tint.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(s * 0.24),
        border: Border.all(color: tint.withValues(alpha: live ? 0.5 : 0.22)),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (live)
            Align(
              alignment: Alignment.bottomCenter,
              child: TweenAnimationBuilder<double>(
                tween: Tween(end: progress.clamp(0.04, 1)),
                duration: const Duration(milliseconds: 500),
                curve: Curves.easeOutCubic,
                builder: (_, v, _) => Container(
                  height: s * v,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [tint.withValues(alpha: 0.08), tint.withValues(alpha: 0.30)],
                    ),
                    border: Border(top: BorderSide(color: tint.withValues(alpha: 0.9), width: 1)),
                  ),
                ),
              ),
            ),
          inner,
        ],
      ),
    );
  }
}

/// An action: its icon and its word, flat on the page with nothing behind them (the same as the
/// computer's flat buttons); a soft ripple shows only while pressed. It grows with the phone's
/// text size instead of clipping. Every one has a tooltip.
class IconPill extends StatelessWidget {
  const IconPill({super.key, required this.icon, required this.tip, required this.onTap, this.label, this.tint, this.size = 36, this.filled = false});
  final String icon, tip;
  final String? label;
  final VoidCallback? onTap;
  final Color? tint;

  /// The least height; at least 40, the size a finger needs.
  final double size;

  /// Colours the word with [tint] (an action that stands out, such as Pause all).
  final bool filled;

  @override
  Widget build(BuildContext context) {
    final off = onTap == null;
    final wordColor = off ? Rc.faint : (filled && tint != null ? tint! : Rc.text);
    return Tooltip(
      message: tip,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: onTap,
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: size < 40 ? 40 : size, minWidth: 40),
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: label == null ? 8 : 6, vertical: 4),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Glyph(icon, size: 18, dim: off),
                  if (label != null) ...[
                    const SizedBox(width: 6),
                    Flexible(child: Text(label!, style: txt(13, weight: FontWeight.w500, color: wordColor))),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The main action: a dark pill with a lit neon rim, the same light as the logo.
class NeonButton extends StatelessWidget {
  const NeonButton({super.key, required this.label, required this.onTap, this.icon = 'plus', this.tip, this.expand = false, this.height = 48});
  final String label;
  final String icon;
  final String? tip;
  final VoidCallback? onTap;
  final bool expand;
  final double height;

  @override
  Widget build(BuildContext context) {
    final body = Container(
      constraints: BoxConstraints(minHeight: height),
      padding: const EdgeInsets.all(1.2),
      decoration: BoxDecoration(
        gradient: Rc.rampGradient(),
        borderRadius: BorderRadius.circular(999),
        boxShadow: onTap == null ? null : [BoxShadow(color: Rc.n3.withValues(alpha: 0.22), blurRadius: 18, offset: const Offset(0, 4))],
      ),
      child: Material(
        color: Rc.light ? Colors.white : const Color(0xFF07090C),
        shape: const StadiumBorder(),
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: onTap,
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 20, vertical: (height - 2.4 - 20) / 2),
            child: Row(
              mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Glyph(icon, size: 18),
                const SizedBox(width: 8),
                Flexible(child: Text(label, textAlign: TextAlign.center, style: txt(14.5, weight: FontWeight.w600))),
              ],
            ),
          ),
        ),
      ),
    );
    return Opacity(
      opacity: onTap == null ? 0.5 : 1,
      child: tip == null ? body : Tooltip(message: tip!, child: body),
    );
  }
}

/// A full screen with a back button and a title, used by every feature page.
class PageFrame extends StatelessWidget {
  const PageFrame({super.key, required this.title, required this.child, this.actions = const [], this.subtitle});
  final String title;
  final String? subtitle;
  final Widget child;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      toolbarHeight: subtitle == null ? 56 : 64,
      leadingWidth: 56,
      leading: Padding(
        padding: const EdgeInsets.only(left: 6),
        child: Center(child: _BackButton()),
      ),
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, maxLines: 1, overflow: TextOverflow.ellipsis),
          if (subtitle != null) Text(subtitle!, style: txt(12, color: Rc.soft)),
        ],
      ),
      actions: [...actions, const SizedBox(width: 6)],
    ),
    body: child,
  );
}

/// The back button of every feature page: a plain arrow on the bar, nothing behind it.
class _BackButton extends StatelessWidget {
  @override
  Widget build(BuildContext context) => TopIcon(
    tip: '${context.l.commonBack}  Esc',
    onTap: () => Navigator.maybePop(context),
    child: Icon(Icons.arrow_back_ios_new_rounded, size: 20, color: Rc.text),
  );
}

/// An icon on a top bar: plain, straight on the bar, no round behind it. The tap area stays
/// 48 by 48 and a soft ripple shows only while pressed.
class TopIcon extends StatelessWidget {
  const TopIcon({super.key, this.icon, this.child, required this.tip, required this.onTap});
  final String? icon;
  final Widget? child;
  final String tip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Tooltip(
    message: tip,
    child: InkResponse(
      onTap: onTap,
      radius: 24,
      child: SizedBox(width: 48, height: 48, child: Center(child: child ?? Glyph(icon!, size: 24))),
    ),
  );
}
