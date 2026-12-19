import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../l10n/l10n.dart';
import 'theme.dart';
import 'widgets.dart';

/// A wheel picker like the iPhone's time wheels, in our light: the chosen row sits in a thin
/// neon band, the rest fade and curve away. Every step clicks softly (the phone's own touch
/// sound, so silent mode keeps it quiet) and gives a light tap. Tapping the chosen row calls
/// [onTapChosen] (used to type a number of your own), tapping another row turns to it.
class NeonWheel<T> extends StatefulWidget {
  const NeonWheel({
    super.key,
    required this.values,
    required this.value,
    required this.label,
    required this.onChanged,
    this.onTapChosen,
    this.height = 200,
    this.itemExtent = 44,
    this.band = true,
    this.enabled = true,
  });
  final List<T> values;
  final T value;
  final String Function(T) label;
  final ValueChanged<T> onChanged;
  final VoidCallback? onTapChosen;
  final double height, itemExtent;

  /// Draw the lit band (off when several wheels share one band).
  final bool band;
  final bool enabled;

  @override
  State<NeonWheel<T>> createState() => _NeonWheelState<T>();
}

class _NeonWheelState<T> extends State<NeonWheel<T>> {
  late final FixedExtentScrollController _c = FixedExtentScrollController(initialItem: _index(widget.value));
  late int _at = _index(widget.value);
  bool _quiet = false;

  int _index(T v) {
    final i = widget.values.indexOf(v);
    return i < 0 ? 0 : i;
  }

  @override
  void didUpdateWidget(NeonWheel<T> old) {
    super.didUpdateWidget(old);
    // A value set from outside (typed, or a list that changed) moves the wheel without a click.
    final i = _index(widget.value);
    if (i != _at || old.values.length != widget.values.length) {
      _at = i;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted || !_c.hasClients || _c.selectedItem == i) return;
        _quiet = true;
        _c.jumpToItem(i);
        _quiet = false;
      });
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  void _step(int i) {
    if (_quiet || i == _at || i >= widget.values.length) return;
    _at = i;
    HapticFeedback.selectionClick();
    SystemSound.play(SystemSoundType.click);
    setState(() {});
    widget.onChanged(widget.values[i]);
  }

  void _tap(int i) {
    if (i == _at) {
      widget.onTapChosen?.call();
    } else {
      _c.animateToItem(i, duration: const Duration(milliseconds: 260), curve: Curves.easeOutCubic);
    }
  }

  @override
  Widget build(BuildContext context) => SizedBox(
    height: widget.height,
    child: Opacity(
      opacity: widget.enabled ? 1 : 0.35,
      child: IgnorePointer(
        ignoring: !widget.enabled,
        child: Stack(alignment: Alignment.center, children: [
          if (widget.band) WheelBand(height: widget.itemExtent),
          ListWheelScrollView.useDelegate(
            controller: _c,
            itemExtent: widget.itemExtent,
            physics: const FixedExtentScrollPhysics(),
            diameterRatio: 1.6,
            perspective: 0.004,
            squeeze: 1.05,
            onSelectedItemChanged: _step,
            childDelegate: ListWheelChildBuilderDelegate(
              childCount: widget.values.length,
              builder: (context, i) {
                final on = i == _at;
                final text = widget.label(widget.values[i]);
                return GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => _tap(i),
                  child: Center(
                    child: on
                        ? Row(mainAxisSize: MainAxisSize.min, children: [
                            NeonText(text, style: fig(22, weight: FontWeight.w700)),
                            if (widget.onTapChosen != null) ...[const SizedBox(width: 6), Icon(Icons.edit_outlined, size: 13, color: Rc.faint)],
                          ])
                        : Text(text, style: fig(17, color: Rc.muted)),
                  ),
                );
              },
            ),
          ),
          IgnorePointer(
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Rc.card, Rc.card.withValues(alpha: 0), Rc.card.withValues(alpha: 0), Rc.card],
                  stops: const [0, 0.3, 0.7, 1],
                ),
              ),
            ),
          ),
        ]),
      ),
    ),
  );
}

