import 'dart:async';
import 'dart:io' show Platform;
import 'dart:collection';
import 'dart:math' show Random;

import 'package:flutter/foundation.dart';

import '../l10n/l10n.dart';
import '../platform/native.dart';
import '../src/rust/api/computer.dart' as pc;
import '../src/rust/api/dash.dart' as rd;
import '../src/rust/api/engine.dart' as rust;
import 'job.dart';
import 'settings.dart';
import 'speed_log.dart';

export 'job.dart';

enum Filter { all, active, done, video, music, other }

/// The app's live state: polls the engine twice a second and listens to native jobs.
class Store extends ChangeNotifier {
  Store(this.edition);

  /// full, play or ios.
  final String edition;
  bool get videoSites => edition == 'full';
  bool get torrents => edition != 'ios';
  bool get hasEngine => edition != 'ios';

  late Settings settings;
  List<Job> jobs = const [];
  rust.Totals? totals;
  List<rust.Net> networks = const [];
  final Map<String, Job> _native = {};
  Filter filter = Filter.all;
  String? startError;
  bool mobileDataOn = false;
  bool mobileDataAvailable = false;
  String downloadsDir = '';
  String dataDir = '';

  /// Overall download and upload speed over the last minute, newest last (bytes per second).
  final ListQueue<double> history = ListQueue.of(List.filled(120, 0));
  final ListQueue<double> upHistory = ListQueue.of(List.filled(120, 0));

  /// The same for each download, for its own screen.
  final Map<String, ListQueue<double>> jobHistory = {};
  Timer? _tick;
  StreamSubscription<Map<String, dynamic>>? _jobsSub;
  bool _kept = false;

  /// Every download's speed over its whole life, on the phone only.
  SpeedLog speedLog = SpeedLog('.');
  bool _second = false;

  /// The dashboard's numbers (the same as the computer's), refreshed once a second.
  rd.Dash? dash;

  /// Theme changes rebuild the whole app.
  final ValueNotifier<int> themeVersion = ValueNotifier(0);

  Future<void> start() async {
    try {
      final p = await Native.paths();
      downloadsDir = p.downloads;
      dataDir = p.data;
      settings = await Settings.load(p.data);
      speedLog = SpeedLog(p.data);
      await speedLog.load();
      // The dashboard keeps its own hourly history, with or without the engine (the iPhone has none).
      rd.dashStart(dataDir: p.data, offsetSecs: DateTime.now().timeZoneOffset.inSeconds);
      await _identify();
      if (hasEngine) {
        await rust.start(dataDir: p.data, downloadDir: p.downloads, maxActive: settings.maxActive, connections: settings.connsPerNetwork, torrents: torrents);
        await Native.engineStarted();
        rust.setSpeedLimit(down: settings.overallDown, up: settings.overallUp);
        _carryOn();
      }
    } catch (e) {
      startError = '$e';
      settings = await Settings.load(dataDir.isEmpty ? '.' : dataDir);
    }
    if (edition != 'play') {
      try {
        for (final m in await NativeJobs.list()) {
          final j = Job.fromNative(m);
          _native[j.key] = j;
        }
        _jobsSub = NativeJobs.events().listen((m) {
          final j = Job.fromNative(m);
          if (m['removed'] == true) {
            _native.remove(j.key);
          } else {
            _native[j.key] = j;
          }
          _refresh();
        });
      } catch (_) {}
    }
    final md = await Native.mobileData();
    mobileDataAvailable = md.available;
    mobileDataOn = md.on;
    _refresh();
    _tick = Timer.periodic(const Duration(milliseconds: 500), (_) => _refresh());
  }

  /// The engine brings every unfinished download back paused. On a phone, those the user did
  /// not pause carry on by themselves.
  void _carryOn() {
    for (final i in rust.items()) {
      if (i.state == 'paused' && !settings.pausedByYou.contains('e${i.id}')) rust.resume(id: i.id);
    }
  }

