import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../l10n/l10n.dart';
import 'theme.dart';
import 'wheel.dart';

/// A speed: a number wheel next to a unit wheel (KB/s or MB/s, bytes like every speed the app
/// shows), the way a phone's timer sets hours next to minutes. Tap the number to type your
/// own. With [allowOff], a switch above turns the limit off (value 0).
class SpeedPicker extends StatefulWidget {
  const SpeedPicker({super.key, required this.value, required this.onChanged, this.allowOff = true, this.offLabel, this.fallback = 5000000});

  /// Bytes per second; 0 means no limit.
  final int value;
  final ValueChanged<int> onChanged;
  final bool allowOff;

  /// Shown while the limit is off; "No limit" when not given.
  final String? offLabel;

  /// What the wheels show while the limit is off, and what switching it on picks.
  final int fallback;

  @override
  State<SpeedPicker> createState() => _SpeedPickerState();
}

class _SpeedPickerState extends State<SpeedPicker> {
  static const _kb = <double>[10, 20, 50, 100, 150, 200, 250, 300, 400, 500, 600, 700, 800, 900];
  static const _mb = <double>[1, 1.5, 2, 2.5, 3, 4, 5, 6, 8, 10, 12, 15, 20, 25, 30, 40, 50, 75, 100, 150, 200];

  /// Stable unit ids; [_unitLabel] gives each its name on screen.
  static const _units = ['kb', 'mb'];

  late double _num;
  late String _unit;
  final List<double> _typedKb = [], _typedMb = [];

  @override
  void initState() {
    super.initState();
    _from(widget.value == 0 ? widget.fallback : widget.value);
  }

  @override
  void didUpdateWidget(SpeedPicker old) {
    super.didUpdateWidget(old);
    if (widget.value != 0 && widget.value != _bytes) setState(() => _from(widget.value));
  }

  void _from(int bytes) {
    if (bytes >= 1000000) {
      _unit = 'mb';
      _num = _round(bytes / 1e6);
      if (!_mb.contains(_num) && !_typedMb.contains(_num)) _typedMb.add(_num);
    } else {
      _unit = 'kb';
      _num = _round(bytes / 1e3);
      if (!_kb.contains(_num) && !_typedKb.contains(_num)) _typedKb.add(_num);
    }
  }

  static double _round(double v) => (v * 10).round() / 10;

  /// "KB/s" or "MB/s" in the app's language, like every speed the app shows.
  static String _unitLabel(String u) => t.perSecond(u == 'mb' ? t.unitMB : t.unitKB);

  int get _bytes => (_num * (_unit == 'mb' ? 1e6 : 1e3)).round();

  List<double> get _numbers => ([...(_unit == 'mb' ? _mb : _kb), ...(_unit == 'mb' ? _typedMb : _typedKb)].toSet().toList()..sort());

  bool get _on => !widget.allowOff || widget.value != 0;

  void _emit() => widget.onChanged(_bytes);

  void _pickUnit(String u) {
    setState(() {
      _unit = u;
      // The number stays where it is, like a timer's two wheels; one the new unit lacks is added.
      final list = u == 'mb' ? _mb : _kb;
      if (!list.contains(_num)) (u == 'mb' ? _typedMb : _typedKb).add(_num);
    });
    if (_on) _emit();
  }

  Future<void> _type() async {
    final v = await typeNumber(
      context,
      title: context.l.speedPickerTypeSpeed,
      unit: _unitLabel(_unit),
      min: _unit == 'mb' ? 0.1 : 1,
      max: _unit == 'mb' ? 10000 : 999999,
      decimals: true,
      start: _label(_num),
    );
    if (v == null) return;
    setState(() {
      _num = _round(v);
      if (!_numbers.contains(_num)) (_unit == 'mb' ? _typedMb : _typedKb).add(_num);
    });
    _emit();
  }

  static String _label(double v) => v == v.roundToDouble() ? v.toInt().toString() : v.toStringAsFixed(1);

  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    if (widget.allowOff)
      Row(children: [
        Expanded(child: Text(_on ? context.l.speedPickerLimitOn : widget.offLabel ?? context.l.commonNoLimit, style: txt(13.5, weight: FontWeight.w500, color: _on ? Rc.text : Rc.soft))),
        Switch(
          value: _on,
          onChanged: (v) {
            HapticFeedback.selectionClick();
            widget.onChanged(v ? _bytes : 0);
          },
        ),
      ]),
    SizedBox(
      height: 190,
      child: Stack(alignment: Alignment.center, children: [
        const WheelBand(),
        Row(children: [
          Expanded(
            flex: 3,
            child: NeonWheel<double>(
              key: ValueKey('n$_unit'),
              values: _numbers,
              value: _num,
              label: _label,
              band: false,
              enabled: _on,
              height: 190,
              onChanged: (v) {
                _num = v;
                _emit();
              },
              onTapChosen: _type,
            ),
          ),
          Expanded(
            flex: 2,
            child: NeonWheel<String>(values: _units, value: _unit, label: _unitLabel, band: false, enabled: _on, height: 190, onChanged: _pickUnit),
          ),
        ]),
      ]),
    ),
    Padding(
      padding: const EdgeInsets.only(top: 2, left: 4),
      child: Text(_on ? context.l.speedPickerHintOn : context.l.speedPickerHintOff, style: txt(11.5, color: Rc.faint)),
    ),
  ]);
}
