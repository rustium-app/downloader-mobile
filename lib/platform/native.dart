import 'dart:async';
import 'dart:io' show Platform;

import 'package:flutter/services.dart';

import '../l10n/l10n.dart';

/// The thin native layer: Kotlin on Android, Swift on the iPhone.
class Native {
  static const _ch = MethodChannel('rustium/native');
  static const _links = EventChannel('rustium/links');

  /// full (GitHub APK), play (Google Play) or ios.
  static Future<String> edition() async {
    if (Platform.isIOS) return 'ios';
    return await _ch.invokeMethod<String>('edition') ?? 'play';
  }

  /// Where the engine keeps its list and where finished files go.
  static Future<({String data, String downloads})> paths() async {
    final m = Map<String, dynamic>.from(await _ch.invokeMethod('paths') as Map);
    return (data: m['data'] as String, downloads: m['downloads'] as String);
  }

  /// Maker and model, for the speed card ("Google Pixel 9", "iPhone17,1"). Not the phone's name.
  static Future<String> deviceModel() async => await _ch.invokeMethod<String>('deviceModel') ?? '';

  static Future<String> deviceName() async => await _ch.invokeMethod<String>('deviceName') ?? t.nativePhoneName;

  /// Links the app was opened with (share sheet, magnet link, .torrent file, pairing code).
  static Future<List<String>> takeLinks() async {
    final list = await _ch.invokeMethod<List<dynamic>>('takeLinks') ?? const [];
    return list.cast<String>();
  }

  /// Links that arrive while the app is open.
  static Stream<String> links() => _links.receiveBroadcastStream().map((e) => e as String);

  static Future<bool> open(String path) async => await _ch.invokeMethod<bool>('open', {'path': path}) ?? false;

  static Future<void> share(String path) => _ch.invokeMethod('share', {'path': path});

  /// Android: the engine is up, so the network watcher can hand it Wi-Fi and mobile data.
  static Future<void> engineStarted() async {
    if (Platform.isAndroid) await _ch.invokeMethod('engineStarted');
  }

  /// Android: keeps downloads going in the background with a notification.
  static Future<void> keepRunning() async {
    if (Platform.isAndroid) await _ch.invokeMethod('keepRunning');
  }

  static Future<bool> notificationsAllowed() async => await _ch.invokeMethod<bool>('notificationsAllowed') ?? true;

  static Future<void> askNotifications() => _ch.invokeMethod('askNotifications');

  /// Android: keeps mobile data up next to Wi-Fi so both carry downloads.
  static Future<void> setMobileData(bool on) async {
    if (Platform.isAndroid) await _ch.invokeMethod('setMobileData', {'on': on});
  }

  static Future<({bool available, bool on})> mobileData() async {
    if (!Platform.isAndroid) return (available: false, on: false);
    final m = Map<String, dynamic>.from(await _ch.invokeMethod('mobileData') as Map);
    return (available: m['available'] == true, on: m['on'] == true);
  }

  /// Picks a .torrent file and returns a readable copy's path.
  static Future<String?> pickTorrent() => _ch.invokeMethod<String>('pickTorrent');

  /// Android: lets TV discovery hear the network while the TV sheet is open.
  static Future<void> tvListening(bool on) async {
    if (Platform.isAndroid) await _ch.invokeMethod('tvListening', {'on': on});
  }

  static Future<String?> clipboardLink() async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    return data?.text;
  }

  /// iPhone: plays a file with the system player, which has the AirPlay button.
  static Future<void> play(String path) => _ch.invokeMethod('play', {'path': path});

  /// A small picture of a video's first frames, cached on the phone. Null when there is none.
  static Future<String?> thumbnail(String path) async {
    try {
      return await _ch.invokeMethod<String>('thumbnail', {'path': path});
    } catch (_) {
      return null;
    }
  }

  /// Shares a picture (the speed test card) to WhatsApp, Instagram and the rest.
  static Future<void> shareImage(Uint8List png, String name) => _ch.invokeMethod('shareImage', {'png': png, 'name': name});

  /// Shares a line of text, such as the player link, to any app.
  static Future<void> shareText(String text) => _ch.invokeMethod('shareText', {'text': text});

  /// Copies text, for "Copy link".
  static Future<void> copy(String text) => Clipboard.setData(ClipboardData(text: text));

  /// Android: whether to post "Downloads finished".
  static Future<void> setNotifyDone(bool on) => _ch.invokeMethod('setNotifyDone', {'on': on});

  /// The iPhone's "downloads finished" notice, in the app's language.
  static Future<void> doneWords({required String title, required String body}) => _ch.invokeMethod('doneWords', {'title': title, 'body': body});

  /// Hands the phone side the notification texts in the app's language.
  /// The app's language, so the download notification speaks it too ('' follows the phone).
  static Future<void> setLanguage(String lang) => _ch.invokeMethod('setLanguage', {'lang': lang});

  /// Opens the phone's notification settings for this app.
  static Future<void> notificationSettings() => _ch.invokeMethod('notificationSettings');

  /// Opens a web page in the phone's browser (rustium.app).
  static Future<void> openWeb(String url) => _ch.invokeMethod('openWeb', {'url': url});

  static Future<String> version() async => await _ch.invokeMethod<String>('version') ?? '0.1.0';
}

