import 'dart:convert';
import 'dart:io';

/// One download's speed over its whole life: the total and each network's share, one point a
/// second at first. Past [maxPoints] neighbouring points merge, so a long download keeps its
/// whole shape in a small file. Kept on the phone only.
class SpeedTrace {
  SpeedTrace({required this.start, this.step = 1});

  static const maxPoints = 1200;

  /// Unix seconds of the first point, and seconds each point covers.
  final int start;
  int step;
  final List<int> total = [];

  /// Network id -> bytes per second, one value per point (0 where the network had no part).
  final Map<String, List<int>> nets = {};

  /// Network id -> its kind (wifi, phone, ethernet) and name, so old traces keep their colours
  /// after the network goes away.
  final Map<String, String> kinds = {};
  final Map<String, String> names = {};

  int peak = 0;
  int _pending = 0, _count = 0;
  final Map<String, int> _pendingNets = {};

  /// Seconds the download spent running.
  int get seconds => total.length * step;

  /// Adds one second of speed. Points of more than a second average their seconds.
  void add(int speed, Map<String, int> perNet) {
    _pending += speed;
    perNet.forEach((k, v) => _pendingNets[k] = (_pendingNets[k] ?? 0) + v);
    _count++;
    if (_count < step) return;
    final v = _pending ~/ _count;
    total.add(v);
    if (v > peak) peak = v;
    for (final k in {...nets.keys, ..._pendingNets.keys}) {
      final list = nets.putIfAbsent(k, () => List.filled(total.length - 1, 0, growable: true));
      list.add((_pendingNets[k] ?? 0) ~/ _count);
    }
    _pending = 0;
    _count = 0;
    _pendingNets.clear();
    if (total.length > maxPoints) _merge();
  }

  void _merge() {
    List<int> half(List<int> l) => [for (var i = 0; i + 1 < l.length; i += 2) (l[i] + l[i + 1]) ~/ 2, if (l.length.isOdd) l.last];
    final t = half(total);
    total
      ..clear()
      ..addAll(t);
    for (final k in nets.keys.toList()) {
      nets[k] = half(nets[k]!);
    }
    step *= 2;
  }

  Map<String, dynamic> toJson() => {'start': start, 'step': step, 'peak': peak, 'total': total, 'nets': nets, 'kinds': kinds, 'names': names};

  static SpeedTrace? fromJson(Map<String, dynamic> m) {
    try {
      final t = SpeedTrace(start: (m['start'] as num).toInt(), step: (m['step'] as num?)?.toInt() ?? 1);
      t.peak = (m['peak'] as num?)?.toInt() ?? 0;
      t.total.addAll([for (final v in m['total'] as List) (v as num).toInt()]);
      (m['nets'] as Map? ?? const {}).forEach((k, v) => t.nets['$k'] = [for (final x in v as List) (x as num).toInt()]);
      (m['kinds'] as Map? ?? const {}).forEach((k, v) => t.kinds['$k'] = '$v');
      (m['names'] as Map? ?? const {}).forEach((k, v) => t.names['$k'] = '$v');
      return t;
    } catch (_) {
      return null;
    }
  }
}

/// Every download's [SpeedTrace], saved in the app's own folder (never sent anywhere).
class SpeedLog {
  SpeedLog(String dataDir) : _file = File('$dataDir/speed-history.json');

  /// The most downloads kept; the oldest go first.
  static const maxTraces = 300;

  final File _file;
  final Map<String, SpeedTrace> traces = {};
  bool _dirty = false;
  DateTime _saved = DateTime.now();

  Future<void> load() async {
    try {
      if (!await _file.exists()) return;
      final m = jsonDecode(await _file.readAsString()) as Map<String, dynamic>;
      m.forEach((k, v) {
        final t = SpeedTrace.fromJson(Map<String, dynamic>.from(v as Map));
        if (t != null) traces[k] = t;
      });
    } catch (_) {
      // A damaged file only costs the old graphs.
    }
  }

  /// One second of a running download.
  void record(String key, int speed, Map<String, (int, String, String)> perNet) {
    final t = traces.putIfAbsent(key, () => SpeedTrace(start: DateTime.now().millisecondsSinceEpoch ~/ 1000));
    perNet.forEach((id, v) {
      t.kinds[id] = v.$2;
      t.names[id] = v.$3;
    });
    t.add(speed, {for (final e in perNet.entries) e.key: e.value.$1});
    _dirty = true;
  }

  void remove(String key) {
    if (traces.remove(key) != null) _dirty = true;
  }

  /// Writes at most every 15 seconds, or at once with [now].
  Future<void> save({bool now = false}) async {
    if (!_dirty) return;
    if (!now && DateTime.now().difference(_saved).inSeconds < 15) return;
    _dirty = false;
    _saved = DateTime.now();
    while (traces.length > maxTraces) {
      final oldest = traces.entries.reduce((a, b) => a.value.start <= b.value.start ? a : b).key;
      traces.remove(oldest);
    }
    try {
      final tmp = File('${_file.path}.tmp');
      await tmp.writeAsString(jsonEncode({for (final e in traces.entries) e.key: e.value.toJson()}));
      await tmp.rename(_file.path);
    } catch (_) {
      _dirty = true;
    }
  }

  Future<void> clear() async {
    traces.clear();
    _dirty = false;
    try {
      if (await _file.exists()) await _file.delete();
    } catch (_) {}
  }
}
