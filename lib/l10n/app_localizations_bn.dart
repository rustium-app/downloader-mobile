// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Bengali Bangla (`bn`).
class AppLocalizationsBn extends AppLocalizations {
  AppLocalizationsBn([String locale = 'bn']) : super(locale);

  @override
  String get languageName => 'বাংলা';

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
  String get unknownSize => 'সাইজ জানা নেই';

  @override
  String durationSeconds(int s) {
    return '$s সেকেন্ড';
  }

  @override
  String durationMinutes(int m) {
    return '$m মিনিট';
  }

  @override
  String durationMinutesSeconds(int m, int s) {
    return '$m মিনিট $s সেকেন্ড';
  }

  @override
  String durationHours(int h) {
    return '$h ঘণ্টা';
  }

  @override
  String durationHoursMinutes(int h, int m) {
    return '$h ঘণ্টা $m মিনিট';
  }

  @override
  String get agoJustNow => 'এইমাত্র';

  @override
  String agoMinutes(int m) {
    return '$m মিনিট আগে';
  }

  @override
  String agoHours(int h) {
    return '$h ঘণ্টা আগে';
  }

  @override
  String get agoYesterday => 'গতকাল';

  @override
  String agoDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count দিন আগে',
      one: '$count দিন আগে',
    );
    return '$_temp0';
  }

  @override
  String get commonCancel => 'বাতিল করুন';

  @override
  String get commonBack => 'ফিরে যান';

  @override
  String get commonSet => 'সেট করুন';

  @override
  String get commonClear => 'সাফ করুন';

  @override
  String get commonDone => 'হয়ে গেছে';

  @override
  String get commonSettings => 'সেটিংস';

  @override
  String get commonNoLimit => 'কোনো সীমা নেই';

  @override
  String get commonAuto => 'অটো';

  @override
  String get commonOpen => 'খুলুন';

  @override
  String get commonSend => 'পাঠান';

  @override
  String get commonShare => 'শেয়ার করুন';

  @override
  String get commonRemove => 'সরান';

  @override
  String get commonPause => 'পজ করুন';

  @override
  String get commonResume => 'আবার শুরু করুন';

  @override
  String get commonAdd => 'যোগ করুন';

  @override
  String get commonPaste => 'পেস্ট করুন';

  @override
  String get commonWifi => 'ওয়াই-ফাই';

  @override
  String get commonMobileData => 'মোবাইল ডেটা';

  @override
  String get commonEthernet => 'ইথারনেট';

  @override
  String get commonDownload => 'ডাউনলোড';

  @override
  String get addDownloadButton => 'ডাউনলোড করুন';

  @override
  String percentValue(int n) {
    return '$n%';
  }

  @override
  String get commonUpload => 'আপলোড';

  @override
  String get commonPing => 'পিং';

  @override
  String get settingsLanguage => 'ভাষা';

  @override
  String get settingsLanguageSystem => 'ফোনের ভাষা';

  @override
  String get dashToday => 'আজ';

  @override
  String dashIn(String time) {
    return '$time ধরে';
  }

  @override
  String get dashLast7Days => 'গত 7 দিন';

  @override
  String dashOnDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count দিনে',
      one: '$count দিনে',
    );
    return '$_temp0';
  }

  @override
  String get dashAverageSpeed => 'গড় স্পিড';

  @override
  String get dashWhileBusy => 'আজ, ডাউনলোড চলার সময়';

  @override
  String get dashPeakSpeed => 'সর্বোচ্চ স্পিড';

  @override
  String get dashFastestToday => 'আজকের সবচেয়ে দ্রুত';

  @override
  String get dashTimeLeft => 'বাকি সময়';

  @override
  String get dashNone => 'কিছু নেই';

  @override
  String get dashNothingRunning => 'কিছু চলছে না';

  @override
  String dashRunning(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countটি চলছে',
      one: '$countটি চলছে',
    );
    return '$_temp0';
  }

  @override
  String dashWaiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countটি অপেক্ষায়',
      one: '$countটি অপেক্ষায়',
    );
    return '$_temp0';
  }

  @override
  String get dashSavedAtMost => 'সর্বোচ্চ সময় সাশ্রয়';

  @override
  String get dashBySplitting => 'ফাইল ভাগ করে';

  @override
  String get dashConnections => 'কানেকশন';

  @override
  String dashEach(String speed) {
    return 'প্রতিটি $speed';
  }

  @override
  String get dashNoneOpen => 'কোনোটি খোলা নেই';

  @override
  String get dashTorrentPeers => 'টরেন্ট পিয়ার';

  @override
  String get dashNoTorrent => 'কোনো টরেন্ট চলছে না';

  @override
  String dashInTorrents(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countটি টরেন্টে',
      one: '$countটি টরেন্টে',
    );
    return '$_temp0';
  }

  @override
  String get dashUploadedToday => 'আজ আপলোড';

  @override
  String get dashToPeers => 'টরেন্ট পিয়ারদের কাছে';

  @override
  String get dashShareRatio => 'ফেরত দেওয়া';

  @override
  String get dashSentPerReceived => '1 ডাউনলোডে';

  @override
  String get dashBusiestHour => 'সবচেয়ে ব্যস্ত ঘণ্টা';

  @override
  String get dashIn24Hours => '24 ঘণ্টায়';

  @override
  String get dashAddedToday => 'আজ যোগ হয়েছে';

  @override
  String dashInTheList(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'তালিকায় $countটি',
      one: 'তালিকায় $countটি',
    );
    return '$_temp0';
  }

  @override
  String get dashOverTime => 'সময়ের সাথে ডাউনলোড';

  @override
  String dashLastHours(String size) {
    return 'গত 24 ঘণ্টায় $size';
  }

  @override
  String dashLastDays(String size) {
    return 'গত 7 দিনে $size';
  }

  @override
  String get dashRange24Hours => '24 ঘণ্টা';

  @override
  String get dashRange7Days => '7 দিন';

  @override
  String get dashResults => 'ফলাফল';

  @override
  String get dashFinished => 'সম্পূর্ণ';

  @override
  String get dashFailedOrStuck => 'হয়নি বা আটকে আছে';

  @override
  String get dashNothingFinished => 'এখনও কিছু সম্পূর্ণ হয়নি';

  @override
  String get dashNothingStuck => 'কিছুই আটকে নেই';

  @override
  String get dashSomeStuck => 'কয়েকটি দেখা দরকার';

  @override
  String get dashDownloadedAndLeft => 'ডাউনলোড হয়েছে ও বাকি';

  @override
  String get dashDownloaded => 'ডাউনলোড হয়েছে';

  @override
  String get dashLeftToGo => 'বাকি';

  @override
  String get dashNothingLeft => 'ডাউনলোডের কিছু বাকি নেই';

  @override
  String get dashWaitingForData => 'ডেটার অপেক্ষায়';

  @override
  String dashAboutLeft(String time) {
    return 'এই স্পিডে প্রায় $time';
  }

  @override
  String get dashAddedEachDay => 'প্রতিদিন যোগ হয়েছে';

  @override
  String get dashNothingAdded => 'গত 7 দিনে কিছু যোগ হয়নি';

  @override
  String get dashKindVideo => 'ভিডিও';

  @override
  String get dashKindMusic => 'মিউজিক';

  @override
  String get dashKindDocument => 'ডকুমেন্ট';

  @override
  String get dashKindArchive => 'আর্কাইভ';

  @override
  String get dashKindProgram => 'প্রোগ্রাম';

  @override
  String get dashKindImage => 'ছবি';

  @override
  String get dashKindTorrent => 'টরেন্ট';

  @override
  String get dashKindOther => 'অন্যান্য';

  @override
  String get dashWhenYouDownload => 'আপনি কখন ডাউনলোড করেন';

  @override
  String get dashBrighterHours =>
      'যে ঘণ্টা যত উজ্জ্বল, তাতে তত বেশি ডেটা এসেছে';

  @override
  String get dashRidgeTitle => 'গত 10 মিনিটের স্পিড';

  @override
  String get dashRidgeNote => 'যত উঁচু, সেই স্পিডে তত বেশি সময়';

  @override
  String get dashRidgeEmpty => 'কিছু ডাউনলোড হলে এখানে ঢেউ তৈরি হয়';

  @override
  String get dashWhereFrom => 'কোথা থেকে এসেছে';

  @override
  String get dashSitesEmpty => 'সাইটগুলো এখানে দেখা যাবে';

  @override
  String get dashByNetwork => 'নেটওয়ার্ক অনুযায়ী';

  @override
  String get dashNoNetwork => 'কোনো নেটওয়ার্ক পাওয়া যায়নি';

  @override
  String get dashBiggest => 'সবচেয়ে বড় ডাউনলোড';

  @override
  String get jobPageGone => 'এই ডাউনলোডটি আর নেই';

  @override
  String get jobPageMoreTip => 'আরও বিকল্প';

  @override
  String get jobPageFinished => 'সম্পূর্ণ';

  @override
  String get jobPageStopped => 'থেমে গেছে';

  @override
  String jobPagePausedAt(String percent) {
    return '$percent-এ পজ করা আছে';
  }

  @override
  String get jobPageWaitingSlot => 'পালার অপেক্ষায়';

  @override
  String get jobPageChecking => 'সেভ করা অংশ যাচাই হচ্ছে';

  @override
  String get jobPageLookingForPeers => 'যাঁরা ভাগ করছেন, তাঁদের খোঁজা হচ্ছে';

  @override
  String get jobPageConnecting => 'কানেক্ট হচ্ছে';

  @override
  String get jobPageDownloading => 'ডাউনলোড হচ্ছে';

  @override
  String jobPageDoneOfTotal(String done, String total) {
    return '$total-এর মধ্যে $done';
  }

  @override
  String get jobPageSmallerGraph => 'ছোট গ্রাফ';

  @override
  String get jobPageBiggerGraph => 'বড় গ্রাফ';

  @override
  String get jobPageWholeDownload => 'পুরো ডাউনলোড';

  @override
  String get jobPageLastMinute => 'গত এক মিনিট';

  @override
  String get jobPageTapForGraph => 'গ্রাফের জন্য ট্যাপ করুন';

  @override
  String get jobPageTimeLeft => 'বাকি সময়';

  @override
  String get jobPageWorkingItOut => 'হিসাব করা হচ্ছে';

  @override
  String get jobPageNotRunning => 'চলছে না';

  @override
  String get jobPageSize => 'সাইজ';

  @override
  String get jobPageConnections => 'কানেকশন';

  @override
  String jobPageConnectionsOpen(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countটি খোলা',
      one: '$countটি খোলা',
    );
    return '$_temp0';
  }

  @override
  String get jobPageNetworks => 'নেটওয়ার্ক';

  @override
  String get jobPageNoneYet => 'এখনও নেই';

  @override
  String get jobPageServer => 'সার্ভার';

  @override
  String get jobPagePauseResume => 'পজ করে আবার শুরু';

  @override
  String get jobPageSupported => 'সাপোর্ট করে';

  @override
  String get jobPageStartsAgain => 'আবার গোড়া থেকে';

  @override
  String get jobPageLimit => 'সীমা';

  @override
  String jobPageLimitDown(String speed) {
    return 'ডাউনলোড $speed';
  }

  @override
  String jobPageLimitUp(String speed) {
    return 'আপলোড $speed';
  }

  @override
  String get jobPageAdded => 'যোগ হয়েছে';

  @override
  String get jobPagePlay => 'চালান';

  @override
  String get jobPageOnTv => 'টিভিতে';

  @override
  String get jobPageSendToTv => 'টিভি বা কম্পিউটারে পাঠান';

  @override
  String get jobPageSendTip => 'ফাইলটি কোনো অ্যাপ বা কাউকে পাঠান';

  @override
  String get jobPageTryAgain => 'আবার চেষ্টা করুন';

  @override
  String get jobPageForceStart => 'এখনই শুরু করুন';

  @override
  String get jobPageFindPeers => 'পিয়ার খুঁজুন';

  @override
  String get jobPageFindPeersTip => 'আবার পিয়ার খুঁজুন';

  @override
  String get jobPageSpeedLimitTitle => 'এই ডাউনলোডের স্পিড সীমা';

  @override
  String get jobPageDownloadLimit => 'ডাউনলোড সীমা';

  @override
  String get jobPageDownloadLimitNote => 'এই ডাউনলোড কত দ্রুত আসতে পারবে';

  @override
  String get jobPageUploadLimit => 'আপলোড সীমা';

  @override
  String get jobPageUploadLimitNote =>
      'ডাউনলোডের সময় ফোন এই টরেন্টের অংশ অন্যদেরও পাঠায়। এটি পাঠানোর স্পিড সীমিত করে।';

  @override
  String get jobPageConnectionsNote =>
      'এই ডাউনলোডের জন্য, আপনার সব নেটওয়ার্কে ভাগ করে। অটো বেছে নিলে সেটিংসের সংখ্যাটি নেওয়া হয়।';

  @override
  String get jobPageConnectionsWheel => 'এই ডাউনলোডের কানেকশন';

  @override
  String get jobPagePeopleSharing => 'যাঁরা ভাগ করছেন';

  @override
  String get jobPageConnected => 'যুক্ত';

  @override
  String get jobPageHaveItAll => 'পুরো ফাইল আছে';

  @override
  String get jobPageKnown => 'জানা';

  @override
  String jobPageCountries(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'দেশ',
      one: 'দেশ',
    );
    return '$_temp0';
  }

  @override
  String get jobPageNoOneYet => 'এখনও কেউ যুক্ত হননি';

  @override
  String get jobPageGeoNote => 'দেশ DB-IP থেকে, এই ফোনেই খোঁজা হয়েছে';

  @override
  String jobPageTrackers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ট্র্যাকার  $count',
      one: 'ট্র্যাকার  $count',
    );
    return '$_temp0';
  }

  @override
  String get jobMenuSpeedLimit => 'স্পিড সীমা';

  @override
  String get jobMenuPlayOrOpen => 'চালান বা খুলুন';

  @override
  String get jobMenuCopyLink => 'লিঙ্ক কপি করুন';

  @override
  String get jobMenuLinkCopied => 'লিঙ্ক কপি হয়েছে';

  @override
  String get jobMenuDetails => 'বিবরণ';

  @override
  String get jobMenuRemoveTitle => 'এই ডাউনলোড সরাবেন?';

  @override
  String get jobMenuRemoveKeepOrDelete =>
      'ফাইলটি ফোনে রাখুন, অথবা সেটিও মুছে দিন।';

  @override
  String get jobMenuRemovePartDeleted =>
      'এ পর্যন্ত ডাউনলোড হওয়া অংশটি মুছে যাবে।';

  @override
  String get jobMenuKeepFile => 'ফাইল রাখুন';

  @override
  String get jobMenuDeleteFile => 'ফাইল মুছুন';

  @override
  String get jobRowPaused => 'পজ করা আছে';

  @override
  String get jobRowWaiting => 'অপেক্ষায়';

  @override
  String get jobRowTorrent => 'টরেন্ট';

  @override
  String get jobRowVideoSite => 'ভিডিও সাইট';

  @override
  String get jobRowGettingDetails => 'টরেন্টের বিবরণ আনা হচ্ছে';

  @override
  String jobRowPeers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countজন পিয়ার',
      one: '$countজন পিয়ার',
    );
    return '$_temp0';
  }

  @override
  String get jobPartsPhone => 'ফোন';

  @override
  String jobPartsFiles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ফাইল  $count',
      one: 'ফাইল  $count',
    );
    return '$_temp0';
  }

  @override
  String get historyStart => 'শুরু';

  @override
  String get historyFastest => 'সবচেয়ে দ্রুত';

  @override
  String historyRan(String time) {
    return '$time চলেছে';
  }

  @override
  String get historyTitle => 'স্পিডের ইতিহাস';

  @override
  String get historyTapOne => 'গ্রাফ দেখতে একটিতে ট্যাপ করুন';

  @override
  String historyAtBest(String speed) {
    return 'সর্বোচ্চ $speed';
  }

  @override
  String get flowCardReady => 'আপনি চাইলেই তৈরি';

  @override
  String flowCardWaiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countটি অপেক্ষায়',
      one: '$countটি অপেক্ষায়',
    );
    return '$_temp0';
  }

  @override
  String get flowCardIdle => 'কিছু ডাউনলোড হচ্ছে না';

  @override
  String flowCardDownloading(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countটি ডাউনলোড হচ্ছে',
      one: '$countটি ডাউনলোড হচ্ছে',
    );
    return '$_temp0';
  }

  @override
  String flowCardTimeLeft(String time) {
    return '$time বাকি';
  }

  @override
  String flowCardUp(String speed) {
    return 'আপলোড $speed';
  }

  @override
  String get flowCardSpeed => 'স্পিড';

  @override
  String get flowCardLeftToGet => 'বাকি';

  @override
  String flowCardNetworks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'নেটওয়ার্ক',
      one: 'নেটওয়ার্ক',
    );
    return '$_temp0';
  }

  @override
  String get downloadsFilterAll => 'সব';

  @override
  String get downloadsFilterActive => 'চালু';

  @override
  String get downloadsFilterDone => 'সম্পূর্ণ';

  @override
  String get downloadsFilterVideos => 'ভিডিও';

  @override
  String get downloadsFilterMusic => 'মিউজিক';

  @override
  String get downloadsFilterOther => 'অন্যান্য';

  @override
  String get downloadsPasteHint => 'ডাউনলোড করতে লিঙ্ক পেস্ট করুন';

  @override
  String get downloadsPasteLinkTip => 'লিঙ্ক পেস্ট করুন';

  @override
  String get downloadsAddTip => 'ডাউনলোড যোগ করুন';

  @override
  String downloadsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countটি ডাউনলোড',
      one: '$countটি ডাউনলোড',
    );
    return '$_temp0';
  }

  @override
  String get downloadsPauseAll => 'সব পজ করুন';

  @override
  String get downloadsResumeAll => 'সব আবার শুরু করুন';

  @override
  String get downloadsEmptyTitle => 'এখানে এখনও কিছু নেই';

  @override
  String get downloadsEmptyFilteredTitle => 'এই তালিকায় কিছু নেই';

  @override
  String get downloadsEmptyBody =>
      'লিঙ্ক পেস্ট করুন বা যেকোনো অ্যাপ থেকে শেয়ার করুন। সব বিকল্প দেখতে কোনো ডাউনলোড টিপে ধরে রাখুন।';

  @override
  String get downloadsEmptyFilteredBody => 'এই ধরনের ডাউনলোড এখানে দেখা যাবে।';

  @override
  String get dashboardNothingRunning => 'কিছু চলছে না';

  @override
  String get dashboardRunningNow => 'এখন চলছে';

  @override
  String get dashboardNotFinished => 'এখনও সম্পূর্ণ হয়নি';

  @override
  String get dashboardAllDownloads => 'সব ডাউনলোড';

  @override
  String get dashboardEmptyNoDownloads =>
      'লিঙ্ক যোগ করুন, যেকোনো অ্যাপ থেকে শেয়ার করুন, বা Magnet লিঙ্ক খুলুন।';

  @override
  String get dashboardAllFinished => 'সব ডাউনলোড সম্পূর্ণ হয়েছে।';

  @override
  String get dashboardAddTitle => 'ডাউনলোড যোগ করুন';

  @override
  String get dashboardAddSubtitle => 'লিঙ্ক, Magnet লিঙ্ক বা .torrent ফাইল';

  @override
  String get dashboardPasteLinkTip => 'লিঙ্ক পেস্ট করুন';

  @override
  String get dashboardDownloadedToday => 'আজ ডাউনলোড হয়েছে';

  @override
  String dashboardFilesFinished(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ফাইল সম্পূর্ণ',
      one: 'ফাইল সম্পূর্ণ',
    );
    return '$_temp0';
  }

  @override
  String get dashboardFastestLastMinute => 'গত এক মিনিটে সবচেয়ে দ্রুত';

  @override
  String get shellTorrentAdded => 'টরেন্ট যোগ হয়েছে';

  @override
  String get shellTabDashboard => 'ড্যাশবোর্ড';

  @override
  String get shellTabDownloads => 'ডাউনলোড';

  @override
  String get shellTabSpeedTest => 'স্পিড টেস্ট';

  @override
  String get widgetsFileTag => 'ফাইল';

  @override
  String get chartNow => 'এখন';

  @override
  String get gaugeOneGigabit => '1G';

  @override
  String get storeUnnamedDownload => 'ডাউনলোড';

  @override
  String get nativePhoneName => 'ফোন';

  @override
  String notificationDownloadingName(String name) {
    return '$name ডাউনলোড হচ্ছে';
  }

  @override
  String notificationDownloadingFiles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countটি ফাইল ডাউনলোড হচ্ছে',
      one: '$countটি ফাইল ডাউনলোড হচ্ছে',
    );
    return '$_temp0';
  }

  @override
  String notificationWaiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countটি অপেক্ষায়',
      one: '$countটি অপেক্ষায়',
    );
    return '$_temp0';
  }

  @override
  String notificationPaused(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countটি পজ করা আছে',
      one: '$countটি পজ করা আছে',
    );
    return '$_temp0';
  }

  @override
  String get notificationFinished => 'ডাউনলোড সম্পূর্ণ হয়েছে';

  @override
  String get notificationTapToOpen => 'খুলতে ট্যাপ করুন';

  @override
  String notificationTimeLeft(String time) {
    return '$time বাকি';
  }

  @override
  String get notificationPauseAll => 'সব পজ করুন';

  @override
  String get notificationResumeAll => 'সব আবার শুরু করুন';

  @override
  String get notificationChannelProgress => 'ডাউনলোড';

  @override
  String get notificationChannelProgressAbout => 'ফাইল ডাউনলোডের অগ্রগতি';

  @override
  String get notificationChannelDone => 'সম্পূর্ণ';

  @override
  String get notificationChannelDoneAbout => 'ডাউনলোড সম্পূর্ণ হলে';

  @override
  String get settingsGroupDownloads => 'ডাউনলোড';

  @override
  String get settingsDownloadFolder => 'ডাউনলোড ফোল্ডার';

  @override
  String get settingsSpeedLimit => 'স্পিড সীমা';

  @override
  String settingsLimitEach(String speed) {
    return 'প্রতিটি ডাউনলোডে $speed';
  }

  @override
  String settingsLimitAll(String speed) {
    return 'সব ডাউনলোড মিলিয়ে $speed';
  }

  @override
  String get settingsConnections => 'কানেকশন';

  @override
  String settingsConnsValue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'প্রতিটি নেটওয়ার্কে $countটি',
      one: 'প্রতিটি নেটওয়ার্কে $countটি',
    );
    return '$_temp0';
  }

  @override
  String get settingsDownloadsAtOnce => 'একসাথে ডাউনলোড';

  @override
  String settingsAtOnceValue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'একসাথে $countটি',
      one: 'একসাথে $countটি',
    );
    return '$_temp0';
  }

  @override
  String get settingsNetworks => 'নেটওয়ার্ক';

  @override
  String get settingsNetworksBoth => 'ওয়াই-ফাই আর মোবাইল ডেটা একসাথে';

  @override
  String get settingsGroupApp => 'অ্যাপ';

  @override
  String get settingsNotifications => 'বিজ্ঞপ্তি';

  @override
  String get settingsNotifyAll => 'অগ্রগতি এবং ডাউনলোড সম্পূর্ণ হলে';

  @override
  String get settingsNotifyProgressOnly => 'শুধু অগ্রগতি';

  @override
  String get settingsTheme => 'থিম';

  @override
  String get settingsThemeLight => 'হালকা';

  @override
  String get settingsThemeBlack => 'কালো';

  @override
  String get settingsSpeedHistory => 'স্পিডের ইতিহাস';

  @override
  String get settingsSpeedHistoryValue =>
      'প্রতিটি ডাউনলোডের গ্রাফ, শুধু এই ফোনেই রাখা';

  @override
  String get settingsCopiedLinks => 'কপি করা লিঙ্ক';

  @override
  String get settingsCopiedLinksValue =>
      'কপি করা লিঙ্ক দিয়ে \"ডাউনলোড যোগ করুন\" খুলুন';

  @override
  String get settingsGroupTools => 'টুল';

  @override
  String get settingsSpeedTest => 'স্পিড টেস্ট';

  @override
  String get settingsSpeedTestValue => 'সব নেটওয়ার্ক একসাথে বা একটি আলাদা';

  @override
  String get settingsYourComputer => 'আপনার কম্পিউটার';

  @override
  String get settingsYourComputerValue =>
      'আপনার কম্পিউটারের Rustium-এ লিঙ্ক পাঠান';

  @override
  String get settingsGroupVideoSites => 'ভিডিও সাইট';

  @override
  String get settingsAbout => 'সম্পর্কে';

  @override
  String get settingsAboutValue => 'ভার্সন, rustium.app, এরপর কী আসছে';

  @override
  String get settingsClearHistoryTitle => 'স্পিডের ইতিহাস সাফ করবেন?';

  @override
  String get settingsClearHistoryBody =>
      'প্রতিটি ডাউনলোডের গ্রাফ এই ফোন থেকে মুছে যাবে। আপনার ডাউনলোডগুলো থেকে যাবে।';

  @override
  String get settingsThisPhone => 'এই ফোন';

  @override
  String get settingsVideoUpdating => 'ভিডিও সাপোর্ট আপডেট হচ্ছে';

  @override
  String get settingsVideoUpdate => 'ভিডিও সাপোর্ট আপডেট করুন';

  @override
  String get settingsVideoUpdateValue =>
      'সাইট প্রায়ই বদলায়। কোনোটি কাজ না করলে আপডেট করুন।';

  @override
  String get settingsVideoUpToDate => 'আপ-টু-ডেট আছে';

  @override
  String settingsVideoUpdateFailed(String error) {
    return 'আপডেট করা যায়নি: $error';
  }

  @override
  String get settingsFolderSavedIn => 'ফাইল সেভ হয় এখানে';

  @override
  String get settingsFolderPublicNote =>
      'Files অ্যাপে ডাউনলোড > Rustium-এ এগুলো পাবেন। ছবি ও ভিডিও আপনার গ্যালারিতেও দেখা যায়।';

  @override
  String get settingsFolderPrivateNote =>
      'এই ফোন এগুলো অ্যাপের নিজস্ব ফোল্ডারে রাখে। অন্য কোথাও নিতে, সম্পূর্ণ হওয়া ডাউনলোডে \"পাঠান\" ব্যবহার করুন।';

  @override
  String get settingsNotifyProgress => 'অগ্রগতি';

  @override
  String get settingsNotifyProgressValue =>
      'ডাউনলোডের সময় সবসময় দেখায়, যাতে অ্যাপ বন্ধ থাকলেও ফোন ডাউনলোড চালিয়ে যায়';

  @override
  String get settingsNotifyDone => 'ডাউনলোড সম্পূর্ণ হলে';

  @override
  String get settingsNotifyPhoneSettings => 'ফোনের বিজ্ঞপ্তি সেটিংস';

  @override
  String get tuningLimitSubtitle => 'কল আর ফোনের বাকি কাজের জন্য জায়গা রাখুন';

  @override
  String get tuningNoLimitNote =>
      'আপনার নেটওয়ার্ক যত দ্রুত দেয়, ডাউনলোড তত দ্রুত চলে';

  @override
  String get tuningEachTitle => 'প্রতিটি ডাউনলোড';

  @override
  String get tuningEachNote =>
      'প্রতিটি ডাউনলোড একই সীমা পায়। কোনো একটির সীমা তার নিজের স্ক্রিনে বদলান।';

  @override
  String get tuningAllTitle => 'সব ডাউনলোড একসাথে';

  @override
  String get tuningAllNote => 'একটিই সীমা, যা সব ডাউনলোড ভাগ করে নেয়';

  @override
  String get tuningLimitEach => 'প্রতিটি ডাউনলোডের সীমা';

  @override
  String get tuningLimitAll => 'সব ডাউনলোডের সীমা';

  @override
  String tuningLimitUnits(String kb, String mb) {
    return '$kb বা $mb, যে ইউনিটে আপনি স্পিড দেখেন';
  }

  @override
  String get tuningUploadTitle => 'টরেন্টের আপলোড সীমা';

  @override
  String get tuningUploadNote =>
      'টরেন্ট ডাউনলোডের সময় ফোন তার অংশ অন্যদেরও পাঠায়। এটি পাঠানোর স্পিড সীমিত করে।';

  @override
  String get tuningConnsSubtitle => 'একসাথে আনা অংশ';

  @override
  String get tuningConnsBody =>
      'ওয়েব ডাউনলোড কয়েকটি অংশে ভাগ হয়, যা আপনার প্রতিটি নেটওয়ার্কে একাধিক কানেকশনে একসাথে আসে। বেশি হলে দ্রুত হতে পারে; কিছু সার্ভার অল্প কয়েকটিই দেয়।';

  @override
  String get tuningConnsCardTitle => 'প্রতিটি নেটওয়ার্কে';

  @override
  String tuningConnsNote(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'সব মিলিয়ে সর্বোচ্চ $countটি। চলমান ডাউনলোড পরের বার কানেক্ট হলে এটি নেবে।',
      one:
          'সব মিলিয়ে সর্বোচ্চ $countটি। চলমান ডাউনলোড পরের বার কানেক্ট হলে এটি নেবে।',
    );
    return '$_temp0';
  }

  @override
  String get tuningConnsTypeTitle => 'প্রতিটি নেটওয়ার্কে কানেকশন';

  @override
  String tuningConnsStart(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'শুরুতে $countটি থাকে।',
      one: 'শুরুতে $countটি থাকে।',
    );
    return '$_temp0';
  }

  @override
  String get tuningAtOnceSubtitle => 'বাকিগুলো নিজের পালার অপেক্ষায় থাকে';

  @override
  String get tuningAtOnceBody =>
      'এই সংখ্যার বেশি ডাউনলোড লাইনে অপেক্ষা করে, আর অন্যগুলো শেষ হলে শুরু হয়। লাইন এড়াতে কোনো ডাউনলোড টিপে ধরে রাখুন এবং \"এখনই শুরু করুন\" বেছে নিন।';

  @override
  String get tuningAtOnceCardTitle => 'একসাথে চলবে';

  @override
  String get tuningAtOnceNote =>
      'সঙ্গে সঙ্গে বদলায়। সংখ্যায় ট্যাপ করে নিজে লিখুন।';

  @override
  String get aboutVisit => 'rustium.app দেখুন';

  @override
  String get aboutVisitTip => 'আপনার ব্রাউজারে rustium.app খোলে';

  @override
  String get aboutVersion => 'ভার্সন';

  @override
  String get aboutEdition => 'এডিশন';

  @override
  String get aboutEditionFull => 'পূর্ণ: ওয়েব, টরেন্ট ও ভিডিও সাইট';

  @override
  String get aboutEditionPlay => 'Google Play: ওয়েব ও টরেন্ট';

  @override
  String get aboutEditionIphone =>
      'iPhone: ওয়েব ডাউনলোড, আপনার কম্পিউটার, AirPlay';

  @override
  String get aboutOpenSource => 'ফ্রি ও ওপেন সোর্স';

  @override
  String get aboutOpenSourceValue => 'Apache-2.0। Rust দিয়ে তৈরি।';

  @override
  String get aboutPrivate => 'ব্যক্তিগত';

  @override
  String get aboutPrivateValue =>
      'আপনার সম্পর্কে কিছুই সংগ্রহ করা হয় না, কোথাও পাঠানোও হয় না।';

  @override
  String get aboutPeerCountries => 'পিয়ারদের দেশ';

  @override
  String get aboutPeerCountriesValue =>
      'DB-IP (db-ip.com)-এর IP to Country Lite, CC BY 4.0';

  @override
  String get aboutLicences => 'ওপেন সোর্স লাইসেন্স';

  @override
  String get aboutComingNext => 'এরপর আসছে';

  @override
  String get aboutNextBody =>
      'এই পরিবারের পরের অ্যাপ। খবর পেতে rustium.app দেখুন।';

  @override
  String get networksSubtitle =>
      'প্রতিটি ডাউনলোড আপনার চালু রাখা সব নেটওয়ার্ক ব্যবহার করে';

  @override
  String get networksTotalCaption => 'এই মুহূর্তে সব নেটওয়ার্ক একসাথে';

  @override
  String get networksNotConnected => 'কানেক্ট করা নেই';

  @override
  String get networksStarting => 'চালু হচ্ছে';

  @override
  String get networksMobileOff => 'বন্ধ, নিচে চালু করুন';

  @override
  String get networksEthernetHint => 'USB-C ইথারনেট অ্যাডাপ্টার লাগান';

  @override
  String get networksMobileWithWifi => 'ওয়াই-ফাইয়ের সাথে মোবাইল ডেটা';

  @override
  String get networksMobileWithWifiBody =>
      'ওয়াই-ফাইয়ের পাশাপাশি মোবাইল ডেটাও চালু রাখে, যাতে দুটো মিলে ডাউনলোড করে। এতে আপনার ডেটা প্ল্যান খরচ হয়।';

  @override
  String get networksNoMobileData => 'এই ফোনে মোবাইল ডেটা নেই।';

  @override
  String get networksStopMobile => 'মোবাইল ডেটা ব্যবহার বন্ধ করুন';

  @override
  String get networksUseMobileToo => 'মোবাইল ডেটাও ব্যবহার করুন';

  @override
  String get networksFootnote =>
      'ফোন একবারে একটিই ওয়াই-ফাই নেটওয়ার্কে যুক্ত হয়, তাই দুটি ওয়াই-ফাই নেটওয়ার্ক মিলে একটি ডাউনলোড করতে পারে না। ওয়াই-ফাই, মোবাইল ডেটা আর ইথারনেট পারে।';

  @override
  String networksStopUsing(String network) {
    return '$network ব্যবহার বন্ধ করুন';
  }

  @override
  String networksUse(String network) {
    return '$network ব্যবহার করুন';
  }

  @override
  String get speedPickerTypeSpeed => 'স্পিড লিখুন';

  @override
  String get speedPickerLimitOn => 'সীমা চালু';

  @override
  String get speedPickerHintOn =>
      'চাকা ঘোরান, অথবা সংখ্যায় ট্যাপ করে নিজে লিখুন।';

  @override
  String get speedPickerHintOff => 'স্পিড সেট করতে সীমা চালু করুন।';

  @override
  String wheelNumberRange(String min, String max) {
    return '$min থেকে $max-এর মধ্যে একটি সংখ্যা';
  }

  @override
  String get wheelTypeNumber => 'একটি সংখ্যা লিখুন';

  @override
  String get shareTitle => 'আপনার স্পিড শেয়ার করুন';

  @override
  String get shareSubtitle => 'আপনার স্টোরি বা ফিডের জন্য একটি ছবি';

  @override
  String get shareShape => 'আকার';

  @override
  String get shareStory => 'স্টোরি';

  @override
  String get shareSquare => 'চৌকো';

  @override
  String get shareResults => 'কার্ডে ফলাফল';

  @override
  String get shareEvery => 'সব ফলাফল';

  @override
  String get shareAllTogether => 'সব একসাথে';

  @override
  String get shareAllNetworks => 'সব নেটওয়ার্ক একসাথে';

  @override
  String get shareSpeedTest => 'স্পিড টেস্ট';

  @override
  String get shareMaking => 'ছবি তৈরি হচ্ছে';

  @override
  String get shareButtonTip => 'সোশ্যাল মিডিয়া বা চ্যাটে শেয়ার করুন';

  @override
  String shareFailed(String error) {
    return 'ছবি তৈরি করা যায়নি: $error';
  }

  @override
  String get speedTestTitle => 'স্পিড টেস্ট';

  @override
  String get speedTestSubtitle => 'আপনার নেটওয়ার্ক আসলে কত দ্রুত';

  @override
  String get speedTestAllTogether => 'সব একসাথে';

  @override
  String get speedTestChooseHow =>
      'কীভাবে টেস্ট করবেন বেছে নিন, তারপর শুরু করুন';

  @override
  String get speedTestTapStart => 'মাপতে \"শুরু করুন\" ট্যাপ করুন';

  @override
  String speedTestResult(String network) {
    return 'ফলাফল: $network';
  }

  @override
  String speedTestSpeedForDownloads(String speed) {
    return 'ডাউনলোডের জন্য $speed';
  }

  @override
  String speedTestMobileDataUse(int megabytes) {
    String _temp0 = intl.Intl.pluralLogic(
      megabytes,
      locale: localeName,
      other:
          'মোবাইল ডেটায় টেস্ট করলে আপনার প্ল্যানের সর্বোচ্চ $megabytes MB খরচ হয়।',
      one:
          'মোবাইল ডেটায় টেস্ট করলে আপনার প্ল্যানের সর্বোচ্চ $megabytes MB খরচ হয়।',
    );
    return '$_temp0';
  }

  @override
  String get speedTestStop => 'থামান';

  @override
  String get speedTestStopTip => 'টেস্ট থামান';

  @override
  String get speedTestStart => 'শুরু করুন';

  @override
  String get speedTestAgain => 'আবার টেস্ট করুন';

  @override
  String get speedTestStartTip => 'টেস্ট শুরু করুন';

  @override
  String get speedTestShare => 'ফলাফল শেয়ার করুন';

  @override
  String get speedTestShareTip => 'ছবি হিসেবে শেয়ার করুন';

  @override
  String get speedTestFootnote =>
      'Cloudflare-এর স্পিড টেস্ট সার্ভারে মাপা। ফলাফল ফোন, তার স্টোরেজ আর দিনের সময়ের ওপর নির্ভর করে।';

  @override
  String get speedTestEveryNetwork => 'প্রতিটি নেটওয়ার্ক';

  @override
  String get speedTestEveryNetworkSub => 'আলাদাভাবে, তারপর সব একসাথে';

  @override
  String get speedTestOneNetwork => 'একটি নেটওয়ার্ক';

  @override
  String get speedTestOneNetworkSub => 'কোনটি, বেছে নিন';

  @override
  String speedTestJump(int percent) {
    return 'একা সবচেয়ে দ্রুতটির চেয়ে +$percent%';
  }

  @override
  String get speedTestForDownloads => 'ডাউনলোডের জন্য';

  @override
  String get speedTestNoInternet => 'এই নেটওয়ার্কে ইন্টারনেটে পৌঁছানো যায়নি।';

  @override
  String addCouldNotReadVideo(String error) {
    return 'এই ভিডিওর তথ্য পাওয়া যায়নি: $error';
  }

  @override
  String get addVideoTitle => 'ভিডিও';

  @override
  String get addTitle => 'ডাউনলোড যোগ করুন';

  @override
  String get addWayLink => 'লিঙ্ক';

  @override
  String get addWayLinkFilesVideos => 'ফাইল ও ভিডিও';

  @override
  String get addWayLinkAnyFile => 'যেকোনো ফাইল';

  @override
  String get addWayMagnet => 'Magnet';

  @override
  String get addWayTorrentFile => 'টরেন্ট ফাইল';

  @override
  String get addHintTorrent =>
      'এটি টরেন্ট। যাঁরা এটি ভাগ করছেন, তাঁদের কাছ থেকে ডাউনলোড হয়।';

  @override
  String get addHintMagnet => 'magnet: দিয়ে শুরু হওয়া লিঙ্ক পেস্ট করুন';

  @override
  String get addHintWebFile =>
      'ওয়েবের একটি ফাইল। একসাথে কয়েকটি কানেকশনে ডাউনলোড হয়।';

  @override
  String get addReadingVideo => 'ভিডিওর তথ্য আনা হচ্ছে';

  @override
  String get addHintVideoPage => 'ভিডিও পেজ। নিচে কোয়ালিটি বেছে নিন।';

  @override
  String get addHintPageNotFile => 'এটি পেজ, ফাইল নয়। শুধু পেজটিই সেভ হবে।';

  @override
  String get addHintMovedToMagnet =>
      'এটি Magnet লিঙ্ক: তাই Magnet-এ সরানো হয়েছে।';

  @override
  String get addHintLinks => 'লিঙ্ক https:// দিয়ে শুরু হয়';

  @override
  String get addPasteLink => 'লিঙ্ক পেস্ট করুন';

  @override
  String get addWorking => 'চলছে';

  @override
  String get addChooseTorrent => '.torrent ফাইল বেছে নিন';

  @override
  String get addChooseTorrentSub =>
      'ডাউনলোড, Files বা ফাইল রাখে এমন যেকোনো অ্যাপ থেকে';

  @override
  String get addOpenFromOtherApp =>
      'অন্য অ্যাপ থেকেও .torrent ফাইল খুলতে পারেন: সেখানে Rustium দেখাবে।';

  @override
  String get addFormatBest => 'সেরা';

  @override
  String get addFormatBestSub => 'সবচেয়ে ভালো কোয়ালিটি';

  @override
  String get addFormatAudio => 'শুধু অডিও';

  @override
  String get addFormatAudioSub => 'শুধু শব্দ, ছবি নয়';

  @override
  String computerSentTo(String name) {
    return '$name-এ পাঠানো হয়েছে';
  }

  @override
  String get computerTitle => 'আপনার কম্পিউটার';

  @override
  String get computerSubtitle => 'আপনার কম্পিউটারের Rustium-এ লিঙ্ক পাঠান';

  @override
  String get computerForget => 'এই কম্পিউটার ভুলে যান';

  @override
  String get computerNeedsUpdate =>
      'এর জন্য আপনার কম্পিউটারে Rustium Downloader-এর পরের আপডেট লাগবে। সেটি এলে পেয়ার করতে কয়েক সেকেন্ড লাগবে।';

  @override
  String get computerStep1 =>
      'আপনার কম্পিউটারে Rustium Downloader খুলুন, \"আপনার ফোন\" চাপুন, তারপর \"ফোন পেয়ার করুন\" বেছে নিন।';

  @override
  String get computerStep1Sub => 'Mac বা Windows, এই ফোনের একই ওয়াই-ফাইয়ে।';

  @override
  String get computerStep2 => 'একটি কোড দেখা যাবে।';

  @override
  String get computerStep2Sub => 'কোডটি একবারই, 10 মিনিটের জন্য কাজ করে।';

  @override
  String get computerStep3 =>
      'ফোনের ক্যামেরা এর দিকে ধরুন, তারপর যে লিঙ্ক দেখা যাবে তাতে ট্যাপ করুন।';

  @override
  String get computerStep3Sub =>
      'Rustium এখানে খুলবে এবং দুটি পেয়ার হয়ে যাবে। কিছুই ইন্টারনেট দিয়ে যায় না।';

  @override
  String get computerPastePairingLink => 'অথবা পেয়ারিং লিঙ্ক পেস্ট করুন';

  @override
  String get computerPair => 'পেয়ার করুন';

  @override
  String get computerConnecting => 'কানেক্ট হচ্ছে';

  @override
  String computerDownloadingCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countটি ডাউনলোড হচ্ছে',
      one: '$countটি ডাউনলোড হচ্ছে',
    );
    return '$_temp0';
  }

  @override
  String get computerSendLinkHint => 'কম্পিউটারে লিঙ্ক পাঠান';

  @override
  String get computerPasteLink => 'লিঙ্ক পেস্ট করুন';

  @override
  String get computerSending => 'পাঠানো হচ্ছে';

  @override
  String get computerSendTip => 'কম্পিউটারে পাঠান';

  @override
  String get computerOnTheComputer => 'কম্পিউটারে';

  @override
  String computerSizeOf(String done, String total) {
    return '$total-এর মধ্যে $done';
  }

  @override
  String computerTimeLeft(String time) {
    return '$time বাকি';
  }

  @override
  String get computerPauseTip => 'কম্পিউটারে পজ করুন';

  @override
  String get computerResumeTip => 'কম্পিউটারে আবার শুরু করুন';

  @override
  String tvDidNotStart(String error) {
    return 'ওই টিভিতে চালু হয়নি: $error';
  }

  @override
  String get tvTitle => 'স্ক্রিনে পাঠান';

  @override
  String get tvLooking => 'আপনার ওয়াই-ফাইয়ে টিভি খোঁজা হচ্ছে';

  @override
  String get tvFound => 'আপনার ওয়াই-ফাইয়ে থাকা টিভি';

  @override
  String get tvExplainer =>
      'স্মার্ট টিভি, Fire TV এবং নেটওয়ার্ক থেকে চালাতে পারে এমন অন্য স্ক্রিন এখানে দেখা যায়।';

  @override
  String get tvStopTip => 'এই টিভিতে থামান';

  @override
  String get tvStop => 'থামান';

  @override
  String tvPlayOn(String name) {
    return '$name-এ চালান';
  }

  @override
  String get tvPlay => 'চালান';

  @override
  String get tvOtherDevice => 'ল্যাপটপ, ট্যাবলেট বা অন্য ফোন';

  @override
  String get tvScanOrType =>
      'অন্য ডিভাইসের ক্যামেরা দিয়ে কোডটি স্ক্যান করুন, বা তার ব্রাউজারে লিঙ্কটি লিখুন। দুটিকেই এই ওয়াই-ফাইয়ে থাকতে হবে।';

  @override
  String get tvTypeExactly => 'ঠিক এভাবেই লিখুন, http:// দিয়ে শুরু করে';

  @override
  String get tvCopyLink => 'লিঙ্ক কপি করুন';

  @override
  String get tvLinkCopied => 'লিঙ্ক কপি হয়েছে';

  @override
  String get tvSendLink => 'লিঙ্ক পাঠান';

  @override
  String get tvSendLinkTip => 'লিঙ্কটি অন্য ডিভাইসে পাঠান';

  @override
  String get addLookForVideo => 'এই পেজে ভিডিও খুঁজুন';

  @override
  String get addLookForVideoTip =>
      'yt-dlp-কে জিজ্ঞেস করুন, এই পেজে ডাউনলোড করার মতো ভিডিও আছে কি না';

  @override
  String get addSubtitles => 'সাবটাইটেল';

  @override
  String get addSubtitlesOff => 'বন্ধ';

  @override
  String get addSubtitlesOffTip => 'কোনো সাবটাইটেল নয়';

  @override
  String get addSubtitlesAutoTip => 'সাইট নিজে কথা শুনে তৈরি করেছে';

  @override
  String get addSubtitlesFileTip => 'ভিডিও ফাইলের ভেতরে রাখা হয়';

  @override
  String get addFormatMp3Tip => 'শুধু অডিও, mp3 ফাইল হিসেবে';

  @override
  String get addFormatM4aTip => 'শুধু অডিও, m4a ফাইল হিসেবে (কোয়ালিটি কমে না)';

  @override
  String get settingsJustAsk => 'জিজ্ঞেস করুন';

  @override
  String get settingsJustAskValue => 'শুধু ইংরেজি কমান্ড সমর্থিত';

  @override
  String get computerNoAnswer =>
      'কম্পিউটার সাড়া দেয়নি। এটি কি একই ওয়াই-ফাইয়ে আছে, আর Rustium Downloader খোলা আছে?';

  @override
  String get computerForgotten =>
      'কম্পিউটার আর এই ফোনটিকে চেনে না। আবার পেয়ার করুন।';

  @override
  String get computerNeedsNewer =>
      'এটি ব্যবহার করতে কম্পিউটারে Rustium Downloader আপডেট করুন।';

  @override
  String get computerNotACode => 'এটি Rustium-এর পেয়ারিং কোড নয়।';

  @override
  String get computerPhoneTooOld =>
      'এই কম্পিউটারের সঙ্গে পেয়ার করতে এই ফোনে Rustium Downloader আপডেট করুন।';

  @override
  String get computerRememberHint =>
      'কম্পিউটারে Rustium Downloader বন্ধ হওয়ার পরও পেয়ারিং রাখতে, স্ক্যান করার আগে সেখানে \"এই ফোনটি মনে রাখুন\" টিক দিন।';

  @override
  String get streamPickTitle => 'কী স্ট্রিম করবেন বেছে নিন';

  @override
  String get streamPickNone => 'এখনও কিছু বেছে নেওয়া হয়নি';

  @override
  String streamPicked(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countটি ফাইল বেছে নেওয়া হয়েছে, এই ক্রমে চলবে',
      one: '$countটি ফাইল বেছে নেওয়া হয়েছে, এই ক্রমে চলবে',
    );
    return '$_temp0';
  }

  @override
  String get streamSelectedVideo => '1টি ভিডিও বেছে নেওয়া হয়েছে';

  @override
  String get streamSelectedSong => '1টি গান বেছে নেওয়া হয়েছে';

  @override
  String get streamSelectedFile => '1টি ফাইল বেছে নেওয়া হয়েছে';

  @override
  String streamSelectedPhotos(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countটি ছবি বেছে নেওয়া হয়েছে',
      one: '$countটি ছবি বেছে নেওয়া হয়েছে',
    );
    return '$_temp0';
  }

  @override
  String get streamStartVideo => 'ভিডিও স্ট্রিম করুন';

  @override
  String get streamStartSong => 'গান স্ট্রিম করুন';

  @override
  String get streamStartFile => 'ফাইল স্ট্রিম করুন';

  @override
  String streamStartPhotos(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countটি ছবি স্ট্রিম করুন',
      one: '$countটি ছবি স্ট্রিম করুন',
    );
    return '$_temp0';
  }

  @override
  String streamStartAll(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countটি ফাইল স্ট্রিম করুন',
      one: '$countটি ফাইল স্ট্রিম করুন',
    );
    return '$_temp0';
  }

  @override
  String get streamStartTip => 'স্ট্রিমিং শুরু করুন';

  @override
  String get streamCancel => 'বাতিল করুন';

  @override
  String get streamCancelTip => 'স্ট্রিম মোড থেকে বের হন';

  @override
  String streamShareFileFailed(String name) {
    return '$name স্ট্রিম করা যায়নি';
  }

  @override
  String streamPhotosTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countটি ছবি',
      one: '$countটি ছবি',
    );
    return '$_temp0';
  }

  @override
  String streamFilesTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countটি ফাইল',
      one: '$countটি ফাইল',
    );
    return '$_temp0';
  }

  @override
  String get streamStart => 'স্ট্রিম করুন';

  @override
  String get streamPickHint =>
      'টিভি বা অন্য স্ক্রিনে যা চালাতে চান, যে ক্রমে চান সেই ক্রমে ট্যাপ করুন। সরাতে আবার ট্যাপ করুন।';
}
