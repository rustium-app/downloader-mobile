import 'dart:io' show Platform;

import 'package:flutter/material.dart';

import '../../format.dart' as f;
import '../../model/store.dart';
import '../../platform/native.dart';
import '../../src/rust/api/ask.dart' as rust;
import '../rows.dart';
import '../stream_pick_page.dart';
import '../tv_page.dart';

// Just ask speaks English, as on the computer: its commands are English words. Its replies
// follow the computer's (crates/app/src/ask/run.rs in the desktop repository), worded for a phone.

/// What running a command did.
class AskDone {
  const AskDone(this.reply, {this.ok = true, this.then});
  final String reply;

  /// It went as asked (the face brightens), or it could not (a warm tint).
  final bool ok;

  /// Something to open once Just ask has closed (a page, the player, a tab).
  final VoidCallback? then;
}

AskDone _no(String reply) => AskDone(reply, ok: false);

String _count(int n, String one, String many) => n == 1 ? '1 $one' : '$n $many';

/// A time to finish, rounded the way people say it.
String about(int secs) {
  if (secs < 60) return 'a minute';
  if (secs < 5400) {
    final m = (secs + 30) ~/ 60;
    return m == 1 ? '1 minute' : '$m minutes';
  }
  final m = (secs + 59) ~/ 60;
  return '${m ~/ 60} h ${m % 60} min';
}

/// Commands the iPhone cannot run: iOS picks the network and the speed itself.
bool askFits(rust.AskCommand c) => !Platform.isIOS || !const {'limit', 'only_wifi', 'every_network'}.contains(c.action);

/// The words Just ask shows for a command.
String askLabel(rust.AskCommand c) {
  final n = c.name ?? 'that download';
  return switch (c.action) {
    'pause_all' => 'Pause all',
    'resume_all' => 'Resume all',
    'pause' => 'Pause $n',
    'resume' => 'Resume $n',
    'cancel' => 'Cancel $n',
    'finish' => c.job == null ? 'When will everything finish' : 'When will $n finish',
    'left' => 'What is left',
    'copied' => 'Download what I copied',
    'stream' => Platform.isIOS ? 'Play $n' : 'Send $n to the TV',
    'pick_stream' => 'Choose what to watch',
    'folder' => c.job == null ? 'Show all downloads' : 'Open $n',
    'limit' => c.bps == null ? 'Remove the speed limit' : 'Limit speed to ${_limit(c.bps!)}',
    'only_wifi' => 'Use only Wi-Fi',
    'every_network' => 'Use every network',
    _ => 'What can I say',
  };
}

/// "2 MB/s", "500 KB/s", as the computer writes a limit.
String _limit(int bps) {
  final (v, u) = bps >= 1000000 ? (bps / 1e6, 'MB/s') : (bps / 1e3, 'KB/s');
  var s = v.toStringAsFixed(2);
  if (s.contains('.')) s = s.replaceFirst(RegExp(r'\.?0+$'), '');
  return '$s $u';
}

