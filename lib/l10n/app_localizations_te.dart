// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Telugu (`te`).
class AppLocalizationsTe extends AppLocalizations {
  AppLocalizationsTe([String locale = 'te']) : super(locale);

  @override
  String get languageName => 'తెలుగు';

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
  String get unknownSize => 'పరిమాణం తెలియదు';

  @override
  String durationSeconds(int s) {
    return '$s సెక.';
  }

  @override
  String durationMinutes(int m) {
    return '$m నిమి.';
  }

  @override
  String durationMinutesSeconds(int m, int s) {
    return '$m నిమి. $s సెక.';
  }

  @override
  String durationHours(int h) {
    return '$h గం.';
  }

  @override
  String durationHoursMinutes(int h, int m) {
    return '$h గం. $m నిమి.';
  }

  @override
  String get agoJustNow => 'ఇప్పుడే';

  @override
  String agoMinutes(int m) {
    return '$m నిమి. క్రితం';
  }

  @override
  String agoHours(int h) {
    return '$h గం. క్రితం';
  }

  @override
  String get agoYesterday => 'నిన్న';

  @override
  String agoDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count రోజుల క్రితం',
      one: '$count రోజు క్రితం',
    );
    return '$_temp0';
  }

  @override
  String get commonCancel => 'రద్దు చేయి';

  @override
  String get commonBack => 'వెనుకకు';

  @override
  String get commonSet => 'సెట్ చేయి';

  @override
  String get commonClear => 'క్లియర్ చేయి';

  @override
  String get commonDone => 'పూర్తయింది';

  @override
  String get commonSettings => 'సెట్టింగ్‌లు';

  @override
  String get commonNoLimit => 'పరిమితి లేదు';

  @override
  String get commonAuto => 'ఆటోమేటిక్';

  @override
  String get commonOpen => 'తెరువు';

  @override
  String get commonSend => 'పంపు';

  @override
  String get commonShare => 'షేర్ చేయి';

  @override
  String get commonRemove => 'తీసివేయి';

  @override
  String get commonPause => 'పాజ్ చేయి';

  @override
  String get commonResume => 'కొనసాగించు';

  @override
  String get commonAdd => 'జోడించు';

  @override
  String get commonPaste => 'అతికించు';

  @override
  String get commonWifi => 'Wi-Fi';

  @override
  String get commonMobileData => 'మొబైల్ డేటా';

  @override
  String get commonEthernet => 'ఈథర్‌నెట్';

  @override
  String get commonDownload => 'డౌన్‌లోడ్';

  @override
  String get addDownloadButton => 'డౌన్‌లోడ్ చేయి';

  @override
  String percentValue(int n) {
    return '$n%';
  }

  @override
  String get commonUpload => 'అప్‌లోడ్';

  @override
  String get commonPing => 'పింగ్';

  @override
  String get settingsLanguage => 'భాష';

  @override
  String get settingsLanguageSystem => 'ఫోన్ భాష';

  @override
  String get dashToday => 'ఈరోజు';

  @override
  String dashIn(String time) {
    return '$time సమయంలో';
  }

  @override
  String get dashLast7Days => 'గత 7 రోజులు';

  @override
  String dashOnDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count రోజుల్లో',
      one: '$count రోజున',
    );
    return '$_temp0';
  }

  @override
  String get dashAverageSpeed => 'సగటు వేగం';

  @override
  String get dashWhileBusy => 'ఈరోజు, డౌన్‌లోడ్ జరిగినప్పుడు';

  @override
  String get dashPeakSpeed => 'గరిష్ఠ వేగం';

  @override
  String get dashFastestToday => 'ఈరోజు అత్యధికం';

  @override
  String get dashTimeLeft => 'మిగిలిన సమయం';

  @override
  String get dashNone => 'ఏదీ లేదు';

  @override
  String get dashNothingRunning => 'ఏదీ రన్ కావడం లేదు';

  @override
  String dashRunning(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count రన్ అవుతున్నాయి',
      one: '$count రన్ అవుతోంది',
    );
    return '$_temp0';
  }

  @override
  String dashWaiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count వేచి ఉన్నాయి',
      one: '$count వేచి ఉంది',
    );
    return '$_temp0';
  }

  @override
  String get dashSavedAtMost => 'గరిష్ఠంగా ఆదా';

  @override
  String get dashBySplitting => 'ఫైల్‌లను విభజించడం వల్ల';

  @override
  String get dashConnections => 'కనెక్షన్‌లు';

  @override
  String dashEach(String speed) {
    return 'ఒక్కొక్కటి $speed';
  }

  @override
  String get dashNoneOpen => 'ఏవీ తెరిచి లేవు';

  @override
  String get dashTorrentPeers => 'టొరెంట్ పీర్‌లు';

  @override
  String get dashNoTorrent => 'టొరెంట్ ఏదీ రన్ కావడం లేదు';

  @override
  String dashInTorrents(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count టొరెంట్‌లలో',
      one: '$count టొరెంట్‌లో',
    );
    return '$_temp0';
  }

  @override
  String get dashUploadedToday => 'ఈరోజు అప్‌లోడ్';

  @override
  String get dashToPeers => 'టొరెంట్ పీర్‌లకు';

  @override
  String get dashShareRatio => 'తిరిగి ఇచ్చింది';

  @override
  String get dashSentPerReceived => 'అందిన ప్రతి 1కి';

  @override
  String get dashBusiestHour => 'రద్దీ గంట';

  @override
  String get dashIn24Hours => 'గత 24 గంటల్లో';

  @override
  String get dashAddedToday => 'ఈరోజు జోడించినవి';

  @override
  String dashInTheList(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'జాబితాలో $count',
      one: 'జాబితాలో $count',
    );
    return '$_temp0';
  }

  @override
  String get dashOverTime => 'సమయం వారీగా డౌన్‌లోడ్';

  @override
  String dashLastHours(String size) {
    return 'గత 24 గంటల్లో $size';
  }

  @override
  String dashLastDays(String size) {
    return 'గత 7 రోజుల్లో $size';
  }

  @override
  String get dashRange24Hours => '24 గంటలు';

  @override
  String get dashRange7Days => '7 రోజులు';

  @override
  String get dashResults => 'ఫలితాలు';

  @override
  String get dashFinished => 'పూర్తయినవి';

  @override
  String get dashFailedOrStuck => 'విఫలమైనవి లేదా ఆగినవి';

  @override
  String get dashNothingFinished => 'ఇంకా ఏదీ పూర్తి కాలేదు';

  @override
  String get dashNothingStuck => 'ఏదీ ఆగిపోలేదు';

  @override
  String get dashSomeStuck => 'కొన్నింటిని చూడండి';

  @override
  String get dashDownloadedAndLeft => 'డౌన్‌లోడ్ అయినది, మిగిలినది';

  @override
  String get dashDownloaded => 'డౌన్‌లోడ్ అయినది';

  @override
  String get dashLeftToGo => 'మిగిలినది';

  @override
  String get dashNothingLeft => 'డౌన్‌లోడ్ చేయడానికి ఏమీ మిగల్లేదు';

  @override
  String get dashWaitingForData => 'డేటా కోసం వేచి ఉంది';

  @override
  String dashAboutLeft(String time) {
    return 'ఈ వేగంతో సుమారు $time';
  }

  @override
  String get dashAddedEachDay => 'రోజువారీగా జోడించినవి';

  @override
  String get dashNothingAdded => 'గత 7 రోజుల్లో ఏదీ జోడించలేదు';

  @override
  String get dashKindVideo => 'వీడియోలు';

  @override
  String get dashKindMusic => 'సంగీతం';

  @override
  String get dashKindDocument => 'డాక్యుమెంట్‌లు';

  @override
  String get dashKindArchive => 'ఆర్కైవ్‌లు';

  @override
  String get dashKindProgram => 'ప్రోగ్రామ్‌లు';

  @override
  String get dashKindImage => 'చిత్రాలు';

  @override
  String get dashKindTorrent => 'టొరెంట్‌లు';

  @override
  String get dashKindOther => 'ఇతరాలు';

  @override
  String get dashWhenYouDownload => 'మీరు డౌన్‌లోడ్ చేసే సమయం';

  @override
  String get dashBrighterHours => 'ప్రకాశవంతమైన గంటల్లో ఎక్కువ డేటా వచ్చింది';

  @override
  String get dashRidgeTitle => 'గత 10 నిమిషాల వేగం';

  @override
  String get dashRidgeNote => 'ఎత్తుగా ఉంటే ఆ వేగంలో ఎక్కువ సమయం';

  @override
  String get dashRidgeEmpty =>
      'ఏదైనా డౌన్‌లోడ్ అవుతున్నప్పుడు శిఖరాలు ఏర్పడతాయి';

  @override
  String get dashWhereFrom => 'ఎక్కడి నుండి వచ్చింది';

  @override
  String get dashSitesEmpty => 'సైట్‌లు ఇక్కడ కనిపిస్తాయి';

  @override
  String get dashByNetwork => 'నెట్‌వర్క్ వారీగా';

  @override
  String get dashNoNetwork => 'నెట్‌వర్క్ ఏదీ కనుగొనబడలేదు';

  @override
  String get dashBiggest => 'అతి పెద్ద డౌన్‌లోడ్‌లు';

  @override
  String get jobPageGone => 'ఈ డౌన్‌లోడ్ తీసివేయబడింది';

  @override
  String get jobPageMoreTip => 'మరిన్ని';

  @override
  String get jobPageFinished => 'పూర్తయింది';

  @override
  String get jobPageStopped => 'ఆగిపోయింది';

  @override
  String jobPagePausedAt(String percent) {
    return '$percent వద్ద పాజ్ అయింది';
  }

  @override
  String get jobPageWaitingSlot => 'ఖాళీ స్లాట్ కోసం వేచి ఉంది';

  @override
  String get jobPageChecking => 'సేవ్ అయిన భాగాలను తనిఖీ చేస్తోంది';

  @override
  String get jobPageLookingForPeers => 'దీన్ని కలిగి ఉన్నవారి కోసం వెతుకుతోంది';

  @override
  String get jobPageConnecting => 'కనెక్ట్ అవుతోంది';

  @override
  String get jobPageDownloading => 'డౌన్‌లోడ్ అవుతోంది';

  @override
  String jobPageDoneOfTotal(String done, String total) {
    return '$totalలో $done';
  }

  @override
  String get jobPageSmallerGraph => 'గ్రాఫ్‌ను చిన్నదిగా చేయి';

  @override
  String get jobPageBiggerGraph => 'గ్రాఫ్‌ను పెద్దదిగా చేయి';

  @override
  String get jobPageWholeDownload => 'మొత్తం డౌన్‌లోడ్';

  @override
  String get jobPageLastMinute => 'గత నిమిషం';

  @override
  String get jobPageTapForGraph => 'గ్రాఫ్ కోసం నొక్కండి';

  @override
  String get jobPageTimeLeft => 'మిగిలిన సమయం';

  @override
  String get jobPageWorkingItOut => 'లెక్కిస్తోంది';

  @override
  String get jobPageNotRunning => 'రన్ కావడం లేదు';

  @override
  String get jobPageSize => 'పరిమాణం';

  @override
  String get jobPageConnections => 'కనెక్షన్‌లు';

  @override
  String jobPageConnectionsOpen(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count తెరిచి ఉన్నాయి',
      one: '$count తెరిచి ఉంది',
    );
    return '$_temp0';
  }

  @override
  String get jobPageNetworks => 'నెట్‌వర్క్‌లు';

  @override
  String get jobPageNoneYet => 'ఇంకా ఏదీ లేదు';

  @override
  String get jobPageServer => 'సర్వర్';

  @override
  String get jobPagePauseResume => 'పాజ్ చేసి కొనసాగించడం';

  @override
  String get jobPageSupported => 'సపోర్ట్ చేస్తుంది';

  @override
  String get jobPageStartsAgain => 'మొదటి నుండి మొదలవుతుంది';

  @override
  String get jobPageLimit => 'పరిమితి';

  @override
  String jobPageLimitDown(String speed) {
    return 'డౌన్‌లోడ్ $speed';
  }

  @override
  String jobPageLimitUp(String speed) {
    return 'అప్‌లోడ్ $speed';
  }

  @override
  String get jobPageAdded => 'జోడించబడింది';

  @override
  String get jobPagePlay => 'ప్లే చేయి';

  @override
  String get jobPageOnTv => 'టీవీలో';

  @override
  String get jobPageSendToTv => 'టీవీకి లేదా కంప్యూటర్‌కు పంపు';

  @override
  String get jobPageSendTip => 'ఫైల్‌ను యాప్‌కు లేదా వ్యక్తికి పంపు';

  @override
  String get jobPageTryAgain => 'మళ్లీ ప్రయత్నించు';

  @override
  String get jobPageForceStart => 'వెంటనే ప్రారంభించు';

  @override
  String get jobPageFindPeers => 'పీర్‌లను వెతుకు';

  @override
  String get jobPageFindPeersTip => 'పీర్‌లను మళ్లీ వెతుకు';

  @override
  String get jobPageSpeedLimitTitle => 'ఈ డౌన్‌లోడ్‌కు వేగ పరిమితి';

  @override
  String get jobPageDownloadLimit => 'డౌన్‌లోడ్ పరిమితి';

  @override
  String get jobPageDownloadLimitNote => 'ఈ డౌన్‌లోడ్ ఎంత వేగంగా రావచ్చు';

  @override
  String get jobPageUploadLimit => 'అప్‌లోడ్ పరిమితి';

  @override
  String get jobPageUploadLimitNote =>
      'డౌన్‌లోడ్ అవుతున్నప్పుడే, ఫోన్ ఈ టొరెంట్ భాగాలను ఇతరులకు కూడా పంపుతుంది. ఇది ఆ పంపే వేగాన్ని పరిమితం చేస్తుంది.';

  @override
  String get jobPageConnectionsNote =>
      'ఈ డౌన్‌లోడ్‌కు మాత్రమే, మీ నెట్‌వర్క్‌ల మధ్య పంచబడుతుంది. ఆటోమేటిక్ అంటే సెట్టింగ్‌లలోని సంఖ్యను వాడుతుంది.';

  @override
  String get jobPageConnectionsWheel => 'ఈ డౌన్‌లోడ్‌కు కనెక్షన్‌లు';

  @override
  String get jobPagePeopleSharing => 'దీన్ని కలిగి ఉన్నవారు';

  @override
  String get jobPageConnected => 'కనెక్ట్ అయినవారు';

  @override
  String get jobPageHaveItAll => 'పూర్తిగా ఉన్నవారు';

  @override
  String get jobPageKnown => 'తెలిసినవారు';

  @override
  String jobPageCountries(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'దేశాలు',
      one: 'దేశం',
    );
    return '$_temp0';
  }

  @override
  String get jobPageNoOneYet => 'ఇంకా ఎవరూ కనెక్ట్ కాలేదు';

  @override
  String get jobPageGeoNote =>
      'దేశాలు DB-IP నుండి, ఈ ఫోన్‌లోనే గుర్తించబడ్డాయి';

  @override
  String jobPageTrackers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ట్రాకర్‌లు  $count',
      one: 'ట్రాకర్‌లు  $count',
    );
    return '$_temp0';
  }

  @override
  String get jobMenuSpeedLimit => 'వేగ పరిమితి';

  @override
  String get jobMenuPlayOrOpen => 'ప్లే చేయి లేదా తెరువు';

  @override
  String get jobMenuCopyLink => 'లింక్‌ను కాపీ చేయి';

  @override
  String get jobMenuLinkCopied => 'లింక్ కాపీ అయింది';

  @override
  String get jobMenuDetails => 'వివరాలు';

  @override
  String get jobMenuRemoveTitle => 'ఈ డౌన్‌లోడ్‌ను తీసివేయాలా?';

  @override
  String get jobMenuRemoveKeepOrDelete =>
      'ఫైల్‌ను ఫోన్‌లో ఉంచవచ్చు, లేదా దాన్ని కూడా తొలగించవచ్చు.';

  @override
  String get jobMenuRemovePartDeleted =>
      'ఇప్పటివరకు డౌన్‌లోడ్ అయిన భాగం తొలగించబడుతుంది.';

  @override
  String get jobMenuKeepFile => 'ఫైల్‌ను ఉంచు';

  @override
  String get jobMenuDeleteFile => 'ఫైల్‌ను తొలగించు';

  @override
  String get jobRowPaused => 'పాజ్ అయింది';

  @override
  String get jobRowWaiting => 'వేచి ఉంది';

  @override
  String get jobRowTorrent => 'టొరెంట్';

  @override
  String get jobRowVideoSite => 'వీడియో సైట్';

  @override
  String get jobRowGettingDetails => 'టొరెంట్ వివరాలను పొందుతోంది';

  @override
  String jobRowPeers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count పీర్‌లు',
      one: '$count పీర్',
    );
    return '$_temp0';
  }

  @override
  String get jobPartsPhone => 'ఫోన్';

  @override
  String jobPartsFiles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ఫైల్‌లు  $count',
      one: 'ఫైల్‌లు  $count',
    );
    return '$_temp0';
  }

  @override
  String get historyStart => 'ప్రారంభం';

  @override
  String get historyFastest => 'అత్యధికం';

  @override
  String historyRan(String time) {
    return '$time రన్ అయింది';
  }

  @override
  String get historyTitle => 'వేగ చరిత్ర';

  @override
  String get historyTapOne => 'గ్రాఫ్ కోసం ఒకదాన్ని నొక్కండి';

  @override
  String historyAtBest(String speed) {
    return 'అత్యధికంగా $speed';
  }

  @override
  String get flowCardReady => 'ప్రారంభించడానికి సిద్ధం';

  @override
  String flowCardWaiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count వేచి ఉన్నాయి',
      one: '$count వేచి ఉంది',
    );
    return '$_temp0';
  }

  @override
  String get flowCardIdle => 'ఏదీ డౌన్‌లోడ్ కావడం లేదు';

  @override
  String flowCardDownloading(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count డౌన్‌లోడ్ అవుతున్నాయి',
      one: '$count డౌన్‌లోడ్ అవుతోంది',
    );
    return '$_temp0';
  }

  @override
  String flowCardTimeLeft(String time) {
    return '$time మిగిలి ఉంది';
  }

  @override
  String flowCardUp(String speed) {
    return 'అప్‌లోడ్ $speed';
  }

  @override
  String get flowCardSpeed => 'వేగం';

  @override
  String get flowCardLeftToGet => 'ఇంకా రావలసింది';

  @override
  String flowCardNetworks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'నెట్‌వర్క్‌లు',
      one: 'నెట్‌వర్క్',
    );
    return '$_temp0';
  }

  @override
  String get downloadsFilterAll => 'అన్నీ';

  @override
  String get downloadsFilterActive => 'యాక్టివ్';

  @override
  String get downloadsFilterDone => 'పూర్తయినవి';

  @override
  String get downloadsFilterVideos => 'వీడియోలు';

  @override
  String get downloadsFilterMusic => 'సంగీతం';

  @override
  String get downloadsFilterOther => 'ఇతరాలు';

  @override
  String get downloadsPasteHint => 'డౌన్‌లోడ్ చేయడానికి లింక్‌ను అతికించండి';

  @override
  String get downloadsPasteLinkTip => 'లింక్‌ను అతికించు';

  @override
  String get downloadsAddTip => 'డౌన్‌లోడ్‌ను జోడించు';

  @override
  String downloadsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count డౌన్‌లోడ్‌లు',
      one: '$count డౌన్‌లోడ్',
    );
    return '$_temp0';
  }

  @override
  String get downloadsPauseAll => 'అన్నీ పాజ్ చేయి';

  @override
  String get downloadsResumeAll => 'అన్నీ కొనసాగించు';

  @override
  String get downloadsEmptyTitle => 'ఇక్కడ ఇంకా ఏమీ లేదు';

  @override
  String get downloadsEmptyFilteredTitle => 'ఈ జాబితాలో ఏమీ లేదు';

  @override
  String get downloadsEmptyBody =>
      'లింక్‌ను అతికించండి లేదా ఏ యాప్ నుండైనా షేర్ చేయండి. అన్ని ఆప్షన్‌ల కోసం డౌన్‌లోడ్‌ను నొక్కి పట్టుకోండి.';

  @override
  String get downloadsEmptyFilteredBody =>
      'ఈ రకం డౌన్‌లోడ్‌లు ఇక్కడ కనిపిస్తాయి.';

  @override
  String get dashboardNothingRunning => 'ఏదీ రన్ కావడం లేదు';

  @override
  String get dashboardRunningNow => 'ఇప్పుడు రన్ అవుతున్నవి';

  @override
  String get dashboardNotFinished => 'ఇంకా పూర్తి కానివి';

  @override
  String get dashboardAllDownloads => 'అన్ని డౌన్‌లోడ్‌లు';

  @override
  String get dashboardEmptyNoDownloads =>
      'లింక్‌ను జోడించండి, ఏ యాప్ నుండైనా షేర్ చేయండి, లేదా Magnet లింక్‌ను తెరవండి.';

  @override
  String get dashboardAllFinished => 'అన్ని డౌన్‌లోడ్‌లు పూర్తయ్యాయి.';

  @override
  String get dashboardAddTitle => 'డౌన్‌లోడ్‌ను జోడించు';

  @override
  String get dashboardAddSubtitle => 'లింక్, Magnet లింక్ లేదా .torrent ఫైల్';

  @override
  String get dashboardPasteLinkTip => 'లింక్‌ను అతికించు';

  @override
  String get dashboardDownloadedToday => 'ఈరోజు డౌన్‌లోడ్ అయినది';

  @override
  String dashboardFilesFinished(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ఫైల్‌లు పూర్తయ్యాయి',
      one: 'ఫైల్ పూర్తయింది',
    );
    return '$_temp0';
  }

  @override
  String get dashboardFastestLastMinute => 'అత్యధికం, గత నిమిషం';

  @override
  String get shellTorrentAdded => 'టొరెంట్ జోడించబడింది';

  @override
  String get shellTabDashboard => 'డాష్‌బోర్డ్';

  @override
  String get shellTabDownloads => 'డౌన్‌లోడ్‌లు';

  @override
  String get shellTabSpeedTest => 'స్పీడ్ టెస్ట్';

  @override
  String get widgetsFileTag => 'ఫైల్';

  @override
  String get chartNow => 'ఇప్పుడు';

  @override
  String get gaugeOneGigabit => '1G';

  @override
  String get storeUnnamedDownload => 'డౌన్‌లోడ్';

  @override
  String get nativePhoneName => 'ఫోన్';

  @override
  String notificationDownloadingName(String name) {
    return '$name డౌన్‌లోడ్ అవుతోంది';
  }

  @override
  String notificationDownloadingFiles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ఫైల్‌లు డౌన్‌లోడ్ అవుతున్నాయి',
      one: '$count ఫైల్ డౌన్‌లోడ్ అవుతోంది',
    );
    return '$_temp0';
  }

  @override
  String notificationWaiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count వేచి ఉన్నాయి',
      one: '$count వేచి ఉంది',
    );
    return '$_temp0';
  }

  @override
  String notificationPaused(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count పాజ్ అయ్యాయి',
      one: '$count పాజ్ అయింది',
    );
    return '$_temp0';
  }

  @override
  String get notificationFinished => 'డౌన్‌లోడ్‌లు పూర్తయ్యాయి';

  @override
  String get notificationTapToOpen => 'తెరవడానికి నొక్కండి';

  @override
  String notificationTimeLeft(String time) {
    return '$time మిగిలి ఉంది';
  }

  @override
  String get notificationPauseAll => 'అన్నీ పాజ్ చేయి';

  @override
  String get notificationResumeAll => 'అన్నీ కొనసాగించు';

  @override
  String get notificationChannelProgress => 'డౌన్‌లోడ్‌లు';

  @override
  String get notificationChannelProgressAbout =>
      'ఫైల్‌లు డౌన్‌లోడ్ అవుతున్నప్పుడు ప్రోగ్రెస్';

  @override
  String get notificationChannelDone => 'పూర్తయినవి';

  @override
  String get notificationChannelDoneAbout => 'డౌన్‌లోడ్‌లు పూర్తయినప్పుడు';

  @override
  String get settingsGroupDownloads => 'డౌన్‌లోడ్‌లు';

  @override
  String get settingsDownloadFolder => 'డౌన్‌లోడ్ ఫోల్డర్';

  @override
  String get settingsSpeedLimit => 'వేగ పరిమితి';

  @override
  String settingsLimitEach(String speed) {
    return 'ప్రతి డౌన్‌లోడ్‌కు $speed';
  }

  @override
  String settingsLimitAll(String speed) {
    return 'అన్ని డౌన్‌లోడ్‌లకు కలిపి $speed';
  }

  @override
  String get settingsConnections => 'కనెక్షన్‌లు';

  @override
  String settingsConnsValue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ప్రతి నెట్‌వర్క్‌లో $count',
      one: 'ప్రతి నెట్‌వర్క్‌లో $count',
    );
    return '$_temp0';
  }

  @override
  String get settingsDownloadsAtOnce => 'ఒకేసారి డౌన్‌లోడ్‌లు';

  @override
  String settingsAtOnceValue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ఒకేసారి $count',
      one: 'ఒకేసారి $count',
    );
    return '$_temp0';
  }

  @override
  String get settingsNetworks => 'నెట్‌వర్క్‌లు';

  @override
  String get settingsNetworksBoth => 'Wi-Fi, మొబైల్ డేటా కలిపి';

  @override
  String get settingsGroupApp => 'యాప్';

  @override
  String get settingsNotifications => 'నోటిఫికేషన్‌లు';

  @override
  String get settingsNotifyAll => 'ప్రోగ్రెస్, డౌన్‌లోడ్‌లు పూర్తయినప్పుడు';

  @override
  String get settingsNotifyProgressOnly => 'ప్రోగ్రెస్ మాత్రమే';

  @override
  String get settingsTheme => 'థీమ్';

  @override
  String get settingsThemeLight => 'లేత';

  @override
  String get settingsThemeBlack => 'నలుపు';

  @override
  String get settingsSpeedHistory => 'వేగ చరిత్ర';

  @override
  String get settingsSpeedHistoryValue =>
      'ప్రతి డౌన్‌లోడ్ గ్రాఫ్, ఈ ఫోన్‌లో మాత్రమే';

  @override
  String get settingsCopiedLinks => 'కాపీ చేసిన లింక్‌లు';

  @override
  String get settingsCopiedLinksValue =>
      'మీరు కాపీ చేసిన లింక్‌తో జోడించు స్క్రీన్‌ను తెరుస్తుంది';

  @override
  String get settingsGroupTools => 'టూల్స్';

  @override
  String get settingsSpeedTest => 'స్పీడ్ టెస్ట్';

  @override
  String get settingsSpeedTestValue => 'అన్ని నెట్‌వర్క్‌లు కలిపి లేదా ఒక్కటే';

  @override
  String get settingsYourComputer => 'మీ కంప్యూటర్';

  @override
  String get settingsYourComputerValue =>
      'మీ కంప్యూటర్‌లోని Rustiumకు లింక్‌లను పంపండి';

  @override
  String get settingsGroupVideoSites => 'వీడియో సైట్‌లు';

  @override
  String get settingsAbout => 'పరిచయం';

  @override
  String get settingsAboutValue => 'వెర్షన్, rustium.app, తర్వాత వచ్చేది';

  @override
  String get settingsClearHistoryTitle => 'వేగ చరిత్రను క్లియర్ చేయాలా?';

  @override
  String get settingsClearHistoryBody =>
      'ప్రతి డౌన్‌లోడ్ గ్రాఫ్ ఈ ఫోన్ నుండి తొలగించబడుతుంది. మీ డౌన్‌లోడ్‌లు అలాగే ఉంటాయి.';

  @override
  String get settingsThisPhone => 'ఈ ఫోన్';

  @override
  String get settingsVideoUpdating => 'వీడియో సపోర్ట్‌ను అప్‌డేట్ చేస్తోంది';

  @override
  String get settingsVideoUpdate => 'వీడియో సపోర్ట్‌ను అప్‌డేట్ చేయి';

  @override
  String get settingsVideoUpdateValue =>
      'సైట్‌లు తరచూ మారుతుంటాయి. ఏదైనా పని చేయనప్పుడు అప్‌డేట్ చేయండి.';

  @override
  String get settingsVideoUpToDate => 'తాజాగా ఉంది';

  @override
  String settingsVideoUpdateFailed(String error) {
    return 'అప్‌డేట్ చేయడం సాధ్యపడలేదు: $error';
  }

  @override
  String get settingsFolderSavedIn => 'ఫైల్‌లు సేవ్ అయ్యే చోటు';

  @override
  String get settingsFolderPublicNote =>
      'Files యాప్‌లో, డౌన్‌లోడ్‌లలోని Rustium ఫోల్డర్‌లో అవి ఉంటాయి. ఫోటోలు, వీడియోలు మీ గ్యాలరీలో కూడా కనిపిస్తాయి.';

  @override
  String get settingsFolderPrivateNote =>
      'ఈ ఫోన్ వాటిని యాప్ సొంత ఫోల్డర్‌లో ఉంచుతుంది. వేరే చోటుకు తరలించాలంటే, పూర్తయిన డౌన్‌లోడ్‌లో పంపు నొక్కండి.';

  @override
  String get settingsNotifyProgress => 'ప్రోగ్రెస్';

  @override
  String get settingsNotifyProgressValue =>
      'డౌన్‌లోడ్ అవుతున్నంత సేపు ఎప్పుడూ కనిపిస్తుంది, కాబట్టి యాప్ మూసినా ఫోన్ డౌన్‌లోడ్‌లను కొనసాగిస్తుంది';

  @override
  String get settingsNotifyDone => 'డౌన్‌లోడ్‌లు పూర్తయినప్పుడు';

  @override
  String get settingsNotifyPhoneSettings => 'ఫోన్ నోటిఫికేషన్ సెట్టింగ్‌లు';

  @override
  String get tuningLimitSubtitle =>
      'కాల్స్‌కు, ఫోన్‌లోని మిగతా పనులకు కొంత చోటు ఉంచండి';

  @override
  String get tuningNoLimitNote =>
      'మీ నెట్‌వర్క్‌లు అనుమతించినంత వేగంగా డౌన్‌లోడ్‌లు జరుగుతాయి';

  @override
  String get tuningEachTitle => 'ప్రతి డౌన్‌లోడ్';

  @override
  String get tuningEachNote =>
      'ప్రతి డౌన్‌లోడ్‌కు ఒకే పరిమితి. ఒక్కదాన్ని మార్చాలంటే దాని స్క్రీన్‌లో మార్చండి.';

  @override
  String get tuningAllTitle => 'అన్ని డౌన్‌లోడ్‌లు కలిపి';

  @override
  String get tuningAllNote => 'అన్ని డౌన్‌లోడ్‌లకు కలిపి ఒకే పరిమితి';

  @override
  String get tuningLimitEach => 'ప్రతి డౌన్‌లోడ్‌కు పరిమితి';

  @override
  String get tuningLimitAll => 'అన్ని డౌన్‌లోడ్‌లకు పరిమితి';

  @override
  String tuningLimitUnits(String kb, String mb) {
    return '$kb లేదా $mb, మీరు చూసే వేగాల యూనిట్‌లే';
  }

  @override
  String get tuningUploadTitle => 'టొరెంట్‌లకు అప్‌లోడ్ పరిమితి';

  @override
  String get tuningUploadNote =>
      'టొరెంట్ డౌన్‌లోడ్ అవుతున్నప్పుడే, ఫోన్ దాని భాగాలను ఇతరులకు కూడా పంపుతుంది. ఇది ఆ పంపే వేగాన్ని పరిమితం చేస్తుంది.';

  @override
  String get tuningConnsSubtitle => 'ఒకేసారి తెచ్చే భాగాలు';

  @override
  String get tuningConnsBody =>
      'వెబ్ డౌన్‌లోడ్‌ను భాగాలుగా విభజించి, మీరు వాడే ప్రతి నెట్‌వర్క్‌లో అనేక కనెక్షన్‌ల ద్వారా ఒకేసారి తెస్తుంది. ఎక్కువ ఉంటే వేగం పెరగవచ్చు; కొన్ని సర్వర్‌లు కొన్నింటినే అనుమతిస్తాయి.';

  @override
  String get tuningConnsCardTitle => 'ప్రతి నెట్‌వర్క్‌లో';

  @override
  String tuningConnsNote(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'మొత్తం గరిష్ఠంగా $count. రన్ అవుతున్న డౌన్‌లోడ్‌లు మళ్లీ కనెక్ట్ అయినప్పుడు దీన్ని వాడతాయి.',
      one:
          'మొత్తం గరిష్ఠంగా $count. రన్ అవుతున్న డౌన్‌లోడ్‌లు మళ్లీ కనెక్ట్ అయినప్పుడు దీన్ని వాడతాయి.',
    );
    return '$_temp0';
  }

  @override
  String get tuningConnsTypeTitle => 'ప్రతి నెట్‌వర్క్‌లో కనెక్షన్‌లు';

  @override
  String tuningConnsStart(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ప్రారంభ విలువ $count.',
      one: 'ప్రారంభ విలువ $count.',
    );
    return '$_temp0';
  }

  @override
  String get tuningAtOnceSubtitle => 'మిగతావి తమ వంతు కోసం వేచి ఉంటాయి';

  @override
  String get tuningAtOnceBody =>
      'ఈ సంఖ్యకు మించిన డౌన్‌లోడ్‌లు వరుసలో వేచి ఉండి, ఇతరాలు పూర్తయ్యాక మొదలవుతాయి. వరుసను దాటాలంటే, డౌన్‌లోడ్‌ను నొక్కి పట్టుకుని వెంటనే ప్రారంభించు ఎంచుకోండి.';

  @override
  String get tuningAtOnceCardTitle => 'ఒకేసారి రన్ అయ్యేవి';

  @override
  String get tuningAtOnceNote =>
      'వెంటనే మారుతుంది. సంఖ్యను టైప్ చేయడానికి దాన్ని నొక్కండి.';

  @override
  String get aboutVisit => 'rustium.app సందర్శించు';

  @override
  String get aboutVisitTip => 'rustium.appను మీ బ్రౌజర్‌లో తెరుస్తుంది';

  @override
  String get aboutVersion => 'వెర్షన్';

  @override
  String get aboutEdition => 'ఎడిషన్';

  @override
  String get aboutEditionFull => 'పూర్తి: వెబ్, టొరెంట్‌లు, వీడియో సైట్‌లు';

  @override
  String get aboutEditionPlay => 'Google Play: వెబ్, టొరెంట్‌లు';

  @override
  String get aboutEditionIphone =>
      'iPhone: వెబ్ డౌన్‌లోడ్‌లు, మీ కంప్యూటర్, AirPlay';

  @override
  String get aboutOpenSource => 'ఉచితం, ఓపెన్ సోర్స్';

  @override
  String get aboutOpenSourceValue => 'Apache-2.0. Rustతో రూపొందించబడింది.';

  @override
  String get aboutPrivate => 'గోప్యత';

  @override
  String get aboutPrivateValue =>
      'మీ గురించి ఏదీ సేకరించబడదు, ఎక్కడికీ పంపబడదు.';

  @override
  String get aboutPeerCountries => 'పీర్‌ల దేశాలు';

  @override
  String get aboutPeerCountriesValue =>
      'DB-IP అందించిన IP to Country Lite (db-ip.com), CC BY 4.0';

  @override
  String get aboutLicences => 'ఓపెన్ సోర్స్ లైసెన్స్‌లు';

  @override
  String get aboutComingNext => 'తర్వాత రానుంది';

  @override
  String get aboutNextBody =>
      'ఈ కుటుంబంలో తర్వాతి యాప్. rustium.appలో అప్‌డేట్‌లు చూడండి.';

  @override
  String get networksSubtitle =>
      'మీరు ఆన్‌లో ఉంచిన ప్రతి నెట్‌వర్క్‌ను ప్రతి డౌన్‌లోడ్ వాడుతుంది';

  @override
  String get networksTotalCaption => 'ఇప్పుడు అన్ని నెట్‌వర్క్‌లు కలిపి';

  @override
  String get networksNotConnected => 'కనెక్ట్ కాలేదు';

  @override
  String get networksStarting => 'ప్రారంభమవుతోంది';

  @override
  String get networksMobileOff => 'ఆఫ్‌లో ఉంది, కింద ఆన్ చేయండి';

  @override
  String get networksEthernetHint => 'USB-C ఈథర్‌నెట్ అడాప్టర్‌ను ప్లగ్ చేయండి';

  @override
  String get networksMobileWithWifi => 'Wi-Fiతో పాటు మొబైల్ డేటా';

  @override
  String get networksMobileWithWifiBody =>
      'Wi-Fiతో పాటు మొబైల్ డేటాను కూడా ఆన్‌లో ఉంచుతుంది, రెండూ మీ డౌన్‌లోడ్‌లను తెస్తాయి. మీ డేటా ప్లాన్‌ను వాడుతుంది.';

  @override
  String get networksNoMobileData => 'ఈ ఫోన్‌లో మొబైల్ డేటా లేదు.';

  @override
  String get networksStopMobile => 'మొబైల్ డేటా వాడకం ఆపు';

  @override
  String get networksUseMobileToo => 'మొబైల్ డేటాను కూడా వాడు';

  @override
  String get networksFootnote =>
      'ఫోన్ ఒకసారి ఒక Wi-Fi నెట్‌వర్క్‌కు మాత్రమే కనెక్ట్ అవుతుంది, కాబట్టి రెండు Wi-Fi నెట్‌వర్క్‌లు కలిసి ఒక డౌన్‌లోడ్‌ను చేయలేవు. Wi-Fi, మొబైల్ డేటా, ఈథర్‌నెట్ కలిసి చేయగలవు.';

  @override
  String networksStopUsing(String network) {
    return '$network వాడకం ఆపు';
  }

  @override
  String networksUse(String network) {
    return '$network వాడు';
  }

  @override
  String get speedPickerTypeSpeed => 'వేగాన్ని టైప్ చేయండి';

  @override
  String get speedPickerLimitOn => 'పరిమితి ఆన్';

  @override
  String get speedPickerHintOn =>
      'చక్రాలను తిప్పండి, లేదా మీ సంఖ్యను టైప్ చేయడానికి సంఖ్యను నొక్కండి.';

  @override
  String get speedPickerHintOff =>
      'వేగాన్ని సెట్ చేయడానికి పరిమితిని ఆన్ చేయండి.';

  @override
  String wheelNumberRange(String min, String max) {
    return '$min నుండి $max వరకు ఒక సంఖ్య';
  }

  @override
  String get wheelTypeNumber => 'సంఖ్యను టైప్ చేయండి';

  @override
  String get shareTitle => 'మీ వేగాన్ని షేర్ చేయండి';

  @override
  String get shareSubtitle => 'మీ స్టోరీ లేదా ఫీడ్ కోసం ఒక చిత్రం';

  @override
  String get shareShape => 'ఆకారం';

  @override
  String get shareStory => 'స్టోరీ';

  @override
  String get shareSquare => 'చతురస్రం';

  @override
  String get shareResults => 'చిత్రంపై ఫలితాలు';

  @override
  String get shareEvery => 'అన్ని ఫలితాలు';

  @override
  String get shareAllTogether => 'అన్నీ కలిపి';

  @override
  String get shareAllNetworks => 'అన్ని నెట్‌వర్క్‌లు కలిపి';

  @override
  String get shareSpeedTest => 'స్పీడ్ టెస్ట్';

  @override
  String get shareMaking => 'చిత్రాన్ని తయారు చేస్తోంది';

  @override
  String get shareButtonTip => 'సోషల్ మీడియాలో లేదా చాట్‌లో షేర్ చేయి';

  @override
  String shareFailed(String error) {
    return 'చిత్రాన్ని తయారు చేయడం సాధ్యపడలేదు: $error';
  }

  @override
  String get speedTestTitle => 'స్పీడ్ టెస్ట్';

  @override
  String get speedTestSubtitle => 'మీ నెట్‌వర్క్‌ల అసలు వేగం';

  @override
  String get speedTestAllTogether => 'అన్నీ కలిపి';

  @override
  String get speedTestChooseHow => 'ఎలా టెస్ట్ చేయాలో ఎంచుకుని, ప్రారంభించండి';

  @override
  String get speedTestTapStart => 'కొలవడానికి ప్రారంభించు నొక్కండి';

  @override
  String speedTestResult(String network) {
    return 'ఫలితం: $network';
  }

  @override
  String speedTestSpeedForDownloads(String speed) {
    return 'డౌన్‌లోడ్‌లకు $speed';
  }

  @override
  String speedTestMobileDataUse(int megabytes) {
    String _temp0 = intl.Intl.pluralLogic(
      megabytes,
      locale: localeName,
      other:
          'మొబైల్ డేటాపై టెస్ట్ చేస్తే మీ ప్లాన్ నుండి $megabytes MB వరకు ఖర్చవుతుంది.',
    );
    return '$_temp0';
  }

  @override
  String get speedTestStop => 'ఆపు';

  @override
  String get speedTestStopTip => 'టెస్ట్‌ను ఆపు';

  @override
  String get speedTestStart => 'ప్రారంభించు';

  @override
  String get speedTestAgain => 'మళ్లీ టెస్ట్ చేయి';

  @override
  String get speedTestStartTip => 'టెస్ట్‌ను ప్రారంభించు';

  @override
  String get speedTestShare => 'ఫలితాన్ని షేర్ చేయి';

  @override
  String get speedTestShareTip => 'చిత్రంగా షేర్ చేయి';

  @override
  String get speedTestFootnote =>
      'Cloudflare స్పీడ్ టెస్ట్ సర్వర్‌లతో కొలవబడింది. ఫలితాలు ఫోన్, దాని స్టోరేజ్, రోజులోని సమయంపై ఆధారపడి ఉంటాయి.';

  @override
  String get speedTestEveryNetwork => 'అన్ని నెట్‌వర్క్‌లు';

  @override
  String get speedTestEveryNetworkSub => 'ఒక్కొక్కటిగా, తర్వాత అన్నీ కలిపి';

  @override
  String get speedTestOneNetwork => 'ఒక నెట్‌వర్క్';

  @override
  String get speedTestOneNetworkSub => 'ఏదో ఎంచుకోండి';

  @override
  String speedTestJump(int percent) {
    return 'వేగవంతమైన ఒక్క నెట్‌వర్క్ కంటే +$percent%';
  }

  @override
  String get speedTestForDownloads => 'డౌన్‌లోడ్‌లకు';

  @override
  String get speedTestNoInternet =>
      'ఈ నెట్‌వర్క్‌లో ఇంటర్నెట్ అందుబాటులో లేదు.';

  @override
  String addCouldNotReadVideo(String error) {
    return 'ఈ వీడియోను చదవడం సాధ్యపడలేదు: $error';
  }

  @override
  String get addVideoTitle => 'వీడియో';

  @override
  String get addTitle => 'డౌన్‌లోడ్‌ను జోడించు';

  @override
  String get addWayLink => 'లింక్';

  @override
  String get addWayLinkFilesVideos => 'ఫైల్‌లు, వీడియోలు';

  @override
  String get addWayLinkAnyFile => 'ఏ ఫైల్ అయినా';

  @override
  String get addWayMagnet => 'Magnet';

  @override
  String get addWayTorrentFile => 'టొరెంట్ ఫైల్';

  @override
  String get addHintTorrent =>
      'ఒక టొరెంట్. దీన్ని కలిగి ఉన్నవారి నుండి డౌన్‌లోడ్ అవుతుంది.';

  @override
  String get addHintMagnet => 'magnet:తో మొదలయ్యే లింక్‌ను అతికించండి';

  @override
  String get addHintWebFile =>
      'వెబ్‌లోని ఒక ఫైల్. ఇది అనేక కనెక్షన్‌ల ద్వారా ఒకేసారి డౌన్‌లోడ్ అవుతుంది.';

  @override
  String get addReadingVideo => 'వీడియోను చదువుతోంది';

  @override
  String get addHintVideoPage => 'ఒక వీడియో పేజీ. కింద క్వాలిటీని ఎంచుకోండి.';

  @override
  String get addHintPageNotFile =>
      'ఇది ఫైల్ కాదు, పేజీ. పేజీనే సేవ్ చేస్తుంది.';

  @override
  String get addHintMovedToMagnet => 'ఇది Magnet లింక్: Magnetకు తరలించబడింది.';

  @override
  String get addHintLinks => 'లింక్‌లు https://తో మొదలవుతాయి';

  @override
  String get addPasteLink => 'లింక్‌ను అతికించు';

  @override
  String get addWorking => 'ప్రాసెస్ చేస్తోంది';

  @override
  String get addChooseTorrent => '.torrent ఫైల్‌ను ఎంచుకోండి';

  @override
  String get addChooseTorrentSub =>
      'డౌన్‌లోడ్‌లు, Files లేదా ఫైల్‌లను ఉంచే ఏ యాప్ నుండైనా';

  @override
  String get addOpenFromOtherApp =>
      'వేరే యాప్ నుండి కూడా .torrent ఫైల్‌ను తెరవవచ్చు: అక్కడ Rustium కనిపిస్తుంది.';

  @override
  String get addFormatBest => 'ఉత్తమం';

  @override
  String get addFormatBestSub => 'అత్యధిక క్వాలిటీ';

  @override
  String get addFormatAudio => 'ఆడియో మాత్రమే';

  @override
  String get addFormatAudioSub => 'శబ్దం మాత్రమే, చిత్రం లేదు';

  @override
  String computerSentTo(String name) {
    return '$nameకు పంపబడింది';
  }

  @override
  String get computerTitle => 'మీ కంప్యూటర్';

  @override
  String get computerSubtitle => 'మీ కంప్యూటర్‌లోని Rustiumకు లింక్‌లను పంపండి';

  @override
  String get computerForget => 'ఈ కంప్యూటర్‌ను విస్మరించు';

  @override
  String get computerNeedsUpdate =>
      'దీనికి మీ కంప్యూటర్‌లో Rustium Downloader తర్వాతి అప్‌డేట్ అవసరం. అది వచ్చాక, జత చేయడానికి కొన్ని సెకన్లే పడుతుంది.';

  @override
  String get computerStep1 =>
      'మీ కంప్యూటర్‌లో Rustium Downloaderను తెరిచి, మీ ఫోన్ నొక్కి, ఆపై ఫోన్‌ను జత చేయి ఎంచుకోండి.';

  @override
  String get computerStep1Sub => 'Mac లేదా Windows, ఈ ఫోన్ ఉన్న అదే Wi-Fiలో.';

  @override
  String get computerStep2 => 'ఒక కోడ్ కనిపిస్తుంది.';

  @override
  String get computerStep2Sub =>
      'ఈ కోడ్ ఒక్కసారి మాత్రమే, 10 నిమిషాల పాటు పనిచేస్తుంది.';

  @override
  String get computerStep3 =>
      'మీ ఫోన్ కెమెరాను దాని వైపు చూపి, కనిపించే లింక్‌ను నొక్కండి.';

  @override
  String get computerStep3Sub =>
      'Rustium ఇక్కడ తెరుచుకుంటుంది, రెండూ జత అవుతాయి. ఏదీ ఇంటర్నెట్ ద్వారా వెళ్లదు.';

  @override
  String get computerPastePairingLink => 'లేదా జత చేసే లింక్‌ను అతికించండి';

  @override
  String get computerPair => 'జత చేయి';

  @override
  String get computerConnecting => 'కనెక్ట్ అవుతోంది';

  @override
  String computerDownloadingCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count డౌన్‌లోడ్ అవుతున్నాయి',
      one: '$count డౌన్‌లోడ్ అవుతోంది',
    );
    return '$_temp0';
  }

  @override
  String get computerSendLinkHint => 'కంప్యూటర్‌కు లింక్ పంపండి';

  @override
  String get computerPasteLink => 'లింక్‌ను అతికించు';

  @override
  String get computerSending => 'పంపుతోంది';

  @override
  String get computerSendTip => 'కంప్యూటర్‌కు పంపు';

  @override
  String get computerOnTheComputer => 'కంప్యూటర్‌లో';

  @override
  String computerSizeOf(String done, String total) {
    return '$totalలో $done';
  }

  @override
  String computerTimeLeft(String time) {
    return '$time మిగిలి ఉంది';
  }

  @override
  String get computerPauseTip => 'కంప్యూటర్‌లో పాజ్ చేయి';

  @override
  String get computerResumeTip => 'కంప్యూటర్‌లో కొనసాగించు';

  @override
  String tvDidNotStart(String error) {
    return 'ఆ టీవీలో ప్లే కాలేదు: $error';
  }

  @override
  String get tvTitle => 'స్క్రీన్‌కు పంపు';

  @override
  String get tvLooking => 'మీ Wi-Fiలో టీవీల కోసం వెతుకుతోంది';

  @override
  String get tvFound => 'మీ Wi-Fiలోని టీవీలు';

  @override
  String get tvExplainer =>
      'స్మార్ట్ టీవీలు, Fire TV, నెట్‌వర్క్ నుండి ప్లే చేసే ఇతర స్క్రీన్‌లు ఇక్కడ కనిపిస్తాయి.';

  @override
  String get tvStopTip => 'ఈ టీవీలో ఆపు';

  @override
  String get tvStop => 'ఆపు';

  @override
  String tvPlayOn(String name) {
    return '$nameలో ప్లే చేయి';
  }

  @override
  String get tvPlay => 'ప్లే చేయి';

  @override
  String get tvOtherDevice => 'ల్యాప్‌టాప్, టాబ్లెట్ లేదా మరో ఫోన్';

  @override
  String get tvScanOrType =>
      'వేరే పరికరం కెమెరాతో కోడ్‌ను స్కాన్ చేయండి, లేదా దాని బ్రౌజర్‌లో లింక్‌ను టైప్ చేయండి. రెండూ ఈ Wi-Fiలోనే ఉండాలి.';

  @override
  String get tvTypeExactly =>
      'http://తో మొదలుపెట్టి, సరిగ్గా అలాగే టైప్ చేయండి';

  @override
  String get tvCopyLink => 'లింక్‌ను కాపీ చేయి';

  @override
  String get tvLinkCopied => 'లింక్ కాపీ అయింది';

  @override
  String get tvSendLink => 'లింక్‌ను పంపు';

  @override
  String get tvSendLinkTip => 'లింక్‌ను మరో పరికరానికి పంపు';

  @override
  String get addLookForVideo => 'ఈ పేజీలో వీడియో కోసం వెతుకు';

  @override
  String get addLookForVideoTip =>
      'ఈ పేజీలో డౌన్‌లోడ్ చేయగల వీడియో ఉందేమో yt-dlpను అడుగు';

  @override
  String get addSubtitles => 'సబ్‌టైటిల్‌లు';

  @override
  String get addSubtitlesOff => 'ఆఫ్';

  @override
  String get addSubtitlesOffTip => 'సబ్‌టైటిల్‌లు వద్దు';

  @override
  String get addSubtitlesAutoTip => 'సైట్ స్పీచ్ రికగ్నిషన్ ద్వారా తయారైనవి';

  @override
  String get addSubtitlesFileTip => 'వీడియో ఫైల్‌లోనే చేర్చబడతాయి';

  @override
  String get addFormatMp3Tip => 'ఆడియో మాత్రమే, mp3 ఫైల్‌గా';

  @override
  String get addFormatM4aTip => 'ఆడియో మాత్రమే, m4a ఫైల్‌గా (క్వాలిటీ తగ్గదు)';

  @override
  String get settingsJustAsk => 'అడగండి';

  @override
  String get settingsJustAskValue => 'ఇంగ్లీష్ ఆదేశాలకు మాత్రమే మద్దతు ఉంది';

  @override
  String get computerNoAnswer =>
      'కంప్యూటర్ స్పందించలేదు. అది అదే Wi-Fiలో ఉందా, Rustium Downloader తెరిచి ఉందా?';

  @override
  String get computerForgotten =>
      'కంప్యూటర్‌కు ఈ ఫోన్ ఇక తెలియదు. మళ్లీ జత చేయండి.';

  @override
  String get computerNeedsNewer =>
      'దీన్ని వాడేందుకు కంప్యూటర్‌లో Rustium Downloaderను అప్‌డేట్ చేయండి.';

  @override
  String get computerNotACode => 'ఇది Rustium జత కోడ్ కాదు.';

  @override
  String get computerPhoneTooOld =>
      'ఈ కంప్యూటర్‌తో జత చేయడానికి ఈ ఫోన్‌లో Rustium Downloaderను అప్‌డేట్ చేయండి.';

  @override
  String get computerRememberHint =>
      'కంప్యూటర్‌లో Rustium Downloader మూసిన తర్వాత కూడా జత ఉండాలంటే, స్కాన్ చేసే ముందు అక్కడ \"ఈ ఫోన్‌ను గుర్తుంచుకో\" టిక్ చేయండి.';

  @override
  String get streamPickTitle => 'ఏం స్ట్రీమ్ చేయాలో ఎంచుకోండి';

  @override
  String get streamPickNone => 'ఇంకా ఏదీ ఎంచుకోలేదు';

  @override
  String streamPicked(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ఫైళ్లు ఎంచుకోబడ్డాయి, ఈ క్రమంలో ప్లే అవుతాయి',
      one: '$count ఫైల్ ఎంచుకోబడింది, ఈ క్రమంలో ప్లే అవుతుంది',
    );
    return '$_temp0';
  }

  @override
  String get streamSelectedVideo => '1 వీడియో ఎంచుకోబడింది';

  @override
  String get streamSelectedSong => '1 పాట ఎంచుకోబడింది';

  @override
  String get streamSelectedFile => '1 ఫైల్ ఎంచుకోబడింది';

  @override
  String streamSelectedPhotos(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ఫోటోలు ఎంచుకోబడ్డాయి',
      one: '$count ఫోటో ఎంచుకోబడింది',
    );
    return '$_temp0';
  }

  @override
  String get streamStartVideo => 'వీడియోను స్ట్రీమ్ చేయి';

  @override
  String get streamStartSong => 'పాటను స్ట్రీమ్ చేయి';

  @override
  String get streamStartFile => 'ఫైల్‌ను స్ట్రీమ్ చేయి';

  @override
  String streamStartPhotos(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ఫోటోలను స్ట్రీమ్ చేయి',
      one: '$count ఫోటోను స్ట్రీమ్ చేయి',
    );
    return '$_temp0';
  }

  @override
  String streamStartAll(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ఫైళ్లను స్ట్రీమ్ చేయి',
      one: '$count ఫైల్‌ను స్ట్రీమ్ చేయి',
    );
    return '$_temp0';
  }

  @override
  String get streamStartTip => 'స్ట్రీమింగ్ ప్రారంభించు';

  @override
  String get streamCancel => 'రద్దు చేయి';

  @override
  String get streamCancelTip => 'స్ట్రీమ్ మోడ్ నుండి బయటకు వెళ్లు';

  @override
  String streamShareFileFailed(String name) {
    return '$name: స్ట్రీమ్ చేయడం సాధ్యపడలేదు';
  }

  @override
  String streamPhotosTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ఫోటోలు',
      one: '$count ఫోటో',
    );
    return '$_temp0';
  }

  @override
  String streamFilesTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ఫైళ్లు',
      one: '$count ఫైల్',
    );
    return '$_temp0';
  }

  @override
  String get streamStart => 'స్ట్రీమ్ చేయి';

  @override
  String get streamPickHint =>
      'టీవీలో లేదా మరో స్క్రీన్‌లో ప్లే చేయాల్సిన వాటిని, మీకు కావలసిన క్రమంలో నొక్కండి. తీసేయడానికి మళ్లీ నొక్కండి.';
}
