// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get languageName => 'English';

  @override
  String get decimalPoint => '.';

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
  String get unitMbps => 'Mbps';

  @override
  String get unitMs => 'ms';

  @override
  String get unknownSize => 'Unknown size';

  @override
  String durationSeconds(int s) {
    return '$s s';
  }

  @override
  String durationMinutes(int m) {
    return '$m min';
  }

  @override
  String durationMinutesSeconds(int m, int s) {
    return '$m min $s s';
  }

  @override
  String durationHours(int h) {
    return '$h h';
  }

  @override
  String durationHoursMinutes(int h, int m) {
    return '$h h $m min';
  }

  @override
  String get agoJustNow => 'Just now';

  @override
  String agoMinutes(int m) {
    return '$m min ago';
  }

  @override
  String agoHours(int h) {
    return '$h h ago';
  }

  @override
  String get agoYesterday => 'Yesterday';

  @override
  String agoDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days ago',
      one: '1 day ago',
    );
    return '$_temp0';
  }

  @override
  String get commonCancel => 'Cancel';

  @override
  String get commonBack => 'Back';

  @override
  String get commonSet => 'Set';

  @override
  String get commonClear => 'Clear';

  @override
  String get commonDone => 'Done';

  @override
  String get commonSettings => 'Settings';

  @override
  String get commonNoLimit => 'No limit';

  @override
  String get commonAuto => 'Auto';

  @override
  String get commonOpen => 'Open';

  @override
  String get commonSend => 'Send';

  @override
  String get commonShare => 'Share';

  @override
  String get commonRemove => 'Remove';

  @override
  String get commonPause => 'Pause';

  @override
  String get commonResume => 'Resume';

  @override
  String get commonAdd => 'Add';

  @override
  String get commonPaste => 'Paste';

  @override
  String get commonWifi => 'Wi-Fi';

  @override
  String get commonMobileData => 'Mobile data';

  @override
  String get commonEthernet => 'Ethernet';

  @override
  String get commonDownload => 'Download';

  @override
  String get addDownloadButton => 'Download';

  @override
  String percentValue(int n) {
    return '$n%';
  }

  @override
  String get commonUpload => 'Upload';

  @override
  String get commonPing => 'Ping';

  @override
  String get settingsLanguage => 'Language';

  @override
  String get settingsLanguageSystem => 'Same as the phone';

  @override
  String get dashToday => 'Today';

  @override
  String dashIn(String time) {
    return 'In $time';
  }

  @override
  String get dashLast7Days => 'Last 7 days';

  @override
  String dashOnDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'On $count days',
      one: 'On 1 day',
    );
    return '$_temp0';
  }

  @override
  String get dashAverageSpeed => 'Average speed';

  @override
  String get dashWhileBusy => 'Today, while busy';

  @override
  String get dashPeakSpeed => 'Peak speed';

  @override
  String get dashFastestToday => 'Fastest today';

  @override
  String get dashTimeLeft => 'Time left';

  @override
  String get dashNone => 'None';

  @override
  String get dashNothingRunning => 'Nothing is running';

  @override
  String dashRunning(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count running',
      one: '1 running',
    );
    return '$_temp0';
  }

  @override
  String dashWaiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count waiting',
      one: '1 waiting',
    );
    return '$_temp0';
  }

  @override
  String get dashSavedAtMost => 'Saved, at most';

  @override
  String get dashBySplitting => 'By splitting files';

  @override
  String get dashConnections => 'Connections';

  @override
  String dashEach(String speed) {
    return '$speed each';
  }

  @override
  String get dashNoneOpen => 'None open';

  @override
  String get dashTorrentPeers => 'Torrent peers';

  @override
  String get dashNoTorrent => 'No torrent running';

  @override
  String dashInTorrents(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'In $count torrents',
      one: 'In 1 torrent',
    );
    return '$_temp0';
  }

  @override
  String get dashUploadedToday => 'Uploaded today';

  @override
  String get dashToPeers => 'To torrent peers';

  @override
  String get dashShareRatio => 'Given back';

  @override
  String get dashSentPerReceived => 'Per 1 downloaded';

  @override
  String get dashBusiestHour => 'Busiest hour';

  @override
  String get dashIn24Hours => 'In 24 hours';

  @override
  String get dashAddedToday => 'Added today';

  @override
  String dashInTheList(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count in the list',
      one: '1 in the list',
    );
    return '$_temp0';
  }

  @override
  String get dashOverTime => 'Downloaded over time';

  @override
  String dashLastHours(String size) {
    return '$size in the last 24 hours';
  }

  @override
  String dashLastDays(String size) {
    return '$size in the last 7 days';
  }

  @override
  String get dashRange24Hours => '24 hours';

  @override
  String get dashRange7Days => '7 days';

  @override
  String get dashResults => 'Results';

  @override
  String get dashFinished => 'Finished';

  @override
  String get dashFailedOrStuck => 'Failed or stuck';

  @override
  String get dashNothingFinished => 'Nothing finished yet';

  @override
  String get dashNothingStuck => 'Nothing is stuck';

  @override
  String get dashSomeStuck => 'Some need a look';

  @override
  String get dashDownloadedAndLeft => 'Downloaded and left';

  @override
  String get dashDownloaded => 'Downloaded';

  @override
  String get dashLeftToGo => 'Left to go';

  @override
  String get dashNothingLeft => 'Nothing left to download';

  @override
  String get dashWaitingForData => 'Waiting for data';

  @override
  String dashAboutLeft(String time) {
    return 'About $time at this speed';
  }

  @override
  String get dashAddedEachDay => 'Added each day';

  @override
  String get dashNothingAdded => 'Nothing added in the last 7 days';

  @override
  String get dashKindVideo => 'Videos';

  @override
  String get dashKindMusic => 'Music';

  @override
  String get dashKindDocument => 'Documents';

  @override
  String get dashKindArchive => 'Archives';

  @override
  String get dashKindProgram => 'Programs';

  @override
  String get dashKindImage => 'Pictures';

  @override
  String get dashKindTorrent => 'Torrents';

  @override
  String get dashKindOther => 'Other';

  @override
  String get dashWhenYouDownload => 'When you download';

  @override
  String get dashBrighterHours => 'Brighter hours moved more data';

  @override
  String get dashRidgeTitle => 'Speed over the last 10 minutes';

  @override
  String get dashRidgeNote => 'Higher means more time at that speed';

  @override
  String get dashRidgeEmpty => 'Ridges build up while something downloads';

  @override
  String get dashWhereFrom => 'Where it came from';

  @override
  String get dashSitesEmpty => 'Sites show up here';

  @override
  String get dashByNetwork => 'By network';

  @override
  String get dashNoNetwork => 'No network found';

  @override
  String get dashBiggest => 'Biggest downloads';

  @override
  String get jobPageGone => 'This download is gone';

  @override
  String get jobPageMoreTip => 'More';

  @override
  String get jobPageFinished => 'Finished';

  @override
  String get jobPageStopped => 'Stopped';

  @override
  String jobPagePausedAt(String percent) {
    return 'Paused at $percent';
  }

  @override
  String get jobPageWaitingSlot => 'Waiting for a free slot';

  @override
  String get jobPageChecking => 'Checking what is on disk';

  @override
  String get jobPageLookingForPeers => 'Looking for people sharing it';

  @override
  String get jobPageConnecting => 'Connecting';

  @override
  String get jobPageDownloading => 'Downloading';

  @override
  String jobPageDoneOfTotal(String done, String total) {
    return '$done of $total';
  }

  @override
  String get jobPageSmallerGraph => 'Smaller graph';

  @override
  String get jobPageBiggerGraph => 'Bigger graph';

  @override
  String get jobPageWholeDownload => 'Whole download';

  @override
  String get jobPageLastMinute => 'Last minute';

  @override
  String get jobPageTapForGraph => 'Tap for the graph';

  @override
  String get jobPageTimeLeft => 'Time left';

  @override
  String get jobPageWorkingItOut => 'Working it out';

  @override
  String get jobPageNotRunning => 'Not running';

  @override
  String get jobPageSize => 'Size';

  @override
  String get jobPageConnections => 'Connections';

  @override
  String jobPageConnectionsOpen(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count open',
      one: '1 open',
    );
    return '$_temp0';
  }

  @override
  String get jobPageNetworks => 'Networks';

  @override
  String get jobPageNoneYet => 'None yet';

  @override
  String get jobPageServer => 'Server';

  @override
  String get jobPagePauseResume => 'Pause and resume';

  @override
  String get jobPageSupported => 'Supported';

  @override
  String get jobPageStartsAgain => 'Starts again';

  @override
  String get jobPageLimit => 'Limit';

  @override
  String jobPageLimitDown(String speed) {
    return 'Down $speed';
  }

  @override
  String jobPageLimitUp(String speed) {
    return 'Up $speed';
  }

  @override
  String get jobPageAdded => 'Added';

  @override
  String get jobPagePlay => 'Play';

  @override
  String get jobPageOnTv => 'On TV';

  @override
  String get jobPageSendToTv => 'Send to TV or computer';

  @override
  String get jobPageSendTip => 'Send the file to an app or a person';

  @override
  String get jobPageTryAgain => 'Try again';

  @override
  String get jobPageForceStart => 'Force start';

  @override
  String get jobPageFindPeers => 'Find peers';

  @override
  String get jobPageFindPeersTip => 'Find peers again';

  @override
  String get jobPageSpeedLimitTitle => 'Speed limit for this download';

  @override
  String get jobPageDownloadLimit => 'Download limit';

  @override
  String get jobPageDownloadLimitNote => 'How fast this download may come in';

  @override
  String get jobPageUploadLimit => 'Upload limit';

  @override
  String get jobPageUploadLimitNote =>
      'While it downloads, the phone also sends pieces of this torrent to other people. This caps how fast it sends.';

  @override
  String get jobPageConnectionsNote =>
      'For this download, shared across your networks. Auto uses the number in Settings.';

  @override
  String get jobPageConnectionsWheel => 'Connections for this download';

  @override
  String get jobPagePeopleSharing => 'People sharing it';

  @override
  String get jobPageConnected => 'Connected';

  @override
  String get jobPageHaveItAll => 'Have it all';

  @override
  String get jobPageKnown => 'Known';

  @override
  String jobPageCountries(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Countries',
      one: 'Country',
    );
    return '$_temp0';
  }

  @override
  String get jobPageNoOneYet => 'No one connected yet';

  @override
  String get jobPageGeoNote => 'Countries from DB-IP, looked up on this phone';

  @override
  String jobPageTrackers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Trackers  $count',
      one: 'Trackers  1',
    );
    return '$_temp0';
  }

  @override
  String get jobMenuSpeedLimit => 'Speed limit';

  @override
  String get jobMenuPlayOrOpen => 'Play or open';

  @override
  String get jobMenuCopyLink => 'Copy link';

  @override
  String get jobMenuLinkCopied => 'Link copied';

  @override
  String get jobMenuDetails => 'Details';

  @override
  String get jobMenuRemoveTitle => 'Remove this download?';

  @override
  String get jobMenuRemoveKeepOrDelete =>
      'Keep the file on the phone, or delete it too.';

  @override
  String get jobMenuRemovePartDeleted =>
      'The part downloaded so far is deleted.';

  @override
  String get jobMenuKeepFile => 'Keep file';

  @override
  String get jobMenuDeleteFile => 'Delete file';

  @override
  String get jobRowPaused => 'Paused';

  @override
  String get jobRowWaiting => 'Waiting';

  @override
  String get jobRowTorrent => 'Torrent';

  @override
  String get jobRowVideoSite => 'Video site';

  @override
  String get jobRowGettingDetails => 'Getting the torrent details';

  @override
  String jobRowPeers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count peers',
      one: '1 peer',
    );
    return '$_temp0';
  }

  @override
  String get jobPartsPhone => 'Phone';

  @override
  String jobPartsFiles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Files  $count',
      one: 'Files  1',
    );
    return '$_temp0';
  }

  @override
  String get historyStart => 'Start';

  @override
  String get historyFastest => 'Fastest';

  @override
  String historyRan(String time) {
    return 'Ran $time';
  }

  @override
  String get historyTitle => 'Speed history';

  @override
  String get historyTapOne => 'Tap one for its graph';

  @override
  String historyAtBest(String speed) {
    return '$speed at best';
  }

  @override
  String get flowCardReady => 'Ready when you are';

  @override
  String flowCardWaiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count waiting',
      one: '1 waiting',
    );
    return '$_temp0';
  }

  @override
  String get flowCardIdle => 'Nothing downloading';

  @override
  String flowCardDownloading(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count downloading',
      one: '1 downloading',
    );
    return '$_temp0';
  }

  @override
  String flowCardTimeLeft(String time) {
    return '$time left';
  }

  @override
  String flowCardUp(String speed) {
    return 'up $speed';
  }

  @override
  String get flowCardSpeed => 'Speed';

  @override
  String get flowCardLeftToGet => 'Left to get';

  @override
  String flowCardNetworks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Networks',
      one: 'Network',
    );
    return '$_temp0';
  }

  @override
  String get downloadsFilterAll => 'All';

  @override
  String get downloadsFilterActive => 'Active';

  @override
  String get downloadsFilterDone => 'Done';

  @override
  String get downloadsFilterVideos => 'Videos';

  @override
  String get downloadsFilterMusic => 'Music';

  @override
  String get downloadsFilterOther => 'Other';

  @override
  String get downloadsPasteHint => 'Paste a link to download';

  @override
  String get downloadsPasteLinkTip => 'Paste link';

  @override
  String get downloadsAddTip => 'Add a download';

  @override
  String downloadsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count downloads',
      one: '1 download',
    );
    return '$_temp0';
  }

  @override
  String get downloadsPauseAll => 'Pause all';

  @override
  String get downloadsResumeAll => 'Resume all';

  @override
  String get downloadsEmptyTitle => 'Nothing here yet';

  @override
  String get downloadsEmptyFilteredTitle => 'Nothing in this list';

  @override
  String get downloadsEmptyBody =>
      'Paste a link or share one from any app. Hold a download for every option.';

  @override
  String get downloadsEmptyFilteredBody =>
      'Downloads of this kind show up here.';

  @override
  String get dashboardNothingRunning => 'Nothing running';

  @override
  String get dashboardRunningNow => 'Running now';

  @override
  String get dashboardNotFinished => 'Not finished yet';

  @override
  String get dashboardAllDownloads => 'All downloads';

  @override
  String get dashboardEmptyNoDownloads =>
      'Add a link, share one from any app, or open a magnet link.';

  @override
  String get dashboardAllFinished => 'Every download has finished.';

  @override
  String get dashboardAddTitle => 'Add a download';

  @override
  String get dashboardAddSubtitle => 'A link, a magnet link or a .torrent file';

  @override
  String get dashboardPasteLinkTip => 'Paste link';

  @override
  String get dashboardDownloadedToday => 'Downloaded today';

  @override
  String dashboardFilesFinished(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Files finished',
      one: 'File finished',
    );
    return '$_temp0';
  }

  @override
  String get dashboardFastestLastMinute => 'Fastest, last minute';

  @override
  String get shellTorrentAdded => 'Torrent added';

  @override
  String get shellTabDashboard => 'Dashboard';

  @override
  String get shellTabDownloads => 'Downloads';

  @override
  String get shellTabSpeedTest => 'Speed test';

  @override
  String get widgetsFileTag => 'FILE';

  @override
  String get chartNow => 'Now';

  @override
  String get gaugeOneGigabit => '1G';

  @override
  String get storeUnnamedDownload => 'Download';

  @override
  String get nativePhoneName => 'Phone';

  @override
  String notificationDownloadingName(String name) {
    return 'Downloading $name';
  }

  @override
  String notificationDownloadingFiles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Downloading $count files',
      one: 'Downloading 1 file',
    );
    return '$_temp0';
  }

  @override
  String notificationWaiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count waiting',
      one: '1 waiting',
    );
    return '$_temp0';
  }

  @override
  String notificationPaused(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count paused',
      one: '1 paused',
    );
    return '$_temp0';
  }

  @override
  String get notificationFinished => 'Downloads finished';

  @override
  String get notificationTapToOpen => 'Tap to open them';

  @override
  String notificationTimeLeft(String time) {
    return '$time left';
  }

  @override
  String get notificationPauseAll => 'Pause all';

  @override
  String get notificationResumeAll => 'Resume all';

  @override
  String get notificationChannelProgress => 'Downloads';

  @override
  String get notificationChannelProgressAbout =>
      'Progress while files download';

  @override
  String get notificationChannelDone => 'Finished';

  @override
  String get notificationChannelDoneAbout => 'When downloads finish';

  @override
  String get settingsGroupDownloads => 'Downloads';

  @override
  String get settingsDownloadFolder => 'Download folder';

  @override
  String get settingsSpeedLimit => 'Speed limit';

  @override
  String settingsLimitEach(String speed) {
    return '$speed on each download';
  }

  @override
  String settingsLimitAll(String speed) {
    return '$speed for all downloads';
  }

  @override
  String get settingsConnections => 'Connections';

  @override
  String settingsConnsValue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count on each network',
      one: '1 on each network',
    );
    return '$_temp0';
  }

  @override
  String get settingsDownloadsAtOnce => 'Downloads at once';

  @override
  String settingsAtOnceValue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count at the same time',
      one: '1 at the same time',
    );
    return '$_temp0';
  }

  @override
  String get settingsNetworks => 'Networks';

  @override
  String get settingsNetworksBoth => 'Wi-Fi and mobile data together';

  @override
  String get settingsGroupApp => 'App';

  @override
  String get settingsNotifications => 'Notifications';

  @override
  String get settingsNotifyAll => 'Progress and when downloads finish';

  @override
  String get settingsNotifyProgressOnly => 'Progress only';

  @override
  String get settingsTheme => 'Theme';

  @override
  String get settingsThemeLight => 'Light';

  @override
  String get settingsThemeBlack => 'Black';

  @override
  String get settingsSpeedHistory => 'Speed history';

  @override
  String get settingsSpeedHistoryValue =>
      'Each download\'s graph, kept on this phone only';

  @override
  String get settingsCopiedLinks => 'Copied links';

  @override
  String get settingsCopiedLinksValue => 'Open Add with a link you copied';

  @override
  String get settingsGroupTools => 'Tools';

  @override
  String get settingsSpeedTest => 'Speed test';

  @override
  String get settingsSpeedTestValue => 'All networks together or one alone';

  @override
  String get settingsYourComputer => 'Your computer';

  @override
  String get settingsYourComputerValue =>
      'Send links to Rustium on your computer';

  @override
  String get settingsGroupVideoSites => 'Video sites';

  @override
  String get settingsAbout => 'About';

  @override
  String get settingsAboutValue => 'Version, rustium.app, what comes next';

  @override
  String get settingsClearHistoryTitle => 'Clear speed history?';

  @override
  String get settingsClearHistoryBody =>
      'Every download\'s graph is deleted from this phone. Your downloads stay.';

  @override
  String get settingsThisPhone => 'This phone';

  @override
  String get settingsVideoUpdating => 'Updating video support';

  @override
  String get settingsVideoUpdate => 'Update video support';

  @override
  String get settingsVideoUpdateValue =>
      'Sites change often. Update when one stops working.';

  @override
  String get settingsVideoUpToDate => 'Up to date';

  @override
  String settingsVideoUpdateFailed(String error) {
    return 'Could not update: $error';
  }

  @override
  String get settingsFolderSavedIn => 'Files are saved in';

  @override
  String get settingsFolderPublicNote =>
      'You find them in the Files app under Downloads, Rustium. Photos and videos also show in your gallery.';

  @override
  String get settingsFolderPrivateNote =>
      'This phone keeps them in the app\'s own folder. Use Send on a finished download to move one elsewhere.';

  @override
  String get settingsNotifyProgress => 'Progress';

  @override
  String get settingsNotifyProgressValue =>
      'Always shown while downloading, so the phone keeps downloads going with the app closed';

  @override
  String get settingsNotifyDone => 'When downloads finish';

  @override
  String get settingsNotifyPhoneSettings => 'Phone notification settings';

  @override
  String get tuningLimitSubtitle =>
      'Keep room for calls and the rest of the phone';

  @override
  String get tuningNoLimitNote => 'Downloads go as fast as your networks allow';

  @override
  String get tuningEachTitle => 'Each download';

  @override
  String get tuningEachNote =>
      'Every download gets the same limit. Change one on its own screen.';

  @override
  String get tuningAllTitle => 'All downloads together';

  @override
  String get tuningAllNote => 'One limit that every download shares';

  @override
  String get tuningLimitEach => 'Limit for each download';

  @override
  String get tuningLimitAll => 'Limit for all downloads';

  @override
  String tuningLimitUnits(String kb, String mb) {
    return '$kb or $mb, the same units as the speeds you see';
  }

  @override
  String get tuningUploadTitle => 'Upload limit for torrents';

  @override
  String get tuningUploadNote =>
      'While a torrent downloads, the phone also sends pieces of it to other people. This caps how fast it sends.';

  @override
  String get tuningConnsSubtitle => 'Pieces fetched at once';

  @override
  String get tuningConnsBody =>
      'A web download is cut into pieces fetched over several connections at once, on every network you use. More can be faster; some servers allow only a few.';

  @override
  String get tuningConnsCardTitle => 'On each network';

  @override
  String tuningConnsNote(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count in all at most. Running downloads use it when they next reconnect.',
      one:
          '1 in all at most. Running downloads use it when they next reconnect.',
    );
    return '$_temp0';
  }

  @override
  String get tuningConnsTypeTitle => 'Connections on each network';

  @override
  String tuningConnsStart(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count is the starting value.',
      one: '1 is the starting value.',
    );
    return '$_temp0';
  }

  @override
  String get tuningAtOnceSubtitle => 'The rest wait their turn';

  @override
  String get tuningAtOnceBody =>
      'Downloads past this number wait in line and start as others finish. Hold a download and choose Force start to skip the line.';

  @override
  String get tuningAtOnceCardTitle => 'Run at the same time';

  @override
  String get tuningAtOnceNote =>
      'Changes straight away. Tap the number to type one.';

  @override
  String get aboutVisit => 'Visit rustium.app';

  @override
  String get aboutVisitTip => 'Opens rustium.app in your browser';

  @override
  String get aboutVersion => 'Version';

  @override
  String get aboutEdition => 'Edition';

  @override
  String get aboutEditionFull => 'Full: web, torrents and video sites';

  @override
  String get aboutEditionPlay => 'Google Play: web and torrents';

  @override
  String get aboutEditionIphone =>
      'iPhone: web downloads, your computer, AirPlay';

  @override
  String get aboutOpenSource => 'Free and open source';

  @override
  String get aboutOpenSourceValue => 'Apache-2.0. Built in Rust.';

  @override
  String get aboutPrivate => 'Private';

  @override
  String get aboutPrivateValue =>
      'Nothing about you is collected or sent anywhere.';

  @override
  String get aboutPeerCountries => 'Peer countries';

  @override
  String get aboutPeerCountriesValue =>
      'IP to Country Lite by DB-IP (db-ip.com), CC BY 4.0';

  @override
  String get aboutLicences => 'Open source licences';

  @override
  String get aboutComingNext => 'Coming next';

  @override
  String get aboutNextBody =>
      'The next app in the family. Follow along at rustium.app.';

  @override
  String get networksSubtitle =>
      'Each download uses every network you leave on';

  @override
  String get networksTotalCaption => 'All networks together right now';

  @override
  String get networksNotConnected => 'Not connected';

  @override
  String get networksStarting => 'Starting';

  @override
  String get networksMobileOff => 'Off, turn it on below';

  @override
  String get networksEthernetHint => 'Plug in a USB-C Ethernet adapter';

  @override
  String get networksMobileWithWifi => 'Mobile data with Wi-Fi';

  @override
  String get networksMobileWithWifiBody =>
      'Keeps mobile data on next to Wi-Fi so both carry your downloads. Uses your data plan.';

  @override
  String get networksNoMobileData => 'This phone has no mobile data.';

  @override
  String get networksStopMobile => 'Stop using mobile data';

  @override
  String get networksUseMobileToo => 'Use mobile data too';

  @override
  String get networksFootnote =>
      'A phone joins one Wi-Fi network at a time, so two Wi-Fi networks cannot share a download. Wi-Fi, mobile data and Ethernet can.';

  @override
  String networksStopUsing(String network) {
    return 'Stop using $network';
  }

  @override
  String networksUse(String network) {
    return 'Use $network';
  }

  @override
  String get speedPickerTypeSpeed => 'Type a speed';

  @override
  String get speedPickerLimitOn => 'Limit on';

  @override
  String get speedPickerHintOn =>
      'Turn the wheels, or tap the number to type your own.';

  @override
  String get speedPickerHintOff => 'Switch the limit on to set a speed.';

  @override
  String wheelNumberRange(String min, String max) {
    return 'A number from $min to $max';
  }

  @override
  String get wheelTypeNumber => 'Type a number';

  @override
  String get shareTitle => 'Share your speed';

  @override
  String get shareSubtitle => 'A picture for your story or feed';

  @override
  String get shareShape => 'Shape';

  @override
  String get shareStory => 'Story';

  @override
  String get shareSquare => 'Square';

  @override
  String get shareResults => 'Results on the card';

  @override
  String get shareEvery => 'Every result';

  @override
  String get shareAllTogether => 'All together';

  @override
  String get shareAllNetworks => 'All networks together';

  @override
  String get shareSpeedTest => 'Speed test';

  @override
  String get shareMaking => 'Making the picture';

  @override
  String get shareButtonTip => 'Share to social media or a chat';

  @override
  String shareFailed(String error) {
    return 'Could not make the picture: $error';
  }

  @override
  String get speedTestTitle => 'Speed test';

  @override
  String get speedTestSubtitle => 'How fast your networks really are';

  @override
  String get speedTestAllTogether => 'All together';

  @override
  String get speedTestChooseHow => 'Choose how to test, then start';

  @override
  String get speedTestTapStart => 'Tap Start to measure';

  @override
  String speedTestResult(String network) {
    return 'Result: $network';
  }

  @override
  String speedTestSpeedForDownloads(String speed) {
    return '$speed for downloads';
  }

  @override
  String speedTestMobileDataUse(int megabytes) {
    String _temp0 = intl.Intl.pluralLogic(
      megabytes,
      locale: localeName,
      other: 'Testing mobile data uses up to $megabytes MB of your plan.',
    );
    return '$_temp0';
  }

  @override
  String get speedTestStop => 'Stop';

  @override
  String get speedTestStopTip => 'Stop the test';

  @override
  String get speedTestStart => 'Start';

  @override
  String get speedTestAgain => 'Test again';

  @override
  String get speedTestStartTip => 'Start the test';

  @override
  String get speedTestShare => 'Share the result';

  @override
  String get speedTestShareTip => 'Share as a picture';

  @override
  String get speedTestFootnote =>
      'Measured against Cloudflare\'s speed test servers. Results depend on the phone, its storage and the time of day.';

  @override
  String get speedTestEveryNetwork => 'Every network';

  @override
  String get speedTestEveryNetworkSub => 'Each alone, then all together';

  @override
  String get speedTestOneNetwork => 'One network';

  @override
  String get speedTestOneNetworkSub => 'Pick which one';

  @override
  String speedTestJump(int percent) {
    return '+$percent% over the fastest alone';
  }

  @override
  String get speedTestForDownloads => 'For downloads';

  @override
  String get speedTestNoInternet =>
      'Could not reach the internet on this network.';

  @override
  String addCouldNotReadVideo(String error) {
    return 'Could not read this video: $error';
  }

  @override
  String get addVideoTitle => 'Video';

  @override
  String get addTitle => 'Add a download';

  @override
  String get addWayLink => 'Link';

  @override
  String get addWayLinkFilesVideos => 'Files and videos';

  @override
  String get addWayLinkAnyFile => 'Any file';

  @override
  String get addWayMagnet => 'Magnet';

  @override
  String get addWayTorrentFile => 'Torrent file';

  @override
  String get addHintTorrent =>
      'A torrent. It downloads from people sharing it.';

  @override
  String get addHintMagnet => 'Paste a link that starts with magnet:';

  @override
  String get addHintWebFile =>
      'A file on the web. It downloads over several connections at once.';

  @override
  String get addReadingVideo => 'Reading the video';

  @override
  String get addHintVideoPage => 'A video page. Pick a quality below.';

  @override
  String get addHintPageNotFile =>
      'This is a page, not a file. It will save the page itself.';

  @override
  String get addHintMovedToMagnet =>
      'That is a magnet link: it moved to Magnet.';

  @override
  String get addHintLinks => 'Links start with https://';

  @override
  String get addPasteLink => 'Paste link';

  @override
  String get addWorking => 'Working';

  @override
  String get addChooseTorrent => 'Choose a .torrent file';

  @override
  String get addChooseTorrentSub =>
      'From Downloads, Files or any app that keeps files';

  @override
  String get addOpenFromOtherApp =>
      'You can also open a .torrent file from another app: Rustium is offered there.';

  @override
  String get addFormatBest => 'Best';

  @override
  String get addFormatBestSub => 'Highest quality';

  @override
  String get addFormatAudio => 'Audio only';

  @override
  String get addFormatAudioSub => 'Sound, no picture';

  @override
  String computerSentTo(String name) {
    return 'Sent to $name';
  }

  @override
  String get computerTitle => 'Your computer';

  @override
  String get computerSubtitle => 'Send links to Rustium on your computer';

  @override
  String get computerForget => 'Forget this computer';

  @override
  String get computerNeedsUpdate =>
      'This needs the next update of Rustium Downloader on your computer. Once it is out, pairing takes a few seconds.';

  @override
  String get computerStep1 =>
      'On your computer, open Rustium Downloader, press Your phone, then Pair a phone.';

  @override
  String get computerStep1Sub =>
      'Mac or Windows, on the same Wi-Fi as this phone.';

  @override
  String get computerStep2 => 'A code appears.';

  @override
  String get computerStep2Sub => 'The code works once, for 10 minutes.';

  @override
  String get computerStep3 =>
      'Point your phone\'s camera at it and tap the link that appears.';

  @override
  String get computerStep3Sub =>
      'Rustium opens here and the two are paired. Nothing goes through the internet.';

  @override
  String get computerPastePairingLink => 'Or paste the pairing link';

  @override
  String get computerPair => 'Pair';

  @override
  String get computerConnecting => 'Connecting';

  @override
  String computerDownloadingCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count downloading',
      one: '1 downloading',
    );
    return '$_temp0';
  }

  @override
  String get computerSendLinkHint => 'Send a link to the computer';

  @override
  String get computerPasteLink => 'Paste link';

  @override
  String get computerSending => 'Sending';

  @override
  String get computerSendTip => 'Send to computer';

  @override
  String get computerOnTheComputer => 'On the computer';

  @override
  String computerSizeOf(String done, String total) {
    return '$done of $total';
  }

  @override
  String computerTimeLeft(String time) {
    return '$time left';
  }

  @override
  String get computerPauseTip => 'Pause on the computer';

  @override
  String get computerResumeTip => 'Resume on the computer';

  @override
  String tvDidNotStart(String error) {
    return 'That TV did not start: $error';
  }

  @override
  String get tvTitle => 'Send to a screen';

  @override
  String get tvLooking => 'Looking for TVs on your Wi-Fi';

  @override
  String get tvFound => 'TVs on your Wi-Fi';

  @override
  String get tvExplainer =>
      'Smart TVs, Fire TV and other screens that play from the network show up here.';

  @override
  String get tvStopTip => 'Stop on this TV';

  @override
  String get tvStop => 'Stop';

  @override
  String tvPlayOn(String name) {
    return 'Play on $name';
  }

  @override
  String get tvPlay => 'Play';

  @override
  String get tvOtherDevice => 'A laptop, tablet or another phone';

  @override
  String get tvScanOrType =>
      'Scan the code with the other device\'s camera, or type the link into its browser. Both must be on this Wi-Fi.';

  @override
  String get tvTypeExactly => 'Type it exactly, starting with http://';

  @override
  String get tvCopyLink => 'Copy link';

  @override
  String get tvLinkCopied => 'Link copied';

  @override
  String get tvSendLink => 'Send link';

  @override
  String get tvSendLinkTip => 'Send the link to another device';

  @override
  String get addLookForVideo => 'Look for a video on this page';

  @override
  String get addLookForVideoTip =>
      'Ask yt-dlp whether this page holds a video it can download';

  @override
  String get addSubtitles => 'Subtitles';

  @override
  String get addSubtitlesOff => 'Off';

  @override
  String get addSubtitlesOffTip => 'No subtitles';

  @override
  String get addSubtitlesAutoTip => 'Made by the site\'s speech recognition';

  @override
  String get addSubtitlesFileTip => 'Put into the video file';

  @override
  String get addFormatMp3Tip => 'Sound only, as an mp3 file';

  @override
  String get addFormatM4aTip => 'Sound only, as an m4a file (no quality lost)';

  @override
  String get settingsJustAsk => 'Just ask';

  @override
  String get settingsJustAskValue => 'Only English commands are supported';

  @override
  String get computerNoAnswer =>
      'The computer did not answer. Is it on the same Wi-Fi, with Rustium Downloader open?';

  @override
  String get computerForgotten =>
      'The computer no longer knows this phone. Pair again.';

  @override
  String get computerNeedsNewer =>
      'Update Rustium Downloader on the computer to use this.';

  @override
  String get computerNotACode => 'This is not a Rustium pairing code.';

  @override
  String get computerPhoneTooOld =>
      'Update Rustium Downloader on this phone to pair with this computer.';

  @override
  String get computerRememberHint =>
      'To keep the pairing after Rustium Downloader closes on the computer, tick Remember this phone there before you scan.';

  @override
  String get streamPickTitle => 'Choose what to stream';

  @override
  String get streamPickNone => 'Nothing picked yet';

  @override
  String streamPicked(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count files picked, played in this order',
      one: '$count file picked, played in this order',
    );
    return '$_temp0';
  }

  @override
  String get streamSelectedVideo => '1 video selected';

  @override
  String get streamSelectedSong => '1 song selected';

  @override
  String get streamSelectedFile => '1 file selected';

  @override
  String streamSelectedPhotos(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count photos selected',
      one: '$count photo selected',
    );
    return '$_temp0';
  }

  @override
  String get streamStartVideo => 'Stream video';

  @override
  String get streamStartSong => 'Stream song';

  @override
  String get streamStartFile => 'Stream file';

  @override
  String streamStartPhotos(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Stream $count photos',
      one: 'Stream $count photo',
    );
    return '$_temp0';
  }

  @override
  String streamStartAll(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Stream $count files',
      one: 'Stream $count file',
    );
    return '$_temp0';
  }

  @override
  String get streamStartTip => 'Start streaming';

  @override
  String get streamCancel => 'Cancel';

  @override
  String get streamCancelTip => 'Leave stream mode';

  @override
  String streamShareFileFailed(String name) {
    return 'Couldn\'t share $name';
  }

  @override
  String streamPhotosTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count photos',
      one: '$count photo',
    );
    return '$_temp0';
  }

  @override
  String streamFilesTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count files',
      one: '$count file',
    );
    return '$_temp0';
  }

  @override
  String get streamStart => 'Stream';

  @override
  String get streamPickHint =>
      'Tap what to play on a TV or another screen, in the order you want it. Tap again to take it out.';
}
