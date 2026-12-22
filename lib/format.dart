/// Sizes, speeds and times in the same short words as the desktop app, in the app's language.
library;

import 'l10n/l10n.dart';

String size(num? bytes) {
  if (bytes == null) return t.unknownSize;
  final b = bytes.toDouble();
  if (b < 1000) return '${b.toInt()} ${t.unitB}';
  final units = [t.unitKB, t.unitMB, t.unitGB, t.unitTB];
  var v = b / 1000;
  var i = 0;
  while (v >= 1000 && i < units.length - 1) {
    v /= 1000;
    i++;
  }
  final digits = v >= 100 ? 0 : (v >= 10 ? 1 : 2);
  return '${decimal(v.toStringAsFixed(digits))} ${units[i]}';
}

/// A number written with this language's decimal point ("1,5" in French).
String decimal(String n) => t.decimalPoint == '.' ? n : n.replaceAll('.', t.decimalPoint);

/// "11.3 MB/s"; split into figure and unit for the big numbers.
String speed(num bps) {
  final (n, u) = sizeParts(bps);
  return '$n ${t.perSecond(u)}';
}

(String, String) speedParts(num bps) {
  final (n, u) = sizeParts(bps);
  return (n, t.perSecond(u));
}

(String, String) sizeParts(num bytes) {
  final s = size(bytes);
  final i = s.lastIndexOf(' ');
  return i < 0 ? (s, '') : (s.substring(0, i), s.substring(i + 1));
}

String eta(num? secs) {
  if (secs == null) return '';
  final s = secs.toInt();
  if (s < 60) return t.durationSeconds(s);
  if (s < 3600) {
    final m = s ~/ 60;
    final r = s % 60;
    return r == 0 ? t.durationMinutes(m) : t.durationMinutesSeconds(m, r);
  }
  final h = s ~/ 3600;
  final m = (s % 3600) ~/ 60;
  return m == 0 ? t.durationHours(h) : t.durationHoursMinutes(h, m);
}

String ago(int unixSecs) {
  final now = DateTime.now().millisecondsSinceEpoch ~/ 1000;
  final d = (now - unixSecs).clamp(0, 1 << 31);
  if (d < 60) return t.agoJustNow;
  if (d < 3600) return t.agoMinutes(d ~/ 60);
  if (d < 86400) return t.agoHours(d ~/ 3600);
  final days = d ~/ 86400;
  return days == 1 ? t.agoYesterday : t.agoDays(days);
}

String percent(double share) => t.percentValue((share * 100).clamp(0, 100).floor().toInt());

/// What a link is, from its text alone.
enum LinkKind { web, magnet, video, none }

/// Sites whose links are videos or posts with video, looked up as soon as they are pasted: the
/// computer's list (rustium-engine video/mod.rs). Other pages can still be looked up on request.
const _videoHosts = [
  'youtube.com',
  'youtu.be',
  'youtube-nocookie.com',
  'instagram.com',
  'facebook.com',
  'fb.watch',
  'fb.com',
  'tiktok.com',
  'x.com',
  'twitter.com',
  'vimeo.com',
  'dailymotion.com',
  'dai.ly',
  'twitch.tv',
  'reddit.com',
  'redd.it',
  'soundcloud.com',
  'bilibili.com',
  'bsky.app',
  'threads.net',
  'threads.com',
  'pinterest.com',
  'pin.it',
  'rumble.com',
  'streamable.com',
  'kick.com',
  'bandcamp.com',
  'mixcloud.com',
  'ted.com',
  'vk.com',
  'ok.ru',
  'nicovideo.jp',
  'linkedin.com',
  'snapchat.com',
];

LinkKind linkKind(String text) {
  final t = text.trim();
  if (t.startsWith('magnet:?')) return LinkKind.magnet;
  final uri = Uri.tryParse(t);
  if (uri == null || !(uri.scheme == 'http' || uri.scheme == 'https') || uri.host.isEmpty) return LinkKind.none;
  final host = uri.host.toLowerCase();
  if (_videoHosts.any((h) => host == h || host.endsWith('.$h'))) return LinkKind.video;
  return LinkKind.web;
}

/// Whether a web link points at a page rather than a file (no file ending such as .zip or
/// .mp4), so it may hold a video to look for, as on the computer.
bool mayHoldVideo(String text) {
  final uri = Uri.tryParse(text.trim());
  if (uri == null || !(uri.scheme == 'http' || uri.scheme == 'https') || uri.host.isEmpty) return false;
  final last = uri.pathSegments.where((p) => p.isNotEmpty).lastOrNull ?? '';
  final dot = last.lastIndexOf('.');
  if (dot < 0) return true;
  return const {'html', 'htm', 'php', 'aspx', 'asp'}.contains(last.substring(dot + 1).toLowerCase());
}

/// The first link in shared text ("Look at this https://...").
String? firstLink(String text) {
  final m = RegExp(r'(magnet:\?[^\s]+|https?://[^\s<>"]+)').firstMatch(text);
  return m?.group(0);
}
