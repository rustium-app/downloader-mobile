/// Sizes, speeds and times in the same short words as the desktop app.
library;

String size(num? bytes) {
  if (bytes == null) return 'Unknown size';
  final b = bytes.toDouble();
  if (b < 1000) return '${b.toInt()} B';
  const units = ['KB', 'MB', 'GB', 'TB'];
  var v = b / 1000;
  var i = 0;
  while (v >= 1000 && i < units.length - 1) {
    v /= 1000;
    i++;
  }
  final digits = v >= 100 ? 0 : (v >= 10 ? 1 : 2);
  return '${v.toStringAsFixed(digits)} ${units[i]}';
}

/// "11.3 MB/s"; split into figure and unit for the big numbers.
String speed(num bps) => '${size(bps)}/s';

(String, String) speedParts(num bps) {
  final s = speed(bps).split(' ');
  return (s.first, s.length > 1 ? s[1] : '');
}

(String, String) sizeParts(num bytes) {
  final s = size(bytes).split(' ');
  return (s.first, s.length > 1 ? s[1] : '');
}

String eta(num? secs) {
  if (secs == null) return '';
  final s = secs.toInt();
  if (s < 60) return '$s s';
  if (s < 3600) {
    final m = s ~/ 60;
    final r = s % 60;
    return r == 0 ? '$m min' : '$m min $r s';
  }
  final h = s ~/ 3600;
  final m = (s % 3600) ~/ 60;
  return m == 0 ? '$h h' : '$h h $m min';
}

String ago(int unixSecs) {
  final now = DateTime.now().millisecondsSinceEpoch ~/ 1000;
  final d = (now - unixSecs).clamp(0, 1 << 31);
  if (d < 60) return 'Just now';
  if (d < 3600) return '${d ~/ 60} min ago';
  if (d < 86400) return '${d ~/ 3600} h ago';
  final days = d ~/ 86400;
  return days == 1 ? 'Yesterday' : '$days days ago';
}

String percent(double share) => '${(share * 100).clamp(0, 100).floor()}%';

/// What a link is, from its text alone.
enum LinkKind { web, magnet, video, none }

const _videoHosts = [
  'youtube.com',
  'youtu.be',
  'm.youtube.com',
  'music.youtube.com',
  'instagram.com',
  'facebook.com',
  'fb.watch',
  'tiktok.com',
  'x.com',
  'twitter.com',
  'vimeo.com',
  'dailymotion.com',
  'reddit.com',
  'v.redd.it',
  'twitch.tv',
  'soundcloud.com',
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

/// The first link in shared text ("Look at this https://...").
String? firstLink(String text) {
  final m = RegExp(r'(magnet:\?[^\s]+|https?://[^\s<>"]+)').firstMatch(text);
  return m?.group(0);
}
