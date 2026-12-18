import 'dart:async';
import 'dart:collection';
import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';

import '../platform/native.dart';
import '../src/rust/api/engine.dart' as rust;

/// Who runs a download: the Rust engine, yt-dlp (video sites) or iOS itself.
enum Runner { engine, video, ios }

/// One row of the list, whoever runs it.
class Job {
  Job({
    required this.key,
    required this.runner,
    required this.name,
    required this.url,
    required this.path,
    required this.kind,
    required this.source,
    required this.state,
    this.error,
    this.total,
    this.done = 0,
    this.speed = 0,
    this.upload = 0,
    this.eta,
    this.connections = 0,
    this.peers = 0,
    this.resumable = true,
    this.addedAt = 0,
    this.shares = const [],
    this.connectionsLimit,
    this.engineId,
    this.nativeId,
  });

  final String key;
  final Runner runner;
  final String name, url, path, kind;

  /// web, torrent or video.
  final String source;

  /// queued, connecting, downloading, checking, paused, done or failed.
  final String state;
  final String? error;
  final int? total;
  final int done, speed, upload;
  final int? eta;
  final int connections, peers;
  final bool resumable;
  final int addedAt;
  final List<rust.Share> shares;
  final int? connectionsLimit;
  final int? engineId;
  final String? nativeId;

  bool get running => state == 'downloading' || state == 'connecting' || state == 'checking';
  bool get finished => state == 'done';
  bool get paused => state == 'paused';
  bool get failed => state == 'failed';
  double get share => (total == null || total == 0) ? (finished ? 1 : 0) : (done / total!).clamp(0, 1).toDouble();

  static Job fromEngine(rust.Item i) => Job(
        key: 'e${i.id}',
        runner: Runner.engine,
        name: i.name,
        url: i.url,
        path: i.path,
        kind: i.kind,
        source: i.source,
        state: i.state,
        error: i.error,
        total: i.total,
        done: i.done,
        speed: i.speed,
        upload: i.upload,
        eta: i.eta,
        connections: i.connections,
        peers: i.peers,
        resumable: i.resumable,
        addedAt: i.addedAt,
        shares: i.shares,
        connectionsLimit: i.connectionsLimit,
        engineId: i.id,
      );

  static Job fromNative(Map<String, dynamic> m) {
    final runner = Platform.isIOS ? Runner.ios : Runner.video;
    int? n(String k) => (m[k] as num?)?.toInt();
    return Job(
      key: 'n${m['id']}',
      runner: runner,
      name: (m['name'] as String?) ?? 'Download',
      url: (m['url'] as String?) ?? '',
      path: (m['path'] as String?) ?? '',
      kind: (m['kind'] as String?) ?? (runner == Runner.video ? 'video' : 'other'),
      source: runner == Runner.video ? 'video' : 'web',
      state: (m['state'] as String?) ?? 'queued',
      error: m['error'] as String?,
      total: n('total'),
      done: n('done') ?? 0,
      speed: n('speed') ?? 0,
      eta: n('eta'),
      connections: runner == Runner.ios ? 1 : 0,
      resumable: m['resumable'] != false,
      addedAt: n('addedAt') ?? 0,
      nativeId: m['id'] as String?,
    );
  }
}

enum Filter { all, active, done, video, music, other }

/// The app's live state: polls the engine twice a second and listens to native jobs.
class Store extends ChangeNotifier {
  Store(this.edition);

  /// full, play or ios.
  final String edition;
  bool get videoSites => edition == 'full';
  bool get torrents => edition != 'ios';
  bool get hasEngine => edition != 'ios';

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

  /// Overall download speed over the last minute, newest last (bytes per second).
  final ListQueue<double> history = ListQueue.of(List.filled(120, 0));
  Timer? _tick;
  StreamSubscription<Map<String, dynamic>>? _jobsSub;
  bool _kept = false;

