import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'theme.dart';
import 'widgets.dart';

/// A wheel picker like the iPhone's time wheels, in our light: the chosen row sits in a thin
/// neon band, the rest fade and curve away. Every step clicks softly (the phone's own touch
/// sound, so silent mode keeps it quiet) and gives a light tap.
class NeonWheel<T> extends StatefulWidget {
  const NeonWheel({super.key, required this.values, required this.value, required this.label, required this.onChanged, this.height = 200, this.itemExtent = 44});
  final List<T> values;
  final T value;
  final String Function(T) label;
  final ValueChanged<T> onChanged;
  final double height, itemExtent;

  @override
  State<NeonWheel<T>> createState() => _NeonWheelState<T>();
}

class _NeonWheelState<T> extends State<NeonWheel<T>> {
  late final FixedExtentScrollController _c = FixedExtentScrollController(initialItem: _index(widget.value));
  late int _at = _index(widget.value);

  int _index(T v) {
    final i = widget.values.indexOf(v);
    return i < 0 ? 0 : i;
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  void _step(int i) {
    if (i == _at) return;
    _at = i;
    HapticFeedback.selectionClick();
    SystemSound.play(SystemSoundType.click);
    setState(() {});
    widget.onChanged(widget.values[i]);
  }

  @override
  Widget build(BuildContext context) => SizedBox(
    height: widget.height,
    child: Stack(alignment: Alignment.center, children: [
      // The lit band behind the chosen row.
      IgnorePointer(
        child: Container(
          height: widget.itemExtent,
          margin: const EdgeInsets.symmetric(horizontal: 8),
          decoration: BoxDecoration(
            color: Rc.n2.withValues(alpha: 0.06),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Rc.n2.withValues(alpha: 0.45)),
            boxShadow: [BoxShadow(color: Rc.n3.withValues(alpha: 0.18), blurRadius: 18)],
          ),
        ),
      ),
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
            return Center(
              child: AnimatedDefaultTextStyle(
                duration: const Duration(milliseconds: 140),
                style: fig(on ? 22 : 17, weight: on ? FontWeight.w700 : FontWeight.w500, color: on ? Rc.text : Rc.muted),
                child: on ? NeonText(text, style: fig(22, weight: FontWeight.w700)) : Text(text),
              ),
            );
          },
        ),
      ),
      // Fade the top and bottom rows into the page.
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
  );
}

/// A wheel on its own card with a title and a short line under it.
class WheelCard<T> extends StatelessWidget {
  const WheelCard({super.key, required this.icon, required this.title, required this.note, required this.values, required this.value, required this.label, required this.onChanged});
  final String icon, title, note;
  final List<T> values;
  final T value;
  final String Function(T) label;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) => Panel(
    padding: const EdgeInsets.fromLTRB(14, 14, 14, 10),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [Glyph(icon, size: 17), const SizedBox(width: 9), Text(title, style: txt(14.5, weight: FontWeight.w600))]),
      const SizedBox(height: 3),
      Text(note, style: txt(12, color: Rc.soft)),
      const SizedBox(height: 6),
      NeonWheel<T>(values: values, value: value, label: label, onChanged: onChanged),
    ]),
  );
}