/// The lit band behind the chosen row.
class WheelBand extends StatelessWidget {
  const WheelBand({super.key, this.height = 44});
  final double height;

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: Container(
      height: height,
      margin: const EdgeInsets.symmetric(horizontal: 8),
      decoration: BoxDecoration(
        color: Rc.n2.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Rc.n2.withValues(alpha: 0.45)),
        boxShadow: [BoxShadow(color: Rc.n3.withValues(alpha: 0.18), blurRadius: 18)],
      ),
    ),
  );
}

/// Asks for a number with the keyboard. Returns null when cancelled or not a number in
/// [min]..[max].
Future<double?> typeNumber(BuildContext context, {required String title, required String unit, required double min, required double max, bool decimals = false, String? start}) async {
  final c = TextEditingController(text: start ?? '');
  String? error;
  final got = await showDialog<double>(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, set) {
        void done() {
          final v = double.tryParse(c.text.trim().replaceAll(',', '.'));
          if (v == null || v < min || v > max || (!decimals && v != v.roundToDouble())) {
            set(() => error = ctx.l.wheelNumberRange(_plain(min), _plain(max)));
            return;
          }
          Navigator.pop(ctx, v);
        }

        return AlertDialog(
          backgroundColor: Rc.raised,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18), side: BorderSide(color: Rc.lineStrong)),
          title: Text(title, style: txt(16, weight: FontWeight.w600)),
          content: TextField(
            controller: c,
            autofocus: true,
            keyboardType: TextInputType.numberWithOptions(decimal: decimals),
            inputFormatters: [FilteringTextInputFormatter.allow(RegExp(decimals ? r'[0-9.,]' : r'[0-9]'))],
            style: fig(24, weight: FontWeight.w700),
            onSubmitted: (_) => done(),
            decoration: InputDecoration(suffixText: unit, suffixStyle: fig(14, color: Rc.soft), errorText: error),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: Text(ctx.l.commonCancel, style: txt(14, color: Rc.soft))),
            TextButton(onPressed: done, child: Text(ctx.l.commonSet, style: txt(14, color: Rc.n2))),
          ],
        );
      },
    ),
  );
  c.dispose();
  return got;
}

String _plain(double v) => v == v.roundToDouble() ? v.toInt().toString() : v.toString();

/// A whole number on a wheel (connections, downloads at once); tap it to type one.
class IntWheel extends StatelessWidget {
  const IntWheel({super.key, required this.min, required this.max, required this.value, required this.onChanged, this.title, this.unit = '', this.auto});

  final int min, max, value;
  final ValueChanged<int> onChanged;
  final String unit;

  /// The typing dialog's title; "Type a number" when not given.
  final String? title;

  /// When set, 0 is offered first under this name (for example "Auto").
  final String? auto;

  @override
  Widget build(BuildContext context) => NeonWheel<int>(
    values: [if (auto != null) 0, for (var i = min; i <= max; i++) i],
    value: value,
    label: (v) => v == 0 && auto != null ? auto! : '$v',
    onChanged: onChanged,
    onTapChosen: () async {
      final v = await typeNumber(context, title: title ?? context.l.wheelTypeNumber, unit: unit, min: min.toDouble(), max: max.toDouble(), start: value == 0 ? '' : '$value');
      if (v != null) onChanged(v.round());
    },
  );
}

/// A wheel on its own card with a title and a short line under it.
class WheelCard extends StatelessWidget {
  const WheelCard({super.key, required this.icon, required this.title, required this.note, required this.child});
  final String icon, title, note;
  final Widget child;

  @override
  Widget build(BuildContext context) => Panel(
    padding: const EdgeInsets.fromLTRB(14, 14, 14, 10),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [Glyph(icon, size: 17), const SizedBox(width: 9), Expanded(child: Text(title, style: txt(14.5, weight: FontWeight.w600)))]),
      const SizedBox(height: 3),
      Text(note, style: txt(12, color: Rc.soft)),
      const SizedBox(height: 6),
      child,
    ]),
  );
}