/// Runs a command through the same code as its button, and words the reply.
Future<AskDone> runAsk(
  Store s,
  rust.AskCommand c, {
  required BuildContext host,
  required VoidCallback showDownloads,
  required Future<void> Function(String link) openAdd,
}) async {
  final j = c.job == null ? null : s.byKey(c.job!);
  final name = c.name ?? j?.name ?? 'That download';
  const gone = AskDone('That download is no longer on the list', ok: false);
  if (c.job != null && j == null) return gone;
  switch (c.action) {
    case 'pause_all':
      final n = s.jobs.where((j) => j.running || j.waiting).length;
      if (n == 0) return _no('Nothing is downloading');
      s.pauseAll();
      return AskDone('Paused ${_count(n, 'download', 'downloads')}');
    case 'resume_all':
      final n = s.jobs.where((j) => j.paused || j.failed).length;
      if (n == 0) return _no('Nothing is paused');
      s.resumeAll();
      return AskDone('Resumed ${_count(n, 'download', 'downloads')}');
    case 'pause':
      if (j!.finished) return _no('$name is already done');
      if (j.paused || j.failed) return _no('$name is already paused');
      await s.pause(j);
      return AskDone('Paused $name');
    case 'resume':
      if (j!.finished) return _no('$name is already done');
      if (!(j.paused || j.failed)) return _no('$name is already downloading');
      await s.resume(j);
      return AskDone('Resumed $name');
    case 'cancel':
      if (j!.finished) return _no('$name is already done. Its menu can remove it');
      // As the Remove button: off the list, a finished file left alone.
      await s.remove(j);
      return AskDone('Cancelled $name');
    case 'finish':
      if (j != null) return _finish(j, name);
      final running = s.jobs.where((j) => j.running || j.waiting).toList();
      if (running.isEmpty) return const AskDone('Nothing is downloading');
      final etas = running.map((j) => j.eta).whereType<int>();
      if (etas.isEmpty) return AskDone('${_count(running.length, 'download', 'downloads')} on the way, no time yet');
      return AskDone('Everything finishes in about ${about(etas.reduce((a, b) => a > b ? a : b))}');
    case 'left':
      final left = s.jobs.where((j) => !j.finished).toList();
      if (left.isEmpty) return const AskDone('Nothing left. All done');
      final bytes = left.fold<int>(0, (sum, j) => sum + (j.total == null ? 0 : (j.total! - j.done).clamp(0, j.total!)));
      final etas = left.where((j) => j.running || j.waiting).map((j) => j.eta).whereType<int>();
      var reply = '${_count(left.length, 'download', 'downloads')} left';
      if (bytes > 0) reply += ', ${f.size(bytes)} to go';
      if (etas.isNotEmpty) reply += ', about ${about(etas.reduce((a, b) => a > b ? a : b))}';
      return AskDone(reply);
    case 'copied':
      final text = await Native.clipboardLink() ?? '';
      final links = text.split(RegExp(r'\s+')).where((w) {
        final k = f.linkKind(w);
        return k == f.LinkKind.web || (k == f.LinkKind.magnet && s.hasEngine) || (k == f.LinkKind.video && s.edition == 'full');
      }).toList();
      if (links.isEmpty) return _no('No download link on the clipboard');
      // Video sites ask which quality first, on the Add page.
      final video = links.where((l) => f.linkKind(l) == f.LinkKind.video).toList();
      var started = 0;
      for (final l in links.where((l) => f.linkKind(l) != f.LinkKind.video)) {
        try {
          await s.add(l);
          started++;
        } catch (_) {}
      }
      if (video.isNotEmpty) {
        return AskDone(started == 0 ? 'Choose the video quality' : 'Started ${_count(started, 'download', 'downloads')}', then: () => openAdd(video.first));
      }
      if (started == 0) return _no("That link can't be downloaded");
      return AskDone('Started ${_count(started, 'download', 'downloads')}');
    case 'stream':
      if (!j!.finished) return _no('$name is still downloading');
      if (!const {'video', 'music', 'image'}.contains(j.kind)) return _no(Platform.isIOS ? "$name can't play" : "$name can't play on a TV");
      if (Platform.isIOS) return AskDone('Playing $name', then: () => Native.play(j.path));
      return AskDone('Sending $name to the TV', then: () => go(host, TvPage(job: j)));
    case 'pick_stream':
      if (!s.jobs.any((j) => j.finished && const {'video', 'music', 'image'}.contains(j.kind))) return _no('Nothing finished to watch yet');
      // Android picks in order and plays on a TV or another screen; the iPhone plays with AirPlay.
      if (!Platform.isIOS) return AskDone('Pick what to watch', then: () => go(host, StreamPickPage(store: s)));
      s.setFilter(Filter.video);
      return AskDone('Pick what to watch', then: showDownloads);
    case 'folder':
      if (j == null) {
        s.setFilter(Filter.all);
        return AskDone('Showing all downloads', then: showDownloads);
      }
      if (!j.finished) return _no('$name is still downloading');
      return AskDone('Opening $name', then: () => Platform.isIOS ? Native.play(j.path) : Native.open(j.path));
    case 'limit':
      if (!s.hasEngine) return _no('The iPhone sets the speed itself');
      final bps = c.bps;
      s.setLimit(mode: bps == null ? 'off' : 'all', value: bps ?? 0);
      return AskDone(bps == null ? 'No speed limit' : 'Speed limit ${_limit(bps)}');
    case 'only_wifi':
      if (!s.hasEngine) return _no('The iPhone picks the network itself');
      final wifi = s.networks.where((n) => n.kind == 'wifi').toList();
      if (wifi.isEmpty) return _no('No Wi-Fi network right now');
      // Wi-Fi on first, so a network is always left on.
      for (final n in wifi) {
        s.setNetwork(n, true);
      }
      for (final n in s.networks.where((n) => n.kind != 'wifi' && n.enabled).toList()) {
        s.setNetwork(n, false);
      }
      return const AskDone('Using only Wi-Fi');
    case 'every_network':
      if (!s.hasEngine) return _no('The iPhone picks the network itself');
      for (final n in s.networks.where((n) => !n.enabled).toList()) {
        s.setNetwork(n, true);
      }
      final n = s.networks.length;
      return AskDone(n <= 1 ? 'Using your one network' : 'Using all $n networks');
    default:
      return AskDone(Platform.isIOS ? 'Try "pause all", "what is left" or "play the movie"' : 'Try "pause all", "what is left" or "stream the movie to the TV"');
  }
}

AskDone _finish(Job j, String name) {
  final left = j.total == null ? null : f.size((j.total! - j.done).clamp(0, j.total!));
  if (j.finished) return AskDone('$name is done');
  if (j.failed) return _no(j.error == null ? '$name stopped' : '$name stopped: ${j.error}');
  if (j.paused) return AskDone(left == null ? '$name is paused' : '$name is paused with $left to go');
  if (j.waiting) return AskDone('$name is waiting its turn');
  if (j.running && j.eta != null) return AskDone('$name finishes in about ${about(j.eta!)}');
  return AskDone('$name is starting, no time yet');
}
