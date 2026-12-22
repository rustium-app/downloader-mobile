import 'dart:io' show Platform;

import '../l10n/l10n.dart';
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
    this.downLimit = 0,
    this.upLimit = 0,
    this.forced = false,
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
  final bool resumable, forced;
  final int addedAt;
  final List<rust.Share> shares;
  final int? connectionsLimit;
  final int downLimit, upLimit;
  final int? engineId;
  final String? nativeId;

  bool get running => state == 'downloading' || state == 'connecting' || state == 'checking';
  bool get finished => state == 'done';
  bool get paused => state == 'paused';
  bool get failed => state == 'failed';
  bool get waiting => state == 'queued';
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
    downLimit: i.downLimit,
    upLimit: i.upLimit,
    forced: i.forced,
    engineId: i.id,
  );

  static Job fromNative(Map<String, dynamic> m) {
    final runner = Platform.isIOS ? Runner.ios : Runner.video;
    int? n(String k) => (m[k] as num?)?.toInt();
    return Job(
      key: 'n${m['id']}',
      runner: runner,
      name: (m['name'] as String?) ?? t.storeUnnamedDownload,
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
      // The iPhone says which network carried a finished download (wifi, cell or ethernet).
      shares: [if (m['network'] case final String net) rust.Share(network: net, bytes: n('done') ?? 0, speed: 0)],
      nativeId: m['id'] as String?,
    );
  }
}
