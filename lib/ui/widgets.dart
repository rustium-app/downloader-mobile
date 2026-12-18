import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../platform/native.dart';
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

  String get _ext {
    final dot = name.lastIndexOf('.');
    if (dot < 0 || dot == name.length - 1) return kind == 'other' ? 'FILE' : kind.substring(0, math.min(3, kind.length)).toUpperCase();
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
        _ext,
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
                _ext,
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

/// A small round or pill button with an icon and an optional label. Every one has a tooltip.
class IconPill extends StatelessWidget {
  const IconPill({super.key, required this.icon, required this.tip, required this.onTap, this.label, this.tint, this.size = 36, this.filled = false});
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
              padding: EdgeInsets.symmetric(horizontal: label == null ? (size - 18) / 2 : 13),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Glyph(icon, size: 18, dim: onTap == null),
                  if (label != null) ...[
                    const SizedBox(width: 7),
                    Text(
                      label!,
                      style: txt(13, weight: FontWeight.w500, color: onTap == null ? Rc.faint : Rc.text),
                    ),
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
      height: height,
      padding: const EdgeInsets.all(1.2),
      decoration: BoxDecoration(
        gradient: Rc.rampGradient(),
        borderRadius: BorderRadius.circular(height / 2),
        boxShadow: onTap == null ? null : [BoxShadow(color: Rc.n3.withValues(alpha: 0.22), blurRadius: 18, offset: const Offset(0, 4))],
      ),
      child: Material(
        color: Rc.light ? Colors.white : const Color(0xFF07090C),
        shape: const StadiumBorder(),
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Glyph(icon, size: 18),
                const SizedBox(width: 8),
                Text(label, style: txt(14.5, weight: FontWeight.w600)),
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
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: on ? Rc.raised : Colors.transparent,
        borderRadius: BorderRadius.circular(9),
        border: Border.all(color: on ? Rc.lineStrong : Colors.transparent),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: txt(13, weight: on ? FontWeight.w600 : FontWeight.w500, color: on ? Rc.text : Rc.soft),
          ),
          const SizedBox(width: 6),
          Text('$count', style: fig(11, color: on ? Rc.n2 : Rc.muted)),
        ],
      ),
    ),
  );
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
      leadingWidth: 60,
      leading: Padding(
        padding: const EdgeInsets.only(left: 12),
        child: Center(child: _BackButton()),
      ),
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, maxLines: 1, overflow: TextOverflow.ellipsis),
          if (subtitle != null) Text(subtitle!, style: txt(12, color: Rc.soft)),
        ],
      ),
      actions: [...actions, const SizedBox(width: 12)],
    ),
    body: child,
  );
}

/// The back button of every feature page: a plain arrow in a soft round.
class _BackButton extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Tooltip(
    message: 'Back  Esc',
    child: Material(
      color: Rc.raised,
      shape: CircleBorder(side: BorderSide(color: Rc.line)),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: () => Navigator.maybePop(context),
        child: SizedBox(width: 40, height: 40, child: Icon(Icons.arrow_back_ios_new_rounded, size: 17, color: Rc.text)),
      ),
    ),
  );
}

/// One row of a settings list: icon, title, value, and an arrow when it opens a page.
class SettingRow extends StatelessWidget {
  const SettingRow({super.key, required this.icon, required this.title, this.value, this.onTap, this.trailing});
  final String icon, title;
  final String? value;
  final VoidCallback? onTap;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
      child: Row(
        children: [
          Glyph(icon, size: 19),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: txt(14.5, weight: FontWeight.w500)),
                if (value != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    value!,
                    style: txt(12.5, color: Rc.soft),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ],
            ),
          ),
          if (trailing != null) trailing! else if (onTap != null) Icon(Icons.chevron_right_rounded, color: Rc.faint, size: 22),
        ],
      ),
    ),
  );
}

/// A group of settings rows on one card, with a small heading.
class SettingGroup extends StatelessWidget {
  const SettingGroup({super.key, required this.children, this.heading});
  final String? heading;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (heading != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 4, 4, 8),
            child: Text(
              heading!,
              style: txt(13, weight: FontWeight.w600, color: Rc.soft),
            ),
          ),
        Panel(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Column(
            children: [
              for (var i = 0; i < children.length; i++) ...[if (i > 0) Divider(height: 1, indent: 49, color: Rc.line), children[i]],
            ],
          ),
        ),
      ],
    ),
  );
}

/// Small choice chips (speed limits, connections).
class Choices<T> extends StatelessWidget {
  const Choices({super.key, required this.values, required this.selected, required this.label, required this.onPick});
  final List<T> values;
  final T selected;
  final String Function(T) label;
  final ValueChanged<T> onPick;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 6,
    runSpacing: 6,
    children: [
      for (final v in values)
        GestureDetector(
          onTap: () => onPick(v),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: v == selected ? Rc.n2.withValues(alpha: 0.10) : Rc.raised,
              borderRadius: BorderRadius.circular(9),
              border: Border.all(color: v == selected ? Rc.n2.withValues(alpha: 0.6) : Rc.line),
            ),
            child: Text(label(v), style: fig(12.5, color: v == selected ? Rc.text : Rc.soft)),
          ),
        ),
    ],
  );
}

/// Grab handle and title row of a bottom sheet.
class SheetHead extends StatelessWidget {
  const SheetHead({super.key, required this.title, this.trailing, this.subtitle});
  final String title;
  final String? subtitle;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Center(
        child: Container(
          width: 34,
          height: 4,
          margin: const EdgeInsets.only(top: 8, bottom: 14),
          decoration: BoxDecoration(color: Rc.lineStrong, borderRadius: BorderRadius.circular(2)),
        ),
      ),
      Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: txt(16, weight: FontWeight.w600),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                if (subtitle != null) ...[const SizedBox(height: 2), Text(subtitle!, style: txt(12, color: Rc.soft))],
              ],
            ),
          ),
          ?trailing,
        ],
      ),
    ],
  );
}

/// Opens a sheet that slides up and fades in, with no overshoot.
Future<T?> showSheet<T>(BuildContext context, WidgetBuilder builder) => showModalBottomSheet<T>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  backgroundColor: Rc.card,
  shape: RoundedRectangleBorder(
    borderRadius: const BorderRadius.vertical(top: Radius.circular(18)),
    side: BorderSide(color: Rc.line),
  ),
  sheetAnimationStyle: const AnimationStyle(
    duration: Duration(milliseconds: 320),
    reverseDuration: Duration(milliseconds: 220),
    curve: Curves.easeOutCubic,
  ),
  builder: (c) => Padding(
    padding: EdgeInsets.only(bottom: MediaQuery.of(c).viewInsets.bottom),
    child: builder(c),
  ),
);

/// Pushes a feature page with the standard transition.
Future<T?> go<T>(BuildContext context, Widget page) => Navigator.of(context).push<T>(MaterialPageRoute(builder: (_) => page));

void toast(BuildContext context, String text) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(text), duration: const Duration(seconds: 3)));
}
