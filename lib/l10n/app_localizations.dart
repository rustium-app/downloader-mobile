import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_bn.dart';
import 'app_localizations_de.dart';
import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
import 'app_localizations_fr.dart';
import 'app_localizations_hi.dart';
import 'app_localizations_id.dart';
import 'app_localizations_ja.dart';
import 'app_localizations_pt.dart';
import 'app_localizations_ru.dart';
import 'app_localizations_ta.dart';
import 'app_localizations_te.dart';
import 'app_localizations_tr.dart';
import 'app_localizations_vi.dart';
import 'app_localizations_zh.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('bn'),
    Locale('de'),
    Locale('en'),
    Locale('es'),
    Locale('fr'),
    Locale('hi'),
    Locale('id'),
    Locale('ja'),
    Locale('pt'),
    Locale('ru'),
    Locale('ta'),
    Locale('te'),
    Locale('tr'),
    Locale('vi'),
    Locale('zh'),
  ];

  /// This language's own name, shown in Settings > Language.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageName;

  /// The decimal separator for numbers like 1.5 (a comma in many languages).
  ///
  /// In en, this message translates to:
  /// **'.'**
  String get decimalPoint;

  /// Bytes, after a number: 512 B.
  ///
  /// In en, this message translates to:
  /// **'B'**
  String get unitB;

  /// Kilobytes, after a number.
  ///
  /// In en, this message translates to:
  /// **'KB'**
  String get unitKB;

  /// Megabytes, after a number.
  ///
  /// In en, this message translates to:
  /// **'MB'**
  String get unitMB;

  /// Gigabytes, after a number.
  ///
  /// In en, this message translates to:
  /// **'GB'**
  String get unitGB;

  /// Terabytes, after a number.
  ///
  /// In en, this message translates to:
  /// **'TB'**
  String get unitTB;

  /// A speed unit made from a size unit, e.g. MB/s.
  ///
  /// In en, this message translates to:
  /// **'{unit}/s'**
  String perSecond(String unit);

  /// Megabits per second, used only in the speed test.
  ///
  /// In en, this message translates to:
  /// **'Mbps'**
  String get unitMbps;

  /// Milliseconds, for ping.
  ///
  /// In en, this message translates to:
  /// **'ms'**
  String get unitMs;

  /// Shown instead of a size when the server does not say how big a file is.
  ///
  /// In en, this message translates to:
  /// **'Unknown size'**
  String get unknownSize;

  /// A short time in seconds.
  ///
  /// In en, this message translates to:
  /// **'{s} s'**
  String durationSeconds(int s);

  /// A time in minutes, short.
  ///
  /// In en, this message translates to:
  /// **'{m} min'**
  String durationMinutes(int m);

  /// Minutes and seconds, short.
  ///
  /// In en, this message translates to:
  /// **'{m} min {s} s'**
  String durationMinutesSeconds(int m, int s);

  /// A time in hours, short.
  ///
  /// In en, this message translates to:
  /// **'{h} h'**
  String durationHours(int h);

  /// Hours and minutes, short.
  ///
  /// In en, this message translates to:
  /// **'{h} h {m} min'**
  String durationHoursMinutes(int h, int m);

  /// When something was added: less than a minute ago.
  ///
  /// In en, this message translates to:
  /// **'Just now'**
  String get agoJustNow;

  /// When something was added, minutes ago.
  ///
  /// In en, this message translates to:
  /// **'{m} min ago'**
  String agoMinutes(int m);

  /// When something was added, hours ago.
  ///
  /// In en, this message translates to:
  /// **'{h} h ago'**
  String agoHours(int h);

  /// When something was added: yesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get agoYesterday;

  /// When something was added, days ago.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day ago} other{{count} days ago}}'**
  String agoDays(int count);

  /// Button that closes a dialog without changing anything.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get commonCancel;

  /// Tooltip of the back arrow.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get commonBack;

  /// Button that sets a typed number.
  ///
  /// In en, this message translates to:
  /// **'Set'**
  String get commonSet;

  /// Button that empties a field or clears history.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get commonClear;

  /// Button: finished.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get commonDone;

  /// The Settings screen.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get commonSettings;

  /// No speed limit.
  ///
  /// In en, this message translates to:
  /// **'No limit'**
  String get commonNoLimit;

  /// Automatic choice (for connections).
  ///
  /// In en, this message translates to:
  /// **'Auto'**
  String get commonAuto;

  /// Opens a finished file.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get commonOpen;

  /// Passes a file to another app or person (not social media).
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get commonSend;

  /// Posts a result picture to social media or a chat.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get commonShare;

  /// Removes a download from the list.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get commonRemove;

  /// Pauses a download.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get commonPause;

  /// Continues a paused download.
  ///
  /// In en, this message translates to:
  /// **'Resume'**
  String get commonResume;

  /// Adds a new download.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get commonAdd;

  /// Pastes a copied link.
  ///
  /// In en, this message translates to:
  /// **'Paste'**
  String get commonPaste;

  /// The Wi-Fi network.
  ///
  /// In en, this message translates to:
  /// **'Wi-Fi'**
  String get commonWifi;

  /// The phone's mobile data network.
  ///
  /// In en, this message translates to:
  /// **'Mobile data'**
  String get commonMobileData;

  /// A wired network.
  ///
  /// In en, this message translates to:
  /// **'Ethernet'**
  String get commonEthernet;

  /// Download (a direction or a speed).
  ///
  /// In en, this message translates to:
  /// **'Download'**
  String get commonDownload;

  /// Button on the Add screen that starts the download (a verb: download it now).
  ///
  /// In en, this message translates to:
  /// **'Download'**
  String get addDownloadButton;

  /// A percentage, e.g. 42%. Write it the way your language does (%42, 42 %).
  ///
  /// In en, this message translates to:
  /// **'{n}%'**
  String percentValue(int n);

  /// Upload (a direction or a speed).
  ///
  /// In en, this message translates to:
  /// **'Upload'**
  String get commonUpload;

  /// Network delay, in milliseconds.
  ///
  /// In en, this message translates to:
  /// **'Ping'**
  String get commonPing;

  /// Settings row and page title for the app's language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get settingsLanguage;

  /// Language choice: follow the phone's own language.
  ///
  /// In en, this message translates to:
  /// **'Same as the phone'**
  String get settingsLanguageSystem;

  /// Dashboard tile: bytes downloaded today.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get dashToday;

  /// Dashboard tile note: how long data was arriving today, e.g. 'In 4 min'.
  ///
  /// In en, this message translates to:
  /// **'In {time}'**
  String dashIn(String time);

  /// Dashboard tile title.
  ///
  /// In en, this message translates to:
  /// **'Last 7 days'**
  String get dashLast7Days;

  /// Dashboard tile note: on how many of the last 7 days anything downloaded.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{On 1 day} other{On {count} days}}'**
  String dashOnDays(int count);

  /// Dashboard tile title.
  ///
  /// In en, this message translates to:
  /// **'Average speed'**
  String get dashAverageSpeed;

  /// Note under the average speed: averaged only over time when data arrived.
  ///
  /// In en, this message translates to:
  /// **'Today, while busy'**
  String get dashWhileBusy;

  /// Dashboard tile title.
  ///
  /// In en, this message translates to:
  /// **'Peak speed'**
  String get dashPeakSpeed;

  /// Note under the peak speed.
  ///
  /// In en, this message translates to:
  /// **'Fastest today'**
  String get dashFastestToday;

  /// Dashboard tile title.
  ///
  /// In en, this message translates to:
  /// **'Time left'**
  String get dashTimeLeft;

  /// A tile's value when there is nothing to show.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get dashNone;

  /// Note under time left.
  ///
  /// In en, this message translates to:
  /// **'Nothing is running'**
  String get dashNothingRunning;

  /// Downloads running now.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 running} other{{count} running}}'**
  String dashRunning(int count);

  /// Downloads waiting their turn.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 waiting} other{{count} waiting}}'**
  String dashWaiting(int count);

  /// Dashboard tile title: time saved by splitting files into pieces (an upper bound).
  ///
  /// In en, this message translates to:
  /// **'Saved, at most'**
  String get dashSavedAtMost;

  /// Note under 'Saved, at most'.
  ///
  /// In en, this message translates to:
  /// **'By splitting files'**
  String get dashBySplitting;

  /// Dashboard tile title: connections open now.
  ///
  /// In en, this message translates to:
  /// **'Connections'**
  String get dashConnections;

  /// Note under connections: speed of each connection.
  ///
  /// In en, this message translates to:
  /// **'{speed} each'**
  String dashEach(String speed);

  /// Note under connections when none are open.
  ///
  /// In en, this message translates to:
  /// **'None open'**
  String get dashNoneOpen;

  /// Dashboard tile title.
  ///
  /// In en, this message translates to:
  /// **'Torrent peers'**
  String get dashTorrentPeers;

  /// Note under torrent peers.
  ///
  /// In en, this message translates to:
  /// **'No torrent running'**
  String get dashNoTorrent;

  /// Note under torrent peers.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{In 1 torrent} other{In {count} torrents}}'**
  String dashInTorrents(int count);

  /// Dashboard tile title.
  ///
  /// In en, this message translates to:
  /// **'Uploaded today'**
  String get dashUploadedToday;

  /// Note under uploaded today.
  ///
  /// In en, this message translates to:
  /// **'To torrent peers'**
  String get dashToPeers;

  /// Dashboard tile title: torrent bytes given back to other people for each one downloaded (the same words as the computer app).
  ///
  /// In en, this message translates to:
  /// **'Given back'**
  String get dashShareRatio;

  /// Note under 'Given back': the figure is per 1 byte downloaded.
  ///
  /// In en, this message translates to:
  /// **'Per 1 downloaded'**
  String get dashSentPerReceived;

  /// Dashboard tile title.
  ///
  /// In en, this message translates to:
  /// **'Busiest hour'**
  String get dashBusiestHour;

  /// Note under busiest hour when there was none.
  ///
  /// In en, this message translates to:
  /// **'In 24 hours'**
  String get dashIn24Hours;

  /// Dashboard tile title.
  ///
  /// In en, this message translates to:
  /// **'Added today'**
  String get dashAddedToday;

  /// Note under added today: downloads in the whole list.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 in the list} other{{count} in the list}}'**
  String dashInTheList(int count);

  /// Dashboard card title.
  ///
  /// In en, this message translates to:
  /// **'Downloaded over time'**
  String get dashOverTime;

  /// Note under 'Downloaded over time'.
  ///
  /// In en, this message translates to:
  /// **'{size} in the last 24 hours'**
  String dashLastHours(String size);

  /// Note under 'Downloaded over time'.
  ///
  /// In en, this message translates to:
  /// **'{size} in the last 7 days'**
  String dashLastDays(String size);

  /// Small switch: show the last 24 hours.
  ///
  /// In en, this message translates to:
  /// **'24 hours'**
  String get dashRange24Hours;

  /// Small switch: show the last 7 days.
  ///
  /// In en, this message translates to:
  /// **'7 days'**
  String get dashRange7Days;

  /// Dashboard card title: finished against failed downloads.
  ///
  /// In en, this message translates to:
  /// **'Results'**
  String get dashResults;

  /// Label beside the number of finished downloads.
  ///
  /// In en, this message translates to:
  /// **'Finished'**
  String get dashFinished;

  /// Label beside the number of failed or stuck downloads.
  ///
  /// In en, this message translates to:
  /// **'Failed or stuck'**
  String get dashFailedOrStuck;

  /// Note in the Results card.
  ///
  /// In en, this message translates to:
  /// **'Nothing finished yet'**
  String get dashNothingFinished;

  /// Note in the Results card.
  ///
  /// In en, this message translates to:
  /// **'Nothing is stuck'**
  String get dashNothingStuck;

  /// Note in the Results card when some failed or got stuck.
  ///
  /// In en, this message translates to:
  /// **'Some need a look'**
  String get dashSomeStuck;

  /// Dashboard card title.
  ///
  /// In en, this message translates to:
  /// **'Downloaded and left'**
  String get dashDownloadedAndLeft;

  /// Label beside the bytes downloaded.
  ///
  /// In en, this message translates to:
  /// **'Downloaded'**
  String get dashDownloaded;

  /// Label beside the bytes still to download.
  ///
  /// In en, this message translates to:
  /// **'Left to go'**
  String get dashLeftToGo;

  /// Note in 'Downloaded and left'.
  ///
  /// In en, this message translates to:
  /// **'Nothing left to download'**
  String get dashNothingLeft;

  /// Note in 'Downloaded and left' when nothing arrives.
  ///
  /// In en, this message translates to:
  /// **'Waiting for data'**
  String get dashWaitingForData;

  /// Note in 'Downloaded and left'.
  ///
  /// In en, this message translates to:
  /// **'About {time} at this speed'**
  String dashAboutLeft(String time);

  /// Dashboard card title: downloads added per day, by kind.
  ///
  /// In en, this message translates to:
  /// **'Added each day'**
  String get dashAddedEachDay;

  /// Shown when the chart is empty.
  ///
  /// In en, this message translates to:
  /// **'Nothing added in the last 7 days'**
  String get dashNothingAdded;

  /// Chart legend.
  ///
  /// In en, this message translates to:
  /// **'Videos'**
  String get dashKindVideo;

  /// Chart legend.
  ///
  /// In en, this message translates to:
  /// **'Music'**
  String get dashKindMusic;

  /// Chart legend.
  ///
  /// In en, this message translates to:
  /// **'Documents'**
  String get dashKindDocument;

  /// Chart legend.
  ///
  /// In en, this message translates to:
  /// **'Archives'**
  String get dashKindArchive;

  /// Chart legend.
  ///
  /// In en, this message translates to:
  /// **'Programs'**
  String get dashKindProgram;

  /// Chart legend.
  ///
  /// In en, this message translates to:
  /// **'Pictures'**
  String get dashKindImage;

  /// Chart legend.
  ///
  /// In en, this message translates to:
  /// **'Torrents'**
  String get dashKindTorrent;

  /// Chart legend.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get dashKindOther;

  /// Dashboard card title: hours of the day, last 7 days.
  ///
  /// In en, this message translates to:
  /// **'When you download'**
  String get dashWhenYouDownload;

  /// Note under that title.
  ///
  /// In en, this message translates to:
  /// **'Brighter hours moved more data'**
  String get dashBrighterHours;

  /// Dashboard card title: one ridge per minute.
  ///
  /// In en, this message translates to:
  /// **'Speed over the last 10 minutes'**
  String get dashRidgeTitle;

  /// Note under the ridges.
  ///
  /// In en, this message translates to:
  /// **'Higher means more time at that speed'**
  String get dashRidgeNote;

  /// Note when nothing downloaded lately.
  ///
  /// In en, this message translates to:
  /// **'Ridges build up while something downloads'**
  String get dashRidgeEmpty;

  /// Dashboard card title: websites downloads came from.
  ///
  /// In en, this message translates to:
  /// **'Where it came from'**
  String get dashWhereFrom;

  /// Shown when there are none yet.
  ///
  /// In en, this message translates to:
  /// **'Sites show up here'**
  String get dashSitesEmpty;

  /// Dashboard card title: bytes per network (Wi-Fi, mobile data).
  ///
  /// In en, this message translates to:
  /// **'By network'**
  String get dashByNetwork;

  /// Shown when there are none.
  ///
  /// In en, this message translates to:
  /// **'No network found'**
  String get dashNoNetwork;

  /// Heading of the three largest downloads.
  ///
  /// In en, this message translates to:
  /// **'Biggest downloads'**
  String get dashBiggest;

  /// Centre text on a download's screen when that download was removed.
  ///
  /// In en, this message translates to:
  /// **'This download is gone'**
  String get jobPageGone;

  /// Tooltip on the top-right button of a download's screen that opens every action for it. A keyboard shortcut follows it.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get jobPageMoreTip;

  /// State under the title of a finished download's screen. The file size follows it after a dot.
  ///
  /// In en, this message translates to:
  /// **'Finished'**
  String get jobPageFinished;

  /// State of a download that stopped with an error. Shows under the title of its screen and on its row in the list.
  ///
  /// In en, this message translates to:
  /// **'Stopped'**
  String get jobPageStopped;

  /// State under the title of a paused download's screen.
  ///
  /// In en, this message translates to:
  /// **'Paused at {percent}'**
  String jobPagePausedAt(String percent);

  /// State of a queued download, waiting until fewer downloads run at once. Shows on its screen and on its row in the list.
  ///
  /// In en, this message translates to:
  /// **'Waiting for a free slot'**
  String get jobPageWaitingSlot;

  /// State of a download while the app checks the parts already saved. Shows on its screen and on its row in the list.
  ///
  /// In en, this message translates to:
  /// **'Checking what is on disk'**
  String get jobPageChecking;

  /// State of a torrent while it looks for other people who share the file. Shows on its screen and on its row in the list.
  ///
  /// In en, this message translates to:
  /// **'Looking for people sharing it'**
  String get jobPageLookingForPeers;

  /// State of a download while it connects to the server. Shows on its screen and on its row in the list.
  ///
  /// In en, this message translates to:
  /// **'Connecting'**
  String get jobPageConnecting;

  /// State under the title of a running download's screen.
  ///
  /// In en, this message translates to:
  /// **'Downloading'**
  String get jobPageDownloading;

  /// How much of a file has come in so far, out of its whole size. Shows on a download's screen, its menu, its row in the list and in a torrent's file list.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total}'**
  String jobPageDoneOfTotal(String done, String total);

  /// Tooltip on the speed figure when the big speed graph is open: tapping makes the graph small again. Shows on a download's screen and on the Dashboard speed card.
  ///
  /// In en, this message translates to:
  /// **'Smaller graph'**
  String get jobPageSmallerGraph;

  /// Tooltip on the speed figure: tapping opens the big speed graph. Shows on a download's screen and on the Dashboard speed card.
  ///
  /// In en, this message translates to:
  /// **'Bigger graph'**
  String get jobPageBiggerGraph;

  /// Small note beside the speed on a download's screen: the big graph covers the whole download.
  ///
  /// In en, this message translates to:
  /// **'Whole download'**
  String get jobPageWholeDownload;

  /// Small note beside the speed on a download's screen: the big graph covers the last minute.
  ///
  /// In en, this message translates to:
  /// **'Last minute'**
  String get jobPageLastMinute;

  /// Small hint beside the speed on a download's screen: tap the speed to open the big graph.
  ///
  /// In en, this message translates to:
  /// **'Tap for the graph'**
  String get jobPageTapForGraph;

  /// Label of a fact on a download's screen: how long until it finishes.
  ///
  /// In en, this message translates to:
  /// **'Time left'**
  String get jobPageTimeLeft;

  /// Value of the Time left fact while the app does not yet know how long it will take.
  ///
  /// In en, this message translates to:
  /// **'Working it out'**
  String get jobPageWorkingItOut;

  /// Value of the Time left fact when the download is not running.
  ///
  /// In en, this message translates to:
  /// **'Not running'**
  String get jobPageNotRunning;

  /// Label of a fact on a download's screen: the file's size.
  ///
  /// In en, this message translates to:
  /// **'Size'**
  String get jobPageSize;

  /// Network connections a download uses at once. Label of a fact and title of a setting card on a download's screen, heading of its connection list, and label under the count on the Dashboard speed card.
  ///
  /// In en, this message translates to:
  /// **'Connections'**
  String get jobPageConnections;

  /// Value of the Connections fact on a download's screen: how many connections are open now.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 open} other{{count} open}}'**
  String jobPageConnectionsOpen(int count);

  /// Label of a fact on a download's screen: the networks (Wi-Fi, mobile data) that carried it.
  ///
  /// In en, this message translates to:
  /// **'Networks'**
  String get jobPageNetworks;

  /// Value of the Networks fact on a download's screen when no network has carried any of it yet.
  ///
  /// In en, this message translates to:
  /// **'None yet'**
  String get jobPageNoneYet;

  /// Label of a fact on a download's screen: the server the file comes from.
  ///
  /// In en, this message translates to:
  /// **'Server'**
  String get jobPageServer;

  /// Label of a fact on a download's screen: whether the server lets the download pause and carry on later.
  ///
  /// In en, this message translates to:
  /// **'Pause and resume'**
  String get jobPagePauseResume;

  /// Value of the Pause and resume fact: the download can carry on from where it stopped.
  ///
  /// In en, this message translates to:
  /// **'Supported'**
  String get jobPageSupported;

  /// Value of the Pause and resume fact: after a pause the download starts again from the beginning.
  ///
  /// In en, this message translates to:
  /// **'Starts again'**
  String get jobPageStartsAgain;

  /// Label of a fact on a download's screen: the speed limits set for it.
  ///
  /// In en, this message translates to:
  /// **'Limit'**
  String get jobPageLimit;

  /// Value of the Limit fact on a download's screen: the download speed limit.
  ///
  /// In en, this message translates to:
  /// **'Down {speed}'**
  String jobPageLimitDown(String speed);

  /// Value of the Limit fact on a download's screen: the upload speed limit.
  ///
  /// In en, this message translates to:
  /// **'Up {speed}'**
  String jobPageLimitUp(String speed);

  /// Label of a fact on a download's screen: when it was added, for example 5 min ago.
  ///
  /// In en, this message translates to:
  /// **'Added'**
  String get jobPageAdded;

  /// Button on a finished video, song or picture download's screen, and item in its menu: plays or shows the file.
  ///
  /// In en, this message translates to:
  /// **'Play'**
  String get jobPagePlay;

  /// Short button label on a finished download's screen: shows the file on a TV or computer.
  ///
  /// In en, this message translates to:
  /// **'On TV'**
  String get jobPageOnTv;

  /// Tooltip of the On TV button on a download's screen, and item in a download's menu. A keyboard shortcut may follow it.
  ///
  /// In en, this message translates to:
  /// **'Send to TV or computer'**
  String get jobPageSendToTv;

  /// Tooltip of the Send button on a finished download's screen. A keyboard shortcut follows it.
  ///
  /// In en, this message translates to:
  /// **'Send the file to an app or a person'**
  String get jobPageSendTip;

  /// Button on a stopped download's screen, and item in its menu: starts it again.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get jobPageTryAgain;

  /// Button on a download's screen and item in its menu: starts it now, even when the most downloads at once are already running.
  ///
  /// In en, this message translates to:
  /// **'Force start'**
  String get jobPageForceStart;

  /// Button on a torrent's screen: looks again for other people sharing it.
  ///
  /// In en, this message translates to:
  /// **'Find peers'**
  String get jobPageFindPeers;

  /// Tooltip of the Find peers button on a torrent's screen. A keyboard shortcut follows it.
  ///
  /// In en, this message translates to:
  /// **'Find peers again'**
  String get jobPageFindPeersTip;

  /// Section heading on a download's screen, above its speed limit and connection settings.
  ///
  /// In en, this message translates to:
  /// **'Speed limit for this download'**
  String get jobPageSpeedLimitTitle;

  /// Title of a setting card for one download's top download speed. Shows on its screen and in the Speed limit sheet.
  ///
  /// In en, this message translates to:
  /// **'Download limit'**
  String get jobPageDownloadLimit;

  /// Note under the Download limit title.
  ///
  /// In en, this message translates to:
  /// **'How fast this download may come in'**
  String get jobPageDownloadLimitNote;

  /// Title of a setting card for one torrent's top upload speed. Shows on its screen and in the Speed limit sheet.
  ///
  /// In en, this message translates to:
  /// **'Upload limit'**
  String get jobPageUploadLimit;

  /// Note under the Upload limit title.
  ///
  /// In en, this message translates to:
  /// **'While it downloads, the phone also sends pieces of this torrent to other people. This caps how fast it sends.'**
  String get jobPageUploadLimitNote;

  /// Note under the Connections setting card on a download's screen. Auto is the option name used in the number picker; translate it the same way as that word elsewhere.
  ///
  /// In en, this message translates to:
  /// **'For this download, shared across your networks. Auto uses the number in Settings.'**
  String get jobPageConnectionsNote;

  /// Title of the box for typing the number of connections for one download.
  ///
  /// In en, this message translates to:
  /// **'Connections for this download'**
  String get jobPageConnectionsWheel;

  /// Section heading on a torrent's screen, above the peers and the globe.
  ///
  /// In en, this message translates to:
  /// **'People sharing it'**
  String get jobPagePeopleSharing;

  /// Label under a number on a torrent's screen: people connected now.
  ///
  /// In en, this message translates to:
  /// **'Connected'**
  String get jobPageConnected;

  /// Label under a number on a torrent's screen: connected people who have the whole file (seeds).
  ///
  /// In en, this message translates to:
  /// **'Have it all'**
  String get jobPageHaveItAll;

  /// Label under a number on a torrent's screen: every person the app has heard of for this torrent.
  ///
  /// In en, this message translates to:
  /// **'Known'**
  String get jobPageKnown;

  /// Label under a number on a torrent's screen: how many countries the connected people are in. The number shows above, not in this text.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Country} other{Countries}}'**
  String jobPageCountries(int count);

  /// Text under the globe on a torrent's screen when no one is connected.
  ///
  /// In en, this message translates to:
  /// **'No one connected yet'**
  String get jobPageNoOneYet;

  /// Small note under the globe on a torrent's screen. Keep the name DB-IP as is.
  ///
  /// In en, this message translates to:
  /// **'Countries from DB-IP, looked up on this phone'**
  String get jobPageGeoNote;

  /// Heading of the folding list of trackers (servers that help find people) on a torrent's screen, with how many there are.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Trackers  1} other{Trackers  {count}}}'**
  String jobPageTrackers(int count);

  /// Item in a download's menu, and title of the sheet it opens with that download's speed limits.
  ///
  /// In en, this message translates to:
  /// **'Speed limit'**
  String get jobMenuSpeedLimit;

  /// Item in a finished video, song or picture download's menu: plays or opens the file.
  ///
  /// In en, this message translates to:
  /// **'Play or open'**
  String get jobMenuPlayOrOpen;

  /// Item in a download's menu: copies its web link.
  ///
  /// In en, this message translates to:
  /// **'Copy link'**
  String get jobMenuCopyLink;

  /// Short message after Copy link.
  ///
  /// In en, this message translates to:
  /// **'Link copied'**
  String get jobMenuLinkCopied;

  /// Item in a download's menu: opens the download's own screen.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get jobMenuDetails;

  /// Title of the dialog that asks before removing a download.
  ///
  /// In en, this message translates to:
  /// **'Remove this download?'**
  String get jobMenuRemoveTitle;

  /// Text of the remove dialog for a finished download.
  ///
  /// In en, this message translates to:
  /// **'Keep the file on the phone, or delete it too.'**
  String get jobMenuRemoveKeepOrDelete;

  /// Text of the remove dialog for a download that has not finished.
  ///
  /// In en, this message translates to:
  /// **'The part downloaded so far is deleted.'**
  String get jobMenuRemovePartDeleted;

  /// Button in the remove dialog: removes the download from the list but keeps the file.
  ///
  /// In en, this message translates to:
  /// **'Keep file'**
  String get jobMenuKeepFile;

  /// Button in the remove dialog: removes the download and deletes the file.
  ///
  /// In en, this message translates to:
  /// **'Delete file'**
  String get jobMenuDeleteFile;

  /// Short state on the right of a paused download's row in the list.
  ///
  /// In en, this message translates to:
  /// **'Paused'**
  String get jobRowPaused;

  /// Short state on the right of a queued download's row in the list.
  ///
  /// In en, this message translates to:
  /// **'Waiting'**
  String get jobRowWaiting;

  /// Where a download comes from, in the short line on its row in the list.
  ///
  /// In en, this message translates to:
  /// **'Torrent'**
  String get jobRowTorrent;

  /// Where a download comes from (a video website), in the short line on its row in the list.
  ///
  /// In en, this message translates to:
  /// **'Video site'**
  String get jobRowVideoSite;

  /// Short line on a torrent's row in the list while it fetches the torrent's file list and size.
  ///
  /// In en, this message translates to:
  /// **'Getting the torrent details'**
  String get jobRowGettingDetails;

  /// How many people a torrent is connected to. Shows on its row in the list and per country on its screen.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 peer} other{{count} peers}}'**
  String jobRowPeers(int count);

  /// Network name in a download's connection list when the network is not known: the phone's own connection.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get jobPartsPhone;

  /// Heading of the list of files inside a torrent, with how many there are.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Files  1} other{Files  {count}}}'**
  String jobPartsFiles(int count);

  /// Time label at the left end of a download's whole speed graph: when it began.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get historyStart;

  /// Legend item under a download's big speed graph: its top speed follows.
  ///
  /// In en, this message translates to:
  /// **'Fastest'**
  String get historyFastest;

  /// Legend item under a download's big speed graph: how long it ran.
  ///
  /// In en, this message translates to:
  /// **'Ran {time}'**
  String historyRan(String time);

  /// Title of the Dashboard card with the latest downloads and their speed graphs.
  ///
  /// In en, this message translates to:
  /// **'Speed history'**
  String get historyTitle;

  /// Small hint at the top right of the Speed history card.
  ///
  /// In en, this message translates to:
  /// **'Tap one for its graph'**
  String get historyTapOne;

  /// Under a download's name on the Speed history card: its top speed. How long it ran follows after a dot.
  ///
  /// In en, this message translates to:
  /// **'{speed} at best'**
  String historyAtBest(String speed);

  /// Line under the speed on the Dashboard speed card when there are no downloads at all.
  ///
  /// In en, this message translates to:
  /// **'Ready when you are'**
  String get flowCardReady;

  /// Part of the line under the speed on the Dashboard speed card: downloads queued.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 waiting} other{{count} waiting}}'**
  String flowCardWaiting(int count);

  /// Line under the speed on the Dashboard speed card when no download is running.
  ///
  /// In en, this message translates to:
  /// **'Nothing downloading'**
  String get flowCardIdle;

  /// Part of the line under the speed on the Dashboard speed card: downloads running now.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 downloading} other{{count} downloading}}'**
  String flowCardDownloading(int count);

  /// Part of the line under the speed on the Dashboard speed card: time until every download finishes.
  ///
  /// In en, this message translates to:
  /// **'{time} left'**
  String flowCardTimeLeft(String time);

  /// Part of the line under the speed on the Dashboard speed card: the upload speed now. Lower case, as it sits mid-line.
  ///
  /// In en, this message translates to:
  /// **'up {speed}'**
  String flowCardUp(String speed);

  /// Title of the Dashboard speed card.
  ///
  /// In en, this message translates to:
  /// **'Speed'**
  String get flowCardSpeed;

  /// Label under a size on the Dashboard speed card: how much is still to download.
  ///
  /// In en, this message translates to:
  /// **'Left to get'**
  String get flowCardLeftToGet;

  /// Label under a number on the Dashboard speed card: how many networks are in use. The number shows above, not in this text. Tap it to open the networks screen.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Network} other{Networks}}'**
  String flowCardNetworks(int count);

  /// Filter tile on the Downloads tab: every download.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get downloadsFilterAll;

  /// Filter tile on the Downloads tab: downloads that have not finished.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get downloadsFilterActive;

  /// Filter tile on the Downloads tab: finished downloads.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get downloadsFilterDone;

  /// Filter tile on the Downloads tab: video files.
  ///
  /// In en, this message translates to:
  /// **'Videos'**
  String get downloadsFilterVideos;

  /// Filter tile on the Downloads tab: music and audio files.
  ///
  /// In en, this message translates to:
  /// **'Music'**
  String get downloadsFilterMusic;

  /// Filter tile on the Downloads tab: every file that is not a video or music.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get downloadsFilterOther;

  /// Grey text in the paste box at the top of the Downloads tab.
  ///
  /// In en, this message translates to:
  /// **'Paste a link to download'**
  String get downloadsPasteHint;

  /// Tooltip on the paste box of the Downloads tab; a keyboard shortcut follows it.
  ///
  /// In en, this message translates to:
  /// **'Paste link'**
  String get downloadsPasteLinkTip;

  /// Tooltip on the Add button of the Downloads tab; a keyboard shortcut follows it.
  ///
  /// In en, this message translates to:
  /// **'Add a download'**
  String get downloadsAddTip;

  /// How many downloads the chosen filter shows, above the list on the Downloads tab.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 download} other{{count} downloads}}'**
  String downloadsCount(int count);

  /// Button above the list on the Downloads tab that pauses every download (also its tooltip).
  ///
  /// In en, this message translates to:
  /// **'Pause all'**
  String get downloadsPauseAll;

  /// Button above the list on the Downloads tab that resumes every paused download (also its tooltip).
  ///
  /// In en, this message translates to:
  /// **'Resume all'**
  String get downloadsResumeAll;

  /// Heading on the Downloads tab when there are no downloads at all.
  ///
  /// In en, this message translates to:
  /// **'Nothing here yet'**
  String get downloadsEmptyTitle;

  /// Heading on the Downloads tab when the chosen filter has no downloads.
  ///
  /// In en, this message translates to:
  /// **'Nothing in this list'**
  String get downloadsEmptyFilteredTitle;

  /// Line under the heading on the Downloads tab when there are no downloads at all. 'Hold' means a long press.
  ///
  /// In en, this message translates to:
  /// **'Paste a link or share one from any app. Hold a download for every option.'**
  String get downloadsEmptyBody;

  /// Line under the heading on the Downloads tab when the chosen filter has no downloads.
  ///
  /// In en, this message translates to:
  /// **'Downloads of this kind show up here.'**
  String get downloadsEmptyFilteredBody;

  /// Section heading on the Dashboard when no download is unfinished.
  ///
  /// In en, this message translates to:
  /// **'Nothing running'**
  String get dashboardNothingRunning;

  /// Section heading on the Dashboard above the downloads that are running.
  ///
  /// In en, this message translates to:
  /// **'Running now'**
  String get dashboardRunningNow;

  /// Section heading on the Dashboard above unfinished downloads when none of them is running.
  ///
  /// In en, this message translates to:
  /// **'Not finished yet'**
  String get dashboardNotFinished;

  /// Link on the Dashboard that opens the Downloads tab.
  ///
  /// In en, this message translates to:
  /// **'All downloads'**
  String get dashboardAllDownloads;

  /// Line on the Dashboard when there are no downloads at all.
  ///
  /// In en, this message translates to:
  /// **'Add a link, share one from any app, or open a magnet link.'**
  String get dashboardEmptyNoDownloads;

  /// Line on the Dashboard when every download has finished.
  ///
  /// In en, this message translates to:
  /// **'Every download has finished.'**
  String get dashboardAllFinished;

  /// Heading of the Add card on the Dashboard, also the tooltip of its Add button (a keyboard shortcut follows it there).
  ///
  /// In en, this message translates to:
  /// **'Add a download'**
  String get dashboardAddTitle;

  /// Line under 'Add a download' on the Dashboard. Keep '.torrent' as it is (a file type).
  ///
  /// In en, this message translates to:
  /// **'A link, a magnet link or a .torrent file'**
  String get dashboardAddSubtitle;

  /// Tooltip on the Paste button of the Add card on the Dashboard; a keyboard shortcut follows it.
  ///
  /// In en, this message translates to:
  /// **'Paste link'**
  String get dashboardPasteLinkTip;

  /// Label under a size (e.g. 1.2 GB) in the Today card on the Dashboard.
  ///
  /// In en, this message translates to:
  /// **'Downloaded today'**
  String get dashboardDownloadedToday;

  /// Label under a number in the Today card on the Dashboard: how many files finished today. The number is shown above it, not in this text.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{File finished} other{Files finished}}'**
  String dashboardFilesFinished(int count);

  /// Label under a speed (e.g. 12 MB/s) in the Today card on the Dashboard: the top speed over the last minute.
  ///
  /// In en, this message translates to:
  /// **'Fastest, last minute'**
  String get dashboardFastestLastMinute;

  /// Short message after a .torrent file opened from another app was added.
  ///
  /// In en, this message translates to:
  /// **'Torrent added'**
  String get shellTorrentAdded;

  /// First tab in the bottom bar (also its tooltip, followed by a keyboard shortcut).
  ///
  /// In en, this message translates to:
  /// **'Dashboard'**
  String get shellTabDashboard;

  /// Second tab in the bottom bar and the page title at the top of that tab.
  ///
  /// In en, this message translates to:
  /// **'Downloads'**
  String get shellTabDownloads;

  /// Third tab in the bottom bar and the page title at the top of that tab.
  ///
  /// In en, this message translates to:
  /// **'Speed test'**
  String get shellTabSpeedTest;

  /// Short tag in capitals on a file's tile in the list when the file has no extension (like MP4 or ZIP). Keep it to about four letters.
  ///
  /// In en, this message translates to:
  /// **'FILE'**
  String get widgetsFileTag;

  /// Label at the right edge under a speed chart: the present moment.
  ///
  /// In en, this message translates to:
  /// **'Now'**
  String get chartNow;

  /// Last scale mark on the speed test dial: 1 gigabit per second (1000 Mbps). Keep it very short.
  ///
  /// In en, this message translates to:
  /// **'1G'**
  String get gaugeOneGigabit;

  /// Name shown in the list for a download whose file name is not known yet (a noun: one download).
  ///
  /// In en, this message translates to:
  /// **'Download'**
  String get storeUnnamedDownload;

  /// Name this phone shows to TVs on the network when the phone's own name cannot be read.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get nativePhoneName;

  /// Phone notification title while one file downloads.
  ///
  /// In en, this message translates to:
  /// **'Downloading {name}'**
  String notificationDownloadingName(String name);

  /// Phone notification title while several files download.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Downloading 1 file} other{Downloading {count} files}}'**
  String notificationDownloadingFiles(int count);

  /// Phone notification title: downloads waiting their turn.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 waiting} other{{count} waiting}}'**
  String notificationWaiting(int count);

  /// Phone notification title: paused downloads.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 paused} other{{count} paused}}'**
  String notificationPaused(int count);

  /// Phone notification title when everything has finished.
  ///
  /// In en, this message translates to:
  /// **'Downloads finished'**
  String get notificationFinished;

  /// Phone notification line under 'Downloads finished'.
  ///
  /// In en, this message translates to:
  /// **'Tap to open them'**
  String get notificationTapToOpen;

  /// Phone notification: time left, e.g. '3 min left'.
  ///
  /// In en, this message translates to:
  /// **'{time} left'**
  String notificationTimeLeft(String time);

  /// Button on the phone notification.
  ///
  /// In en, this message translates to:
  /// **'Pause all'**
  String get notificationPauseAll;

  /// Button on the phone notification.
  ///
  /// In en, this message translates to:
  /// **'Resume all'**
  String get notificationResumeAll;

  /// Name of the notification category in the phone's settings.
  ///
  /// In en, this message translates to:
  /// **'Downloads'**
  String get notificationChannelProgress;

  /// Description of that notification category.
  ///
  /// In en, this message translates to:
  /// **'Progress while files download'**
  String get notificationChannelProgressAbout;

  /// Name of the 'finished' notification category in the phone's settings.
  ///
  /// In en, this message translates to:
  /// **'Finished'**
  String get notificationChannelDone;

  /// Description of that notification category.
  ///
  /// In en, this message translates to:
  /// **'When downloads finish'**
  String get notificationChannelDoneAbout;

  /// Settings: heading of the group of download settings.
  ///
  /// In en, this message translates to:
  /// **'Downloads'**
  String get settingsGroupDownloads;

  /// Settings: row title, and the title of the page it opens.
  ///
  /// In en, this message translates to:
  /// **'Download folder'**
  String get settingsDownloadFolder;

  /// Settings: row title, and the title of the Speed limit page it opens.
  ///
  /// In en, this message translates to:
  /// **'Speed limit'**
  String get settingsSpeedLimit;

  /// Settings: Speed limit row value when every download gets the same limit.
  ///
  /// In en, this message translates to:
  /// **'{speed} on each download'**
  String settingsLimitEach(String speed);

  /// Settings: Speed limit row value when all downloads share one limit.
  ///
  /// In en, this message translates to:
  /// **'{speed} for all downloads'**
  String settingsLimitAll(String speed);

  /// Settings: row title, and the title of the Connections page it opens.
  ///
  /// In en, this message translates to:
  /// **'Connections'**
  String get settingsConnections;

  /// Settings: Connections row value, how many connections each network opens.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 on each network} other{{count} on each network}}'**
  String settingsConnsValue(int count);

  /// Settings: row title, the title of the page it opens, and the title of the dialog for typing the number.
  ///
  /// In en, this message translates to:
  /// **'Downloads at once'**
  String get settingsDownloadsAtOnce;

  /// Settings: Downloads at once row value, how many downloads run together.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 at the same time} other{{count} at the same time}}'**
  String settingsAtOnceValue(int count);

  /// Settings: row title, and the title of the Networks page it opens.
  ///
  /// In en, this message translates to:
  /// **'Networks'**
  String get settingsNetworks;

  /// Settings: Networks row value when mobile data is used next to Wi-Fi.
  ///
  /// In en, this message translates to:
  /// **'Wi-Fi and mobile data together'**
  String get settingsNetworksBoth;

  /// Settings: heading of the group of app settings (notifications, theme, language).
  ///
  /// In en, this message translates to:
  /// **'App'**
  String get settingsGroupApp;

  /// Settings: row title, and the title of the page it opens.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get settingsNotifications;

  /// Settings: Notifications row value when finished downloads also notify.
  ///
  /// In en, this message translates to:
  /// **'Progress and when downloads finish'**
  String get settingsNotifyAll;

  /// Settings: Notifications row value when only the progress notification shows.
  ///
  /// In en, this message translates to:
  /// **'Progress only'**
  String get settingsNotifyProgressOnly;

  /// Settings: row title, and the title of the Theme page it opens.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get settingsTheme;

  /// Settings: the light theme, as the Theme row value and as an option on the Theme page.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get settingsThemeLight;

  /// Settings: the black (dark) theme, as the Theme row value and as an option on the Theme page.
  ///
  /// In en, this message translates to:
  /// **'Black'**
  String get settingsThemeBlack;

  /// Settings: row title for the saved speed graphs, with a Clear button.
  ///
  /// In en, this message translates to:
  /// **'Speed history'**
  String get settingsSpeedHistory;

  /// Settings: line under Speed history.
  ///
  /// In en, this message translates to:
  /// **'Each download\'s graph, kept on this phone only'**
  String get settingsSpeedHistoryValue;

  /// Settings: row title of the switch that reads copied links.
  ///
  /// In en, this message translates to:
  /// **'Copied links'**
  String get settingsCopiedLinks;

  /// Settings: line under Copied links. "Add" is the name of the screen for adding a download; use the same word as that screen.
  ///
  /// In en, this message translates to:
  /// **'Open Add with a link you copied'**
  String get settingsCopiedLinksValue;

  /// Settings: heading of the group with the speed test and the computer link.
  ///
  /// In en, this message translates to:
  /// **'Tools'**
  String get settingsGroupTools;

  /// Settings: row title that opens the speed test.
  ///
  /// In en, this message translates to:
  /// **'Speed test'**
  String get settingsSpeedTest;

  /// Settings: line under Speed test.
  ///
  /// In en, this message translates to:
  /// **'All networks together or one alone'**
  String get settingsSpeedTestValue;

  /// Settings: row title that opens the page for sending links to the computer app.
  ///
  /// In en, this message translates to:
  /// **'Your computer'**
  String get settingsYourComputer;

  /// Settings: line under Your computer. Keep "Rustium" as it is (brand name).
  ///
  /// In en, this message translates to:
  /// **'Send links to Rustium on your computer'**
  String get settingsYourComputerValue;

  /// Settings: heading of the group about downloading from video sites.
  ///
  /// In en, this message translates to:
  /// **'Video sites'**
  String get settingsGroupVideoSites;

  /// Settings: row title, and the title of the About page it opens.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get settingsAbout;

  /// Settings: line under About. Keep "rustium.app" as it is (web address).
  ///
  /// In en, this message translates to:
  /// **'Version, rustium.app, what comes next'**
  String get settingsAboutValue;

  /// Settings: title of the dialog that asks before deleting every speed graph.
  ///
  /// In en, this message translates to:
  /// **'Clear speed history?'**
  String get settingsClearHistoryTitle;

  /// Settings: text of the Clear speed history dialog.
  ///
  /// In en, this message translates to:
  /// **'Every download\'s graph is deleted from this phone. Your downloads stay.'**
  String get settingsClearHistoryBody;

  /// Settings: Download folder row value when no folder path is known yet.
  ///
  /// In en, this message translates to:
  /// **'This phone'**
  String get settingsThisPhone;

  /// Settings, Video sites: row title while the update runs.
  ///
  /// In en, this message translates to:
  /// **'Updating video support'**
  String get settingsVideoUpdating;

  /// Settings, Video sites: row title; tapping it updates the part that reads video sites.
  ///
  /// In en, this message translates to:
  /// **'Update video support'**
  String get settingsVideoUpdate;

  /// Settings, Video sites: line under Update video support.
  ///
  /// In en, this message translates to:
  /// **'Sites change often. Update when one stops working.'**
  String get settingsVideoUpdateValue;

  /// Settings, Video sites: shown after an update when nothing newer was found.
  ///
  /// In en, this message translates to:
  /// **'Up to date'**
  String get settingsVideoUpToDate;

  /// Settings, Video sites: shown when the update fails; error is the technical reason, left untranslated.
  ///
  /// In en, this message translates to:
  /// **'Could not update: {error}'**
  String settingsVideoUpdateFailed(String error);

  /// Download folder page: label above the folder path.
  ///
  /// In en, this message translates to:
  /// **'Files are saved in'**
  String get settingsFolderSavedIn;

  /// Download folder page: note when files go to the shared Downloads folder. "Files" is the phone's file manager app and "Downloads, Rustium" the folders inside it; keep "Rustium" as it is.
  ///
  /// In en, this message translates to:
  /// **'You find them in the Files app under Downloads, Rustium. Photos and videos also show in your gallery.'**
  String get settingsFolderPublicNote;

  /// Download folder page: note when files stay in the app's own folder. "Share" is the button on a download; use the same word.
  ///
  /// In en, this message translates to:
  /// **'This phone keeps them in the app\'s own folder. Use Send on a finished download to move one elsewhere.'**
  String get settingsFolderPrivateNote;

  /// Notifications page: row title for the progress notification.
  ///
  /// In en, this message translates to:
  /// **'Progress'**
  String get settingsNotifyProgress;

  /// Notifications page: line under Progress.
  ///
  /// In en, this message translates to:
  /// **'Always shown while downloading, so the phone keeps downloads going with the app closed'**
  String get settingsNotifyProgressValue;

  /// Notifications page: row title of the switch for a notification when a download finishes.
  ///
  /// In en, this message translates to:
  /// **'When downloads finish'**
  String get settingsNotifyDone;

  /// Notifications page: row that opens the phone's own notification settings for the app.
  ///
  /// In en, this message translates to:
  /// **'Phone notification settings'**
  String get settingsNotifyPhoneSettings;

  /// Speed limit page: subtitle under the title.
  ///
  /// In en, this message translates to:
  /// **'Keep room for calls and the rest of the phone'**
  String get tuningLimitSubtitle;

  /// Speed limit page: line under the "No limit" choice.
  ///
  /// In en, this message translates to:
  /// **'Downloads go as fast as your networks allow'**
  String get tuningNoLimitNote;

  /// Speed limit page: choice where every download gets its own limit of the same size.
  ///
  /// In en, this message translates to:
  /// **'Each download'**
  String get tuningEachTitle;

  /// Speed limit page: line under "Each download".
  ///
  /// In en, this message translates to:
  /// **'Every download gets the same limit. Change one on its own screen.'**
  String get tuningEachNote;

  /// Speed limit page: choice where all downloads share one limit.
  ///
  /// In en, this message translates to:
  /// **'All downloads together'**
  String get tuningAllTitle;

  /// Speed limit page: line under "All downloads together".
  ///
  /// In en, this message translates to:
  /// **'One limit that every download shares'**
  String get tuningAllNote;

  /// Speed limit page: title of the speed wheels when each download has the limit.
  ///
  /// In en, this message translates to:
  /// **'Limit for each download'**
  String get tuningLimitEach;

  /// Speed limit page: title of the speed wheels when all downloads share the limit.
  ///
  /// In en, this message translates to:
  /// **'Limit for all downloads'**
  String get tuningLimitAll;

  /// Speed limit page: note under the speed wheels; kb and mb are the speed units as the app shows them.
  ///
  /// In en, this message translates to:
  /// **'{kb} or {mb}, the same units as the speeds you see'**
  String tuningLimitUnits(String kb, String mb);

  /// Speed limit page: title of the upload speed wheels.
  ///
  /// In en, this message translates to:
  /// **'Upload limit for torrents'**
  String get tuningUploadTitle;

  /// Speed limit page: note under Upload limit for torrents.
  ///
  /// In en, this message translates to:
  /// **'While a torrent downloads, the phone also sends pieces of it to other people. This caps how fast it sends.'**
  String get tuningUploadNote;

  /// Connections page: subtitle under the title.
  ///
  /// In en, this message translates to:
  /// **'Pieces fetched at once'**
  String get tuningConnsSubtitle;

  /// Connections page: explanation at the top.
  ///
  /// In en, this message translates to:
  /// **'A web download is cut into pieces fetched over several connections at once, on every network you use. More can be faster; some servers allow only a few.'**
  String get tuningConnsBody;

  /// Connections page: title of the number wheel.
  ///
  /// In en, this message translates to:
  /// **'On each network'**
  String get tuningConnsCardTitle;

  /// Connections page: note under the wheel; count is the highest number of connections.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 in all at most. Running downloads use it when they next reconnect.} other{{count} in all at most. Running downloads use it when they next reconnect.}}'**
  String tuningConnsNote(int count);

  /// Connections page: title of the dialog for typing the number.
  ///
  /// In en, this message translates to:
  /// **'Connections on each network'**
  String get tuningConnsTypeTitle;

  /// Connections page: small line under the wheel; count is the number of connections the app starts with.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 is the starting value.} other{{count} is the starting value.}}'**
  String tuningConnsStart(int count);

  /// Downloads at once page: subtitle under the title.
  ///
  /// In en, this message translates to:
  /// **'The rest wait their turn'**
  String get tuningAtOnceSubtitle;

  /// Downloads at once page: explanation at the top. "Force start" is an item in a download's menu; use the same words.
  ///
  /// In en, this message translates to:
  /// **'Downloads past this number wait in line and start as others finish. Hold a download and choose Force start to skip the line.'**
  String get tuningAtOnceBody;

  /// Downloads at once page: title of the number wheel.
  ///
  /// In en, this message translates to:
  /// **'Run at the same time'**
  String get tuningAtOnceCardTitle;

  /// Downloads at once page: note under the wheel.
  ///
  /// In en, this message translates to:
  /// **'Changes straight away. Tap the number to type one.'**
  String get tuningAtOnceNote;

  /// About page: button that opens the website. Keep "rustium.app" as it is (web address).
  ///
  /// In en, this message translates to:
  /// **'Visit rustium.app'**
  String get aboutVisit;

  /// About page: tooltip of the Visit button. Keep "rustium.app" as it is.
  ///
  /// In en, this message translates to:
  /// **'Opens rustium.app in your browser'**
  String get aboutVisitTip;

  /// About page: row title next to the app version number.
  ///
  /// In en, this message translates to:
  /// **'Version'**
  String get aboutVersion;

  /// About page: row title for which build of the app this is.
  ///
  /// In en, this message translates to:
  /// **'Edition'**
  String get aboutEdition;

  /// About page: Edition value for the full build.
  ///
  /// In en, this message translates to:
  /// **'Full: web, torrents and video sites'**
  String get aboutEditionFull;

  /// About page: Edition value for the Google Play build. Keep "Google Play" as it is.
  ///
  /// In en, this message translates to:
  /// **'Google Play: web and torrents'**
  String get aboutEditionPlay;

  /// About page: Edition value for the iPhone build. Keep "iPhone" and "AirPlay" as they are.
  ///
  /// In en, this message translates to:
  /// **'iPhone: web downloads, your computer, AirPlay'**
  String get aboutEditionIphone;

  /// About page: row title about the app's licence.
  ///
  /// In en, this message translates to:
  /// **'Free and open source'**
  String get aboutOpenSource;

  /// About page: line under Free and open source. Keep "Apache-2.0" (licence name) and "Rust" (programming language) as they are.
  ///
  /// In en, this message translates to:
  /// **'Apache-2.0. Built in Rust.'**
  String get aboutOpenSourceValue;

  /// About page: row title about privacy.
  ///
  /// In en, this message translates to:
  /// **'Private'**
  String get aboutPrivate;

  /// About page: line under Private.
  ///
  /// In en, this message translates to:
  /// **'Nothing about you is collected or sent anywhere.'**
  String get aboutPrivateValue;

  /// About page: row title crediting the data that shows which country each torrent peer is in.
  ///
  /// In en, this message translates to:
  /// **'Peer countries'**
  String get aboutPeerCountries;

  /// About page: licence credit under Peer countries. Keep "IP to Country Lite", "DB-IP", "db-ip.com" and "CC BY 4.0" exactly as they are; only "by" is translated.
  ///
  /// In en, this message translates to:
  /// **'IP to Country Lite by DB-IP (db-ip.com), CC BY 4.0'**
  String get aboutPeerCountriesValue;

  /// About page: row that opens the list of open source licences.
  ///
  /// In en, this message translates to:
  /// **'Open source licences'**
  String get aboutLicences;

  /// About page: small label above the name of the next app.
  ///
  /// In en, this message translates to:
  /// **'Coming next'**
  String get aboutComingNext;

  /// About page: line under "Rustium Browser" in the Coming next card. Keep "rustium.app" as it is.
  ///
  /// In en, this message translates to:
  /// **'The next app in the family. Follow along at rustium.app.'**
  String get aboutNextBody;

  /// Networks page: subtitle under the title.
  ///
  /// In en, this message translates to:
  /// **'Each download uses every network you leave on'**
  String get networksSubtitle;

  /// Networks page: caption under the combined speed of all networks.
  ///
  /// In en, this message translates to:
  /// **'All networks together right now'**
  String get networksTotalCaption;

  /// Networks page: shown under Wi-Fi when the phone is not on Wi-Fi.
  ///
  /// In en, this message translates to:
  /// **'Not connected'**
  String get networksNotConnected;

  /// Networks page: shown under Mobile data while it is being turned on.
  ///
  /// In en, this message translates to:
  /// **'Starting'**
  String get networksStarting;

  /// Networks page: shown under Mobile data when it is off; the switch is further down the page.
  ///
  /// In en, this message translates to:
  /// **'Off, turn it on below'**
  String get networksMobileOff;

  /// Networks page: shown under Ethernet when no cable is plugged in. Keep "USB-C" as it is.
  ///
  /// In en, this message translates to:
  /// **'Plug in a USB-C Ethernet adapter'**
  String get networksEthernetHint;

  /// Networks page: title of the switch that keeps mobile data on next to Wi-Fi.
  ///
  /// In en, this message translates to:
  /// **'Mobile data with Wi-Fi'**
  String get networksMobileWithWifi;

  /// Networks page: line under Mobile data with Wi-Fi.
  ///
  /// In en, this message translates to:
  /// **'Keeps mobile data on next to Wi-Fi so both carry your downloads. Uses your data plan.'**
  String get networksMobileWithWifiBody;

  /// Networks page: line under Mobile data with Wi-Fi on phones without mobile data.
  ///
  /// In en, this message translates to:
  /// **'This phone has no mobile data.'**
  String get networksNoMobileData;

  /// Networks page: tooltip of the mobile data switch while it is on.
  ///
  /// In en, this message translates to:
  /// **'Stop using mobile data'**
  String get networksStopMobile;

  /// Networks page: tooltip of the mobile data switch while it is off.
  ///
  /// In en, this message translates to:
  /// **'Use mobile data too'**
  String get networksUseMobileToo;

  /// Networks page: small note at the bottom.
  ///
  /// In en, this message translates to:
  /// **'A phone joins one Wi-Fi network at a time, so two Wi-Fi networks cannot share a download. Wi-Fi, mobile data and Ethernet can.'**
  String get networksFootnote;

  /// Networks page: tooltip of a network's switch while it is on; network is Wi-Fi, Mobile data or Ethernet.
  ///
  /// In en, this message translates to:
  /// **'Stop using {network}'**
  String networksStopUsing(String network);

  /// Networks page: tooltip of a network's switch while it is off; network is Wi-Fi, Mobile data or Ethernet.
  ///
  /// In en, this message translates to:
  /// **'Use {network}'**
  String networksUse(String network);

  /// Speed wheels: title of the dialog for typing a speed.
  ///
  /// In en, this message translates to:
  /// **'Type a speed'**
  String get speedPickerTypeSpeed;

  /// Speed wheels: label next to the switch while a speed limit is on.
  ///
  /// In en, this message translates to:
  /// **'Limit on'**
  String get speedPickerLimitOn;

  /// Speed wheels: hint under the wheels while the limit is on.
  ///
  /// In en, this message translates to:
  /// **'Turn the wheels, or tap the number to type your own.'**
  String get speedPickerHintOn;

  /// Speed wheels: hint under the wheels while the limit is off.
  ///
  /// In en, this message translates to:
  /// **'Switch the limit on to set a speed.'**
  String get speedPickerHintOff;

  /// Number dialog: error when the typed value is not a number in the allowed range.
  ///
  /// In en, this message translates to:
  /// **'A number from {min} to {max}'**
  String wheelNumberRange(String min, String max);

  /// Number dialog: default title when typing a number on a wheel.
  ///
  /// In en, this message translates to:
  /// **'Type a number'**
  String get wheelTypeNumber;

  /// Title of the sheet for sharing a speed test picture.
  ///
  /// In en, this message translates to:
  /// **'Share your speed'**
  String get shareTitle;

  /// Line under that title.
  ///
  /// In en, this message translates to:
  /// **'A picture for your story or feed'**
  String get shareSubtitle;

  /// Heading above the Story / Square choice.
  ///
  /// In en, this message translates to:
  /// **'Shape'**
  String get shareShape;

  /// Picture shape: tall, for stories (1080 x 1920).
  ///
  /// In en, this message translates to:
  /// **'Story'**
  String get shareStory;

  /// Picture shape: square post (1080 x 1080).
  ///
  /// In en, this message translates to:
  /// **'Square'**
  String get shareSquare;

  /// Heading above the choice of which results go on the picture.
  ///
  /// In en, this message translates to:
  /// **'Results on the card'**
  String get shareResults;

  /// Choice: every network and all together on one picture.
  ///
  /// In en, this message translates to:
  /// **'Every result'**
  String get shareEvery;

  /// The result of all networks at once (short, in a row).
  ///
  /// In en, this message translates to:
  /// **'All together'**
  String get shareAllTogether;

  /// Label above the big number on the picture.
  ///
  /// In en, this message translates to:
  /// **'All networks together'**
  String get shareAllNetworks;

  /// Small chip at the top of the picture.
  ///
  /// In en, this message translates to:
  /// **'Speed test'**
  String get shareSpeedTest;

  /// Button text while the picture is made.
  ///
  /// In en, this message translates to:
  /// **'Making the picture'**
  String get shareMaking;

  /// Tooltip of the Share button.
  ///
  /// In en, this message translates to:
  /// **'Share to social media or a chat'**
  String get shareButtonTip;

  /// Error message when the picture could not be made.
  ///
  /// In en, this message translates to:
  /// **'Could not make the picture: {error}'**
  String shareFailed(String error);

  /// Title of the speed test page, opened from Settings.
  ///
  /// In en, this message translates to:
  /// **'Speed test'**
  String get speedTestTitle;

  /// Subtitle under the speed test page title.
  ///
  /// In en, this message translates to:
  /// **'How fast your networks really are'**
  String get speedTestSubtitle;

  /// Speed test: name of the result where every network downloads at the same time.
  ///
  /// In en, this message translates to:
  /// **'All together'**
  String get speedTestAllTogether;

  /// Speed test: line under the gauge before the first test, when the phone has more than one network.
  ///
  /// In en, this message translates to:
  /// **'Choose how to test, then start'**
  String get speedTestChooseHow;

  /// Speed test: line under the gauge before the first test, when the phone has one network. 'Start' is the button label speedTestStart.
  ///
  /// In en, this message translates to:
  /// **'Tap Start to measure'**
  String get speedTestTapStart;

  /// Speed test: line under the gauge after a test, naming the fastest network.
  ///
  /// In en, this message translates to:
  /// **'Result: {network}'**
  String speedTestResult(String network);

  /// Speed test: caption inside the gauge, the measured speed as file download speed.
  ///
  /// In en, this message translates to:
  /// **'{speed} for downloads'**
  String speedTestSpeedForDownloads(String speed);

  /// Speed test: warning shown when the test will use mobile data. MB means megabytes.
  ///
  /// In en, this message translates to:
  /// **'{megabytes, plural, other{Testing mobile data uses up to {megabytes} MB of your plan.}}'**
  String speedTestMobileDataUse(int megabytes);

  /// Speed test: label of the button that stops a running test.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get speedTestStop;

  /// Speed test: tooltip of the Stop button (a keyboard shortcut follows it).
  ///
  /// In en, this message translates to:
  /// **'Stop the test'**
  String get speedTestStopTip;

  /// Speed test: label of the button that starts the first test.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get speedTestStart;

  /// Speed test: label of the start button once there are results.
  ///
  /// In en, this message translates to:
  /// **'Test again'**
  String get speedTestAgain;

  /// Speed test: tooltip of the Start button (a keyboard shortcut follows it).
  ///
  /// In en, this message translates to:
  /// **'Start the test'**
  String get speedTestStartTip;

  /// Speed test: button under the results that shares them as a picture.
  ///
  /// In en, this message translates to:
  /// **'Share the result'**
  String get speedTestShare;

  /// Speed test: tooltip of the share button.
  ///
  /// In en, this message translates to:
  /// **'Share as a picture'**
  String get speedTestShareTip;

  /// Speed test: small note at the bottom of the page. Keep the brand name Cloudflare as it is.
  ///
  /// In en, this message translates to:
  /// **'Measured against Cloudflare\'s speed test servers. Results depend on the phone, its storage and the time of day.'**
  String get speedTestFootnote;

  /// Speed test: first choice of the mode switch, test every network.
  ///
  /// In en, this message translates to:
  /// **'Every network'**
  String get speedTestEveryNetwork;

  /// Speed test: small line under 'Every network' in the mode switch.
  ///
  /// In en, this message translates to:
  /// **'Each alone, then all together'**
  String get speedTestEveryNetworkSub;

  /// Speed test: second choice of the mode switch, test a single network.
  ///
  /// In en, this message translates to:
  /// **'One network'**
  String get speedTestOneNetwork;

  /// Speed test: small line under 'One network' in the mode switch.
  ///
  /// In en, this message translates to:
  /// **'Pick which one'**
  String get speedTestOneNetworkSub;

  /// Speed test: on the 'All together' result card, how much faster all networks together are than the fastest single network.
  ///
  /// In en, this message translates to:
  /// **'+{percent}% over the fastest alone'**
  String speedTestJump(int percent);

  /// Speed test: label above the file download speed on the 'All together' result card.
  ///
  /// In en, this message translates to:
  /// **'For downloads'**
  String get speedTestForDownloads;

  /// Speed test: shown on a result card when that network measured nothing.
  ///
  /// In en, this message translates to:
  /// **'Could not reach the internet on this network.'**
  String get speedTestNoInternet;

  /// Add a download: error when the video page could not be read. The error text comes from the system.
  ///
  /// In en, this message translates to:
  /// **'Could not read this video: {error}'**
  String addCouldNotReadVideo(String error);

  /// Add a download: name used for a video whose page gives no title.
  ///
  /// In en, this message translates to:
  /// **'Video'**
  String get addVideoTitle;

  /// Title of the page where a new download is added.
  ///
  /// In en, this message translates to:
  /// **'Add a download'**
  String get addTitle;

  /// Add a download: first of three choices at the top, a web link.
  ///
  /// In en, this message translates to:
  /// **'Link'**
  String get addWayLink;

  /// Add a download: small line under 'Link' when video sites are turned on.
  ///
  /// In en, this message translates to:
  /// **'Files and videos'**
  String get addWayLinkFilesVideos;

  /// Add a download: small line under 'Link' when video sites are turned off.
  ///
  /// In en, this message translates to:
  /// **'Any file'**
  String get addWayLinkAnyFile;

  /// Add a download: second choice at the top, a magnet link for a torrent.
  ///
  /// In en, this message translates to:
  /// **'Magnet'**
  String get addWayMagnet;

  /// Add a download: third choice at the top, a .torrent file.
  ///
  /// In en, this message translates to:
  /// **'Torrent file'**
  String get addWayTorrentFile;

  /// Add a download: hint under the field when a magnet link was pasted.
  ///
  /// In en, this message translates to:
  /// **'A torrent. It downloads from people sharing it.'**
  String get addHintTorrent;

  /// Add a download: hint under the field on the Magnet choice before a magnet link is pasted. Keep 'magnet:' as it is.
  ///
  /// In en, this message translates to:
  /// **'Paste a link that starts with magnet:'**
  String get addHintMagnet;

  /// Add a download: hint under the field when a link to a file was pasted.
  ///
  /// In en, this message translates to:
  /// **'A file on the web. It downloads over several connections at once.'**
  String get addHintWebFile;

  /// Add a download: hint under the field while a video page is being read.
  ///
  /// In en, this message translates to:
  /// **'Reading the video'**
  String get addReadingVideo;

  /// Add a download: hint under the field once a video page was read.
  ///
  /// In en, this message translates to:
  /// **'A video page. Pick a quality below.'**
  String get addHintVideoPage;

  /// Add a download: warning under the field when a video page was pasted but video sites are turned off.
  ///
  /// In en, this message translates to:
  /// **'This is a page, not a file. It will save the page itself.'**
  String get addHintPageNotFile;

  /// Add a download: hint when a magnet link is pasted on the Link choice. 'Magnet' is the choice addWayMagnet; use the same word.
  ///
  /// In en, this message translates to:
  /// **'That is a magnet link: it moved to Magnet.'**
  String get addHintMovedToMagnet;

  /// Add a download: hint under the empty field. Keep 'https://' as it is.
  ///
  /// In en, this message translates to:
  /// **'Links start with https://'**
  String get addHintLinks;

  /// Add a download: tooltip of the Paste button next to the field (a keyboard shortcut follows it).
  ///
  /// In en, this message translates to:
  /// **'Paste link'**
  String get addPasteLink;

  /// Add a download: label of the Download button while it is busy.
  ///
  /// In en, this message translates to:
  /// **'Working'**
  String get addWorking;

  /// Add a download: big tap area on the Torrent file choice. Keep '.torrent' as it is.
  ///
  /// In en, this message translates to:
  /// **'Choose a .torrent file'**
  String get addChooseTorrent;

  /// Add a download: small line under 'Choose a .torrent file'. Downloads and Files are the phone's folders and apps; use their names on phones in this language.
  ///
  /// In en, this message translates to:
  /// **'From Downloads, Files or any app that keeps files'**
  String get addChooseTorrentSub;

  /// Add a download: note under the torrent file area. Keep the brand name Rustium and '.torrent' as they are.
  ///
  /// In en, this message translates to:
  /// **'You can also open a .torrent file from another app: Rustium is offered there.'**
  String get addOpenFromOtherApp;

  /// Add a download: video quality choice, the best one available.
  ///
  /// In en, this message translates to:
  /// **'Best'**
  String get addFormatBest;

  /// Add a download: small line under the 'Best' video quality choice.
  ///
  /// In en, this message translates to:
  /// **'Highest quality'**
  String get addFormatBestSub;

  /// Add a download: video quality choice that saves only the sound.
  ///
  /// In en, this message translates to:
  /// **'Audio only'**
  String get addFormatAudio;

  /// Add a download: small line under the 'Audio only' choice.
  ///
  /// In en, this message translates to:
  /// **'Sound, no picture'**
  String get addFormatAudioSub;

  /// Your computer: short message after a link was sent to the paired computer.
  ///
  /// In en, this message translates to:
  /// **'Sent to {name}'**
  String computerSentTo(String name);

  /// Title of the page that pairs the phone with Rustium Downloader on a computer.
  ///
  /// In en, this message translates to:
  /// **'Your computer'**
  String get computerTitle;

  /// Subtitle of the Your computer page. Keep the brand name Rustium as it is.
  ///
  /// In en, this message translates to:
  /// **'Send links to Rustium on your computer'**
  String get computerSubtitle;

  /// Your computer: tooltip of the top button that unpairs the computer.
  ///
  /// In en, this message translates to:
  /// **'Forget this computer'**
  String get computerForget;

  /// Your computer: warning at the top of the pairing steps. Keep the app name Rustium Downloader as it is.
  ///
  /// In en, this message translates to:
  /// **'This needs the next update of Rustium Downloader on your computer. Once it is out, pairing takes a few seconds.'**
  String get computerNeedsUpdate;

  /// Your computer: pairing step 1. Keep Rustium Downloader as it is; 'Phone' is the menu item in the computer app.
  ///
  /// In en, this message translates to:
  /// **'On your computer, open Rustium Downloader, press Your phone, then Pair a phone.'**
  String get computerStep1;

  /// Your computer: small line under pairing step 1. Keep Mac and Windows as they are.
  ///
  /// In en, this message translates to:
  /// **'Mac or Windows, on the same Wi-Fi as this phone.'**
  String get computerStep1Sub;

  /// Your computer: pairing step 2. The code is a QR code on the computer screen.
  ///
  /// In en, this message translates to:
  /// **'A code appears.'**
  String get computerStep2;

  /// Your computer: small line under pairing step 2.
  ///
  /// In en, this message translates to:
  /// **'The code works once, for 10 minutes.'**
  String get computerStep2Sub;

  /// Your computer: pairing step 3.
  ///
  /// In en, this message translates to:
  /// **'Point your phone\'s camera at it and tap the link that appears.'**
  String get computerStep3;

  /// Your computer: small line under pairing step 3. Keep the brand name Rustium as it is.
  ///
  /// In en, this message translates to:
  /// **'Rustium opens here and the two are paired. Nothing goes through the internet.'**
  String get computerStep3Sub;

  /// Your computer: label above the field where a pairing link can be pasted by hand.
  ///
  /// In en, this message translates to:
  /// **'Or paste the pairing link'**
  String get computerPastePairingLink;

  /// Your computer: button that pairs with the computer from the pasted link; also its tooltip (a keyboard shortcut follows it).
  ///
  /// In en, this message translates to:
  /// **'Pair'**
  String get computerPair;

  /// Your computer: status under the computer's name before it first answers.
  ///
  /// In en, this message translates to:
  /// **'Connecting'**
  String get computerConnecting;

  /// Your computer: status under the computer's name, how many files it is downloading now.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 downloading} other{{count} downloading}}'**
  String computerDownloadingCount(int count);

  /// Your computer: placeholder text in the field for a link to send.
  ///
  /// In en, this message translates to:
  /// **'Send a link to the computer'**
  String get computerSendLinkHint;

  /// Your computer: tooltip of the Paste button under the link field (a keyboard shortcut follows it).
  ///
  /// In en, this message translates to:
  /// **'Paste link'**
  String get computerPasteLink;

  /// Your computer: label of the Send button while the link is being sent.
  ///
  /// In en, this message translates to:
  /// **'Sending'**
  String get computerSending;

  /// Your computer: tooltip of the Send button (a keyboard shortcut follows it).
  ///
  /// In en, this message translates to:
  /// **'Send to computer'**
  String get computerSendTip;

  /// Your computer: heading above the list of downloads on the paired computer.
  ///
  /// In en, this message translates to:
  /// **'On the computer'**
  String get computerOnTheComputer;

  /// Your computer: progress of a download on the computer, size done of full size.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total}'**
  String computerSizeOf(String done, String total);

  /// Your computer: time until a download on the computer finishes.
  ///
  /// In en, this message translates to:
  /// **'{time} left'**
  String computerTimeLeft(String time);

  /// Your computer: tooltip of the pause button next to a download on the computer.
  ///
  /// In en, this message translates to:
  /// **'Pause on the computer'**
  String get computerPauseTip;

  /// Your computer: tooltip of the resume button next to a download on the computer.
  ///
  /// In en, this message translates to:
  /// **'Resume on the computer'**
  String get computerResumeTip;

  /// Send to a screen: short message when a TV refused to play. The error text comes from the system.
  ///
  /// In en, this message translates to:
  /// **'That TV did not start: {error}'**
  String tvDidNotStart(String error);

  /// Title of the page that plays a finished file on a TV or opens it on another device.
  ///
  /// In en, this message translates to:
  /// **'Send to a screen'**
  String get tvTitle;

  /// Send to a screen: heading under the sphere while no TV has been found yet.
  ///
  /// In en, this message translates to:
  /// **'Looking for TVs on your Wi-Fi'**
  String get tvLooking;

  /// Send to a screen: heading under the sphere once TVs were found.
  ///
  /// In en, this message translates to:
  /// **'TVs on your Wi-Fi'**
  String get tvFound;

  /// Send to a screen: line under the heading. Keep the brand name Fire TV as it is.
  ///
  /// In en, this message translates to:
  /// **'Smart TVs, Fire TV and other screens that play from the network show up here.'**
  String get tvExplainer;

  /// Send to a screen: tooltip of the Stop button next to the TV that is playing.
  ///
  /// In en, this message translates to:
  /// **'Stop on this TV'**
  String get tvStopTip;

  /// Send to a screen: button next to the TV that is playing, stops it.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get tvStop;

  /// Send to a screen: tooltip of the Play button next to a TV.
  ///
  /// In en, this message translates to:
  /// **'Play on {name}'**
  String tvPlayOn(String name);

  /// Send to a screen: button next to a TV that plays the file on it.
  ///
  /// In en, this message translates to:
  /// **'Play'**
  String get tvPlay;

  /// Send to a screen: heading of the panel with the QR code and link for other devices.
  ///
  /// In en, this message translates to:
  /// **'A laptop, tablet or another phone'**
  String get tvOtherDevice;

  /// Send to a screen: explanation above the QR code.
  ///
  /// In en, this message translates to:
  /// **'Scan the code with the other device\'s camera, or type the link into its browser. Both must be on this Wi-Fi.'**
  String get tvScanOrType;

  /// Send to a screen: small line under the link. Keep 'http://' as it is.
  ///
  /// In en, this message translates to:
  /// **'Type it exactly, starting with http://'**
  String get tvTypeExactly;

  /// Send to a screen: button that copies the link; also its tooltip (a keyboard shortcut follows it).
  ///
  /// In en, this message translates to:
  /// **'Copy link'**
  String get tvCopyLink;

  /// Send to a screen: short message after the link was copied.
  ///
  /// In en, this message translates to:
  /// **'Link copied'**
  String get tvLinkCopied;

  /// Send to a screen: button that shares the link to another app.
  ///
  /// In en, this message translates to:
  /// **'Send link'**
  String get tvSendLink;

  /// Send to a screen: tooltip of the Send link button.
  ///
  /// In en, this message translates to:
  /// **'Send the link to another device'**
  String get tvSendLinkTip;

  /// Add page: button under a web page link that asks yt-dlp whether the page holds a video.
  ///
  /// In en, this message translates to:
  /// **'Look for a video on this page'**
  String get addLookForVideo;

  /// Tooltip of addLookForVideo.
  ///
  /// In en, this message translates to:
  /// **'Ask yt-dlp whether this page holds a video it can download'**
  String get addLookForVideoTip;

  /// Add page: label in front of the subtitle choices of a video.
  ///
  /// In en, this message translates to:
  /// **'Subtitles'**
  String get addSubtitles;

  /// Subtitle choice: none.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get addSubtitlesOff;

  /// Tooltip of addSubtitlesOff.
  ///
  /// In en, this message translates to:
  /// **'No subtitles'**
  String get addSubtitlesOffTip;

  /// Tooltip of a subtitle made by speech recognition.
  ///
  /// In en, this message translates to:
  /// **'Made by the site\'s speech recognition'**
  String get addSubtitlesAutoTip;

  /// Tooltip of a subtitle the site made: it is put into the video file.
  ///
  /// In en, this message translates to:
  /// **'Put into the video file'**
  String get addSubtitlesFileTip;

  /// Tooltip of the sound-only MP3 choice.
  ///
  /// In en, this message translates to:
  /// **'Sound only, as an mp3 file'**
  String get addFormatMp3Tip;

  /// Tooltip of the sound-only M4A choice.
  ///
  /// In en, this message translates to:
  /// **'Sound only, as an m4a file (no quality lost)'**
  String get addFormatM4aTip;

  /// Settings: the name of Just ask, the command sheet behind the orb.
  ///
  /// In en, this message translates to:
  /// **'Just ask'**
  String get settingsJustAsk;

  /// Settings: under Just ask. Only English commands work, typed or spoken.
  ///
  /// In en, this message translates to:
  /// **'Only English commands are supported'**
  String get settingsJustAskValue;

  /// Your computer: the paired computer did not answer.
  ///
  /// In en, this message translates to:
  /// **'The computer did not answer. Is it on the same Wi-Fi, with Rustium Downloader open?'**
  String get computerNoAnswer;

  /// Your computer: the computer removed this phone (or the key is wrong).
  ///
  /// In en, this message translates to:
  /// **'The computer no longer knows this phone. Pair again.'**
  String get computerForgotten;

  /// Your computer: the computer runs an older Rustium Downloader without the phone link.
  ///
  /// In en, this message translates to:
  /// **'Update Rustium Downloader on the computer to use this.'**
  String get computerNeedsNewer;

  /// Your computer: the scanned or pasted text is not a pairing code.
  ///
  /// In en, this message translates to:
  /// **'This is not a Rustium pairing code.'**
  String get computerNotACode;

  /// Your computer: the pairing code is a newer link version than this app understands.
  ///
  /// In en, this message translates to:
  /// **'Update Rustium Downloader on this phone to pair with this computer.'**
  String get computerPhoneTooOld;

  /// Your computer: under the pairing steps. 'Remember this phone' is a tick box under the computer's QR code.
  ///
  /// In en, this message translates to:
  /// **'To keep the pairing after Rustium Downloader closes on the computer, tick Remember this phone there before you scan.'**
  String get computerRememberHint;

  /// Stream picker (as the computer's stream mode).
  ///
  /// In en, this message translates to:
  /// **'Choose what to stream'**
  String get streamPickTitle;

  /// Stream picker (as the computer's stream mode).
  ///
  /// In en, this message translates to:
  /// **'Nothing picked yet'**
  String get streamPickNone;

  /// Stream picker (as the computer's stream mode).
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{count} file picked, played in this order} other{{count} files picked, played in this order}}'**
  String streamPicked(int count);

  /// Stream picker (as the computer's stream mode).
  ///
  /// In en, this message translates to:
  /// **'1 video selected'**
  String get streamSelectedVideo;

  /// Stream picker (as the computer's stream mode).
  ///
  /// In en, this message translates to:
  /// **'1 song selected'**
  String get streamSelectedSong;

  /// Stream picker (as the computer's stream mode).
  ///
  /// In en, this message translates to:
  /// **'1 file selected'**
  String get streamSelectedFile;

  /// Stream picker (as the computer's stream mode).
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{count} photo selected} other{{count} photos selected}}'**
  String streamSelectedPhotos(int count);

  /// Stream picker (as the computer's stream mode).
  ///
  /// In en, this message translates to:
  /// **'Stream video'**
  String get streamStartVideo;

  /// Stream picker (as the computer's stream mode).
  ///
  /// In en, this message translates to:
  /// **'Stream song'**
  String get streamStartSong;

  /// Stream picker (as the computer's stream mode).
  ///
  /// In en, this message translates to:
  /// **'Stream file'**
  String get streamStartFile;

  /// Stream picker (as the computer's stream mode).
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{Stream {count} photo} other{Stream {count} photos}}'**
  String streamStartPhotos(int count);

  /// Stream picker (as the computer's stream mode).
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{Stream {count} file} other{Stream {count} files}}'**
  String streamStartAll(int count);

  /// Stream picker (as the computer's stream mode).
  ///
  /// In en, this message translates to:
  /// **'Start streaming'**
  String get streamStartTip;

  /// Stream picker (as the computer's stream mode).
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get streamCancel;

  /// Stream picker (as the computer's stream mode).
  ///
  /// In en, this message translates to:
  /// **'Leave stream mode'**
  String get streamCancelTip;

  /// Stream picker (as the computer's stream mode).
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t share {name}'**
  String streamShareFileFailed(String name);

  /// Stream picker (as the computer's stream mode).
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{count} photo} other{{count} photos}}'**
  String streamPhotosTitle(int count);

  /// Stream picker (as the computer's stream mode).
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{count} file} other{{count} files}}'**
  String streamFilesTitle(int count);

  /// Stream picker (as the computer's stream mode).
  ///
  /// In en, this message translates to:
  /// **'Stream'**
  String get streamStart;

  /// Stream picker (as the computer's stream mode).
  ///
  /// In en, this message translates to:
  /// **'Tap what to play on a TV or another screen, in the order you want it. Tap again to take it out.'**
  String get streamPickHint;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>[
    'bn',
    'de',
    'en',
    'es',
    'fr',
    'hi',
    'id',
    'ja',
    'pt',
    'ru',
    'ta',
    'te',
    'tr',
    'vi',
    'zh',
  ].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'bn':
      return AppLocalizationsBn();
    case 'de':
      return AppLocalizationsDe();
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
    case 'fr':
      return AppLocalizationsFr();
    case 'hi':
      return AppLocalizationsHi();
    case 'id':
      return AppLocalizationsId();
    case 'ja':
      return AppLocalizationsJa();
    case 'pt':
      return AppLocalizationsPt();
    case 'ru':
      return AppLocalizationsRu();
    case 'ta':
      return AppLocalizationsTa();
    case 'te':
      return AppLocalizationsTe();
    case 'tr':
      return AppLocalizationsTr();
    case 'vi':
      return AppLocalizationsVi();
    case 'zh':
      return AppLocalizationsZh();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
