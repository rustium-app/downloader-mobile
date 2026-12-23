// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Tamil (`ta`).
class AppLocalizationsTa extends AppLocalizations {
  AppLocalizationsTa([String locale = 'ta']) : super(locale);

  @override
  String get languageName => 'தமிழ்';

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
  String get unknownSize => 'அளவு தெரியவில்லை';

  @override
  String durationSeconds(int s) {
    return '$s வி.';
  }

  @override
  String durationMinutes(int m) {
    return '$m நிமி.';
  }

  @override
  String durationMinutesSeconds(int m, int s) {
    return '$m நிமி. $s வி.';
  }

  @override
  String durationHours(int h) {
    return '$h ம.நே.';
  }

  @override
  String durationHoursMinutes(int h, int m) {
    return '$h ம.நே. $m நிமி.';
  }

  @override
  String get agoJustNow => 'இப்போது';

  @override
  String agoMinutes(int m) {
    return '$m நிமி. முன்பு';
  }

  @override
  String agoHours(int h) {
    return '$h ம.நே. முன்பு';
  }

  @override
  String get agoYesterday => 'நேற்று';

  @override
  String agoDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count நாட்களுக்கு முன்பு',
      one: '$count நாளுக்கு முன்பு',
    );
    return '$_temp0';
  }

  @override
  String get commonCancel => 'ரத்துசெய்';

  @override
  String get commonBack => 'பின்செல்';

  @override
  String get commonSet => 'அமை';

  @override
  String get commonClear => 'அழி';

  @override
  String get commonDone => 'முடிந்தது';

  @override
  String get commonSettings => 'அமைப்புகள்';

  @override
  String get commonNoLimit => 'வரம்பு இல்லை';

  @override
  String get commonAuto => 'தானியங்கு';

  @override
  String get commonOpen => 'திற';

  @override
  String get commonSend => 'அனுப்பு';

  @override
  String get commonShare => 'பகிர்';

  @override
  String get commonRemove => 'அகற்று';

  @override
  String get commonPause => 'இடைநிறுத்து';

  @override
  String get commonResume => 'தொடர்';

  @override
  String get commonAdd => 'சேர்';

  @override
  String get commonPaste => 'ஒட்டு';

  @override
  String get commonWifi => 'வைஃபை';

  @override
  String get commonMobileData => 'மொபைல் டேட்டா';

  @override
  String get commonEthernet => 'ஈதர்நெட்';

  @override
  String get commonDownload => 'பதிவிறக்கம்';

  @override
  String get addDownloadButton => 'பதிவிறக்கு';

  @override
  String percentValue(int n) {
    return '$n%';
  }

  @override
  String get commonUpload => 'பதிவேற்றம்';

  @override
  String get commonPing => 'பிங்';

  @override
  String get settingsLanguage => 'மொழி';

  @override
  String get settingsLanguageSystem => 'ஃபோனின் மொழி';

  @override
  String get dashToday => 'இன்று';

  @override
  String dashIn(String time) {
    return '$time நேரத்தில்';
  }

  @override
  String get dashLast7Days => 'கடந்த 7 நாட்கள்';

  @override
  String dashOnDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count நாட்களில்',
      one: '$count நாளில்',
    );
    return '$_temp0';
  }

  @override
  String get dashAverageSpeed => 'சராசரி வேகம்';

  @override
  String get dashWhileBusy => 'இன்று, இயங்கிய நேரத்தில்';

  @override
  String get dashPeakSpeed => 'உச்ச வேகம்';

  @override
  String get dashFastestToday => 'இன்றைய அதிகபட்சம்';

  @override
  String get dashTimeLeft => 'மீதமுள்ள நேரம்';

  @override
  String get dashNone => 'ஏதுமில்லை';

  @override
  String get dashNothingRunning => 'எதுவும் இயங்கவில்லை';

  @override
  String dashRunning(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count இயங்குகின்றன',
      one: '$count இயங்குகிறது',
    );
    return '$_temp0';
  }

  @override
  String dashWaiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count காத்திருக்கின்றன',
      one: '$count காத்திருக்கிறது',
    );
    return '$_temp0';
  }

  @override
  String get dashSavedAtMost => 'அதிகபட்சம் மிச்சம்';

  @override
  String get dashBySplitting => 'கோப்புகளைப் பிரித்ததால்';

  @override
  String get dashConnections => 'இணைப்புகள்';

  @override
  String dashEach(String speed) {
    return 'தலா $speed';
  }

  @override
  String get dashNoneOpen => 'திறந்தவை இல்லை';

  @override
  String get dashTorrentPeers => 'டொரன்ட் பியர்கள்';

  @override
  String get dashNoTorrent => 'டொரன்ட் எதுவும் இயங்கவில்லை';

  @override
  String dashInTorrents(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count டொரன்ட்களில்',
      one: '$count டொரன்டில்',
    );
    return '$_temp0';
  }

  @override
  String get dashUploadedToday => 'இன்றைய பதிவேற்றம்';

  @override
  String get dashToPeers => 'டொரன்ட் பியர்களுக்கு';

  @override
  String get dashShareRatio => 'கொடுத்தது';

  @override
  String get dashSentPerReceived => 'பெற்ற 1-க்கு';

  @override
  String get dashBusiestHour => 'உச்ச நேரம்';

  @override
  String get dashIn24Hours => 'கடந்த 24 மணிநேரத்தில்';

  @override
  String get dashAddedToday => 'இன்று சேர்த்தவை';

  @override
  String dashInTheList(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'பட்டியலில் $count',
      one: 'பட்டியலில் $count',
    );
    return '$_temp0';
  }

  @override
  String get dashOverTime => 'நேரவாரியாகப் பதிவிறக்கம்';

  @override
  String dashLastHours(String size) {
    return 'கடந்த 24 மணிநேரத்தில் $size';
  }

  @override
  String dashLastDays(String size) {
    return 'கடந்த 7 நாட்களில் $size';
  }

  @override
  String get dashRange24Hours => '24 மணிநேரம்';

  @override
  String get dashRange7Days => '7 நாட்கள்';

  @override
  String get dashResults => 'முடிவுகள்';

  @override
  String get dashFinished => 'முடிந்தவை';

  @override
  String get dashFailedOrStuck => 'தோல்வி அல்லது முடக்கம்';

  @override
  String get dashNothingFinished => 'இன்னும் எதுவும் முடியவில்லை';

  @override
  String get dashNothingStuck => 'எதுவும் முடங்கவில்லை';

  @override
  String get dashSomeStuck => 'சிலவற்றைப் பாருங்கள்';

  @override
  String get dashDownloadedAndLeft => 'பதிவிறக்கியதும் மீதமும்';

  @override
  String get dashDownloaded => 'பதிவிறக்கியது';

  @override
  String get dashLeftToGo => 'மீதமுள்ளது';

  @override
  String get dashNothingLeft => 'பதிவிறக்க எதுவும் மீதமில்லை';

  @override
  String get dashWaitingForData => 'டேட்டாவுக்காகக் காத்திருக்கிறது';

  @override
  String dashAboutLeft(String time) {
    return 'இந்த வேகத்தில் சுமார் $time';
  }

  @override
  String get dashAddedEachDay => 'நாள்தோறும் சேர்த்தவை';

  @override
  String get dashNothingAdded => 'கடந்த 7 நாட்களில் எதுவும் சேர்க்கப்படவில்லை';

  @override
  String get dashKindVideo => 'வீடியோக்கள்';

  @override
  String get dashKindMusic => 'இசை';

  @override
  String get dashKindDocument => 'ஆவணங்கள்';

  @override
  String get dashKindArchive => 'காப்பகங்கள்';

  @override
  String get dashKindProgram => 'நிரல்கள்';

  @override
  String get dashKindImage => 'படங்கள்';

  @override
  String get dashKindTorrent => 'டொரன்ட்கள்';

  @override
  String get dashKindOther => 'மற்றவை';

  @override
  String get dashWhenYouDownload => 'நீங்கள் பதிவிறக்கும் நேரம்';

  @override
  String get dashBrighterHours => 'பிரகாசமான மணிநேரங்களில் அதிக டேட்டா வந்தது';

  @override
  String get dashRidgeTitle => 'கடந்த 10 நிமிடங்களின் வேகம்';

  @override
  String get dashRidgeNote => 'உயரமாக இருந்தால், அந்த வேகத்தில் அதிக நேரம்';

  @override
  String get dashRidgeEmpty => 'ஏதேனும் பதிவிறக்கும்போது முகடுகள் உருவாகும்';

  @override
  String get dashWhereFrom => 'எங்கிருந்து வந்தது';

  @override
  String get dashSitesEmpty => 'தளங்கள் இங்கே தோன்றும்';

  @override
  String get dashByNetwork => 'நெட்வொர்க் வாரியாக';

  @override
  String get dashNoNetwork => 'நெட்வொர்க் எதுவும் இல்லை';

  @override
  String get dashBiggest => 'மிகப் பெரிய பதிவிறக்கங்கள்';

  @override
  String get jobPageGone => 'இந்தப் பதிவிறக்கம் அகற்றப்பட்டது';

  @override
  String get jobPageMoreTip => 'மேலும்';

  @override
  String get jobPageFinished => 'முடிந்தது';

  @override
  String get jobPageStopped => 'நின்றுவிட்டது';

  @override
  String jobPagePausedAt(String percent) {
    return '$percent-இல் இடைநிறுத்தப்பட்டது';
  }

  @override
  String get jobPageWaitingSlot => 'இடம் கிடைக்கக் காத்திருக்கிறது';

  @override
  String get jobPageChecking => 'சேமித்த பகுதிகளைச் சரிபார்க்கிறது';

  @override
  String get jobPageLookingForPeers => 'இதை வைத்திருப்பவர்களைத் தேடுகிறது';

  @override
  String get jobPageConnecting => 'இணைக்கிறது';

  @override
  String get jobPageDownloading => 'பதிவிறக்குகிறது';

  @override
  String jobPageDoneOfTotal(String done, String total) {
    return '$total இல் $done';
  }

  @override
  String get jobPageSmallerGraph => 'வரைபடத்தைச் சிறிதாக்கு';

  @override
  String get jobPageBiggerGraph => 'வரைபடத்தைப் பெரிதாக்கு';

  @override
  String get jobPageWholeDownload => 'முழுப் பதிவிறக்கம்';

  @override
  String get jobPageLastMinute => 'கடைசி நிமிடம்';

  @override
  String get jobPageTapForGraph => 'வரைபடம் காணத் தட்டுங்கள்';

  @override
  String get jobPageTimeLeft => 'மீதமுள்ள நேரம்';

  @override
  String get jobPageWorkingItOut => 'கணக்கிடுகிறது';

  @override
  String get jobPageNotRunning => 'இயங்கவில்லை';

  @override
  String get jobPageSize => 'அளவு';

  @override
  String get jobPageConnections => 'இணைப்புகள்';

  @override
  String jobPageConnectionsOpen(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count திறந்துள்ளன',
      one: '$count திறந்துள்ளது',
    );
    return '$_temp0';
  }

  @override
  String get jobPageNetworks => 'நெட்வொர்க்குகள்';

  @override
  String get jobPageNoneYet => 'இன்னும் இல்லை';

  @override
  String get jobPageServer => 'சர்வர்';

  @override
  String get jobPagePauseResume => 'இடைநிறுத்தித் தொடர்தல்';

  @override
  String get jobPageSupported => 'ஆதரிக்கப்படுகிறது';

  @override
  String get jobPageStartsAgain => 'முதலிலிருந்து தொடங்கும்';

  @override
  String get jobPageLimit => 'வரம்பு';

  @override
  String jobPageLimitDown(String speed) {
    return 'பதிவிறக்கம் $speed';
  }

  @override
  String jobPageLimitUp(String speed) {
    return 'பதிவேற்றம் $speed';
  }

  @override
  String get jobPageAdded => 'சேர்க்கப்பட்டது';

  @override
  String get jobPagePlay => 'இயக்கு';

  @override
  String get jobPageOnTv => 'டிவியில்';

  @override
  String get jobPageSendToTv => 'டிவி அல்லது கணினிக்கு அனுப்பு';

  @override
  String get jobPageSendTip => 'கோப்பை ஆப்ஸுக்கோ ஒருவருக்கோ அனுப்பு';

  @override
  String get jobPageTryAgain => 'மீண்டும் முயல்';

  @override
  String get jobPageForceStart => 'உடனே தொடங்கு';

  @override
  String get jobPageFindPeers => 'பியர்களைத் தேடு';

  @override
  String get jobPageFindPeersTip => 'பியர்களை மீண்டும் தேடு';

  @override
  String get jobPageSpeedLimitTitle => 'இந்தப் பதிவிறக்கத்திற்கான வேக வரம்பு';

  @override
  String get jobPageDownloadLimit => 'பதிவிறக்க வரம்பு';

  @override
  String get jobPageDownloadLimitNote =>
      'இந்தப் பதிவிறக்கம் எவ்வளவு வேகமாக வரலாம்';

  @override
  String get jobPageUploadLimit => 'பதிவேற்ற வரம்பு';

  @override
  String get jobPageUploadLimitNote =>
      'பதிவிறக்கும்போதே, இந்த டொரன்டின் பகுதிகளை ஃபோன் மற்றவர்களுக்கும் அனுப்பும். அனுப்பும் வேகத்தை இது கட்டுப்படுத்தும்.';

  @override
  String get jobPageConnectionsNote =>
      'இந்தப் பதிவிறக்கத்திற்கு மட்டும், உங்கள் நெட்வொர்க்குகளுக்கு இடையே பிரிக்கப்படும். தானியங்கு என்றால் அமைப்புகளில் உள்ள எண் பயன்படும்.';

  @override
  String get jobPageConnectionsWheel => 'இந்தப் பதிவிறக்கத்திற்கான இணைப்புகள்';

  @override
  String get jobPagePeopleSharing => 'இதை வைத்திருப்பவர்கள்';

  @override
  String get jobPageConnected => 'இணைந்தவர்கள்';

  @override
  String get jobPageHaveItAll => 'முழுதும் உள்ளவர்கள்';

  @override
  String get jobPageKnown => 'அறியப்பட்டவர்கள்';

  @override
  String jobPageCountries(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'நாடுகள்',
      one: 'நாடு',
    );
    return '$_temp0';
  }

  @override
  String get jobPageNoOneYet => 'இன்னும் யாரும் இணையவில்லை';

  @override
  String get jobPageGeoNote =>
      'நாடுகள் DB-IP தரவிலிருந்து, இந்த ஃபோனிலேயே கண்டறியப்பட்டவை';

  @override
  String jobPageTrackers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'டிராக்கர்கள்  $count',
      one: 'டிராக்கர்கள்  $count',
    );
    return '$_temp0';
  }

  @override
  String get jobMenuSpeedLimit => 'வேக வரம்பு';

  @override
  String get jobMenuPlayOrOpen => 'இயக்கு அல்லது திற';

  @override
  String get jobMenuCopyLink => 'லிங்கை நகலெடு';

  @override
  String get jobMenuLinkCopied => 'லிங்க் நகலெடுக்கப்பட்டது';

  @override
  String get jobMenuDetails => 'விவரங்கள்';

  @override
  String get jobMenuRemoveTitle => 'இந்தப் பதிவிறக்கத்தை அகற்றவா?';

  @override
  String get jobMenuRemoveKeepOrDelete =>
      'கோப்பை ஃபோனிலேயே வைத்திருக்கலாம், அல்லது அதையும் நீக்கலாம்.';

  @override
  String get jobMenuRemovePartDeleted =>
      'இதுவரை பதிவிறக்கிய பகுதி நீக்கப்படும்.';

  @override
  String get jobMenuKeepFile => 'கோப்பை வைத்திரு';

  @override
  String get jobMenuDeleteFile => 'கோப்பை நீக்கு';

  @override
  String get jobRowPaused => 'இடைநிறுத்தப்பட்டது';

  @override
  String get jobRowWaiting => 'காத்திருக்கிறது';

  @override
  String get jobRowTorrent => 'டொரன்ட்';

  @override
  String get jobRowVideoSite => 'வீடியோ தளம்';

  @override
  String get jobRowGettingDetails => 'டொரன்ட் விவரங்களைப் பெறுகிறது';

  @override
  String jobRowPeers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count பியர்கள்',
      one: '$count பியர்',
    );
    return '$_temp0';
  }

  @override
  String get jobPartsPhone => 'ஃபோன்';

  @override
  String jobPartsFiles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'கோப்புகள்  $count',
      one: 'கோப்புகள்  $count',
    );
    return '$_temp0';
  }

  @override
  String get historyStart => 'தொடக்கம்';

  @override
  String get historyFastest => 'அதிகபட்சம்';

  @override
  String historyRan(String time) {
    return '$time இயங்கியது';
  }

  @override
  String get historyTitle => 'வேக வரலாறு';

  @override
  String get historyTapOne => 'வரைபடம் காண ஒன்றைத் தட்டுங்கள்';

  @override
  String historyAtBest(String speed) {
    return 'அதிகபட்சம் $speed';
  }

  @override
  String get flowCardReady => 'தொடங்கத் தயார்';

  @override
  String flowCardWaiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count காத்திருக்கின்றன',
      one: '$count காத்திருக்கிறது',
    );
    return '$_temp0';
  }

  @override
  String get flowCardIdle => 'எதுவும் பதிவிறக்கப்படவில்லை';

  @override
  String flowCardDownloading(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count பதிவிறக்குகின்றன',
      one: '$count பதிவிறக்குகிறது',
    );
    return '$_temp0';
  }

  @override
  String flowCardTimeLeft(String time) {
    return '$time மீதம்';
  }

  @override
  String flowCardUp(String speed) {
    return 'பதிவேற்றம் $speed';
  }

  @override
  String get flowCardSpeed => 'வேகம்';

  @override
  String get flowCardLeftToGet => 'பெற வேண்டியது';

  @override
  String flowCardNetworks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'நெட்வொர்க்குகள்',
      one: 'நெட்வொர்க்',
    );
    return '$_temp0';
  }

  @override
  String get downloadsFilterAll => 'அனைத்தும்';

  @override
  String get downloadsFilterActive => 'செயலில்';

  @override
  String get downloadsFilterDone => 'முடிந்தவை';

  @override
  String get downloadsFilterVideos => 'வீடியோக்கள்';

  @override
  String get downloadsFilterMusic => 'இசை';

  @override
  String get downloadsFilterOther => 'மற்றவை';

  @override
  String get downloadsPasteHint => 'பதிவிறக்க ஒரு லிங்கை ஒட்டுங்கள்';

  @override
  String get downloadsPasteLinkTip => 'லிங்கை ஒட்டு';

  @override
  String get downloadsAddTip => 'பதிவிறக்கத்தைச் சேர்';

  @override
  String downloadsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count பதிவிறக்கங்கள்',
      one: '$count பதிவிறக்கம்',
    );
    return '$_temp0';
  }

  @override
  String get downloadsPauseAll => 'அனைத்தையும் இடைநிறுத்து';

  @override
  String get downloadsResumeAll => 'அனைத்தையும் தொடர்';

  @override
  String get downloadsEmptyTitle => 'இங்கே இன்னும் எதுவும் இல்லை';

  @override
  String get downloadsEmptyFilteredTitle => 'இந்தப் பட்டியலில் எதுவும் இல்லை';

  @override
  String get downloadsEmptyBody =>
      'ஒரு லிங்கை ஒட்டுங்கள் அல்லது எந்த ஆப்ஸிலிருந்தும் பகிருங்கள். எல்லா விருப்பங்களுக்கும் பதிவிறக்கத்தை அழுத்திப் பிடியுங்கள்.';

  @override
  String get downloadsEmptyFilteredBody =>
      'இந்த வகைப் பதிவிறக்கங்கள் இங்கே தோன்றும்.';

  @override
  String get dashboardNothingRunning => 'எதுவும் இயங்கவில்லை';

  @override
  String get dashboardRunningNow => 'இப்போது இயங்குபவை';

  @override
  String get dashboardNotFinished => 'இன்னும் முடியாதவை';

  @override
  String get dashboardAllDownloads => 'எல்லாப் பதிவிறக்கங்களும்';

  @override
  String get dashboardEmptyNoDownloads =>
      'ஒரு லிங்கைச் சேருங்கள், எந்த ஆப்ஸிலிருந்தும் பகிருங்கள், அல்லது ஒரு Magnet லிங்கைத் திறங்கள்.';

  @override
  String get dashboardAllFinished => 'எல்லாப் பதிவிறக்கங்களும் முடிந்தன.';

  @override
  String get dashboardAddTitle => 'பதிவிறக்கத்தைச் சேர்';

  @override
  String get dashboardAddSubtitle =>
      'ஒரு லிங்க், Magnet லிங்க் அல்லது .torrent கோப்பு';

  @override
  String get dashboardPasteLinkTip => 'லிங்கை ஒட்டு';

  @override
  String get dashboardDownloadedToday => 'இன்று பதிவிறக்கியது';

  @override
  String dashboardFilesFinished(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'கோப்புகள் முடிந்தன',
      one: 'கோப்பு முடிந்தது',
    );
    return '$_temp0';
  }

  @override
  String get dashboardFastestLastMinute => 'அதிகபட்சம், கடைசி நிமிடம்';

  @override
  String get shellTorrentAdded => 'டொரன்ட் சேர்க்கப்பட்டது';

  @override
  String get shellTabDashboard => 'டாஷ்போர்டு';

  @override
  String get shellTabDownloads => 'பதிவிறக்கங்கள்';

  @override
  String get shellTabSpeedTest => 'வேகச் சோதனை';

  @override
  String get widgetsFileTag => 'கோப்பு';

  @override
  String get chartNow => 'இப்போது';

  @override
  String get gaugeOneGigabit => '1G';

  @override
  String get storeUnnamedDownload => 'பதிவிறக்கம்';

  @override
  String get nativePhoneName => 'ஃபோன்';

  @override
  String notificationDownloadingName(String name) {
    return '$name பதிவிறக்கப்படுகிறது';
  }

  @override
  String notificationDownloadingFiles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count கோப்புகள் பதிவிறக்கப்படுகின்றன',
      one: '$count கோப்பு பதிவிறக்கப்படுகிறது',
    );
    return '$_temp0';
  }

  @override
  String notificationWaiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count காத்திருக்கின்றன',
      one: '$count காத்திருக்கிறது',
    );
    return '$_temp0';
  }

  @override
  String notificationPaused(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count இடைநிறுத்தப்பட்டன',
      one: '$count இடைநிறுத்தப்பட்டது',
    );
    return '$_temp0';
  }

  @override
  String get notificationFinished => 'பதிவிறக்கங்கள் முடிந்தன';

  @override
  String get notificationTapToOpen => 'திறக்கத் தட்டுங்கள்';

  @override
  String notificationTimeLeft(String time) {
    return '$time மீதமுள்ளது';
  }

  @override
  String get notificationPauseAll => 'அனைத்தையும் இடைநிறுத்து';

  @override
  String get notificationResumeAll => 'அனைத்தையும் தொடர்';

  @override
  String get notificationChannelProgress => 'பதிவிறக்கங்கள்';

  @override
  String get notificationChannelProgressAbout =>
      'கோப்புகளைப் பதிவிறக்கும்போது முன்னேற்றம்';

  @override
  String get notificationChannelDone => 'முடிந்தவை';

  @override
  String get notificationChannelDoneAbout => 'பதிவிறக்கங்கள் முடியும்போது';

  @override
  String get settingsGroupDownloads => 'பதிவிறக்கங்கள்';

  @override
  String get settingsDownloadFolder => 'பதிவிறக்கக் கோப்புறை';

  @override
  String get settingsSpeedLimit => 'வேக வரம்பு';

  @override
  String settingsLimitEach(String speed) {
    return 'ஒவ்வொரு பதிவிறக்கத்திற்கும் $speed';
  }

  @override
  String settingsLimitAll(String speed) {
    return 'எல்லாப் பதிவிறக்கங்களுக்கும் சேர்த்து $speed';
  }

  @override
  String get settingsConnections => 'இணைப்புகள்';

  @override
  String settingsConnsValue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ஒவ்வொரு நெட்வொர்க்கிலும் $count',
      one: 'ஒவ்வொரு நெட்வொர்க்கிலும் $count',
    );
    return '$_temp0';
  }

  @override
  String get settingsDownloadsAtOnce => 'ஒரே நேரத்தில் பதிவிறக்கங்கள்';

  @override
  String settingsAtOnceValue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ஒரே நேரத்தில் $count',
      one: 'ஒரே நேரத்தில் $count',
    );
    return '$_temp0';
  }

  @override
  String get settingsNetworks => 'நெட்வொர்க்குகள்';

  @override
  String get settingsNetworksBoth => 'வைஃபையும் மொபைல் டேட்டாவும் சேர்ந்து';

  @override
  String get settingsGroupApp => 'ஆப்ஸ்';

  @override
  String get settingsNotifications => 'அறிவிப்புகள்';

  @override
  String get settingsNotifyAll => 'முன்னேற்றமும், பதிவிறக்கம் முடிந்ததும்';

  @override
  String get settingsNotifyProgressOnly => 'முன்னேற்றம் மட்டும்';

  @override
  String get settingsTheme => 'தீம்';

  @override
  String get settingsThemeLight => 'வெளிர்';

  @override
  String get settingsThemeBlack => 'கருப்பு';

  @override
  String get settingsSpeedHistory => 'வேக வரலாறு';

  @override
  String get settingsSpeedHistoryValue =>
      'ஒவ்வொரு பதிவிறக்கத்தின் வரைபடமும், இந்த ஃபோனில் மட்டும்';

  @override
  String get settingsCopiedLinks => 'நகலெடுத்த லிங்குகள்';

  @override
  String get settingsCopiedLinksValue =>
      'நீங்கள் நகலெடுத்த லிங்குடன் சேர் திரையைத் திறக்கும்';

  @override
  String get settingsGroupTools => 'கருவிகள்';

  @override
  String get settingsSpeedTest => 'வேகச் சோதனை';

  @override
  String get settingsSpeedTestValue =>
      'எல்லா நெட்வொர்க்குகளும் சேர்ந்து அல்லது ஒன்று மட்டும்';

  @override
  String get settingsYourComputer => 'உங்கள் கணினி';

  @override
  String get settingsYourComputerValue =>
      'உங்கள் கணினியில் உள்ள Rustium-க்கு லிங்குகளை அனுப்புங்கள்';

  @override
  String get settingsGroupVideoSites => 'வீடியோ தளங்கள்';

  @override
  String get settingsAbout => 'அறிமுகம்';

  @override
  String get settingsAboutValue => 'பதிப்பு, rustium.app, அடுத்து வருவது';

  @override
  String get settingsClearHistoryTitle => 'வேக வரலாற்றை அழிக்கவா?';

  @override
  String get settingsClearHistoryBody =>
      'ஒவ்வொரு பதிவிறக்கத்தின் வரைபடமும் இந்த ஃபோனிலிருந்து நீக்கப்படும். உங்கள் பதிவிறக்கங்கள் அப்படியே இருக்கும்.';

  @override
  String get settingsThisPhone => 'இந்த ஃபோன்';

  @override
  String get settingsVideoUpdating => 'வீடியோ ஆதரவைப் புதுப்பிக்கிறது';

  @override
  String get settingsVideoUpdate => 'வீடியோ ஆதரவைப் புதுப்பி';

  @override
  String get settingsVideoUpdateValue =>
      'தளங்கள் அடிக்கடி மாறும். ஏதேனும் ஒன்று வேலை செய்யாதபோது புதுப்பியுங்கள்.';

  @override
  String get settingsVideoUpToDate => 'புதுப்பித்த நிலையில் உள்ளது';

  @override
  String settingsVideoUpdateFailed(String error) {
    return 'புதுப்பிக்க முடியவில்லை: $error';
  }

  @override
  String get settingsFolderSavedIn => 'கோப்புகள் சேமிக்கப்படும் இடம்';

  @override
  String get settingsFolderPublicNote =>
      'Files ஆப்ஸில், பதிவிறக்கங்கள் என்பதில் உள்ள Rustium கோப்புறையில் அவற்றைக் காணலாம். படங்களும் வீடியோக்களும் உங்கள் கேலரியிலும் தெரியும்.';

  @override
  String get settingsFolderPrivateNote =>
      'இந்த ஃபோன் அவற்றை ஆப்ஸின் சொந்தக் கோப்புறையில் வைக்கிறது. வேறு இடத்திற்கு மாற்ற, முடிந்த பதிவிறக்கத்தில் அனுப்பு என்பதைப் பயன்படுத்துங்கள்.';

  @override
  String get settingsNotifyProgress => 'முன்னேற்றம்';

  @override
  String get settingsNotifyProgressValue =>
      'பதிவிறக்கும்போது எப்போதும் தெரியும், அதனால் ஆப்ஸை மூடினாலும் ஃபோன் பதிவிறக்கங்களைத் தொடரும்';

  @override
  String get settingsNotifyDone => 'பதிவிறக்கங்கள் முடியும்போது';

  @override
  String get settingsNotifyPhoneSettings => 'ஃபோனின் அறிவிப்பு அமைப்புகள்';

  @override
  String get tuningLimitSubtitle =>
      'அழைப்புகளுக்கும் ஃபோனின் மற்ற வேலைகளுக்கும் இடம் விடுங்கள்';

  @override
  String get tuningNoLimitNote =>
      'நெட்வொர்க்குகள் அனுமதிக்கும் முழு வேகத்தில் பதிவிறக்கங்கள் நடக்கும்';

  @override
  String get tuningEachTitle => 'ஒவ்வொரு பதிவிறக்கமும்';

  @override
  String get tuningEachNote =>
      'ஒவ்வொன்றுக்கும் ஒரே வரம்பு. ஒன்றை மட்டும் மாற்ற, அதன் திரையில் மாற்றுங்கள்.';

  @override
  String get tuningAllTitle => 'எல்லாப் பதிவிறக்கங்களும் ஒன்றாக';

  @override
  String get tuningAllNote =>
      'எல்லாப் பதிவிறக்கங்களுக்கும் சேர்த்து ஒரே வரம்பு';

  @override
  String get tuningLimitEach => 'ஒவ்வொரு பதிவிறக்கத்திற்குமான வரம்பு';

  @override
  String get tuningLimitAll => 'எல்லாப் பதிவிறக்கங்களுக்குமான வரம்பு';

  @override
  String tuningLimitUnits(String kb, String mb) {
    return '$kb அல்லது $mb, நீங்கள் பார்க்கும் வேகங்களின் அதே அலகுகள்';
  }

  @override
  String get tuningUploadTitle => 'டொரன்ட்களுக்கான பதிவேற்ற வரம்பு';

  @override
  String get tuningUploadNote =>
      'டொரன்ட் பதிவிறக்கும்போதே, அதன் பகுதிகளை ஃபோன் மற்றவர்களுக்கும் அனுப்பும். அனுப்பும் வேகத்தை இது கட்டுப்படுத்தும்.';

  @override
  String get tuningConnsSubtitle => 'ஒரே நேரத்தில் பெறப்படும் பகுதிகள்';

  @override
  String get tuningConnsBody =>
      'இணையப் பதிவிறக்கம் பல பகுதிகளாகப் பிரிக்கப்பட்டு, நீங்கள் பயன்படுத்தும் ஒவ்வொரு நெட்வொர்க்கிலும் பல இணைப்புகள் வழியாக ஒரே நேரத்தில் பெறப்படும். அதிக இணைப்புகள் வேகத்தைக் கூட்டலாம்; சில சர்வர்கள் சிலவற்றை மட்டுமே அனுமதிக்கும்.';

  @override
  String get tuningConnsCardTitle => 'ஒவ்வொரு நெட்வொர்க்கிலும்';

  @override
  String tuningConnsNote(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'மொத்தம் அதிகபட்சம் $count. இயங்கும் பதிவிறக்கங்கள் மீண்டும் இணையும்போது இதைப் பயன்படுத்தும்.',
      one:
          'மொத்தம் அதிகபட்சம் $count. இயங்கும் பதிவிறக்கங்கள் மீண்டும் இணையும்போது இதைப் பயன்படுத்தும்.',
    );
    return '$_temp0';
  }

  @override
  String get tuningConnsTypeTitle => 'ஒவ்வொரு நெட்வொர்க்கிலும் இணைப்புகள்';

  @override
  String tuningConnsStart(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'தொடக்க மதிப்பு $count.',
      one: 'தொடக்க மதிப்பு $count.',
    );
    return '$_temp0';
  }

  @override
  String get tuningAtOnceSubtitle => 'மற்றவை தங்கள் முறைக்குக் காத்திருக்கும்';

  @override
  String get tuningAtOnceBody =>
      'இந்த எண்ணிக்கைக்கு மேலான பதிவிறக்கங்கள் வரிசையில் காத்திருந்து, மற்றவை முடிந்ததும் தொடங்கும். வரிசையைத் தவிர்க்க, பதிவிறக்கத்தை அழுத்திப் பிடித்து உடனே தொடங்கு என்பதைத் தேர்ந்தெடுங்கள்.';

  @override
  String get tuningAtOnceCardTitle => 'ஒரே நேரத்தில் இயங்குபவை';

  @override
  String get tuningAtOnceNote =>
      'உடனே மாறும். சொந்த எண்ணை உள்ளிட, எண்ணைத் தட்டுங்கள்.';

  @override
  String get aboutVisit => 'rustium.app தளத்திற்குச் செல்';

  @override
  String get aboutVisitTip => 'rustium.app தளத்தை உங்கள் உலாவியில் திறக்கும்';

  @override
  String get aboutVersion => 'பதிப்பு';

  @override
  String get aboutEdition => 'பதிப்பு வகை';

  @override
  String get aboutEditionFull =>
      'முழுமையானது: இணையம், டொரன்ட்கள், வீடியோ தளங்கள்';

  @override
  String get aboutEditionPlay => 'Google Play: இணையம், டொரன்ட்கள்';

  @override
  String get aboutEditionIphone =>
      'iPhone: இணையப் பதிவிறக்கங்கள், உங்கள் கணினி, AirPlay';

  @override
  String get aboutOpenSource => 'இலவசம், ஓப்பன் சோர்ஸ்';

  @override
  String get aboutOpenSourceValue => 'Apache-2.0. Rust-இல் உருவாக்கப்பட்டது.';

  @override
  String get aboutPrivate => 'தனியுரிமை';

  @override
  String get aboutPrivateValue =>
      'உங்களைப் பற்றி எதுவும் சேகரிக்கப்படுவதில்லை, எங்கும் அனுப்பப்படுவதில்லை.';

  @override
  String get aboutPeerCountries => 'பியர்களின் நாடுகள்';

  @override
  String get aboutPeerCountriesValue =>
      'DB-IP வழங்கும் IP to Country Lite (db-ip.com), CC BY 4.0';

  @override
  String get aboutLicences => 'ஓப்பன் சோர்ஸ் உரிமங்கள்';

  @override
  String get aboutComingNext => 'அடுத்து வருவது';

  @override
  String get aboutNextBody =>
      'இந்தக் குடும்பத்தின் அடுத்த ஆப்ஸ். rustium.app தளத்தில் தொடர்ந்து பாருங்கள்.';

  @override
  String get networksSubtitle =>
      'ஆனில் உள்ள எல்லா நெட்வொர்க்குகளையும் ஒவ்வொரு பதிவிறக்கமும் பயன்படுத்தும்';

  @override
  String get networksTotalCaption => 'இப்போது எல்லா நெட்வொர்க்குகளும் சேர்ந்து';

  @override
  String get networksNotConnected => 'இணைக்கப்படவில்லை';

  @override
  String get networksStarting => 'தொடங்குகிறது';

  @override
  String get networksMobileOff => 'ஆஃப், கீழே ஆன் செய்யுங்கள்';

  @override
  String get networksEthernetHint => 'USB-C ஈதர்நெட் அடாப்டரைச் செருகுங்கள்';

  @override
  String get networksMobileWithWifi => 'வைஃபையுடன் மொபைல் டேட்டா';

  @override
  String get networksMobileWithWifiBody =>
      'வைஃபையுடன் மொபைல் டேட்டாவையும் ஆனில் வைத்திருக்கும், இரண்டும் உங்கள் பதிவிறக்கங்களைக் கொண்டுவரும். உங்கள் டேட்டா திட்டத்தைப் பயன்படுத்தும்.';

  @override
  String get networksNoMobileData => 'இந்த ஃபோனில் மொபைல் டேட்டா இல்லை.';

  @override
  String get networksStopMobile => 'மொபைல் டேட்டாவை நிறுத்து';

  @override
  String get networksUseMobileToo => 'மொபைல் டேட்டாவையும் பயன்படுத்து';

  @override
  String get networksFootnote =>
      'ஃபோன் ஒரு நேரத்தில் ஒரு வைஃபை நெட்வொர்க்கில் மட்டுமே இணையும், அதனால் இரண்டு வைஃபை நெட்வொர்க்குகள் சேர்ந்து ஒரு பதிவிறக்கத்தைச் செய்ய முடியாது. வைஃபை, மொபைல் டேட்டா, ஈதர்நெட் ஆகியவற்றால் முடியும்.';

  @override
  String networksStopUsing(String network) {
    return '$network பயன்பாட்டை நிறுத்து';
  }

  @override
  String networksUse(String network) {
    return '$network பயன்படுத்து';
  }

  @override
  String get speedPickerTypeSpeed => 'வேகத்தை உள்ளிடுங்கள்';

  @override
  String get speedPickerLimitOn => 'வரம்பு ஆன்';

  @override
  String get speedPickerHintOn =>
      'சக்கரங்களைச் சுழற்றுங்கள், அல்லது சொந்த எண்ணை உள்ளிட எண்ணைத் தட்டுங்கள்.';

  @override
  String get speedPickerHintOff => 'வேகத்தை அமைக்க வரம்பை ஆன் செய்யுங்கள்.';

  @override
  String wheelNumberRange(String min, String max) {
    return '$min முதல் $max வரை ஒரு எண்';
  }

  @override
  String get wheelTypeNumber => 'எண்ணை உள்ளிடுங்கள்';

  @override
  String get shareTitle => 'உங்கள் வேகத்தைப் பகிருங்கள்';

  @override
  String get shareSubtitle => 'உங்கள் ஸ்டோரி அல்லது ஃபீடுக்கான படம்';

  @override
  String get shareShape => 'வடிவம்';

  @override
  String get shareStory => 'ஸ்டோரி';

  @override
  String get shareSquare => 'சதுரம்';

  @override
  String get shareResults => 'படத்தில் வரும் முடிவுகள்';

  @override
  String get shareEvery => 'எல்லா முடிவுகளும்';

  @override
  String get shareAllTogether => 'அனைத்தும் ஒன்றாக';

  @override
  String get shareAllNetworks => 'எல்லா நெட்வொர்க்குகளும் ஒன்றாக';

  @override
  String get shareSpeedTest => 'வேகச் சோதனை';

  @override
  String get shareMaking => 'படம் உருவாகிறது';

  @override
  String get shareButtonTip => 'சமூக ஊடகத்தில் அல்லது சாட்டில் பகிர்';

  @override
  String shareFailed(String error) {
    return 'படத்தை உருவாக்க முடியவில்லை: $error';
  }

  @override
  String get speedTestTitle => 'வேகச் சோதனை';

  @override
  String get speedTestSubtitle => 'உங்கள் நெட்வொர்க்குகளின் உண்மையான வேகம்';

  @override
  String get speedTestAllTogether => 'அனைத்தும் ஒன்றாக';

  @override
  String get speedTestChooseHow =>
      'எப்படிச் சோதிப்பது என்று தேர்ந்தெடுத்து, தொடங்குங்கள்';

  @override
  String get speedTestTapStart => 'அளவிட, தொடங்கு என்பதைத் தட்டுங்கள்';

  @override
  String speedTestResult(String network) {
    return 'முடிவு: $network';
  }

  @override
  String speedTestSpeedForDownloads(String speed) {
    return 'பதிவிறக்கங்களுக்கு $speed';
  }

  @override
  String speedTestMobileDataUse(int megabytes) {
    String _temp0 = intl.Intl.pluralLogic(
      megabytes,
      locale: localeName,
      other:
          'மொபைல் டேட்டாவில் சோதிக்க, உங்கள் திட்டத்திலிருந்து $megabytes MB வரை செலவாகும்.',
    );
    return '$_temp0';
  }

  @override
  String get speedTestStop => 'நிறுத்து';

  @override
  String get speedTestStopTip => 'சோதனையை நிறுத்து';

  @override
  String get speedTestStart => 'தொடங்கு';

  @override
  String get speedTestAgain => 'மீண்டும் சோதி';

  @override
  String get speedTestStartTip => 'சோதனையைத் தொடங்கு';

  @override
  String get speedTestShare => 'முடிவைப் பகிர்';

  @override
  String get speedTestShareTip => 'படமாகப் பகிர்';

  @override
  String get speedTestFootnote =>
      'Cloudflare-இன் வேகச் சோதனை சர்வர்களுடன் அளவிடப்பட்டது. முடிவுகள் ஃபோன், அதன் சேமிப்பகம், நாளின் நேரம் ஆகியவற்றைப் பொறுத்தது.';

  @override
  String get speedTestEveryNetwork => 'எல்லா நெட்வொர்க்குகளும்';

  @override
  String get speedTestEveryNetworkSub => 'தனித்தனியாக, பிறகு ஒன்றாக';

  @override
  String get speedTestOneNetwork => 'ஒரு நெட்வொர்க்';

  @override
  String get speedTestOneNetworkSub => 'எதுவென்று தேர்ந்தெடுங்கள்';

  @override
  String speedTestJump(int percent) {
    return 'வேகமான தனி நெட்வொர்க்கை விட +$percent%';
  }

  @override
  String get speedTestForDownloads => 'பதிவிறக்கங்களுக்கு';

  @override
  String get speedTestNoInternet =>
      'இந்த நெட்வொர்க்கில் இணையத்தை அணுக முடியவில்லை.';

  @override
  String addCouldNotReadVideo(String error) {
    return 'இந்த வீடியோவைப் படிக்க முடியவில்லை: $error';
  }

  @override
  String get addVideoTitle => 'வீடியோ';

  @override
  String get addTitle => 'பதிவிறக்கத்தைச் சேர்';

  @override
  String get addWayLink => 'லிங்க்';

  @override
  String get addWayLinkFilesVideos => 'கோப்புகளும் வீடியோக்களும்';

  @override
  String get addWayLinkAnyFile => 'எந்தக் கோப்பும்';

  @override
  String get addWayMagnet => 'Magnet';

  @override
  String get addWayTorrentFile => 'டொரன்ட் கோப்பு';

  @override
  String get addHintTorrent =>
      'ஒரு டொரன்ட். இதை வைத்திருப்பவர்களிடமிருந்து பதிவிறக்கும்.';

  @override
  String get addHintMagnet => 'magnet: எனத் தொடங்கும் லிங்கை ஒட்டுங்கள்';

  @override
  String get addHintWebFile =>
      'இணையத்தில் உள்ள ஒரு கோப்பு. பல இணைப்புகள் வழியாக ஒரே நேரத்தில் பதிவிறக்கும்.';

  @override
  String get addReadingVideo => 'வீடியோவைப் படிக்கிறது';

  @override
  String get addHintVideoPage =>
      'ஒரு வீடியோ பக்கம். கீழே தரத்தைத் தேர்ந்தெடுங்கள்.';

  @override
  String get addHintPageNotFile =>
      'இது கோப்பு அல்ல, ஒரு பக்கம். பக்கமே சேமிக்கப்படும்.';

  @override
  String get addHintMovedToMagnet =>
      'இது Magnet லிங்க்: Magnet-க்கு மாற்றப்பட்டது.';

  @override
  String get addHintLinks => 'லிங்குகள் https:// எனத் தொடங்கும்';

  @override
  String get addPasteLink => 'லிங்கை ஒட்டு';

  @override
  String get addWorking => 'செயலாக்குகிறது';

  @override
  String get addChooseTorrent => '.torrent கோப்பைத் தேர்ந்தெடு';

  @override
  String get addChooseTorrentSub =>
      'பதிவிறக்கங்கள், Files அல்லது கோப்புகளை வைத்திருக்கும் எந்த ஆப்ஸிலிருந்தும்';

  @override
  String get addOpenFromOtherApp =>
      'மற்றொரு ஆப்ஸிலிருந்தும் .torrent கோப்பைத் திறக்கலாம்: அங்கே Rustium காட்டப்படும்.';

  @override
  String get addFormatBest => 'சிறந்தது';

  @override
  String get addFormatBestSub => 'அதிகபட்சத் தரம்';

  @override
  String get addFormatAudio => 'ஆடியோ மட்டும்';

  @override
  String get addFormatAudioSub => 'ஒலி மட்டும், படம் இல்லை';

  @override
  String computerSentTo(String name) {
    return '$name-க்கு அனுப்பப்பட்டது';
  }

  @override
  String get computerTitle => 'உங்கள் கணினி';

  @override
  String get computerSubtitle =>
      'உங்கள் கணினியில் உள்ள Rustium-க்கு லிங்குகளை அனுப்புங்கள்';

  @override
  String get computerForget => 'இந்தக் கணினியை மற';

  @override
  String get computerNeedsUpdate =>
      'இதற்கு உங்கள் கணினியில் Rustium Downloader-இன் அடுத்த புதுப்பிப்பு தேவை. அது வந்ததும், இணைக்கச் சில வினாடிகளே ஆகும்.';

  @override
  String get computerStep1 =>
      'உங்கள் கணினியில் Rustium Downloader-ஐத் திறந்து, உங்கள் ஃபோன் என்பதை அழுத்தி, பிறகு ஃபோனை இணை என்பதைத் தேர்ந்தெடுங்கள்.';

  @override
  String get computerStep1Sub =>
      'Mac அல்லது Windows, இந்த ஃபோன் உள்ள அதே வைஃபையில்.';

  @override
  String get computerStep2 => 'ஒரு குறியீடு தோன்றும்.';

  @override
  String get computerStep2Sub =>
      'இந்தக் குறியீடு ஒருமுறை மட்டுமே, 10 நிமிடங்களுக்கு வேலை செய்யும்.';

  @override
  String get computerStep3 =>
      'உங்கள் ஃபோன் கேமராவை அதை நோக்கிக் காட்டி, தோன்றும் லிங்கைத் தட்டுங்கள்.';

  @override
  String get computerStep3Sub =>
      'Rustium இங்கே திறக்கும், இரண்டும் இணைக்கப்படும். இணையம் வழியாக எதுவும் செல்லாது.';

  @override
  String get computerPastePairingLink => 'அல்லது இணைக்கும் லிங்கை ஒட்டுங்கள்';

  @override
  String get computerPair => 'இணை';

  @override
  String get computerConnecting => 'இணைக்கிறது';

  @override
  String computerDownloadingCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count பதிவிறக்குகின்றன',
      one: '$count பதிவிறக்குகிறது',
    );
    return '$_temp0';
  }

  @override
  String get computerSendLinkHint => 'கணினிக்கு ஒரு லிங்கை அனுப்புங்கள்';

  @override
  String get computerPasteLink => 'லிங்கை ஒட்டு';

  @override
  String get computerSending => 'அனுப்புகிறது';

  @override
  String get computerSendTip => 'கணினிக்கு அனுப்பு';

  @override
  String get computerOnTheComputer => 'கணினியில்';

  @override
  String computerSizeOf(String done, String total) {
    return '$total இல் $done';
  }

  @override
  String computerTimeLeft(String time) {
    return '$time மீதமுள்ளது';
  }

  @override
  String get computerPauseTip => 'கணினியில் இடைநிறுத்து';

  @override
  String get computerResumeTip => 'கணினியில் தொடர்';

  @override
  String tvDidNotStart(String error) {
    return 'அந்த டிவியில் இயக்க முடியவில்லை: $error';
  }

  @override
  String get tvTitle => 'திரைக்கு அனுப்பு';

  @override
  String get tvLooking => 'உங்கள் வைஃபையில் டிவிகளைத் தேடுகிறது';

  @override
  String get tvFound => 'உங்கள் வைஃபையில் உள்ள டிவிகள்';

  @override
  String get tvExplainer =>
      'ஸ்மார்ட் டிவிகள், Fire TV, நெட்வொர்க்கிலிருந்து இயக்கும் மற்ற திரைகள் இங்கே தோன்றும்.';

  @override
  String get tvStopTip => 'இந்த டிவியில் நிறுத்து';

  @override
  String get tvStop => 'நிறுத்து';

  @override
  String tvPlayOn(String name) {
    return '$name-இல் இயக்கு';
  }

  @override
  String get tvPlay => 'இயக்கு';

  @override
  String get tvOtherDevice => 'லேப்டாப், டேப்லெட் அல்லது மற்றொரு ஃபோன்';

  @override
  String get tvScanOrType =>
      'மற்ற சாதனத்தின் கேமராவால் குறியீட்டை ஸ்கேன் செய்யுங்கள், அல்லது அதன் உலாவியில் லிங்கை உள்ளிடுங்கள். இரண்டும் இதே வைஃபையில் இருக்க வேண்டும்.';

  @override
  String get tvTypeExactly =>
      'http:// எனத் தொடங்கி, அப்படியே சரியாக உள்ளிடுங்கள்';

  @override
  String get tvCopyLink => 'லிங்கை நகலெடு';

  @override
  String get tvLinkCopied => 'லிங்க் நகலெடுக்கப்பட்டது';

  @override
  String get tvSendLink => 'லிங்கை அனுப்பு';

  @override
  String get tvSendLinkTip => 'லிங்கை மற்றொரு சாதனத்திற்கு அனுப்பு';

  @override
  String get addLookForVideo => 'இந்தப் பக்கத்தில் வீடியோவைத் தேடு';

  @override
  String get addLookForVideoTip =>
      'இந்தப் பக்கத்தில் பதிவிறக்கக்கூடிய வீடியோ உள்ளதா என்று yt-dlp-இடம் கேள்';

  @override
  String get addSubtitles => 'வசனங்கள்';

  @override
  String get addSubtitlesOff => 'ஆஃப்';

  @override
  String get addSubtitlesOffTip => 'வசனங்கள் வேண்டாம்';

  @override
  String get addSubtitlesAutoTip =>
      'தளத்தின் பேச்சு அறிதல் மூலம் உருவாக்கப்பட்டது';

  @override
  String get addSubtitlesFileTip => 'வீடியோ கோப்பிலேயே சேர்க்கப்படும்';

  @override
  String get addFormatMp3Tip => 'ஒலி மட்டும், mp3 கோப்பாக';

  @override
  String get addFormatM4aTip => 'ஒலி மட்டும், m4a கோப்பாக (தரம் குறையாது)';

  @override
  String get settingsJustAsk => 'கேளுங்கள்';

  @override
  String get settingsJustAskValue =>
      'ஆங்கிலக் கட்டளைகள் மட்டுமே ஆதரிக்கப்படும்';

  @override
  String get computerNoAnswer =>
      'கணினி பதிலளிக்கவில்லை. அது அதே வைஃபையில், Rustium Downloader திறந்த நிலையில் உள்ளதா?';

  @override
  String get computerForgotten =>
      'கணினிக்கு இந்த ஃபோன் இனி தெரியாது. மீண்டும் இணையுங்கள்.';

  @override
  String get computerNeedsNewer =>
      'இதைப் பயன்படுத்த, கணினியில் Rustium Downloader-ஐப் புதுப்பியுங்கள்.';

  @override
  String get computerNotACode => 'இது Rustium இணைப்புக் குறியீடு அல்ல.';

  @override
  String get computerPhoneTooOld =>
      'இந்தக் கணினியுடன் இணைக்க, இந்த ஃபோனில் Rustium Downloader-ஐப் புதுப்பியுங்கள்.';

  @override
  String get computerRememberHint =>
      'கணினியில் Rustium Downloader மூடிய பிறகும் இணைப்பு நீடிக்க, ஸ்கேன் செய்யும் முன் அங்கே \"இந்த ஃபோனை நினைவில் வை\" என்பதைத் தேர்வுசெய்யுங்கள்.';

  @override
  String get streamPickTitle => 'ஸ்ட்ரீம் செய்ய வேண்டியதைத் தேர்ந்தெடுங்கள்';

  @override
  String get streamPickNone => 'இன்னும் எதுவும் தேர்ந்தெடுக்கப்படவில்லை';

  @override
  String streamPicked(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count கோப்புகள் தேர்ந்தெடுக்கப்பட்டன, இந்த வரிசையில் இயங்கும்',
      one: '$count கோப்பு தேர்ந்தெடுக்கப்பட்டது, இந்த வரிசையில் இயங்கும்',
    );
    return '$_temp0';
  }

  @override
  String get streamSelectedVideo => '1 வீடியோ தேர்ந்தெடுக்கப்பட்டது';

  @override
  String get streamSelectedSong => '1 பாடல் தேர்ந்தெடுக்கப்பட்டது';

  @override
  String get streamSelectedFile => '1 கோப்பு தேர்ந்தெடுக்கப்பட்டது';

  @override
  String streamSelectedPhotos(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count படங்கள் தேர்ந்தெடுக்கப்பட்டன',
      one: '$count படம் தேர்ந்தெடுக்கப்பட்டது',
    );
    return '$_temp0';
  }

  @override
  String get streamStartVideo => 'வீடியோவை ஸ்ட்ரீம் செய்';

  @override
  String get streamStartSong => 'பாடலை ஸ்ட்ரீம் செய்';

  @override
  String get streamStartFile => 'கோப்பை ஸ்ட்ரீம் செய்';

  @override
  String streamStartPhotos(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count படங்களை ஸ்ட்ரீம் செய்',
      one: '$count படத்தை ஸ்ட்ரீம் செய்',
    );
    return '$_temp0';
  }

  @override
  String streamStartAll(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count கோப்புகளை ஸ்ட்ரீம் செய்',
      one: '$count கோப்பை ஸ்ட்ரீம் செய்',
    );
    return '$_temp0';
  }

  @override
  String get streamStartTip => 'ஸ்ட்ரீமிங்கைத் தொடங்கு';

  @override
  String get streamCancel => 'ரத்துசெய்';

  @override
  String get streamCancelTip => 'ஸ்ட்ரீம் பயன்முறையிலிருந்து வெளியேறு';

  @override
  String streamShareFileFailed(String name) {
    return '$name-ஐ ஸ்ட்ரீம் செய்ய முடியவில்லை';
  }

  @override
  String streamPhotosTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count படங்கள்',
      one: '$count படம்',
    );
    return '$_temp0';
  }

  @override
  String streamFilesTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count கோப்புகள்',
      one: '$count கோப்பு',
    );
    return '$_temp0';
  }

  @override
  String get streamStart => 'ஸ்ட்ரீம் செய்';

  @override
  String get streamPickHint =>
      'டிவி அல்லது வேறு திரையில் இயக்க வேண்டியதை, விரும்பும் வரிசையில் தட்டுங்கள். நீக்க மீண்டும் தட்டுங்கள்.';
}
