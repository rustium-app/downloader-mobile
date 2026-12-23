// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Hindi (`hi`).
class AppLocalizationsHi extends AppLocalizations {
  AppLocalizationsHi([String locale = 'hi']) : super(locale);

  @override
  String get languageName => 'हिन्दी';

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
  String get unknownSize => 'साइज़ पता नहीं';

  @override
  String durationSeconds(int s) {
    return '$s सेकंड';
  }

  @override
  String durationMinutes(int m) {
    return '$m मिनट';
  }

  @override
  String durationMinutesSeconds(int m, int s) {
    return '$m मि॰ $s से॰';
  }

  @override
  String durationHours(int h) {
    return '$h घं॰';
  }

  @override
  String durationHoursMinutes(int h, int m) {
    return '$h घं॰ $m मि॰';
  }

  @override
  String get agoJustNow => 'अभी';

  @override
  String agoMinutes(int m) {
    return '$m मिनट पहले';
  }

  @override
  String agoHours(int h) {
    return '$h घंटे पहले';
  }

  @override
  String get agoYesterday => 'कल';

  @override
  String agoDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count दिन पहले',
      one: '$count दिन पहले',
    );
    return '$_temp0';
  }

  @override
  String get commonCancel => 'रद्द करें';

  @override
  String get commonBack => 'वापस जाएं';

  @override
  String get commonSet => 'सेट करें';

  @override
  String get commonClear => 'साफ़ करें';

  @override
  String get commonDone => 'हो गया';

  @override
  String get commonSettings => 'सेटिंग';

  @override
  String get commonNoLimit => 'कोई सीमा नहीं';

  @override
  String get commonAuto => 'ऑटो';

  @override
  String get commonOpen => 'खोलें';

  @override
  String get commonSend => 'भेजें';

  @override
  String get commonShare => 'शेयर करें';

  @override
  String get commonRemove => 'हटाएं';

  @override
  String get commonPause => 'रोकें';

  @override
  String get commonResume => 'फिर से शुरू करें';

  @override
  String get commonAdd => 'जोड़ें';

  @override
  String get commonPaste => 'चिपकाएं';

  @override
  String get commonWifi => 'वाई-फ़ाई';

  @override
  String get commonMobileData => 'मोबाइल डेटा';

  @override
  String get commonEthernet => 'ईथरनेट';

  @override
  String get commonDownload => 'डाउनलोड';

  @override
  String get addDownloadButton => 'डाउनलोड करें';

  @override
  String percentValue(int n) {
    return '$n%';
  }

  @override
  String get commonUpload => 'अपलोड';

  @override
  String get commonPing => 'पिंग';

  @override
  String get settingsLanguage => 'भाषा';

  @override
  String get settingsLanguageSystem => 'फ़ोन की भाषा';

  @override
  String get dashToday => 'आज';

  @override
  String dashIn(String time) {
    return '$time में';
  }

  @override
  String get dashLast7Days => 'पिछले 7 दिन';

  @override
  String dashOnDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count दिनों में',
      one: '$count दिन में',
    );
    return '$_temp0';
  }

  @override
  String get dashAverageSpeed => 'औसत स्पीड';

  @override
  String get dashWhileBusy => 'आज, डाउनलोड के दौरान';

  @override
  String get dashPeakSpeed => 'टॉप स्पीड';

  @override
  String get dashFastestToday => 'आज की सबसे तेज़';

  @override
  String get dashTimeLeft => 'बाकी समय';

  @override
  String get dashNone => 'कुछ नहीं';

  @override
  String get dashNothingRunning => 'कुछ नहीं चल रहा';

  @override
  String dashRunning(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count चल रहे',
      one: '$count चल रहा',
    );
    return '$_temp0';
  }

  @override
  String dashWaiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count इंतज़ार में',
      one: '$count इंतज़ार में',
    );
    return '$_temp0';
  }

  @override
  String get dashSavedAtMost => 'ज़्यादा से ज़्यादा बचत';

  @override
  String get dashBySplitting => 'फ़ाइलें टुकड़ों में बांटकर';

  @override
  String get dashConnections => 'कनेक्शन';

  @override
  String dashEach(String speed) {
    return 'हर एक $speed';
  }

  @override
  String get dashNoneOpen => 'कोई खुला नहीं';

  @override
  String get dashTorrentPeers => 'टॉरेंट पीयर';

  @override
  String get dashNoTorrent => 'कोई टॉरेंट नहीं चल रहा';

  @override
  String dashInTorrents(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count टॉरेंट में',
      one: '$count टॉरेंट में',
    );
    return '$_temp0';
  }

  @override
  String get dashUploadedToday => 'आज अपलोड';

  @override
  String get dashToPeers => 'टॉरेंट पीयर को';

  @override
  String get dashShareRatio => 'वापस दिया';

  @override
  String get dashSentPerReceived => 'हर 1 डाउनलोड पर';

  @override
  String get dashBusiestHour => 'सबसे व्यस्त घंटा';

  @override
  String get dashIn24Hours => '24 घंटों में';

  @override
  String get dashAddedToday => 'आज जोड़े गए';

  @override
  String dashInTheList(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'सूची में $count',
      one: 'सूची में $count',
    );
    return '$_temp0';
  }

  @override
  String get dashOverTime => 'समय के साथ डाउनलोड';

  @override
  String dashLastHours(String size) {
    return 'पिछले 24 घंटों में $size';
  }

  @override
  String dashLastDays(String size) {
    return 'पिछले 7 दिनों में $size';
  }

  @override
  String get dashRange24Hours => '24 घंटे';

  @override
  String get dashRange7Days => '7 दिन';

  @override
  String get dashResults => 'नतीजे';

  @override
  String get dashFinished => 'पूरे हुए';

  @override
  String get dashFailedOrStuck => 'नहीं हो सके या अटके';

  @override
  String get dashNothingFinished => 'अभी कुछ पूरा नहीं हुआ';

  @override
  String get dashNothingStuck => 'कुछ भी अटका नहीं है';

  @override
  String get dashSomeStuck => 'कुछ पर ध्यान दें';

  @override
  String get dashDownloadedAndLeft => 'डाउनलोड हुआ और बाकी';

  @override
  String get dashDownloaded => 'डाउनलोड हुआ';

  @override
  String get dashLeftToGo => 'बाकी';

  @override
  String get dashNothingLeft => 'डाउनलोड के लिए कुछ बाकी नहीं';

  @override
  String get dashWaitingForData => 'डेटा का इंतज़ार';

  @override
  String dashAboutLeft(String time) {
    return 'इस स्पीड पर लगभग $time';
  }

  @override
  String get dashAddedEachDay => 'हर दिन जोड़े गए';

  @override
  String get dashNothingAdded => 'पिछले 7 दिनों में कुछ नहीं जोड़ा गया';

  @override
  String get dashKindVideo => 'वीडियो';

  @override
  String get dashKindMusic => 'म्यूज़िक';

  @override
  String get dashKindDocument => 'दस्तावेज़';

  @override
  String get dashKindArchive => 'आर्काइव';

  @override
  String get dashKindProgram => 'प्रोग्राम';

  @override
  String get dashKindImage => 'फ़ोटो';

  @override
  String get dashKindTorrent => 'टॉरेंट';

  @override
  String get dashKindOther => 'अन्य';

  @override
  String get dashWhenYouDownload => 'आप कब डाउनलोड करते हैं';

  @override
  String get dashBrighterHours => 'ज़्यादा चमकीले घंटों में ज़्यादा डेटा आया';

  @override
  String get dashRidgeTitle => 'पिछले 10 मिनट की स्पीड';

  @override
  String get dashRidgeNote => 'जितना ऊंचा, उस स्पीड पर उतना ज़्यादा समय';

  @override
  String get dashRidgeEmpty => 'कुछ डाउनलोड होने पर यहां लहरें बनती हैं';

  @override
  String get dashWhereFrom => 'कहां से आया';

  @override
  String get dashSitesEmpty => 'साइटें यहां दिखेंगी';

  @override
  String get dashByNetwork => 'नेटवर्क के हिसाब से';

  @override
  String get dashNoNetwork => 'कोई नेटवर्क नहीं मिला';

  @override
  String get dashBiggest => 'सबसे बड़े डाउनलोड';

  @override
  String get jobPageGone => 'यह डाउनलोड अब नहीं है';

  @override
  String get jobPageMoreTip => 'और विकल्प';

  @override
  String get jobPageFinished => 'पूरा हुआ';

  @override
  String get jobPageStopped => 'बंद हो गया';

  @override
  String jobPagePausedAt(String percent) {
    return '$percent पर रुका हुआ';
  }

  @override
  String get jobPageWaitingSlot => 'बारी का इंतज़ार';

  @override
  String get jobPageChecking => 'सेव हुए हिस्सों की जांच हो रही है';

  @override
  String get jobPageLookingForPeers => 'बांटने वाले लोग ढूंढ रहा है';

  @override
  String get jobPageConnecting => 'कनेक्ट हो रहा है';

  @override
  String get jobPageDownloading => 'डाउनलोड हो रहा है';

  @override
  String jobPageDoneOfTotal(String done, String total) {
    return '$total में से $done';
  }

  @override
  String get jobPageSmallerGraph => 'छोटा ग्राफ़';

  @override
  String get jobPageBiggerGraph => 'बड़ा ग्राफ़';

  @override
  String get jobPageWholeDownload => 'पूरा डाउनलोड';

  @override
  String get jobPageLastMinute => 'पिछला मिनट';

  @override
  String get jobPageTapForGraph => 'ग्राफ़ के लिए टैप करें';

  @override
  String get jobPageTimeLeft => 'बाकी समय';

  @override
  String get jobPageWorkingItOut => 'हिसाब लगा रहा है';

  @override
  String get jobPageNotRunning => 'नहीं चल रहा';

  @override
  String get jobPageSize => 'साइज़';

  @override
  String get jobPageConnections => 'कनेक्शन';

  @override
  String jobPageConnectionsOpen(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count खुले',
      one: '$count खुला',
    );
    return '$_temp0';
  }

  @override
  String get jobPageNetworks => 'नेटवर्क';

  @override
  String get jobPageNoneYet => 'अभी कोई नहीं';

  @override
  String get jobPageServer => 'सर्वर';

  @override
  String get jobPagePauseResume => 'रोककर फिर शुरू करना';

  @override
  String get jobPageSupported => 'सपोर्ट है';

  @override
  String get jobPageStartsAgain => 'शुरू से दोबारा';

  @override
  String get jobPageLimit => 'सीमा';

  @override
  String jobPageLimitDown(String speed) {
    return 'डाउनलोड $speed';
  }

  @override
  String jobPageLimitUp(String speed) {
    return 'अपलोड $speed';
  }

  @override
  String get jobPageAdded => 'जोड़ा गया';

  @override
  String get jobPagePlay => 'चलाएं';

  @override
  String get jobPageOnTv => 'टीवी पर';

  @override
  String get jobPageSendToTv => 'टीवी या कंप्यूटर पर भेजें';

  @override
  String get jobPageSendTip => 'फ़ाइल किसी ऐप या व्यक्ति को भेजें';

  @override
  String get jobPageTryAgain => 'फिर से कोशिश करें';

  @override
  String get jobPageForceStart => 'अभी शुरू करें';

  @override
  String get jobPageFindPeers => 'पीयर ढूंढें';

  @override
  String get jobPageFindPeersTip => 'फिर से पीयर ढूंढें';

  @override
  String get jobPageSpeedLimitTitle => 'इस डाउनलोड की स्पीड सीमा';

  @override
  String get jobPageDownloadLimit => 'डाउनलोड सीमा';

  @override
  String get jobPageDownloadLimitNote => 'यह डाउनलोड कितनी तेज़ी से आ सकता है';

  @override
  String get jobPageUploadLimit => 'अपलोड सीमा';

  @override
  String get jobPageUploadLimitNote =>
      'डाउनलोड के दौरान फ़ोन इस टॉरेंट के हिस्से दूसरे लोगों को भी भेजता है। यह भेजने की स्पीड की सीमा है।';

  @override
  String get jobPageConnectionsNote =>
      'इस डाउनलोड के लिए, आपके सभी नेटवर्क में बंटे हुए। ऑटो में सेटिंग वाली संख्या इस्तेमाल होती है।';

  @override
  String get jobPageConnectionsWheel => 'इस डाउनलोड के कनेक्शन';

  @override
  String get jobPagePeopleSharing => 'बांटने वाले लोग';

  @override
  String get jobPageConnected => 'जुड़े हुए';

  @override
  String get jobPageHaveItAll => 'पूरी फ़ाइल वाले';

  @override
  String get jobPageKnown => 'ज्ञात';

  @override
  String jobPageCountries(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'देश',
      one: 'देश',
    );
    return '$_temp0';
  }

  @override
  String get jobPageNoOneYet => 'अभी कोई नहीं जुड़ा';

  @override
  String get jobPageGeoNote => 'देश DB-IP से, इसी फ़ोन पर पता किए गए';

  @override
  String jobPageTrackers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ट्रैकर  $count',
      one: 'ट्रैकर  $count',
    );
    return '$_temp0';
  }

  @override
  String get jobMenuSpeedLimit => 'स्पीड सीमा';

  @override
  String get jobMenuPlayOrOpen => 'चलाएं या खोलें';

  @override
  String get jobMenuCopyLink => 'लिंक कॉपी करें';

  @override
  String get jobMenuLinkCopied => 'लिंक कॉपी हो गया';

  @override
  String get jobMenuDetails => 'जानकारी';

  @override
  String get jobMenuRemoveTitle => 'यह डाउनलोड हटाएं?';

  @override
  String get jobMenuRemoveKeepOrDelete =>
      'फ़ाइल फ़ोन पर रखें या उसे भी मिटाएं।';

  @override
  String get jobMenuRemovePartDeleted => 'अब तक डाउनलोड हुआ हिस्सा मिट जाएगा।';

  @override
  String get jobMenuKeepFile => 'फ़ाइल रखें';

  @override
  String get jobMenuDeleteFile => 'फ़ाइल मिटाएं';

  @override
  String get jobRowPaused => 'रुका हुआ';

  @override
  String get jobRowWaiting => 'इंतज़ार में';

  @override
  String get jobRowTorrent => 'टॉरेंट';

  @override
  String get jobRowVideoSite => 'वीडियो साइट';

  @override
  String get jobRowGettingDetails => 'टॉरेंट की जानकारी ले रहा है';

  @override
  String jobRowPeers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count पीयर',
      one: '$count पीयर',
    );
    return '$_temp0';
  }

  @override
  String get jobPartsPhone => 'फ़ोन';

  @override
  String jobPartsFiles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'फ़ाइलें  $count',
      one: 'फ़ाइल  $count',
    );
    return '$_temp0';
  }

  @override
  String get historyStart => 'शुरू';

  @override
  String get historyFastest => 'सबसे तेज़';

  @override
  String historyRan(String time) {
    return '$time चला';
  }

  @override
  String get historyTitle => 'स्पीड का इतिहास';

  @override
  String get historyTapOne => 'ग्राफ़ के लिए किसी पर टैप करें';

  @override
  String historyAtBest(String speed) {
    return 'ज़्यादा से ज़्यादा $speed';
  }

  @override
  String get flowCardReady => 'जब आप चाहें, तैयार';

  @override
  String flowCardWaiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count इंतज़ार में',
      one: '$count इंतज़ार में',
    );
    return '$_temp0';
  }

  @override
  String get flowCardIdle => 'कुछ डाउनलोड नहीं हो रहा';

  @override
  String flowCardDownloading(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count डाउनलोड हो रहे',
      one: '$count डाउनलोड हो रहा',
    );
    return '$_temp0';
  }

  @override
  String flowCardTimeLeft(String time) {
    return '$time बाकी';
  }

  @override
  String flowCardUp(String speed) {
    return 'अपलोड $speed';
  }

  @override
  String get flowCardSpeed => 'स्पीड';

  @override
  String get flowCardLeftToGet => 'बाकी';

  @override
  String flowCardNetworks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'नेटवर्क',
      one: 'नेटवर्क',
    );
    return '$_temp0';
  }

  @override
  String get downloadsFilterAll => 'सभी';

  @override
  String get downloadsFilterActive => 'चालू';

  @override
  String get downloadsFilterDone => 'पूरे';

  @override
  String get downloadsFilterVideos => 'वीडियो';

  @override
  String get downloadsFilterMusic => 'म्यूज़िक';

  @override
  String get downloadsFilterOther => 'अन्य';

  @override
  String get downloadsPasteHint => 'डाउनलोड के लिए लिंक चिपकाएं';

  @override
  String get downloadsPasteLinkTip => 'लिंक चिपकाएं';

  @override
  String get downloadsAddTip => 'डाउनलोड जोड़ें';

  @override
  String downloadsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count डाउनलोड',
      one: '$count डाउनलोड',
    );
    return '$_temp0';
  }

  @override
  String get downloadsPauseAll => 'सभी रोकें';

  @override
  String get downloadsResumeAll => 'सभी फिर से शुरू करें';

  @override
  String get downloadsEmptyTitle => 'अभी यहां कुछ नहीं है';

  @override
  String get downloadsEmptyFilteredTitle => 'इस सूची में कुछ नहीं';

  @override
  String get downloadsEmptyBody =>
      'लिंक चिपकाएं या किसी भी ऐप से शेयर करें। सभी विकल्पों के लिए किसी डाउनलोड को दबाकर रखें।';

  @override
  String get downloadsEmptyFilteredBody => 'इस तरह के डाउनलोड यहां दिखेंगे।';

  @override
  String get dashboardNothingRunning => 'कुछ नहीं चल रहा';

  @override
  String get dashboardRunningNow => 'अभी चल रहे';

  @override
  String get dashboardNotFinished => 'अभी पूरे नहीं हुए';

  @override
  String get dashboardAllDownloads => 'सभी डाउनलोड';

  @override
  String get dashboardEmptyNoDownloads =>
      'लिंक जोड़ें, किसी भी ऐप से शेयर करें या Magnet लिंक खोलें।';

  @override
  String get dashboardAllFinished => 'सभी डाउनलोड पूरे हो गए।';

  @override
  String get dashboardAddTitle => 'डाउनलोड जोड़ें';

  @override
  String get dashboardAddSubtitle => 'लिंक, Magnet लिंक या .torrent फ़ाइल';

  @override
  String get dashboardPasteLinkTip => 'लिंक चिपकाएं';

  @override
  String get dashboardDownloadedToday => 'आज डाउनलोड हुआ';

  @override
  String dashboardFilesFinished(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'फ़ाइलें पूरी हुईं',
      one: 'फ़ाइल पूरी हुई',
    );
    return '$_temp0';
  }

  @override
  String get dashboardFastestLastMinute => 'पिछले मिनट में सबसे तेज़';

  @override
  String get shellTorrentAdded => 'टॉरेंट जोड़ा गया';

  @override
  String get shellTabDashboard => 'डैशबोर्ड';

  @override
  String get shellTabDownloads => 'डाउनलोड';

  @override
  String get shellTabSpeedTest => 'स्पीड टेस्ट';

  @override
  String get widgetsFileTag => 'फ़ाइल';

  @override
  String get chartNow => 'अभी';

  @override
  String get gaugeOneGigabit => '1G';

  @override
  String get storeUnnamedDownload => 'डाउनलोड';

  @override
  String get nativePhoneName => 'फ़ोन';

  @override
  String notificationDownloadingName(String name) {
    return 'डाउनलोड हो रहा है: $name';
  }

  @override
  String notificationDownloadingFiles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count फ़ाइलें डाउनलोड हो रही हैं',
      one: '$count फ़ाइल डाउनलोड हो रही है',
    );
    return '$_temp0';
  }

  @override
  String notificationWaiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count इंतज़ार में',
      one: '$count इंतज़ार में',
    );
    return '$_temp0';
  }

  @override
  String notificationPaused(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count रुके हुए',
      one: '$count रुका हुआ',
    );
    return '$_temp0';
  }

  @override
  String get notificationFinished => 'डाउनलोड पूरे हुए';

  @override
  String get notificationTapToOpen => 'खोलने के लिए टैप करें';

  @override
  String notificationTimeLeft(String time) {
    return '$time बाकी';
  }

  @override
  String get notificationPauseAll => 'सभी रोकें';

  @override
  String get notificationResumeAll => 'सभी फिर से शुरू करें';

  @override
  String get notificationChannelProgress => 'डाउनलोड';

  @override
  String get notificationChannelProgressAbout =>
      'फ़ाइलों के डाउनलोड की प्रोग्रेस';

  @override
  String get notificationChannelDone => 'पूरे हुए';

  @override
  String get notificationChannelDoneAbout => 'डाउनलोड पूरे होने पर';

  @override
  String get settingsGroupDownloads => 'डाउनलोड';

  @override
  String get settingsDownloadFolder => 'डाउनलोड फ़ोल्डर';

  @override
  String get settingsSpeedLimit => 'स्पीड सीमा';

  @override
  String settingsLimitEach(String speed) {
    return 'हर डाउनलोड पर $speed';
  }

  @override
  String settingsLimitAll(String speed) {
    return 'सभी डाउनलोड के लिए कुल $speed';
  }

  @override
  String get settingsConnections => 'कनेक्शन';

  @override
  String settingsConnsValue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'हर नेटवर्क पर $count',
      one: 'हर नेटवर्क पर $count',
    );
    return '$_temp0';
  }

  @override
  String get settingsDownloadsAtOnce => 'एक साथ डाउनलोड';

  @override
  String settingsAtOnceValue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'एक साथ $count',
      one: 'एक साथ $count',
    );
    return '$_temp0';
  }

  @override
  String get settingsNetworks => 'नेटवर्क';

  @override
  String get settingsNetworksBoth => 'वाई-फ़ाई और मोबाइल डेटा साथ में';

  @override
  String get settingsGroupApp => 'ऐप';

  @override
  String get settingsNotifications => 'सूचनाएं';

  @override
  String get settingsNotifyAll => 'प्रोग्रेस और डाउनलोड पूरे होने पर';

  @override
  String get settingsNotifyProgressOnly => 'सिर्फ़ प्रोग्रेस';

  @override
  String get settingsTheme => 'थीम';

  @override
  String get settingsThemeLight => 'हल्की';

  @override
  String get settingsThemeBlack => 'काली';

  @override
  String get settingsSpeedHistory => 'स्पीड का इतिहास';

  @override
  String get settingsSpeedHistoryValue =>
      'हर डाउनलोड का ग्राफ़, सिर्फ़ इसी फ़ोन में';

  @override
  String get settingsCopiedLinks => 'कॉपी किए लिंक';

  @override
  String get settingsCopiedLinksValue =>
      'कॉपी किया लिंक \"डाउनलोड जोड़ें\" में खोलें';

  @override
  String get settingsGroupTools => 'टूल';

  @override
  String get settingsSpeedTest => 'स्पीड टेस्ट';

  @override
  String get settingsSpeedTestValue => 'सभी नेटवर्क एक साथ या कोई एक';

  @override
  String get settingsYourComputer => 'आपका कंप्यूटर';

  @override
  String get settingsYourComputerValue =>
      'अपने कंप्यूटर पर Rustium को लिंक भेजें';

  @override
  String get settingsGroupVideoSites => 'वीडियो साइटें';

  @override
  String get settingsAbout => 'परिचय';

  @override
  String get settingsAboutValue => 'वर्शन, rustium.app, आगे क्या आ रहा है';

  @override
  String get settingsClearHistoryTitle => 'स्पीड का इतिहास साफ़ करें?';

  @override
  String get settingsClearHistoryBody =>
      'हर डाउनलोड का ग्राफ़ इस फ़ोन से मिट जाएगा। आपके डाउनलोड बने रहेंगे।';

  @override
  String get settingsThisPhone => 'यह फ़ोन';

  @override
  String get settingsVideoUpdating => 'वीडियो सपोर्ट अपडेट हो रहा है';

  @override
  String get settingsVideoUpdate => 'वीडियो सपोर्ट अपडेट करें';

  @override
  String get settingsVideoUpdateValue =>
      'साइटें अक्सर बदलती हैं। कोई साइट काम न करे, तो अपडेट करें।';

  @override
  String get settingsVideoUpToDate => 'अप-टू-डेट है';

  @override
  String settingsVideoUpdateFailed(String error) {
    return 'अपडेट नहीं हो सका: $error';
  }

  @override
  String get settingsFolderSavedIn => 'फ़ाइलें यहां सेव होती हैं';

  @override
  String get settingsFolderPublicNote =>
      'ये आपको Files ऐप में डाउनलोड > Rustium में मिलेंगी। फ़ोटो और वीडियो आपकी गैलरी में भी दिखते हैं।';

  @override
  String get settingsFolderPrivateNote =>
      'यह फ़ोन इन्हें ऐप के अपने फ़ोल्डर में रखता है। किसी पूरे हुए डाउनलोड को कहीं और ले जाने के लिए \"भेजें\" इस्तेमाल करें।';

  @override
  String get settingsNotifyProgress => 'प्रोग्रेस';

  @override
  String get settingsNotifyProgressValue =>
      'डाउनलोड के दौरान हमेशा दिखती है, ताकि ऐप बंद होने पर भी फ़ोन डाउनलोड जारी रखे';

  @override
  String get settingsNotifyDone => 'डाउनलोड पूरे होने पर';

  @override
  String get settingsNotifyPhoneSettings => 'फ़ोन की सूचना सेटिंग';

  @override
  String get tuningLimitSubtitle => 'कॉल और फ़ोन के बाकी कामों के लिए जगह रखें';

  @override
  String get tuningNoLimitNote =>
      'डाउनलोड उतनी तेज़ी से चलते हैं, जितना आपके नेटवर्क चलने दें';

  @override
  String get tuningEachTitle => 'हर डाउनलोड';

  @override
  String get tuningEachNote =>
      'हर डाउनलोड को एक जैसी सीमा मिलती है। किसी एक की सीमा उसकी अपनी स्क्रीन पर बदलें।';

  @override
  String get tuningAllTitle => 'सभी डाउनलोड एक साथ';

  @override
  String get tuningAllNote => 'एक ही सीमा, जो सभी डाउनलोड में बंटती है';

  @override
  String get tuningLimitEach => 'हर डाउनलोड की सीमा';

  @override
  String get tuningLimitAll => 'सभी डाउनलोड की सीमा';

  @override
  String tuningLimitUnits(String kb, String mb) {
    return '$kb या $mb, वही यूनिट जिनमें आप स्पीड देखते हैं';
  }

  @override
  String get tuningUploadTitle => 'टॉरेंट के लिए अपलोड सीमा';

  @override
  String get tuningUploadNote =>
      'टॉरेंट डाउनलोड होते समय फ़ोन उसके हिस्से दूसरे लोगों को भी भेजता है। यह भेजने की स्पीड की सीमा है।';

  @override
  String get tuningConnsSubtitle => 'एक साथ आने वाले हिस्से';

  @override
  String get tuningConnsBody =>
      'वेब डाउनलोड को हिस्सों में बांटा जाता है, जो आपके हर नेटवर्क पर कई कनेक्शन से एक साथ आते हैं। ज़्यादा कनेक्शन से स्पीड बढ़ सकती है; कुछ सर्वर कम ही कनेक्शन देते हैं।';

  @override
  String get tuningConnsCardTitle => 'हर नेटवर्क पर';

  @override
  String tuningConnsNote(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'कुल मिलाकर ज़्यादा से ज़्यादा $count। चल रहे डाउनलोड अगली बार दोबारा जुड़ने पर इसे अपनाएंगे।',
      one:
          'कुल मिलाकर ज़्यादा से ज़्यादा $count। चल रहे डाउनलोड अगली बार दोबारा जुड़ने पर इसे अपनाएंगे।',
    );
    return '$_temp0';
  }

  @override
  String get tuningConnsTypeTitle => 'हर नेटवर्क पर कनेक्शन';

  @override
  String tuningConnsStart(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'शुरुआती संख्या $count है।',
      one: 'शुरुआती संख्या $count है।',
    );
    return '$_temp0';
  }

  @override
  String get tuningAtOnceSubtitle => 'बाकी अपनी बारी का इंतज़ार करते हैं';

  @override
  String get tuningAtOnceBody =>
      'इस संख्या से ज़्यादा डाउनलोड लाइन में रुकते हैं और दूसरों के पूरे होने पर शुरू होते हैं। लाइन से आगे निकलने के लिए किसी डाउनलोड को दबाकर रखें और \"अभी शुरू करें\" चुनें।';

  @override
  String get tuningAtOnceCardTitle => 'एक साथ चलें';

  @override
  String get tuningAtOnceNote =>
      'तुरंत लागू होता है। संख्या पर टैप करके खुद लिखें।';

  @override
  String get aboutVisit => 'rustium.app पर जाएं';

  @override
  String get aboutVisitTip => 'आपके ब्राउज़र में rustium.app खोलता है';

  @override
  String get aboutVersion => 'वर्शन';

  @override
  String get aboutEdition => 'एडिशन';

  @override
  String get aboutEditionFull => 'पूरा: वेब, टॉरेंट और वीडियो साइटें';

  @override
  String get aboutEditionPlay => 'Google Play: वेब और टॉरेंट';

  @override
  String get aboutEditionIphone =>
      'iPhone: वेब डाउनलोड, आपका कंप्यूटर, AirPlay';

  @override
  String get aboutOpenSource => 'मुफ़्त और ओपन सोर्स';

  @override
  String get aboutOpenSourceValue => 'Apache-2.0। Rust में बना।';

  @override
  String get aboutPrivate => 'निजी';

  @override
  String get aboutPrivateValue =>
      'आपके बारे में कुछ भी न इकट्ठा किया जाता है, न कहीं भेजा जाता है।';

  @override
  String get aboutPeerCountries => 'पीयर के देश';

  @override
  String get aboutPeerCountriesValue =>
      'DB-IP (db-ip.com) का IP to Country Lite, CC BY 4.0';

  @override
  String get aboutLicences => 'ओपन सोर्स लाइसेंस';

  @override
  String get aboutComingNext => 'आगे आ रहा है';

  @override
  String get aboutNextBody =>
      'इस परिवार का अगला ऐप। rustium.app पर साथ बने रहें।';

  @override
  String get networksSubtitle =>
      'हर डाउनलोड आपके चालू रखे सभी नेटवर्क इस्तेमाल करता है';

  @override
  String get networksTotalCaption => 'अभी सभी नेटवर्क एक साथ';

  @override
  String get networksNotConnected => 'कनेक्ट नहीं है';

  @override
  String get networksStarting => 'चालू हो रहा है';

  @override
  String get networksMobileOff => 'बंद है, नीचे चालू करें';

  @override
  String get networksEthernetHint => 'USB-C ईथरनेट अडैप्टर लगाएं';

  @override
  String get networksMobileWithWifi => 'वाई-फ़ाई के साथ मोबाइल डेटा';

  @override
  String get networksMobileWithWifiBody =>
      'वाई-फ़ाई के साथ मोबाइल डेटा भी चालू रखता है, ताकि दोनों मिलकर डाउनलोड करें। इसमें आपके डेटा प्लान का इस्तेमाल होता है।';

  @override
  String get networksNoMobileData => 'इस फ़ोन में मोबाइल डेटा नहीं है।';

  @override
  String get networksStopMobile => 'मोबाइल डेटा का इस्तेमाल बंद करें';

  @override
  String get networksUseMobileToo => 'मोबाइल डेटा भी इस्तेमाल करें';

  @override
  String get networksFootnote =>
      'फ़ोन एक बार में एक ही वाई-फ़ाई नेटवर्क से जुड़ता है, इसलिए दो वाई-फ़ाई नेटवर्क मिलकर एक डाउनलोड नहीं कर सकते। वाई-फ़ाई, मोबाइल डेटा और ईथरनेट कर सकते हैं।';

  @override
  String networksStopUsing(String network) {
    return '$network का इस्तेमाल बंद करें';
  }

  @override
  String networksUse(String network) {
    return '$network इस्तेमाल करें';
  }

  @override
  String get speedPickerTypeSpeed => 'स्पीड लिखें';

  @override
  String get speedPickerLimitOn => 'सीमा चालू';

  @override
  String get speedPickerHintOn =>
      'पहिए घुमाएं, या संख्या पर टैप करके खुद लिखें।';

  @override
  String get speedPickerHintOff => 'स्पीड सेट करने के लिए सीमा चालू करें।';

  @override
  String wheelNumberRange(String min, String max) {
    return '$min से $max तक की कोई संख्या';
  }

  @override
  String get wheelTypeNumber => 'संख्या लिखें';

  @override
  String get shareTitle => 'अपनी स्पीड शेयर करें';

  @override
  String get shareSubtitle => 'आपकी स्टोरी या फ़ीड के लिए एक तस्वीर';

  @override
  String get shareShape => 'आकार';

  @override
  String get shareStory => 'स्टोरी';

  @override
  String get shareSquare => 'चौकोर';

  @override
  String get shareResults => 'कार्ड पर नतीजे';

  @override
  String get shareEvery => 'सभी नतीजे';

  @override
  String get shareAllTogether => 'सब एक साथ';

  @override
  String get shareAllNetworks => 'सभी नेटवर्क एक साथ';

  @override
  String get shareSpeedTest => 'स्पीड टेस्ट';

  @override
  String get shareMaking => 'तस्वीर बन रही है';

  @override
  String get shareButtonTip => 'सोशल मीडिया या चैट पर शेयर करें';

  @override
  String shareFailed(String error) {
    return 'तस्वीर नहीं बन सकी: $error';
  }

  @override
  String get speedTestTitle => 'स्पीड टेस्ट';

  @override
  String get speedTestSubtitle => 'आपके नेटवर्क असल में कितने तेज़ हैं';

  @override
  String get speedTestAllTogether => 'सब एक साथ';

  @override
  String get speedTestChooseHow => 'टेस्ट का तरीका चुनें, फिर शुरू करें';

  @override
  String get speedTestTapStart => 'मापने के लिए \"शुरू करें\" पर टैप करें';

  @override
  String speedTestResult(String network) {
    return 'नतीजा: $network';
  }

  @override
  String speedTestSpeedForDownloads(String speed) {
    return 'डाउनलोड के लिए $speed';
  }

  @override
  String speedTestMobileDataUse(int megabytes) {
    String _temp0 = intl.Intl.pluralLogic(
      megabytes,
      locale: localeName,
      other:
          'मोबाइल डेटा के टेस्ट में आपके प्लान का $megabytes MB तक खर्च होता है।',
      one:
          'मोबाइल डेटा के टेस्ट में आपके प्लान का $megabytes MB तक खर्च होता है।',
    );
    return '$_temp0';
  }

  @override
  String get speedTestStop => 'बंद करें';

  @override
  String get speedTestStopTip => 'टेस्ट बंद करें';

  @override
  String get speedTestStart => 'शुरू करें';

  @override
  String get speedTestAgain => 'फिर से टेस्ट करें';

  @override
  String get speedTestStartTip => 'टेस्ट शुरू करें';

  @override
  String get speedTestShare => 'नतीजा शेयर करें';

  @override
  String get speedTestShareTip => 'तस्वीर के रूप में शेयर करें';

  @override
  String get speedTestFootnote =>
      'Cloudflare के स्पीड टेस्ट सर्वर से मापा गया। नतीजे फ़ोन, उसकी स्टोरेज और दिन के समय पर निर्भर करते हैं।';

  @override
  String get speedTestEveryNetwork => 'हर नेटवर्क';

  @override
  String get speedTestEveryNetworkSub => 'पहले अलग-अलग, फिर सब एक साथ';

  @override
  String get speedTestOneNetwork => 'एक नेटवर्क';

  @override
  String get speedTestOneNetworkSub => 'कौन-सा, आप चुनें';

  @override
  String speedTestJump(int percent) {
    return 'अकेले सबसे तेज़ नेटवर्क से +$percent%';
  }

  @override
  String get speedTestForDownloads => 'डाउनलोड के लिए';

  @override
  String get speedTestNoInternet =>
      'इस नेटवर्क पर इंटरनेट से कनेक्ट नहीं हो सका।';

  @override
  String addCouldNotReadVideo(String error) {
    return 'इस वीडियो की जानकारी नहीं मिल सकी: $error';
  }

  @override
  String get addVideoTitle => 'वीडियो';

  @override
  String get addTitle => 'डाउनलोड जोड़ें';

  @override
  String get addWayLink => 'लिंक';

  @override
  String get addWayLinkFilesVideos => 'फ़ाइलें और वीडियो';

  @override
  String get addWayLinkAnyFile => 'कोई भी फ़ाइल';

  @override
  String get addWayMagnet => 'Magnet';

  @override
  String get addWayTorrentFile => 'टॉरेंट फ़ाइल';

  @override
  String get addHintTorrent =>
      'यह टॉरेंट है। यह उसे बांटने वाले लोगों से डाउनलोड होता है।';

  @override
  String get addHintMagnet => 'magnet: से शुरू होने वाला लिंक चिपकाएं';

  @override
  String get addHintWebFile =>
      'वेब पर मौजूद फ़ाइल। यह कई कनेक्शन पर एक साथ डाउनलोड होती है।';

  @override
  String get addReadingVideo => 'वीडियो की जानकारी ले रहा है';

  @override
  String get addHintVideoPage => 'वीडियो पेज। नीचे क्वालिटी चुनें।';

  @override
  String get addHintPageNotFile =>
      'यह पेज है, फ़ाइल नहीं। सिर्फ़ पेज सेव होगा।';

  @override
  String get addHintMovedToMagnet =>
      'यह Magnet लिंक है: इसे Magnet में ले जाया गया।';

  @override
  String get addHintLinks => 'लिंक https:// से शुरू होते हैं';

  @override
  String get addPasteLink => 'लिंक चिपकाएं';

  @override
  String get addWorking => 'जारी है';

  @override
  String get addChooseTorrent => '.torrent फ़ाइल चुनें';

  @override
  String get addChooseTorrentSub =>
      'डाउनलोड, Files या फ़ाइलें रखने वाले किसी भी ऐप से';

  @override
  String get addOpenFromOtherApp =>
      'आप किसी दूसरे ऐप से भी .torrent फ़ाइल खोल सकते हैं: वहां Rustium दिखेगा।';

  @override
  String get addFormatBest => 'सबसे अच्छी';

  @override
  String get addFormatBestSub => 'सबसे ऊंची क्वालिटी';

  @override
  String get addFormatAudio => 'सिर्फ़ ऑडियो';

  @override
  String get addFormatAudioSub => 'सिर्फ़ आवाज़, वीडियो नहीं';

  @override
  String computerSentTo(String name) {
    return '$name पर भेजा गया';
  }

  @override
  String get computerTitle => 'आपका कंप्यूटर';

  @override
  String get computerSubtitle => 'अपने कंप्यूटर पर Rustium को लिंक भेजें';

  @override
  String get computerForget => 'इस कंप्यूटर को भूल जाएं';

  @override
  String get computerNeedsUpdate =>
      'इसके लिए आपके कंप्यूटर पर Rustium Downloader का अगला अपडेट चाहिए। उसके आने के बाद पेयर करने में कुछ ही सेकंड लगेंगे।';

  @override
  String get computerStep1 =>
      'अपने कंप्यूटर पर Rustium Downloader खोलें, \"आपका फ़ोन\" दबाएँ, फिर \"फ़ोन पेयर करें\" चुनें।';

  @override
  String get computerStep1Sub =>
      'Mac या Windows, उसी वाई-फ़ाई पर जिस पर यह फ़ोन है।';

  @override
  String get computerStep2 => 'एक कोड दिखेगा।';

  @override
  String get computerStep2Sub => 'कोड एक ही बार, 10 मिनट तक काम करता है।';

  @override
  String get computerStep3 =>
      'फ़ोन का कैमरा उस पर रखें और दिखने वाले लिंक पर टैप करें।';

  @override
  String get computerStep3Sub =>
      'Rustium यहां खुलेगा और दोनों पेयर हो जाएंगे। कुछ भी इंटरनेट से होकर नहीं जाता।';

  @override
  String get computerPastePairingLink => 'या पेयरिंग लिंक चिपकाएं';

  @override
  String get computerPair => 'पेयर करें';

  @override
  String get computerConnecting => 'कनेक्ट हो रहा है';

  @override
  String computerDownloadingCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count डाउनलोड हो रहे',
      one: '$count डाउनलोड हो रहा',
    );
    return '$_temp0';
  }

  @override
  String get computerSendLinkHint => 'कंप्यूटर पर लिंक भेजें';

  @override
  String get computerPasteLink => 'लिंक चिपकाएं';

  @override
  String get computerSending => 'भेजा जा रहा है';

  @override
  String get computerSendTip => 'कंप्यूटर पर भेजें';

  @override
  String get computerOnTheComputer => 'कंप्यूटर पर';

  @override
  String computerSizeOf(String done, String total) {
    return '$total में से $done';
  }

  @override
  String computerTimeLeft(String time) {
    return '$time बाकी';
  }

  @override
  String get computerPauseTip => 'कंप्यूटर पर रोकें';

  @override
  String get computerResumeTip => 'कंप्यूटर पर फिर से शुरू करें';

  @override
  String tvDidNotStart(String error) {
    return 'उस टीवी पर नहीं चला: $error';
  }

  @override
  String get tvTitle => 'स्क्रीन पर भेजें';

  @override
  String get tvLooking => 'आपके वाई-फ़ाई पर टीवी ढूंढ रहा है';

  @override
  String get tvFound => 'आपके वाई-फ़ाई पर टीवी';

  @override
  String get tvExplainer =>
      'स्मार्ट टीवी, Fire TV और नेटवर्क से चलाने वाली दूसरी स्क्रीनें यहां दिखती हैं।';

  @override
  String get tvStopTip => 'इस टीवी पर बंद करें';

  @override
  String get tvStop => 'बंद करें';

  @override
  String tvPlayOn(String name) {
    return '$name पर चलाएं';
  }

  @override
  String get tvPlay => 'चलाएं';

  @override
  String get tvOtherDevice => 'लैपटॉप, टैबलेट या कोई दूसरा फ़ोन';

  @override
  String get tvScanOrType =>
      'दूसरे डिवाइस के कैमरे से कोड स्कैन करें, या उसके ब्राउज़र में लिंक लिखें। दोनों इसी वाई-फ़ाई पर होने चाहिए।';

  @override
  String get tvTypeExactly => 'ठीक ऐसे ही लिखें, http:// से शुरू करके';

  @override
  String get tvCopyLink => 'लिंक कॉपी करें';

  @override
  String get tvLinkCopied => 'लिंक कॉपी हो गया';

  @override
  String get tvSendLink => 'लिंक भेजें';

  @override
  String get tvSendLinkTip => 'लिंक दूसरे डिवाइस पर भेजें';

  @override
  String get addLookForVideo => 'इस पेज पर वीडियो ढूंढें';

  @override
  String get addLookForVideoTip =>
      'yt-dlp से पूछें कि क्या इस पेज पर कोई ऐसा वीडियो है, जिसे वह डाउनलोड कर सके';

  @override
  String get addSubtitles => 'सबटाइटल';

  @override
  String get addSubtitlesOff => 'बंद';

  @override
  String get addSubtitlesOffTip => 'कोई सबटाइटल नहीं';

  @override
  String get addSubtitlesAutoTip => 'साइट ने आवाज़ पहचानकर बनाए';

  @override
  String get addSubtitlesFileTip => 'वीडियो फ़ाइल में जोड़े जाते हैं';

  @override
  String get addFormatMp3Tip => 'सिर्फ़ आवाज़, mp3 फ़ाइल के रूप में';

  @override
  String get addFormatM4aTip =>
      'सिर्फ़ आवाज़, m4a फ़ाइल के रूप में (क्वालिटी में कोई कमी नहीं)';

  @override
  String get settingsJustAsk => 'बस पूछें';

  @override
  String get settingsJustAskValue => 'केवल अंग्रेज़ी कमांड समर्थित हैं';

  @override
  String get computerNoAnswer =>
      'कंप्यूटर ने जवाब नहीं दिया। क्या वह उसी वाई-फ़ाई पर है और Rustium Downloader खुला है?';

  @override
  String get computerForgotten =>
      'कंप्यूटर अब इस फ़ोन को नहीं पहचानता। फिर से पेयर करें।';

  @override
  String get computerNeedsNewer =>
      'इसे इस्तेमाल करने के लिए कंप्यूटर पर Rustium Downloader अपडेट करें।';

  @override
  String get computerNotACode => 'यह Rustium का पेयरिंग कोड नहीं है।';

  @override
  String get computerPhoneTooOld =>
      'इस कंप्यूटर से पेयर करने के लिए इस फ़ोन पर Rustium Downloader अपडेट करें।';

  @override
  String get computerRememberHint =>
      'कंप्यूटर पर Rustium Downloader बंद होने के बाद भी पेयरिंग बनाए रखने के लिए, स्कैन करने से पहले वहाँ \"इस फ़ोन को याद रखें\" पर टिक करें।';

  @override
  String get streamPickTitle => 'चुनें कि क्या स्ट्रीम करना है';

  @override
  String get streamPickNone => 'अभी कुछ नहीं चुना गया';

  @override
  String streamPicked(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count फ़ाइलें चुनी गईं, इसी क्रम में चलेंगी',
      one: '$count फ़ाइल चुनी गई, इसी क्रम में चलेगी',
    );
    return '$_temp0';
  }

  @override
  String get streamSelectedVideo => '1 वीडियो चुना गया';

  @override
  String get streamSelectedSong => '1 गाना चुना गया';

  @override
  String get streamSelectedFile => '1 फ़ाइल चुनी गई';

  @override
  String streamSelectedPhotos(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count फ़ोटो चुनी गईं',
      one: '$count फ़ोटो चुनी गई',
    );
    return '$_temp0';
  }

  @override
  String get streamStartVideo => 'वीडियो स्ट्रीम करें';

  @override
  String get streamStartSong => 'गाना स्ट्रीम करें';

  @override
  String get streamStartFile => 'फ़ाइल स्ट्रीम करें';

  @override
  String streamStartPhotos(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count फ़ोटो स्ट्रीम करें',
      one: '$count फ़ोटो स्ट्रीम करें',
    );
    return '$_temp0';
  }

  @override
  String streamStartAll(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count फ़ाइलें स्ट्रीम करें',
      one: '$count फ़ाइल स्ट्रीम करें',
    );
    return '$_temp0';
  }

  @override
  String get streamStartTip => 'स्ट्रीमिंग शुरू करें';

  @override
  String get streamCancel => 'रद्द करें';

  @override
  String get streamCancelTip => 'स्ट्रीम मोड से बाहर निकलें';

  @override
  String streamShareFileFailed(String name) {
    return '$name को स्ट्रीम नहीं किया जा सका';
  }

  @override
  String streamPhotosTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count फ़ोटो',
      one: '$count फ़ोटो',
    );
    return '$_temp0';
  }

  @override
  String streamFilesTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count फ़ाइलें',
      one: '$count फ़ाइल',
    );
    return '$_temp0';
  }

  @override
  String get streamStart => 'स्ट्रीम करें';

  @override
  String get streamPickHint =>
      'टीवी या किसी और स्क्रीन पर जो चलाना है, उसे अपनी पसंद के क्रम में टैप करें। हटाने के लिए फिर से टैप करें।';
}
