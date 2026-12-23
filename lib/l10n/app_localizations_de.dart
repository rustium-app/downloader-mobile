// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get languageName => 'Deutsch';

  @override
  String get decimalPoint => ',';

  @override
  String get unitB => 'B';

  @override
  String get unitKB => 'KB';

  @override
  String get unitMB => 'MB';

  @override
  String get unitGB => 'GB';

  @override
  String get unitTB => 'TB';

  @override
  String perSecond(String unit) {
    return '$unit/s';
  }

  @override
  String get unitMbps => 'Mbit/s';

  @override
  String get unitMs => 'ms';

  @override
  String get unknownSize => 'Größe unbekannt';

  @override
  String durationSeconds(int s) {
    return '$s Sek.';
  }

  @override
  String durationMinutes(int m) {
    return '$m Min.';
  }

  @override
  String durationMinutesSeconds(int m, int s) {
    return '$m Min. $s Sek.';
  }

  @override
  String durationHours(int h) {
    return '$h Std.';
  }

  @override
  String durationHoursMinutes(int h, int m) {
    return '$h Std. $m Min.';
  }

  @override
  String get agoJustNow => 'Gerade eben';

  @override
  String agoMinutes(int m) {
    return 'Vor $m Min.';
  }

  @override
  String agoHours(int h) {
    return 'Vor $h Std.';
  }

  @override
  String get agoYesterday => 'Gestern';

  @override
  String agoDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Vor $count Tagen',
      one: 'Vor $count Tag',
    );
    return '$_temp0';
  }

  @override
  String get commonCancel => 'Abbrechen';

  @override
  String get commonBack => 'Zurück';

  @override
  String get commonSet => 'Festlegen';

  @override
  String get commonClear => 'Leeren';

  @override
  String get commonDone => 'Fertig';

  @override
  String get commonSettings => 'Einstellungen';

  @override
  String get commonNoLimit => 'Kein Limit';

  @override
  String get commonAuto => 'Auto';

  @override
  String get commonOpen => 'Öffnen';

  @override
  String get commonSend => 'Senden';

  @override
  String get commonShare => 'Teilen';

  @override
  String get commonRemove => 'Entfernen';

  @override
  String get commonPause => 'Pausieren';

  @override
  String get commonResume => 'Fortsetzen';

  @override
  String get commonAdd => 'Hinzufügen';

  @override
  String get commonPaste => 'Einfügen';

  @override
  String get commonWifi => 'WLAN';

  @override
  String get commonMobileData => 'Mobile Daten';

  @override
  String get commonEthernet => 'Ethernet';

  @override
  String get commonDownload => 'Download';

  @override
  String get addDownloadButton => 'Herunterladen';

  @override
  String percentValue(int n) {
    return '$n %';
  }

  @override
  String get commonUpload => 'Upload';

  @override
  String get commonPing => 'Ping';

  @override
  String get settingsLanguage => 'Sprache';

  @override
  String get settingsLanguageSystem => 'Wie auf dem Handy';

  @override
  String get dashToday => 'Heute';

  @override
  String dashIn(String time) {
    return 'In $time';
  }

  @override
  String get dashLast7Days => 'Letzte 7 Tage';

  @override
  String dashOnDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'An $count Tagen',
      one: 'An $count Tag',
    );
    return '$_temp0';
  }

  @override
  String get dashAverageSpeed => 'Durchschnittstempo';

  @override
  String get dashWhileBusy => 'Heute, nur aktive Zeit';

  @override
  String get dashPeakSpeed => 'Spitzentempo';

  @override
  String get dashFastestToday => 'Heute am schnellsten';

  @override
  String get dashTimeLeft => 'Restzeit';

  @override
  String get dashNone => 'Keine';

  @override
  String get dashNothingRunning => 'Nichts läuft';

  @override
  String dashRunning(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count laufen',
      one: '$count läuft',
    );
    return '$_temp0';
  }

  @override
  String dashWaiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count warten',
      one: '$count wartet',
    );
    return '$_temp0';
  }

  @override
  String get dashSavedAtMost => 'Höchstens gespart';

  @override
  String get dashBySplitting => 'Durch Aufteilen der Dateien';

  @override
  String get dashConnections => 'Verbindungen';

  @override
  String dashEach(String speed) {
    return 'Je $speed';
  }

  @override
  String get dashNoneOpen => 'Keine offen';

  @override
  String get dashTorrentPeers => 'Torrent-Peers';

  @override
  String get dashNoTorrent => 'Kein Torrent aktiv';

  @override
  String dashInTorrents(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'In $count Torrents',
      one: 'In $count Torrent',
    );
    return '$_temp0';
  }

  @override
  String get dashUploadedToday => 'Heute hochgeladen';

  @override
  String get dashToPeers => 'An Torrent-Peers';

  @override
  String get dashShareRatio => 'Rückgabe';

  @override
  String get dashSentPerReceived => 'Je 1 geladen';

  @override
  String get dashBusiestHour => 'Aktivste Stunde';

  @override
  String get dashIn24Hours => 'In 24 Stunden';

  @override
  String get dashAddedToday => 'Heute hinzugefügt';

  @override
  String dashInTheList(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count in der Liste',
      one: '$count in der Liste',
    );
    return '$_temp0';
  }

  @override
  String get dashOverTime => 'Heruntergeladen im Verlauf';

  @override
  String dashLastHours(String size) {
    return '$size in den letzten 24 Stunden';
  }

  @override
  String dashLastDays(String size) {
    return '$size in den letzten 7 Tagen';
  }

  @override
  String get dashRange24Hours => '24 Stunden';

  @override
  String get dashRange7Days => '7 Tage';

  @override
  String get dashResults => 'Ergebnisse';

  @override
  String get dashFinished => 'Fertig';

  @override
  String get dashFailedOrStuck => 'Fehlgeschlagen oder blockiert';

  @override
  String get dashNothingFinished => 'Noch nichts fertig';

  @override
  String get dashNothingStuck => 'Nichts blockiert';

  @override
  String get dashSomeStuck => 'Einige solltest du prüfen';

  @override
  String get dashDownloadedAndLeft => 'Heruntergeladen und offen';

  @override
  String get dashDownloaded => 'Heruntergeladen';

  @override
  String get dashLeftToGo => 'Noch offen';

  @override
  String get dashNothingLeft => 'Nichts mehr herunterzuladen';

  @override
  String get dashWaitingForData => 'Wartet auf Daten';

  @override
  String dashAboutLeft(String time) {
    return 'Etwa $time bei diesem Tempo';
  }

  @override
  String get dashAddedEachDay => 'Pro Tag hinzugefügt';

  @override
  String get dashNothingAdded => 'In den letzten 7 Tagen nichts hinzugefügt';

  @override
  String get dashKindVideo => 'Videos';

  @override
  String get dashKindMusic => 'Musik';

  @override
  String get dashKindDocument => 'Dokumente';

  @override
  String get dashKindArchive => 'Archive';

  @override
  String get dashKindProgram => 'Programme';

  @override
  String get dashKindImage => 'Bilder';

  @override
  String get dashKindTorrent => 'Torrents';

  @override
  String get dashKindOther => 'Sonstige';

  @override
  String get dashWhenYouDownload => 'Wann du herunterlädst';

  @override
  String get dashBrighterHours => 'Hellere Stunden: mehr Daten';

  @override
  String get dashRidgeTitle => 'Tempo der letzten 10 Minuten';

  @override
  String get dashRidgeNote => 'Höher heißt mehr Zeit bei diesem Tempo';

  @override
  String get dashRidgeEmpty => 'Die Kurven entstehen, während etwas lädt';

  @override
  String get dashWhereFrom => 'Herkunft';

  @override
  String get dashSitesEmpty => 'Websites erscheinen hier';

  @override
  String get dashByNetwork => 'Nach Netzwerk';

  @override
  String get dashNoNetwork => 'Kein Netzwerk gefunden';

  @override
  String get dashBiggest => 'Größte Downloads';

  @override
  String get jobPageGone => 'Dieser Download ist nicht mehr da';

  @override
  String get jobPageMoreTip => 'Weitere Optionen';

  @override
  String get jobPageFinished => 'Fertig';

  @override
  String get jobPageStopped => 'Gestoppt';

  @override
  String jobPagePausedAt(String percent) {
    return 'Pausiert bei $percent';
  }

  @override
  String get jobPageWaitingSlot => 'Wartet auf freien Platz';

  @override
  String get jobPageChecking => 'Vorhandene Daten werden geprüft';

  @override
  String get jobPageLookingForPeers => 'Sucht nach Peers';

  @override
  String get jobPageConnecting => 'Verbindet';

  @override
  String get jobPageDownloading => 'Lädt herunter';

  @override
  String jobPageDoneOfTotal(String done, String total) {
    return '$done von $total';
  }

  @override
  String get jobPageSmallerGraph => 'Diagramm verkleinern';

  @override
  String get jobPageBiggerGraph => 'Diagramm vergrößern';

  @override
  String get jobPageWholeDownload => 'Gesamter Download';

  @override
  String get jobPageLastMinute => 'Letzte Minute';

  @override
  String get jobPageTapForGraph => 'Tippen für Diagramm';

  @override
  String get jobPageTimeLeft => 'Restzeit';

  @override
  String get jobPageWorkingItOut => 'Wird berechnet';

  @override
  String get jobPageNotRunning => 'Läuft nicht';

  @override
  String get jobPageSize => 'Größe';

  @override
  String get jobPageConnections => 'Verbindungen';

  @override
  String jobPageConnectionsOpen(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count offen',
      one: '$count offen',
    );
    return '$_temp0';
  }

  @override
  String get jobPageNetworks => 'Netzwerke';

  @override
  String get jobPageNoneYet => 'Noch keins';

  @override
  String get jobPageServer => 'Server';

  @override
  String get jobPagePauseResume => 'Pausieren und fortsetzen';

  @override
  String get jobPageSupported => 'Unterstützt';

  @override
  String get jobPageStartsAgain => 'Beginnt von vorn';

  @override
  String get jobPageLimit => 'Limit';

  @override
  String jobPageLimitDown(String speed) {
    return 'Download $speed';
  }

  @override
  String jobPageLimitUp(String speed) {
    return 'Upload $speed';
  }

  @override
  String get jobPageAdded => 'Hinzugefügt';

  @override
  String get jobPagePlay => 'Abspielen';

  @override
  String get jobPageOnTv => 'Am Fernseher';

  @override
  String get jobPageSendToTv => 'An Fernseher oder Computer senden';

  @override
  String get jobPageSendTip => 'Datei an eine App oder Person senden';

  @override
  String get jobPageTryAgain => 'Erneut versuchen';

  @override
  String get jobPageForceStart => 'Start erzwingen';

  @override
  String get jobPageFindPeers => 'Peers suchen';

  @override
  String get jobPageFindPeersTip => 'Erneut nach Peers suchen';

  @override
  String get jobPageSpeedLimitTitle => 'Tempolimit für diesen Download';

  @override
  String get jobPageDownloadLimit => 'Download-Limit';

  @override
  String get jobPageDownloadLimitNote =>
      'Wie schnell dieser Download laden darf';

  @override
  String get jobPageUploadLimit => 'Upload-Limit';

  @override
  String get jobPageUploadLimitNote =>
      'Während des Downloads sendet das Handy auch Teile dieses Torrents an andere. Das begrenzt, wie schnell es sendet.';

  @override
  String get jobPageConnectionsNote =>
      'Für diesen Download, aufgeteilt auf deine Netzwerke. Auto nutzt die Zahl aus den Einstellungen.';

  @override
  String get jobPageConnectionsWheel => 'Verbindungen für diesen Download';

  @override
  String get jobPagePeopleSharing => 'Peers';

  @override
  String get jobPageConnected => 'Verbunden';

  @override
  String get jobPageHaveItAll => 'Komplett';

  @override
  String get jobPageKnown => 'Bekannt';

  @override
  String jobPageCountries(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Länder',
      one: 'Land',
    );
    return '$_temp0';
  }

  @override
  String get jobPageNoOneYet => 'Noch niemand verbunden';

  @override
  String get jobPageGeoNote => 'Länder laut DB-IP, auf diesem Handy ermittelt';

  @override
  String jobPageTrackers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Tracker  $count',
      one: 'Tracker  $count',
    );
    return '$_temp0';
  }

  @override
  String get jobMenuSpeedLimit => 'Tempolimit';

  @override
  String get jobMenuPlayOrOpen => 'Abspielen oder öffnen';

  @override
  String get jobMenuCopyLink => 'Link kopieren';

  @override
  String get jobMenuLinkCopied => 'Link kopiert';

  @override
  String get jobMenuDetails => 'Details';

  @override
  String get jobMenuRemoveTitle => 'Diesen Download entfernen?';

  @override
  String get jobMenuRemoveKeepOrDelete =>
      'Behalte die Datei auf dem Handy oder lösche sie auch.';

  @override
  String get jobMenuRemovePartDeleted =>
      'Der bisher geladene Teil wird gelöscht.';

  @override
  String get jobMenuKeepFile => 'Datei behalten';

  @override
  String get jobMenuDeleteFile => 'Datei löschen';

  @override
  String get jobRowPaused => 'Pausiert';

  @override
  String get jobRowWaiting => 'Wartet';

  @override
  String get jobRowTorrent => 'Torrent';

  @override
  String get jobRowVideoSite => 'Videoseite';

  @override
  String get jobRowGettingDetails => 'Torrent-Details werden geladen';

  @override
  String jobRowPeers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Peers',
      one: '$count Peer',
    );
    return '$_temp0';
  }

  @override
  String get jobPartsPhone => 'Handy';

  @override
  String jobPartsFiles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Dateien  $count',
      one: 'Dateien  $count',
    );
    return '$_temp0';
  }

  @override
  String get historyStart => 'Start';

  @override
  String get historyFastest => 'Spitze';

  @override
  String historyRan(String time) {
    return 'Dauer $time';
  }

  @override
  String get historyTitle => 'Tempoverlauf';

  @override
  String get historyTapOne => 'Tippen für Diagramm';

  @override
  String historyAtBest(String speed) {
    return 'Bis zu $speed';
  }

  @override
  String get flowCardReady => 'Bereit, wenn du es bist';

  @override
  String flowCardWaiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count warten',
      one: '$count wartet',
    );
    return '$_temp0';
  }

  @override
  String get flowCardIdle => 'Kein Download aktiv';

  @override
  String flowCardDownloading(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count laden',
      one: '$count lädt',
    );
    return '$_temp0';
  }

  @override
  String flowCardTimeLeft(String time) {
    return 'Noch $time';
  }

  @override
  String flowCardUp(String speed) {
    return 'Upload $speed';
  }

  @override
  String get flowCardSpeed => 'Geschwindigkeit';

  @override
  String get flowCardLeftToGet => 'Noch zu laden';

  @override
  String flowCardNetworks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Netzwerke',
      one: 'Netzwerk',
    );
    return '$_temp0';
  }

  @override
  String get downloadsFilterAll => 'Alle';

  @override
  String get downloadsFilterActive => 'Aktiv';

  @override
  String get downloadsFilterDone => 'Fertig';

  @override
  String get downloadsFilterVideos => 'Videos';

  @override
  String get downloadsFilterMusic => 'Musik';

  @override
  String get downloadsFilterOther => 'Sonstige';

  @override
  String get downloadsPasteHint => 'Link zum Herunterladen einfügen';

  @override
  String get downloadsPasteLinkTip => 'Link einfügen';

  @override
  String get downloadsAddTip => 'Download hinzufügen';

  @override
  String downloadsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Downloads',
      one: '$count Download',
    );
    return '$_temp0';
  }

  @override
  String get downloadsPauseAll => 'Alle pausieren';

  @override
  String get downloadsResumeAll => 'Alle fortsetzen';

  @override
  String get downloadsEmptyTitle => 'Noch nichts hier';

  @override
  String get downloadsEmptyFilteredTitle => 'Nichts in dieser Liste';

  @override
  String get downloadsEmptyBody =>
      'Füge einen Link ein oder teile einen aus einer beliebigen App. Halte einen Download gedrückt, um alle Optionen zu sehen.';

  @override
  String get downloadsEmptyFilteredBody =>
      'Downloads dieser Art erscheinen hier.';

  @override
  String get dashboardNothingRunning => 'Nichts läuft';

  @override
  String get dashboardRunningNow => 'Läuft gerade';

  @override
  String get dashboardNotFinished => 'Noch nicht fertig';

  @override
  String get dashboardAllDownloads => 'Alle Downloads';

  @override
  String get dashboardEmptyNoDownloads =>
      'Füge einen Link hinzu, teile einen aus einer App oder öffne einen Magnet-Link.';

  @override
  String get dashboardAllFinished => 'Alle Downloads sind fertig.';

  @override
  String get dashboardAddTitle => 'Download hinzufügen';

  @override
  String get dashboardAddSubtitle =>
      'Ein Link, ein Magnet-Link oder eine .torrent-Datei';

  @override
  String get dashboardPasteLinkTip => 'Link einfügen';

  @override
  String get dashboardDownloadedToday => 'Heute heruntergeladen';

  @override
  String dashboardFilesFinished(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Dateien fertig',
      one: 'Datei fertig',
    );
    return '$_temp0';
  }

  @override
  String get dashboardFastestLastMinute => 'Spitze, letzte Minute';

  @override
  String get shellTorrentAdded => 'Torrent hinzugefügt';

  @override
  String get shellTabDashboard => 'Übersicht';

  @override
  String get shellTabDownloads => 'Downloads';

  @override
  String get shellTabSpeedTest => 'Speedtest';

  @override
  String get widgetsFileTag => 'DATEI';

  @override
  String get chartNow => 'Jetzt';

  @override
  String get gaugeOneGigabit => '1G';

  @override
  String get storeUnnamedDownload => 'Download';

  @override
  String get nativePhoneName => 'Handy';

  @override
  String notificationDownloadingName(String name) {
    return '$name wird heruntergeladen';
  }

  @override
  String notificationDownloadingFiles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Dateien werden heruntergeladen',
      one: '$count Datei wird heruntergeladen',
    );
    return '$_temp0';
  }

  @override
  String notificationWaiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count warten',
      one: '$count wartet',
    );
    return '$_temp0';
  }

  @override
  String notificationPaused(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pausiert',
      one: '$count pausiert',
    );
    return '$_temp0';
  }

  @override
  String get notificationFinished => 'Downloads abgeschlossen';

  @override
  String get notificationTapToOpen => 'Zum Öffnen tippen';

  @override
  String notificationTimeLeft(String time) {
    return 'Noch $time';
  }

  @override
  String get notificationPauseAll => 'Alle pausieren';

  @override
  String get notificationResumeAll => 'Alle fortsetzen';

  @override
  String get notificationChannelProgress => 'Downloads';

  @override
  String get notificationChannelProgressAbout =>
      'Fortschritt beim Herunterladen';

  @override
  String get notificationChannelDone => 'Fertig';

  @override
  String get notificationChannelDoneAbout => 'Wenn Downloads fertig sind';

  @override
  String get settingsGroupDownloads => 'Downloads';

  @override
  String get settingsDownloadFolder => 'Download-Ordner';

  @override
  String get settingsSpeedLimit => 'Tempolimit';

  @override
  String settingsLimitEach(String speed) {
    return '$speed pro Download';
  }

  @override
  String settingsLimitAll(String speed) {
    return '$speed für alle Downloads';
  }

  @override
  String get settingsConnections => 'Verbindungen';

  @override
  String settingsConnsValue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pro Netzwerk',
      one: '$count pro Netzwerk',
    );
    return '$_temp0';
  }

  @override
  String get settingsDownloadsAtOnce => 'Gleichzeitige Downloads';

  @override
  String settingsAtOnceValue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count gleichzeitig',
      one: '$count gleichzeitig',
    );
    return '$_temp0';
  }

  @override
  String get settingsNetworks => 'Netzwerke';

  @override
  String get settingsNetworksBoth => 'WLAN und mobile Daten zusammen';

  @override
  String get settingsGroupApp => 'App';

  @override
  String get settingsNotifications => 'Benachrichtigungen';

  @override
  String get settingsNotifyAll => 'Fortschritt und wenn Downloads fertig sind';

  @override
  String get settingsNotifyProgressOnly => 'Nur Fortschritt';

  @override
  String get settingsTheme => 'Design';

  @override
  String get settingsThemeLight => 'Hell';

  @override
  String get settingsThemeBlack => 'Schwarz';

  @override
  String get settingsSpeedHistory => 'Tempoverlauf';

  @override
  String get settingsSpeedHistoryValue =>
      'Das Diagramm jedes Downloads, nur auf diesem Handy gespeichert';

  @override
  String get settingsCopiedLinks => 'Kopierte Links';

  @override
  String get settingsCopiedLinksValue =>
      '„Hinzufügen“ mit einem kopierten Link öffnen';

  @override
  String get settingsGroupTools => 'Tools';

  @override
  String get settingsSpeedTest => 'Speedtest';

  @override
  String get settingsSpeedTestValue =>
      'Alle Netzwerke zusammen oder eins allein';

  @override
  String get settingsYourComputer => 'Dein Computer';

  @override
  String get settingsYourComputerValue =>
      'Links an Rustium auf deinem Computer senden';

  @override
  String get settingsGroupVideoSites => 'Videoseiten';

  @override
  String get settingsAbout => 'Über';

  @override
  String get settingsAboutValue =>
      'Version, rustium.app, was als Nächstes kommt';

  @override
  String get settingsClearHistoryTitle => 'Tempoverlauf löschen?';

  @override
  String get settingsClearHistoryBody =>
      'Das Diagramm jedes Downloads wird von diesem Handy gelöscht. Deine Downloads bleiben.';

  @override
  String get settingsThisPhone => 'Dieses Handy';

  @override
  String get settingsVideoUpdating => 'Videounterstützung wird aktualisiert';

  @override
  String get settingsVideoUpdate => 'Videounterstützung aktualisieren';

  @override
  String get settingsVideoUpdateValue =>
      'Websites ändern sich oft. Aktualisiere, wenn eine nicht mehr funktioniert.';

  @override
  String get settingsVideoUpToDate => 'Aktuell';

  @override
  String settingsVideoUpdateFailed(String error) {
    return 'Aktualisierung fehlgeschlagen: $error';
  }

  @override
  String get settingsFolderSavedIn => 'Dateien werden gespeichert in';

  @override
  String get settingsFolderPublicNote =>
      'Du findest sie in der App Dateien unter Downloads, Rustium. Fotos und Videos erscheinen auch in deiner Galerie.';

  @override
  String get settingsFolderPrivateNote =>
      'Dieses Handy speichert sie im eigenen Ordner der App. Nutze Senden bei einem fertigen Download, um ihn woandershin zu verschieben.';

  @override
  String get settingsNotifyProgress => 'Fortschritt';

  @override
  String get settingsNotifyProgressValue =>
      'Wird beim Herunterladen immer angezeigt, damit Downloads auch bei geschlossener App weiterlaufen';

  @override
  String get settingsNotifyDone => 'Wenn Downloads fertig sind';

  @override
  String get settingsNotifyPhoneSettings =>
      'Benachrichtigungseinstellungen des Handys';

  @override
  String get tuningLimitSubtitle =>
      'Lass Platz für Anrufe und den Rest des Handys';

  @override
  String get tuningNoLimitNote =>
      'Downloads laufen so schnell, wie deine Netzwerke es erlauben';

  @override
  String get tuningEachTitle => 'Jeder Download';

  @override
  String get tuningEachNote =>
      'Jeder Download bekommt dasselbe Limit. Einzelne änderst du auf ihrer eigenen Seite.';

  @override
  String get tuningAllTitle => 'Alle Downloads zusammen';

  @override
  String get tuningAllNote => 'Ein gemeinsames Limit für alle Downloads';

  @override
  String get tuningLimitEach => 'Limit für jeden Download';

  @override
  String get tuningLimitAll => 'Limit für alle Downloads';

  @override
  String tuningLimitUnits(String kb, String mb) {
    return '$kb oder $mb, dieselben Einheiten wie bei den angezeigten Geschwindigkeiten';
  }

  @override
  String get tuningUploadTitle => 'Upload-Limit für Torrents';

  @override
  String get tuningUploadNote =>
      'Während ein Torrent lädt, sendet das Handy auch Teile davon an andere. Das begrenzt, wie schnell es sendet.';

  @override
  String get tuningConnsSubtitle => 'Gleichzeitig geladene Teile';

  @override
  String get tuningConnsBody =>
      'Ein Web-Download wird in Teile zerlegt, die über mehrere Verbindungen gleichzeitig geladen werden, auf jedem Netzwerk, das du nutzt. Mehr kann schneller sein, manche Server erlauben aber nur wenige.';

  @override
  String get tuningConnsCardTitle => 'Pro Netzwerk';

  @override
  String tuningConnsNote(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Insgesamt höchstens $count. Laufende Downloads übernehmen das beim nächsten Neuverbinden.',
      one:
          'Insgesamt höchstens $count. Laufende Downloads übernehmen das beim nächsten Neuverbinden.',
    );
    return '$_temp0';
  }

  @override
  String get tuningConnsTypeTitle => 'Verbindungen pro Netzwerk';

  @override
  String tuningConnsStart(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ist der Startwert.',
      one: '$count ist der Startwert.',
    );
    return '$_temp0';
  }

  @override
  String get tuningAtOnceSubtitle => 'Der Rest wartet, bis er dran ist';

  @override
  String get tuningAtOnceBody =>
      'Downloads über dieser Zahl warten in der Schlange und starten, sobald andere fertig sind. Halte einen Download gedrückt und wähle Start erzwingen, um die Schlange zu überspringen.';

  @override
  String get tuningAtOnceCardTitle => 'Gleichzeitig';

  @override
  String get tuningAtOnceNote =>
      'Gilt sofort. Tippe auf die Zahl, um eine einzugeben.';

  @override
  String get aboutVisit => 'rustium.app besuchen';

  @override
  String get aboutVisitTip => 'Öffnet rustium.app in deinem Browser';

  @override
  String get aboutVersion => 'Version';

  @override
  String get aboutEdition => 'Edition';

  @override
  String get aboutEditionFull => 'Vollständig: Web, Torrents und Videoseiten';

  @override
  String get aboutEditionPlay => 'Google Play: Web und Torrents';

  @override
  String get aboutEditionIphone =>
      'iPhone: Web-Downloads, dein Computer, AirPlay';

  @override
  String get aboutOpenSource => 'Kostenlos und Open Source';

  @override
  String get aboutOpenSourceValue => 'Apache-2.0. Entwickelt in Rust.';

  @override
  String get aboutPrivate => 'Datenschutz';

  @override
  String get aboutPrivateValue =>
      'Nichts über dich wird gesammelt oder irgendwohin gesendet.';

  @override
  String get aboutPeerCountries => 'Länder der Peers';

  @override
  String get aboutPeerCountriesValue =>
      'IP to Country Lite von DB-IP (db-ip.com), CC BY 4.0';

  @override
  String get aboutLicences => 'Open-Source-Lizenzen';

  @override
  String get aboutComingNext => 'Demnächst';

  @override
  String get aboutNextBody =>
      'Die nächste App der Familie. Bleib auf rustium.app dran.';

  @override
  String get networksSubtitle =>
      'Jeder Download nutzt alle Netzwerke, die du eingeschaltet lässt';

  @override
  String get networksTotalCaption => 'Alle Netzwerke zusammen, gerade jetzt';

  @override
  String get networksNotConnected => 'Nicht verbunden';

  @override
  String get networksStarting => 'Wird aktiviert';

  @override
  String get networksMobileOff => 'Aus, unten einschalten';

  @override
  String get networksEthernetHint => 'Schließe einen USB-C-Ethernet-Adapter an';

  @override
  String get networksMobileWithWifi => 'Mobile Daten zusätzlich zum WLAN';

  @override
  String get networksMobileWithWifiBody =>
      'Hält mobile Daten zusätzlich zum WLAN aktiv, damit beide deine Downloads laden. Verbraucht dein Datenvolumen.';

  @override
  String get networksNoMobileData => 'Dieses Handy hat keine mobilen Daten.';

  @override
  String get networksStopMobile => 'Mobile Daten nicht mehr nutzen';

  @override
  String get networksUseMobileToo => 'Auch mobile Daten nutzen';

  @override
  String get networksFootnote =>
      'Ein Handy ist immer nur mit einem WLAN verbunden, deshalb können sich zwei WLANs keinen Download aufteilen. WLAN, mobile Daten und Ethernet schon.';

  @override
  String networksStopUsing(String network) {
    return '$network nicht mehr nutzen';
  }

  @override
  String networksUse(String network) {
    return '$network nutzen';
  }

  @override
  String get speedPickerTypeSpeed => 'Geschwindigkeit eingeben';

  @override
  String get speedPickerLimitOn => 'Limit an';

  @override
  String get speedPickerHintOn =>
      'Dreh an den Rädern oder tippe auf die Zahl, um selbst eine einzugeben.';

  @override
  String get speedPickerHintOff =>
      'Schalte das Limit ein, um eine Geschwindigkeit festzulegen.';

  @override
  String wheelNumberRange(String min, String max) {
    return 'Eine Zahl von $min bis $max';
  }

  @override
  String get wheelTypeNumber => 'Zahl eingeben';

  @override
  String get shareTitle => 'Dein Tempo teilen';

  @override
  String get shareSubtitle => 'Ein Bild für deine Story oder deinen Feed';

  @override
  String get shareShape => 'Format';

  @override
  String get shareStory => 'Story';

  @override
  String get shareSquare => 'Quadrat';

  @override
  String get shareResults => 'Ergebnisse auf dem Bild';

  @override
  String get shareEvery => 'Alle Ergebnisse';

  @override
  String get shareAllTogether => 'Alle zusammen';

  @override
  String get shareAllNetworks => 'Alle Netzwerke zusammen';

  @override
  String get shareSpeedTest => 'Speedtest';

  @override
  String get shareMaking => 'Bild wird erstellt';

  @override
  String get shareButtonTip => 'In sozialen Medien oder einem Chat teilen';

  @override
  String shareFailed(String error) {
    return 'Bild konnte nicht erstellt werden: $error';
  }

  @override
  String get speedTestTitle => 'Speedtest';

  @override
  String get speedTestSubtitle => 'Wie schnell deine Netzwerke wirklich sind';

  @override
  String get speedTestAllTogether => 'Alle zusammen';

  @override
  String get speedTestChooseHow => 'Wähle, wie getestet wird, dann starte';

  @override
  String get speedTestTapStart => 'Tippe auf Starten, um zu messen';

  @override
  String speedTestResult(String network) {
    return 'Ergebnis: $network';
  }

  @override
  String speedTestSpeedForDownloads(String speed) {
    return '$speed für Downloads';
  }

  @override
  String speedTestMobileDataUse(int megabytes) {
    String _temp0 = intl.Intl.pluralLogic(
      megabytes,
      locale: localeName,
      other:
          'Der Test über mobile Daten verbraucht bis zu $megabytes MB deines Datenvolumens.',
      one:
          'Der Test über mobile Daten verbraucht bis zu $megabytes MB deines Datenvolumens.',
    );
    return '$_temp0';
  }

  @override
  String get speedTestStop => 'Stoppen';

  @override
  String get speedTestStopTip => 'Test stoppen';

  @override
  String get speedTestStart => 'Starten';

  @override
  String get speedTestAgain => 'Erneut testen';

  @override
  String get speedTestStartTip => 'Test starten';

  @override
  String get speedTestShare => 'Ergebnis teilen';

  @override
  String get speedTestShareTip => 'Als Bild teilen';

  @override
  String get speedTestFootnote =>
      'Gemessen mit den Speedtest-Servern von Cloudflare. Die Ergebnisse hängen vom Handy, seinem Speicher und der Tageszeit ab.';

  @override
  String get speedTestEveryNetwork => 'Jedes Netzwerk';

  @override
  String get speedTestEveryNetworkSub => 'Einzeln, dann alle zusammen';

  @override
  String get speedTestOneNetwork => 'Ein Netzwerk';

  @override
  String get speedTestOneNetworkSub => 'Wähle eins aus';

  @override
  String speedTestJump(int percent) {
    return '+$percent % mehr als das schnellste allein';
  }

  @override
  String get speedTestForDownloads => 'Für Downloads';

  @override
  String get speedTestNoInternet =>
      'In diesem Netzwerk war das Internet nicht erreichbar.';

  @override
  String addCouldNotReadVideo(String error) {
    return 'Video konnte nicht gelesen werden: $error';
  }

  @override
  String get addVideoTitle => 'Video';

  @override
  String get addTitle => 'Download hinzufügen';

  @override
  String get addWayLink => 'Link';

  @override
  String get addWayLinkFilesVideos => 'Dateien und Videos';

  @override
  String get addWayLinkAnyFile => 'Jede Datei';

  @override
  String get addWayMagnet => 'Magnet';

  @override
  String get addWayTorrentFile => 'Torrent-Datei';

  @override
  String get addHintTorrent =>
      'Ein Torrent. Er lädt von Leuten, die ihn anbieten.';

  @override
  String get addHintMagnet => 'Füge einen Link ein, der mit magnet: beginnt';

  @override
  String get addHintWebFile =>
      'Eine Datei im Web. Sie lädt über mehrere Verbindungen gleichzeitig.';

  @override
  String get addReadingVideo => 'Video wird gelesen';

  @override
  String get addHintVideoPage => 'Eine Videoseite. Wähle unten eine Qualität.';

  @override
  String get addHintPageNotFile =>
      'Das ist eine Seite, keine Datei. Gespeichert wird die Seite selbst.';

  @override
  String get addHintMovedToMagnet =>
      'Das ist ein Magnet-Link: Er wurde nach Magnet verschoben.';

  @override
  String get addHintLinks => 'Links beginnen mit https://';

  @override
  String get addPasteLink => 'Link einfügen';

  @override
  String get addWorking => 'Bitte warten';

  @override
  String get addChooseTorrent => 'Eine .torrent-Datei wählen';

  @override
  String get addChooseTorrentSub =>
      'Aus Downloads, Dateien oder einer App, die Dateien speichert';

  @override
  String get addOpenFromOtherApp =>
      'Du kannst eine .torrent-Datei auch aus einer anderen App öffnen: Dort wird Rustium angeboten.';

  @override
  String get addFormatBest => 'Beste';

  @override
  String get addFormatBestSub => 'Höchste Qualität';

  @override
  String get addFormatAudio => 'Nur Audio';

  @override
  String get addFormatAudioSub => 'Ton, kein Bild';

  @override
  String computerSentTo(String name) {
    return 'An $name gesendet';
  }

  @override
  String get computerTitle => 'Dein Computer';

  @override
  String get computerSubtitle => 'Links an Rustium auf deinem Computer senden';

  @override
  String get computerForget => 'Diesen Computer vergessen';

  @override
  String get computerNeedsUpdate =>
      'Dafür brauchst du das nächste Update von Rustium Downloader auf deinem Computer. Sobald es da ist, dauert das Koppeln nur Sekunden.';

  @override
  String get computerStep1 =>
      'Öffne auf deinem Computer Rustium Downloader, klicke auf Dein Handy und dann auf Handy koppeln.';

  @override
  String get computerStep1Sub =>
      'Mac oder Windows, im selben WLAN wie dieses Handy.';

  @override
  String get computerStep2 => 'Ein Code erscheint.';

  @override
  String get computerStep2Sub => 'Der Code gilt einmal, 10 Minuten lang.';

  @override
  String get computerStep3 =>
      'Richte die Kamera deines Handys darauf und tippe auf den Link, der erscheint.';

  @override
  String get computerStep3Sub =>
      'Rustium öffnet sich hier und beide sind gekoppelt. Nichts läuft über das Internet.';

  @override
  String get computerPastePairingLink => 'Oder füge den Kopplungslink ein';

  @override
  String get computerPair => 'Koppeln';

  @override
  String get computerConnecting => 'Verbindet';

  @override
  String computerDownloadingCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count laden',
      one: '$count lädt',
    );
    return '$_temp0';
  }

  @override
  String get computerSendLinkHint => 'Link an den Computer senden';

  @override
  String get computerPasteLink => 'Link einfügen';

  @override
  String get computerSending => 'Wird gesendet';

  @override
  String get computerSendTip => 'An Computer senden';

  @override
  String get computerOnTheComputer => 'Auf dem Computer';

  @override
  String computerSizeOf(String done, String total) {
    return '$done von $total';
  }

  @override
  String computerTimeLeft(String time) {
    return 'Noch $time';
  }

  @override
  String get computerPauseTip => 'Auf dem Computer pausieren';

  @override
  String get computerResumeTip => 'Auf dem Computer fortsetzen';

  @override
  String tvDidNotStart(String error) {
    return 'Der Fernseher hat die Wiedergabe nicht gestartet: $error';
  }

  @override
  String get tvTitle => 'An einen Bildschirm senden';

  @override
  String get tvLooking => 'Suche nach Fernsehern in deinem WLAN';

  @override
  String get tvFound => 'Fernseher in deinem WLAN';

  @override
  String get tvExplainer =>
      'Smart-TVs, Fire TV und andere Bildschirme, die aus dem Netzwerk abspielen, erscheinen hier.';

  @override
  String get tvStopTip => 'Auf diesem Fernseher stoppen';

  @override
  String get tvStop => 'Stoppen';

  @override
  String tvPlayOn(String name) {
    return 'Auf $name abspielen';
  }

  @override
  String get tvPlay => 'Abspielen';

  @override
  String get tvOtherDevice => 'Ein Laptop, Tablet oder ein anderes Handy';

  @override
  String get tvScanOrType =>
      'Scanne den Code mit der Kamera des anderen Geräts oder gib den Link in seinen Browser ein. Beide müssen in diesem WLAN sein.';

  @override
  String get tvTypeExactly => 'Genau so eingeben, beginnend mit http://';

  @override
  String get tvCopyLink => 'Link kopieren';

  @override
  String get tvLinkCopied => 'Link kopiert';

  @override
  String get tvSendLink => 'Link senden';

  @override
  String get tvSendLinkTip => 'Link an ein anderes Gerät senden';

  @override
  String get addLookForVideo => 'Auf dieser Seite nach einem Video suchen';

  @override
  String get addLookForVideoTip =>
      'yt-dlp fragen, ob diese Seite ein Video enthält, das es herunterladen kann';

  @override
  String get addSubtitles => 'Untertitel';

  @override
  String get addSubtitlesOff => 'Aus';

  @override
  String get addSubtitlesOffTip => 'Keine Untertitel';

  @override
  String get addSubtitlesAutoTip =>
      'Von der Spracherkennung der Website erstellt';

  @override
  String get addSubtitlesFileTip => 'In die Videodatei eingebettet';

  @override
  String get addFormatMp3Tip => 'Nur Ton, als mp3-Datei';

  @override
  String get addFormatM4aTip =>
      'Nur Ton, als m4a-Datei (ohne Qualitätsverlust)';

  @override
  String get settingsJustAsk => 'Einfach fragen';

  @override
  String get settingsJustAskValue => 'Nur englische Befehle werden unterstützt';

  @override
  String get computerNoAnswer =>
      'Der Computer antwortet nicht. Ist er im selben WLAN und ist Rustium Downloader geöffnet?';

  @override
  String get computerForgotten =>
      'Der Computer kennt dieses Handy nicht mehr. Kopple es erneut.';

  @override
  String get computerNeedsNewer =>
      'Aktualisiere Rustium Downloader auf dem Computer, um das zu nutzen.';

  @override
  String get computerNotACode => 'Das ist kein Rustium-Kopplungscode.';

  @override
  String get computerPhoneTooOld =>
      'Aktualisiere Rustium Downloader auf diesem Handy, um es mit diesem Computer zu koppeln.';

  @override
  String get computerRememberHint =>
      'Damit die Kopplung bleibt, wenn Rustium Downloader auf dem Computer geschlossen wird, hake dort vor dem Scannen „Dieses Handy merken“ an.';

  @override
  String get streamPickTitle => 'Zum Streamen auswählen';

  @override
  String get streamPickNone => 'Noch nichts ausgewählt';

  @override
  String streamPicked(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Dateien ausgewählt, laufen in dieser Reihenfolge',
      one: '$count Datei ausgewählt, läuft in dieser Reihenfolge',
    );
    return '$_temp0';
  }

  @override
  String get streamSelectedVideo => '1 Video ausgewählt';

  @override
  String get streamSelectedSong => '1 Song ausgewählt';

  @override
  String get streamSelectedFile => '1 Datei ausgewählt';

  @override
  String streamSelectedPhotos(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Fotos ausgewählt',
      one: '$count Foto ausgewählt',
    );
    return '$_temp0';
  }

  @override
  String get streamStartVideo => 'Video streamen';

  @override
  String get streamStartSong => 'Song streamen';

  @override
  String get streamStartFile => 'Datei streamen';

  @override
  String streamStartPhotos(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Fotos streamen',
      one: '$count Foto streamen',
    );
    return '$_temp0';
  }

  @override
  String streamStartAll(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Dateien streamen',
      one: '$count Datei streamen',
    );
    return '$_temp0';
  }

  @override
  String get streamStartTip => 'Streamen starten';

  @override
  String get streamCancel => 'Abbrechen';

  @override
  String get streamCancelTip => 'Streammodus verlassen';

  @override
  String streamShareFileFailed(String name) {
    return 'Freigabe von $name fehlgeschlagen';
  }

  @override
  String streamPhotosTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Fotos',
      one: '$count Foto',
    );
    return '$_temp0';
  }

  @override
  String streamFilesTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Dateien',
      one: '$count Datei',
    );
    return '$_temp0';
  }

  @override
  String get streamStart => 'Streamen';

  @override
  String get streamPickHint =>
      'Tippe in der gewünschten Reihenfolge an, was auf einem Fernseher oder anderen Bildschirm laufen soll. Tippe noch einmal, um es herauszunehmen.';
}