  void _refresh() {
    final engineJobs = hasEngine ? rust.items().map(Job.fromEngine).toList() : <Job>[];
    final all = [...engineJobs, ..._native.values]..sort((a, b) => b.addedAt.compareTo(a.addedAt));
    jobs = all;
    if (hasEngine) {
      totals = rust.totals();
      networks = rust.networks();
    }
    final nativeSpeed = _native.values.fold<int>(0, (s, j) => s + (j.running ? j.speed : 0));
    history
      ..removeFirst()
      ..addLast(((totals?.down ?? 0) + nativeSpeed).toDouble());
    upHistory
      ..removeFirst()
      ..addLast((totals?.up ?? 0).toDouble());
    for (final j in all) {
      final h = jobHistory.putIfAbsent(j.key, () => ListQueue.of(List.filled(120, 0)));
      h
        ..removeFirst()
        ..addLast(j.running ? j.speed.toDouble() : 0);
    }
    // Once a second, every running download adds a point to its saved history.
    _second = !_second;
    if (_second) {
      for (final j in all.where((j) => j.running && j.speed > 0)) {
        speedLog.record(j.key, j.speed, {
          for (final sh in j.shares)
            if (sh.speed > 0) sh.network: (sh.speed, _netOf(sh.network)?.kind ?? 'other', _netOf(sh.network)?.name ?? sh.network),
        });
      }
      speedLog.save();
      // Downloads the engine does not run (all of them on the iPhone) count on the dashboard too.
      rd.dashJobs(jobs: [
        for (final j in _native.values)
          rd.DashJob(key: j.key, name: j.name, url: j.url, kind: j.kind, state: j.state, total: j.total, done: j.done, speed: j.running ? j.speed : 0, addedAt: j.addedAt),
      ]);
      rd.dashSample();
      dash = rd.dash();
    }
    final anyRunning = all.any((j) => j.running || j.waiting);
    if (anyRunning && !_kept) {
      _kept = true;
      Native.keepRunning();
    } else if (!anyRunning) {
      _kept = false;
    }
    notifyListeners();
  }

  rust.Net? _netOf(String id) => networks.where((n) => n.id == id).firstOrNull;

  /// Tells the phone link who this phone is: its maker and model, and an id made once.
  Future<void> _identify() async {
    if (settings.phoneId.isEmpty) {
      final r = Random.secure();
      const abc = 'abcdefghijklmnopqrstuvwxyz0123456789';
      settings.phoneId = String.fromCharCodes([for (var i = 0; i < 32; i++) abc.codeUnitAt(r.nextInt(abc.length))]);
      settings.save();
    }
    try {
      pc.computerSetPhone(name: await Native.deviceModel(), id: settings.phoneId);
    } catch (_) {}
  }

  /// Forgets every saved speed graph.
  Future<void> clearSpeedHistory() async {
    await speedLog.clear();
    notifyListeners();
  }

  int get downSpeed => history.last.toInt();
  int get upSpeed => upHistory.last.toInt();
  int get activeCount => jobs.where((j) => j.running).length;
  int get queuedCount => jobs.where((j) => j.waiting).length;

  int get leftBytes => jobs.where((j) => !j.finished && j.total != null).fold(0, (s, j) => s + (j.total! - j.done).clamp(0, 1 << 62));

  int? get etaAll {
    final s = downSpeed;
    if (s <= 0) return null;
    final left = jobs.where((j) => j.running && j.total != null).fold<int>(0, (a, j) => a + (j.total! - j.done).clamp(0, 1 << 62));
    return left == 0 ? null : left ~/ s;
  }

  double get overallShare {
    final live = jobs.where((j) => !j.finished && j.total != null && j.total! > 0);
    final all = live.fold<int>(0, (s, j) => s + j.total!);
    if (all == 0) return jobs.isNotEmpty && jobs.every((j) => j.finished) ? 1 : 0;
    return live.fold<int>(0, (s, j) => s + j.done) / all;
  }

  List<Job> get visible => _of(filter);

  List<Job> _of(Filter f) => switch (f) {
    Filter.all => jobs,
    Filter.active => jobs.where((j) => !j.finished).toList(),
    Filter.done => jobs.where((j) => j.finished).toList(),
    Filter.video => jobs.where((j) => j.kind == 'video').toList(),
    Filter.music => jobs.where((j) => j.kind == 'music').toList(),
    Filter.other => jobs.where((j) => j.kind != 'video' && j.kind != 'music').toList(),
  };

  int count(Filter f) => _of(f).length;

  void setFilter(Filter f) {
    filter = f;
    notifyListeners();
  }

  Job? byKey(String key) {
    for (final j in jobs) {
      if (j.key == key) return j;
    }
    return null;
  }

  // Actions, whoever runs the download.

  Future<void> pause(Job j) async {
    settings.pausedByYou.add(j.key);
    settings.save();
    if (j.runner == Runner.engine) {
      rust.pause(id: j.engineId!);
    } else {
      await NativeJobs.pause(j.nativeId!);
    }
    _refresh();
  }

  Future<void> resume(Job j) async {
    settings.pausedByYou.remove(j.key);
    settings.save();
    if (j.runner == Runner.engine) {
      rust.resume(id: j.engineId!);
    } else {
      await NativeJobs.resume(j.nativeId!);
    }
    _refresh();
  }

  void forceStart(Job j) {
    settings.pausedByYou.remove(j.key);
    settings.save();
    if (j.engineId != null) rust.forceStart(id: j.engineId!);
    if (j.nativeId != null) NativeJobs.resume(j.nativeId!);
    _refresh();
  }

  void setLimits(Job j, {required int down, required int up}) {
    if (j.engineId != null) rust.setDownloadLimits(id: j.engineId!, down: down, up: up);
    _refresh();
  }

