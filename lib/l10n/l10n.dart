import 'package:flutter/widgets.dart';

import 'app_localizations.dart';

export 'app_localizations.dart';

AppLocalizations? _current;

/// The words in the language the app shows now, for code with no BuildContext (formatting,
/// the store, notifications). Widgets use `context.l`, which also rebuilds them on a change.
AppLocalizations get t => _current ?? lookupAppLocalizations(const Locale('en'));

void useWords(AppLocalizations words) => _current = words;

/// A network's name in the app's language. The phone side names them in English ("Wi-Fi",
/// "Mobile data", "Ethernet"); any other name (a computer's adapter) stays as it is.
/// A network's id ("wifi", "cell") names it too: that is all that is left of a network that
/// is not up right now.
String netLabel(String? name) => switch (name) {
  'Wi-Fi' || 'wifi' => t.commonWifi,
  'Mobile data' || 'cell' => t.commonMobileData,
  'Ethernet' || 'ethernet' => t.commonEthernet,
  _ => name ?? '',
};

extension Words on BuildContext {
  AppLocalizations get l => AppLocalizations.of(this);
}

/// Languages in Settings, each in its own name. Arabic, Persian and Urdu come later, with the
/// computer app, when both can show right-to-left text.
const languages = <(String, String)>[
  ('en', 'English'),
  ('hi', 'हिन्दी'),
  ('bn', 'বাংলা'),
  ('ta', 'தமிழ்'),
  ('te', 'తెలుగు'),
  ('id', 'Bahasa Indonesia'),
  ('pt', 'Português (Brasil)'),
  ('es', 'Español'),
  ('fr', 'Français'),
  ('de', 'Deutsch'),
  ('tr', 'Türkçe'),
  ('vi', 'Tiếng Việt'),
  ('ru', 'Русский'),
  ('zh', '简体中文'),
  ('ja', '日本語'),
];
