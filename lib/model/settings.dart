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
          'useClipboard': useClipboard,
          'pausedByYou': pausedByYou.toList(),
          'lastClipboard': lastClipboard,
        }),
      );
    } catch (_) {}
  }
}