  void setConnections(Job j, int n) {
    if (j.engineId != null) rust.setConnections(id: j.engineId!, connections: n);
    _refresh();
  }

  Future<void> remove(Job j, {bool deleteFile = false}) async {
    settings.pausedByYou.remove(j.key);
    settings.save();
    if (j.runner == Runner.engine) {
      rust.remove(id: j.engineId!, deleteFile: deleteFile);
    } else {
      await NativeJobs.remove(j.nativeId!, deleteFile);
      _native.remove(j.key);
    }
    jobHistory.remove(j.key);
    speedLog.remove(j.key);
    _refresh();
  }

  void pauseAll() {
    for (final j in jobs.where((j) => j.running || j.waiting)) {
      settings.pausedByYou.add(j.key);
    }
    settings.save();
    if (hasEngine) rust.pauseAll();
    for (final j in _native.values.where((j) => j.running || j.waiting)) {
      NativeJobs.pause(j.nativeId!);
    }
    _refresh();
  }

  void resumeAll() {
    settings.pausedByYou.clear();
    settings.save();
    if (hasEngine) rust.resumeAll();
    for (final j in _native.values.where((j) => j.paused || j.failed)) {
      NativeJobs.resume(j.nativeId!);
    }
    _refresh();
  }

  /// Adds a web or magnet link, with the default limit and connections from Settings.
  Future<void> add(String url) async {
    if (hasEngine) {
      final id = await rust.add(url: url);
      if (settings.defaultLimit > 0) rust.setDownloadLimits(id: id, down: settings.defaultLimit, up: 0);
    } else {
      await NativeJobs.add(url);
    }
    _refresh();
  }

  Future<void> addTorrentFile(String path) async {
    final id = await rust.addTorrentFile(path: path);
    if (settings.defaultLimit > 0) rust.setDownloadLimits(id: id, down: settings.defaultLimit, up: 0);
    _refresh();
  }

  Future<void> addVideo({required String url, required String format, required String title, required bool audioOnly, String? subLang, bool subAuto = false}) async {
    await NativeJobs.addVideo(url: url, format: format, title: title, audioOnly: audioOnly, subLang: subLang, subAuto: subAuto);
    _refresh();
  }

  void setNetwork(rust.Net n, bool on) {
    rust.setNetworkEnabled(id: n.id, enabled: on);
    _refresh();
  }

  Future<void> setMobileData(bool on) async {
    mobileDataOn = on;
    await Native.setMobileData(on);
    notifyListeners();
  }

  void setOverallLimits({int? down, int? up}) {
    settings.overallDown = down ?? settings.overallDown;
    settings.overallUp = up ?? settings.overallUp;
    settings.save();
    if (hasEngine) rust.setSpeedLimit(down: settings.overallDown, up: settings.overallUp);
    notifyListeners();
  }

  /// How the speed limit works: off, the same limit on each download, or one limit for all.
  void setLimit({required String mode, required int value}) {
    settings.limitMode = mode;
    settings.limitValue = value;
    settings.defaultLimit = mode == 'each' ? value : 0;
    settings.overallDown = mode == 'all' ? value : 0;
    settings.save();
    if (hasEngine) {
      rust.setSpeedLimit(down: settings.overallDown, up: settings.overallUp);
      for (final j in jobs.where((j) => j.engineId != null && !j.finished)) {
        rust.setDownloadLimits(id: j.engineId!, down: settings.defaultLimit, up: j.upLimit);
      }
    }
    _refresh();
  }

  void setMaxActive(int n) {
    settings.maxActive = n.clamp(1, 10);
    settings.save();
    if (hasEngine) rust.setMaxActive(n: settings.maxActive);
    notifyListeners();
  }

  /// The app's language: a code from `languages`, or '' to follow the phone.
  void setLanguage(String code) {
    settings.language = code;
    settings.save();
    themeVersion.value++;
  }

  /// Called when the app's words change: hands the notification texts to the phone side.
  String _wordsFor = '';
  void wordsChanged() {
    final now = t.localeName;
    if (now == _wordsFor) return;
    _wordsFor = now;
    // The notification reads Android strings made from the same translations, in this language.
    if (Platform.isAndroid) Native.setLanguage(now);
    // The iPhone's "downloads finished" notice gets its words handed over.
    if (Platform.isIOS) Native.doneWords(title: t.notificationFinished, body: t.notificationTapToOpen);
  }

  void setConnsPerNetwork(int n) {
    settings.connsPerNetwork = n.clamp(1, 16);
    settings.save();
    if (hasEngine) rust.setDefaultConnections(n: settings.connsPerNetwork);
    notifyListeners();
  }

  void changed() {
    settings.save();
    notifyListeners();
  }

  @override
  void dispose() {
    _tick?.cancel();
    _jobsSub?.cancel();
    super.dispose();
  }
}
