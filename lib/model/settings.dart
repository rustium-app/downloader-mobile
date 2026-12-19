import 'dart:convert';
import 'dart:io';

/// What the user chose in Settings, kept in the app's data folder.
class Settings {
  Settings(this._file);
  final File _file;

  /// black or light.
  String theme = 'black';

  /// Every new download starts with this limit, bytes per second. 0: none.
  int defaultLimit = 0;

  /// All downloads together, bytes per second. 0: none.
  int overallDown = 0;
  int overallUp = 0;

  /// Connections each new web download uses: 0 automatic, or 2, 4, 6, 8.
  int connections = 0;

  /// Downloads that run at once (1 to 10) and connections each network opens per download
  /// (1 to 16).
  int maxActive = 3;
  int connsPerNetwork = 4;

  /// Speed limit: off, each (every download gets [limitValue]) or all (all downloads
  /// together share [limitValue]).
  String limitMode = 'off';
  int limitValue = 5000000;

  /// The app's language code ('' follows the phone).
  String language = '';

  /// A random id made once per install, sent to a paired computer so it can tell phones apart.
  String phoneId = '';

  /// Tell me when downloads finish.
  bool notifyDone = true;

  /// Open Add with a copied link when the app opens.
  bool useClipboard = true;

  /// Downloads the user paused by hand; the rest carry on when the app starts again.
  final Set<String> pausedByYou = {};

  /// The last copied link already offered, so it is not offered twice.
  String lastClipboard = '';

  static Future<Settings> load(String dataDir) async {
    final s = Settings(File('$dataDir/app-settings.json'));
    try {
      final m = jsonDecode(await s._file.readAsString()) as Map<String, dynamic>;
      s.theme = m['theme'] as String? ?? 'black';
      s.defaultLimit = (m['defaultLimit'] as num?)?.toInt() ?? 0;
      s.overallDown = (m['overallDown'] as num?)?.toInt() ?? 0;
      s.overallUp = (m['overallUp'] as num?)?.toInt() ?? 0;
      s.connections = (m['connections'] as num?)?.toInt() ?? 0;
      s.notifyDone = m['notifyDone'] as bool? ?? true;
      s.phoneId = m['phoneId'] as String? ?? '';
      s.language = m['language'] as String? ?? '';
      s.maxActive = ((m['maxActive'] as num?)?.toInt() ?? 3).clamp(1, 10);
      s.connsPerNetwork = ((m['connsPerNetwork'] as num?)?.toInt() ?? 4).clamp(1, 16);
      s.limitMode = m['limitMode'] as String? ?? (s.overallDown > 0 ? 'all' : (s.defaultLimit > 0 ? 'each' : 'off'));
      s.limitValue = (m['limitValue'] as num?)?.toInt() ?? (s.overallDown > 0 ? s.overallDown : (s.defaultLimit > 0 ? s.defaultLimit : 5000000));
      s.useClipboard = m['useClipboard'] as bool? ?? true;
      s.pausedByYou.addAll(((m['pausedByYou'] as List?) ?? const []).cast<String>());
      s.lastClipboard = m['lastClipboard'] as String? ?? '';
    } catch (_) {}
    return s;
  }

  Future<void> save() async {
    try {
      await _file.parent.create(recursive: true);
      await _file.writeAsString(
        jsonEncode({
          'theme': theme,
          'defaultLimit': defaultLimit,
          'overallDown': overallDown,
          'overallUp': overallUp,
          'connections': connections,
          'notifyDone': notifyDone,
          'phoneId': phoneId,
          'language': language,
          'maxActive': maxActive,
          'connsPerNetwork': connsPerNetwork,
          'limitMode': limitMode,
          'limitValue': limitValue,
          'useClipboard': useClipboard,
          'pausedByYou': pausedByYou.toList(),
          'lastClipboard': lastClipboard,
        }),
      );
    } catch (_) {}
  }
}