  Future<void> start() async {
    try {
      final p = await Native.paths();
      downloadsDir = p.downloads;
      dataDir = p.data;
      if (hasEngine) {
        await rust.start(dataDir: p.data, downloadDir: p.downloads, maxActive: 3, connections: 4, torrents: torrents);
        await Native.engineStarted();
      }
    } catch (e) {
      startError = '$e';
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

  void _refresh() {
    final engineJobs = hasEngine ? rust.items().map(Job.fromEngine).toList() : <Job>[];
    final all = [...engineJobs, ..._native.values]..sort((a, b) => b.addedAt.compareTo(a.addedAt));
    jobs = all;
    if (hasEngine) {
      totals = rust.totals();
      networks = rust.networks();
    }
    final nativeSpeed = _native.values.fold<int>(0, (s, j) => s + (j.running ? j.speed : 0));
    history.removeFirst();
    history.addLast(((totals?.down ?? 0) + nativeSpeed).toDouble());
    final anyRunning = all.any((j) => j.running || j.state == 'queued');
    if (anyRunning && !_kept) {
      _kept = true;
      Native.keepRunning();
    } else if (!anyRunning) {
      _kept = false;
    }
    notifyListeners();
  }

  int get downSpeed => history.last.toInt();
  int get activeCount => jobs.where((j) => j.running).length;
  int get queuedCount => jobs.where((j) => j.state == 'queued').length;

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

  List<Job> get visible => switch (filter) {
        Filter.all => jobs,
        Filter.active => jobs.where((j) => !j.finished).toList(),
        Filter.done => jobs.where((j) => j.finished).toList(),
        Filter.video => jobs.where((j) => j.kind == 'video').toList(),
        Filter.music => jobs.where((j) => j.kind == 'music').toList(),
        Filter.other => jobs.where((j) => j.kind != 'video' && j.kind != 'music').toList(),
      };

  int count(Filter f) {
    final keep = filter;
    filter = f;
    final n = visible.length;
    filter = keep;
    return n;
  }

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
    if (j.runner == Runner.engine) {
      rust.pause(id: j.engineId!);
    } else {
      await NativeJobs.pause(j.nativeId!);
    }
    _refresh();
  }

  Future<void> resume(Job j) async {
    if (j.runner == Runner.engine) {
      rust.resume(id: j.engineId!);
    } else {
      await NativeJobs.resume(j.nativeId!);
    }
    _refresh();
  }

  Future<void> remove(Job j, {bool deleteFile = false}) async {
    if (j.runner == Runner.engine) {
      rust.remove(id: j.engineId!, deleteFile: deleteFile);
    } else {
      await NativeJobs.remove(j.nativeId!, deleteFile);
      _native.remove(j.key);
    }
    _refresh();
  }

  void pauseAll() {
    if (hasEngine) rust.pauseAll();
    for (final j in _native.values.where((j) => j.running || j.state == 'queued')) {
      NativeJobs.pause(j.nativeId!);
    }
    _refresh();
  }

  void resumeAll() {
    if (hasEngine) rust.resumeAll();
    for (final j in _native.values.where((j) => j.paused || j.failed)) {
      NativeJobs.resume(j.nativeId!);
    }
    _refresh();
  }

  /// Adds a web or magnet link. Video links go through [addVideo].
  Future<void> add(String url) async {
    if (hasEngine) {
      await rust.add(url: url);
    } else {
      await NativeJobs.add(url);
    }
    _refresh();
  }

  Future<void> addTorrentFile(String path) async {
    await rust.addTorrentFile(path: path);
    _refresh();
  }

  Future<void> addVideo({required String url, required String format, required String title, required bool audioOnly}) async {
    await NativeJobs.addVideo(url: url, format: format, title: title, audioOnly: audioOnly);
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

  @override
  void dispose() {
    _tick?.cancel();
    _jobsSub?.cancel();
    super.dispose();
  }
}
