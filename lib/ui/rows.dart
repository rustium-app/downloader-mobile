import 'package:flutter/material.dart';

import 'theme.dart';
import 'widgets.dart';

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