/// Downloads the native side runs itself: video sites through yt-dlp (Android full edition)
/// and plain downloads through the background URLSession (iPhone).
class NativeJobs {
  static const _ch = MethodChannel('rustium/jobs');
  static const _events = EventChannel('rustium/jobs/events');

  static Stream<Map<String, dynamic>> events() => _events.receiveBroadcastStream().map((e) => Map<String, dynamic>.from(e as Map));

  static Future<List<Map<String, dynamic>>> list() async {
    final l = await _ch.invokeMethod<List<dynamic>>('list') ?? const [];
    return l.map((e) => Map<String, dynamic>.from(e as Map)).toList();
  }

  /// iPhone: a plain web download.
  static Future<String?> add(String url) => _ch.invokeMethod<String>('add', {'url': url});

  /// Video sites: what the link holds (title, formats).
  static Future<Map<String, dynamic>> videoInfo(String url) async =>
      Map<String, dynamic>.from(await _ch.invokeMethod('videoInfo', {'url': url}) as Map);

  static Future<String?> addVideo({required String url, required String format, required String title, required bool audioOnly, String? subLang, bool subAuto = false}) =>
      _ch.invokeMethod<String>('addVideo', {'url': url, 'format': format, 'title': title, 'audioOnly': audioOnly, 'subLang': subLang, 'subAuto': subAuto});

  static Future<void> pause(String id) => _ch.invokeMethod('pause', {'id': id});
  static Future<void> resume(String id) => _ch.invokeMethod('resume', {'id': id});
  static Future<void> remove(String id, bool deleteFile) => _ch.invokeMethod('remove', {'id': id, 'deleteFile': deleteFile});

  /// Full edition: fetches the newest yt-dlp so video sites keep working.
  static Future<String> updateVideoSupport() async => await _ch.invokeMethod<String>('updateVideo') ?? '';
}

/// The speed test: how fast each network really is, then all of them together.
class SpeedTest {
  static const _ch = MethodChannel('rustium/speed');
  static const _events = EventChannel('rustium/speed/events');

  /// Live samples: {"phase": "ping|down|up|done|error", "network": "wifi|cell|ethernet|all",
  /// "bps": int, "ping": int ms, "progress": 0..1, "message": str}.
  static Stream<Map<String, dynamic>> events() => _events.receiveBroadcastStream().map((e) => Map<String, dynamic>.from(e as Map));

  /// Networks the phone can test now: [{"id", "name", "kind"}].
  static Future<List<Map<String, dynamic>>> networks() async {
    final l = await _ch.invokeMethod<List<dynamic>>('networks') ?? const [];
    return l.map((e) => Map<String, dynamic>.from(e as Map)).toList();
  }

  /// [together]: every chosen network at once, measured as one; otherwise each on its own.
  static Future<void> start({required List<String> networks, bool upload = true, bool together = false}) =>
      _ch.invokeMethod('start', {'networks': networks, 'upload': upload, 'together': together});

  static Future<void> stop() => _ch.invokeMethod('stop');
}

/// Just ask's voice: the phone's own on-device speech recogniser (Android 12 and later, or the
/// iPhone's), so nothing said leaves the phone. Off where there is none.
class Voice {
  static const _ch = MethodChannel('rustium/voice');
  static const _events = EventChannel('rustium/voice/events');

  static Future<bool> available() async {
    try {
      return await _ch.invokeMethod<bool>('available') ?? false;
    } catch (_) {
      return false;
    }
  }

  /// ok (listening), permission (the phone is asking for the microphone) or off.
  static Future<String> listen() async {
    try {
      return await _ch.invokeMethod<String>('listen') ?? 'off';
    } catch (_) {
      return 'off';
    }
  }

  /// Stop listening; what was heard still arrives as a final event.
  static Future<void> stop() => _ch.invokeMethod('stop');

  static Future<void> cancel() => _ch.invokeMethod('cancel');

  /// {type: ready | level (value 0 to 1) | partial (text) | final (text) | end | error (code) | denied}
  static Stream<Map<String, dynamic>> events() => _events.receiveBroadcastStream().map((e) => Map<String, dynamic>.from(e as Map));
}
