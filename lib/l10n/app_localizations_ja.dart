// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Japanese (`ja`).
class AppLocalizationsJa extends AppLocalizations {
  AppLocalizationsJa([String locale = 'ja']) : super(locale);

  @override
  String get languageName => '日本語';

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
  String get unknownSize => 'サイズ不明';

  @override
  String durationSeconds(int s) {
    return '$s秒';
  }

  @override
  String durationMinutes(int m) {
    return '$m分';
  }

  @override
  String durationMinutesSeconds(int m, int s) {
    return '$m分$s秒';
  }

  @override
  String durationHours(int h) {
    return '$h時間';
  }

  @override
  String durationHoursMinutes(int h, int m) {
    return '$h時間$m分';
  }

  @override
  String get agoJustNow => 'たった今';

  @override
  String agoMinutes(int m) {
    return '$m分前';
  }

  @override
  String agoHours(int h) {
    return '$h時間前';
  }

  @override
  String get agoYesterday => '昨日';

  @override
  String agoDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count日前',
    );
    return '$_temp0';
  }

  @override
  String get commonCancel => 'キャンセル';

  @override
  String get commonBack => '戻る';

  @override
  String get commonSet => 'OK';

  @override
  String get commonClear => 'クリア';

  @override
  String get commonDone => '完了';

  @override
  String get commonSettings => '設定';

  @override
  String get commonNoLimit => '制限なし';

  @override
  String get commonAuto => '自動';

  @override
  String get commonOpen => '開く';

  @override
  String get commonSend => '送信';

  @override
  String get commonShare => 'シェア';

  @override
  String get commonRemove => 'リストから削除';

  @override
  String get commonPause => '一時停止';

  @override
  String get commonResume => '再開';

  @override
  String get commonAdd => '追加';

  @override
  String get commonPaste => '貼り付け';

  @override
  String get commonWifi => 'Wi-Fi';

  @override
  String get commonMobileData => 'モバイルデータ';

  @override
  String get commonEthernet => 'イーサネット';

  @override
  String get commonDownload => 'ダウンロード';

  @override
  String get addDownloadButton => 'ダウンロード';

  @override
  String percentValue(int n) {
    return '$n%';
  }

  @override
  String get commonUpload => 'アップロード';

  @override
  String get commonPing => 'Ping';

  @override
  String get settingsLanguage => '言語';

  @override
  String get settingsLanguageSystem => 'システムのデフォルト';

  @override
  String get dashToday => '今日';

  @override
  String dashIn(String time) {
    return '$timeで受信';
  }

  @override
  String get dashLast7Days => '過去7日間';

  @override
  String dashOnDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '稼働$count日',
    );
    return '$_temp0';
  }

  @override
  String get dashAverageSpeed => '平均速度';

  @override
  String get dashWhileBusy => '今日、ダウンロード中';

  @override
  String get dashPeakSpeed => '最高速度';

  @override
  String get dashFastestToday => '今日の最速';

  @override
  String get dashTimeLeft => '残り時間';

  @override
  String get dashNone => 'なし';

  @override
  String get dashNothingRunning => '進行中なし';

  @override
  String dashRunning(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count件進行中',
    );
    return '$_temp0';
  }

  @override
  String dashWaiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count件待機中',
    );
    return '$_temp0';
  }

  @override
  String get dashSavedAtMost => '最大短縮時間';

  @override
  String get dashBySplitting => 'ファイル分割で';

  @override
  String get dashConnections => '接続数';

  @override
  String dashEach(String speed) {
    return '各$speed';
  }

  @override
  String get dashNoneOpen => '接続なし';

  @override
  String get dashTorrentPeers => 'トレントのピア';

  @override
  String get dashNoTorrent => '進行中のトレントなし';

  @override
  String dashInTorrents(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count件のトレント',
    );
    return '$_temp0';
  }

  @override
  String get dashUploadedToday => '今日のアップロード';

  @override
  String get dashToPeers => 'トレントのピアへ';

  @override
  String get dashShareRatio => '還元率';

  @override
  String get dashSentPerReceived => 'ダウンロード1あたり';

  @override
  String get dashBusiestHour => 'ピーク時間帯';

  @override
  String get dashIn24Hours => '過去24時間';

  @override
  String get dashAddedToday => '今日の追加';

  @override
  String dashInTheList(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'リストに$count件',
    );
    return '$_temp0';
  }

  @override
  String get dashOverTime => 'ダウンロード量の推移';

  @override
  String dashLastHours(String size) {
    return '過去24時間で$size';
  }

  @override
  String dashLastDays(String size) {
    return '過去7日間で$size';
  }

  @override
  String get dashRange24Hours => '24時間';

  @override
  String get dashRange7Days => '7日間';

  @override
  String get dashResults => '結果';

  @override
  String get dashFinished => '完了';

  @override
  String get dashFailedOrStuck => '失敗または停滞';

  @override
  String get dashNothingFinished => 'まだ完了していません';

  @override
  String get dashNothingStuck => '停滞はありません';

  @override
  String get dashSomeStuck => '一部確認が必要です';

  @override
  String get dashDownloadedAndLeft => 'ダウンロード済みと残り';

  @override
  String get dashDownloaded => 'ダウンロード済み';

  @override
  String get dashLeftToGo => '残り';

  @override
  String get dashNothingLeft => '残りはありません';

  @override
  String get dashWaitingForData => 'データを待機中';

  @override
  String dashAboutLeft(String time) {
    return 'この速度で約$time';
  }

  @override
  String get dashAddedEachDay => '日ごとの追加';

  @override
  String get dashNothingAdded => '過去7日間の追加はありません';

  @override
  String get dashKindVideo => '動画';

  @override
  String get dashKindMusic => '音楽';

  @override
  String get dashKindDocument => 'ドキュメント';

  @override
  String get dashKindArchive => '圧縮ファイル';

  @override
  String get dashKindProgram => 'プログラム';

  @override
  String get dashKindImage => '画像';

  @override
  String get dashKindTorrent => 'トレント';

  @override
  String get dashKindOther => 'その他';

  @override
  String get dashWhenYouDownload => 'ダウンロードする時間帯';

  @override
  String get dashBrighterHours => '明るいほどデータ量が多い時間帯です';

  @override
  String get dashRidgeTitle => '過去10分間の速度';

  @override
  String get dashRidgeNote => '高いほど、その速度だった時間が長くなります';

  @override
  String get dashRidgeEmpty => 'ダウンロード中に山が描かれます';

  @override
  String get dashWhereFrom => 'ダウンロード元';

  @override
  String get dashSitesEmpty => 'サイトがここに表示されます';

  @override
  String get dashByNetwork => 'ネットワーク別';

  @override
  String get dashNoNetwork => 'ネットワークが見つかりません';

  @override
  String get dashBiggest => 'サイズの大きいダウンロード';

  @override
  String get jobPageGone => 'このダウンロードは削除されました';

  @override
  String get jobPageMoreTip => 'その他';

  @override
  String get jobPageFinished => '完了';

  @override
  String get jobPageStopped => '停止';

  @override
  String jobPagePausedAt(String percent) {
    return '$percentで一時停止中';
  }

  @override
  String get jobPageWaitingSlot => '空きを待機中';

  @override
  String get jobPageChecking => '保存済みのデータを確認中';

  @override
  String get jobPageLookingForPeers => '共有中のユーザーを検索中';

  @override
  String get jobPageConnecting => '接続中';

  @override
  String get jobPageDownloading => 'ダウンロード中';

  @override
  String jobPageDoneOfTotal(String done, String total) {
    return '$done / $total';
  }

  @override
  String get jobPageSmallerGraph => 'グラフを縮小';

  @override
  String get jobPageBiggerGraph => 'グラフを拡大';

  @override
  String get jobPageWholeDownload => 'ダウンロード全体';

  @override
  String get jobPageLastMinute => '直近1分間';

  @override
  String get jobPageTapForGraph => 'タップしてグラフを表示';

  @override
  String get jobPageTimeLeft => '残り時間';

  @override
  String get jobPageWorkingItOut => '計算中';

  @override
  String get jobPageNotRunning => '実行していません';

  @override
  String get jobPageSize => 'サイズ';

  @override
  String get jobPageConnections => '接続数';

  @override
  String jobPageConnectionsOpen(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count本接続中',
    );
    return '$_temp0';
  }

  @override
  String get jobPageNetworks => 'ネットワーク';

  @override
  String get jobPageNoneYet => 'まだありません';

  @override
  String get jobPageServer => 'サーバー';

  @override
  String get jobPagePauseResume => '一時停止と再開';

  @override
  String get jobPageSupported => '対応';

  @override
  String get jobPageStartsAgain => '最初からやり直し';

  @override
  String get jobPageLimit => '制限';

  @override
  String jobPageLimitDown(String speed) {
    return '下り$speed';
  }

  @override
  String jobPageLimitUp(String speed) {
    return '上り$speed';
  }

  @override
  String get jobPageAdded => '追加日時';

  @override
  String get jobPagePlay => '再生';

  @override
  String get jobPageOnTv => 'テレビで';

  @override
  String get jobPageSendToTv => 'テレビやパソコンに送信';

  @override
  String get jobPageSendTip => 'ファイルをアプリや他の人に送信';

  @override
  String get jobPageTryAgain => '再試行';

  @override
  String get jobPageForceStart => '強制開始';

  @override
  String get jobPageFindPeers => 'ピアを検索';

  @override
  String get jobPageFindPeersTip => 'ピアを再検索';

  @override
  String get jobPageSpeedLimitTitle => 'このダウンロードの速度制限';

  @override
  String get jobPageDownloadLimit => 'ダウンロード制限';

  @override
  String get jobPageDownloadLimitNote => 'このダウンロードの最大速度';

  @override
  String get jobPageUploadLimit => 'アップロード制限';

  @override
  String get jobPageUploadLimitNote =>
      'ダウンロード中、スマートフォンはこのトレントの一部を他の人にも送信します。その送信速度の上限です。';

  @override
  String get jobPageConnectionsNote =>
      'このダウンロードだけの設定で、すべてのネットワークで分け合います。「自動」では設定画面の値を使います。';

  @override
  String get jobPageConnectionsWheel => 'このダウンロードの接続数';

  @override
  String get jobPagePeopleSharing => '共有中のユーザー';

  @override
  String get jobPageConnected => '接続中';

  @override
  String get jobPageHaveItAll => 'すべて所有';

  @override
  String get jobPageKnown => '検出済み';

  @override
  String jobPageCountries(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '国・地域',
    );
    return '$_temp0';
  }

  @override
  String get jobPageNoOneYet => 'まだ誰も接続していません';

  @override
  String get jobPageGeoNote => '国・地域は DB-IP をもとに、このスマートフォン上で判定しています';

  @override
  String jobPageTrackers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'トラッカー  $count',
    );
    return '$_temp0';
  }

  @override
  String get jobMenuSpeedLimit => '速度制限';

  @override
  String get jobMenuPlayOrOpen => '再生または開く';

  @override
  String get jobMenuCopyLink => 'リンクをコピー';

  @override
  String get jobMenuLinkCopied => 'リンクをコピーしました';

  @override
  String get jobMenuDetails => '詳細';

  @override
  String get jobMenuRemoveTitle => 'リストから削除しますか？';

  @override
  String get jobMenuRemoveKeepOrDelete => 'ファイルをスマートフォンに残すか、一緒に削除できます。';

  @override
  String get jobMenuRemovePartDeleted => 'ここまでにダウンロードした部分は削除されます。';

  @override
  String get jobMenuKeepFile => 'ファイルを残す';

  @override
  String get jobMenuDeleteFile => 'ファイルを削除';

  @override
  String get jobRowPaused => '一時停止中';

  @override
  String get jobRowWaiting => '待機中';

  @override
  String get jobRowTorrent => 'トレント';

  @override
  String get jobRowVideoSite => '動画サイト';

  @override
  String get jobRowGettingDetails => 'トレント情報を取得中';

  @override
  String jobRowPeers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count件のピア',
    );
    return '$_temp0';
  }

  @override
  String get jobPartsPhone => 'スマートフォン';

  @override
  String jobPartsFiles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ファイル  $count',
    );
    return '$_temp0';
  }

  @override
  String get historyStart => '開始';

  @override
  String get historyFastest => '最速';

  @override
  String historyRan(String time) {
    return '実行時間$time';
  }

  @override
  String get historyTitle => '速度の履歴';

  @override
  String get historyTapOne => 'タップしてグラフを表示';

  @override
  String historyAtBest(String speed) {
    return '最速$speed';
  }

  @override
  String get flowCardReady => 'いつでも開始できます';

  @override
  String flowCardWaiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count件待機中',
    );
    return '$_temp0';
  }

  @override
  String get flowCardIdle => 'ダウンロードしていません';

  @override
  String flowCardDownloading(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count件ダウンロード中',
    );
    return '$_temp0';
  }

  @override
  String flowCardTimeLeft(String time) {
    return '残り$time';
  }

  @override
  String flowCardUp(String speed) {
    return '上り$speed';
  }

  @override
  String get flowCardSpeed => '速度';

  @override
  String get flowCardLeftToGet => '残り';

  @override
  String flowCardNetworks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ネットワーク',
    );
    return '$_temp0';
  }

  @override
  String get downloadsFilterAll => 'すべて';

  @override
  String get downloadsFilterActive => '進行中';

  @override
  String get downloadsFilterDone => '完了';

  @override
  String get downloadsFilterVideos => '動画';

  @override
  String get downloadsFilterMusic => '音楽';

  @override
  String get downloadsFilterOther => 'その他';

  @override
  String get downloadsPasteHint => 'リンクを貼り付けてダウンロード';

  @override
  String get downloadsPasteLinkTip => 'リンクを貼り付け';

  @override
  String get downloadsAddTip => 'ダウンロードを追加';

  @override
  String downloadsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count件のダウンロード',
    );
    return '$_temp0';
  }

  @override
  String get downloadsPauseAll => 'すべて一時停止';

  @override
  String get downloadsResumeAll => 'すべて再開';

  @override
  String get downloadsEmptyTitle => 'まだ何もありません';

  @override
  String get downloadsEmptyFilteredTitle => 'このリストは空です';

  @override
  String get downloadsEmptyBody =>
      'リンクを貼り付けるか、他のアプリから共有してください。ダウンロードを長押しすると、すべての操作が表示されます。';

  @override
  String get downloadsEmptyFilteredBody => 'この種類のダウンロードがここに表示されます。';

  @override
  String get dashboardNothingRunning => '進行中のダウンロードなし';

  @override
  String get dashboardRunningNow => '進行中';

  @override
  String get dashboardNotFinished => '未完了';

  @override
  String get dashboardAllDownloads => 'すべてのダウンロード';

  @override
  String get dashboardEmptyNoDownloads =>
      'リンクを追加するか、他のアプリから共有するか、Magnet リンクを開いてください。';

  @override
  String get dashboardAllFinished => 'すべてのダウンロードが完了しました。';

  @override
  String get dashboardAddTitle => 'ダウンロードを追加';

  @override
  String get dashboardAddSubtitle => 'リンク、Magnet リンク、.torrent ファイル';

  @override
  String get dashboardPasteLinkTip => 'リンクを貼り付け';

  @override
  String get dashboardDownloadedToday => '今日のダウンロード量';

  @override
  String dashboardFilesFinished(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '完了したファイル',
    );
    return '$_temp0';
  }

  @override
  String get dashboardFastestLastMinute => '直近1分間の最速';

  @override
  String get shellTorrentAdded => 'トレントを追加しました';

  @override
  String get shellTabDashboard => 'ダッシュボード';

  @override
  String get shellTabDownloads => 'ダウンロード';

  @override
  String get shellTabSpeedTest => '速度テスト';

  @override
  String get widgetsFileTag => 'ファイル';

  @override
  String get chartNow => '現在';

  @override
  String get gaugeOneGigabit => '1G';

  @override
  String get storeUnnamedDownload => 'ダウンロード';

  @override
  String get nativePhoneName => 'スマートフォン';

  @override
  String notificationDownloadingName(String name) {
    return '$nameをダウンロード中';
  }

  @override
  String notificationDownloadingFiles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count件のファイルをダウンロード中',
    );
    return '$_temp0';
  }

  @override
  String notificationWaiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count件待機中',
    );
    return '$_temp0';
  }

  @override
  String notificationPaused(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count件一時停止中',
    );
    return '$_temp0';
  }

  @override
  String get notificationFinished => 'ダウンロードが完了しました';

  @override
  String get notificationTapToOpen => 'タップして開きます';

  @override
  String notificationTimeLeft(String time) {
    return '残り$time';
  }

  @override
  String get notificationPauseAll => 'すべて一時停止';

  @override
  String get notificationResumeAll => 'すべて再開';

  @override
  String get notificationChannelProgress => 'ダウンロード';

  @override
  String get notificationChannelProgressAbout => 'ファイルのダウンロード中に進行状況を表示';

  @override
  String get notificationChannelDone => '完了';

  @override
  String get notificationChannelDoneAbout => 'ダウンロードの完了時';

  @override
  String get settingsGroupDownloads => 'ダウンロード';

  @override
  String get settingsDownloadFolder => '保存先フォルダー';

  @override
  String get settingsSpeedLimit => '速度制限';

  @override
  String settingsLimitEach(String speed) {
    return 'ダウンロードごとに$speed';
  }

  @override
  String settingsLimitAll(String speed) {
    return 'すべてのダウンロードで$speed';
  }

  @override
  String get settingsConnections => '接続数';

  @override
  String settingsConnsValue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ネットワークごとに$count本',
    );
    return '$_temp0';
  }

  @override
  String get settingsDownloadsAtOnce => '同時ダウンロード数';

  @override
  String settingsAtOnceValue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '同時に$count件',
    );
    return '$_temp0';
  }

  @override
  String get settingsNetworks => 'ネットワーク';

  @override
  String get settingsNetworksBoth => 'Wi-Fi とモバイルデータを併用';

  @override
  String get settingsGroupApp => 'アプリ';

  @override
  String get settingsNotifications => '通知';

  @override
  String get settingsNotifyAll => '進行状況と完了時';

  @override
  String get settingsNotifyProgressOnly => '進行状況のみ';

  @override
  String get settingsTheme => 'テーマ';

  @override
  String get settingsThemeLight => 'ライト';

  @override
  String get settingsThemeBlack => 'ブラック';

  @override
  String get settingsSpeedHistory => '速度の履歴';

  @override
  String get settingsSpeedHistoryValue => 'ダウンロードごとのグラフ。このスマートフォンにのみ保存されます';

  @override
  String get settingsCopiedLinks => 'コピーしたリンク';

  @override
  String get settingsCopiedLinksValue => 'コピーしたリンクで「ダウンロードを追加」を開く';

  @override
  String get settingsGroupTools => 'ツール';

  @override
  String get settingsSpeedTest => '速度テスト';

  @override
  String get settingsSpeedTestValue => '全ネットワーク同時、または個別に';

  @override
  String get settingsYourComputer => 'パソコン連携';

  @override
  String get settingsYourComputerValue => 'パソコンの Rustium にリンクを送信';

  @override
  String get settingsGroupVideoSites => '動画サイト';

  @override
  String get settingsAbout => '情報';

  @override
  String get settingsAboutValue => 'バージョン、rustium.app、今後の予定';

  @override
  String get settingsClearHistoryTitle => '速度の履歴をクリアしますか？';

  @override
  String get settingsClearHistoryBody =>
      '各ダウンロードのグラフがこのスマートフォンから削除されます。ダウンロードはそのまま残ります。';

  @override
  String get settingsThisPhone => 'このスマートフォン';

  @override
  String get settingsVideoUpdating => '動画サイト対応を更新中';

  @override
  String get settingsVideoUpdate => '動画サイト対応を更新';

  @override
  String get settingsVideoUpdateValue => 'サイトはよく変わります。うまく動かなくなったら更新してください。';

  @override
  String get settingsVideoUpToDate => '最新の状態です';

  @override
  String settingsVideoUpdateFailed(String error) {
    return '更新できませんでした：$error';
  }

  @override
  String get settingsFolderSavedIn => '保存先';

  @override
  String get settingsFolderPublicNote =>
      '「ファイル」アプリの「ダウンロード」内の「Rustium」にあります。写真と動画はギャラリーにも表示されます。';

  @override
  String get settingsFolderPrivateNote =>
      'このスマートフォンでは、アプリ専用のフォルダーに保存されます。別の場所に移すには、完了したダウンロードで「送信」を使ってください。';

  @override
  String get settingsNotifyProgress => '進行状況';

  @override
  String get settingsNotifyProgressValue =>
      'ダウンロード中は常に表示され、アプリを閉じてもダウンロードが続きます';

  @override
  String get settingsNotifyDone => 'ダウンロードの完了時';

  @override
  String get settingsNotifyPhoneSettings => 'スマートフォンの通知設定';

  @override
  String get tuningLimitSubtitle => '通話やスマートフォンの他の機能のために余裕を残します';

  @override
  String get tuningNoLimitNote => 'ネットワークの最大速度でダウンロードします';

  @override
  String get tuningEachTitle => 'ダウンロードごと';

  @override
  String get tuningEachNote => 'すべてのダウンロードに同じ制限がかかります。個別の画面で変更できます。';

  @override
  String get tuningAllTitle => 'すべてのダウンロードの合計';

  @override
  String get tuningAllNote => 'すべてのダウンロードで共通の制限';

  @override
  String get tuningLimitEach => 'ダウンロードごとの制限';

  @override
  String get tuningLimitAll => 'すべてのダウンロードの合計制限';

  @override
  String tuningLimitUnits(String kb, String mb) {
    return '$kb または $mb。表示される速度と同じ単位です';
  }

  @override
  String get tuningUploadTitle => 'トレントのアップロード制限';

  @override
  String get tuningUploadNote =>
      'トレントのダウンロード中、スマートフォンはその一部を他の人にも送信します。その送信速度の上限です。';

  @override
  String get tuningConnsSubtitle => '同時に取得する分割数';

  @override
  String get tuningConnsBody =>
      'Web のダウンロードは複数のパーツに分けられ、使用中のすべてのネットワークで複数の接続から同時に取得されます。多いほど速くなることがありますが、少数の接続しか許可しないサーバーもあります。';

  @override
  String get tuningConnsCardTitle => 'ネットワークごと';

  @override
  String tuningConnsNote(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '合計で最大$count本。実行中のダウンロードには次の再接続時に適用されます。',
    );
    return '$_temp0';
  }

  @override
  String get tuningConnsTypeTitle => 'ネットワークごとの接続数';

  @override
  String tuningConnsStart(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '初期値は$countです。',
    );
    return '$_temp0';
  }

  @override
  String get tuningAtOnceSubtitle => '残りは順番を待ちます';

  @override
  String get tuningAtOnceBody =>
      'この数を超えたダウンロードは待機し、他が完了すると開始します。ダウンロードを長押しして「強制開始」を選ぶと、順番を飛ばせます。';

  @override
  String get tuningAtOnceCardTitle => '同時に実行';

  @override
  String get tuningAtOnceNote => 'すぐに反映されます。数字をタップすると入力できます。';

  @override
  String get aboutVisit => 'rustium.app を開く';

  @override
  String get aboutVisitTip => 'ブラウザで rustium.app を開きます';

  @override
  String get aboutVersion => 'バージョン';

  @override
  String get aboutEdition => 'エディション';

  @override
  String get aboutEditionFull => 'フル版：Web、トレント、動画サイト';

  @override
  String get aboutEditionPlay => 'Google Play 版：Web、トレント';

  @override
  String get aboutEditionIphone => 'iPhone 版：Web ダウンロード、パソコン連携、AirPlay';

  @override
  String get aboutOpenSource => '無料のオープンソース';

  @override
  String get aboutOpenSourceValue => 'Apache-2.0。Rust で開発されています。';

  @override
  String get aboutPrivate => 'プライバシー';

  @override
  String get aboutPrivateValue => 'あなたに関する情報は一切収集・送信されません。';

  @override
  String get aboutPeerCountries => 'ピアの国・地域';

  @override
  String get aboutPeerCountriesValue =>
      'DB-IP（db-ip.com）の IP to Country Lite、CC BY 4.0';

  @override
  String get aboutLicences => 'オープンソースライセンス';

  @override
  String get aboutComingNext => '近日公開';

  @override
  String get aboutNextBody => 'ファミリーの次のアプリです。最新情報は rustium.app でご確認ください。';

  @override
  String get networksSubtitle => '各ダウンロードはオンにしたすべてのネットワークを使います';

  @override
  String get networksTotalCaption => '現在のすべてのネットワークの合計';

  @override
  String get networksNotConnected => '未接続';

  @override
  String get networksStarting => '起動中';

  @override
  String get networksMobileOff => 'オフです。下でオンにできます';

  @override
  String get networksEthernetHint => 'USB-C イーサネットアダプターを接続してください';

  @override
  String get networksMobileWithWifi => 'Wi-Fi 接続中もモバイルデータを使用';

  @override
  String get networksMobileWithWifiBody =>
      'Wi-Fi と同時にモバイルデータもオンにして、両方でダウンロードします。データ通信量を消費します。';

  @override
  String get networksNoMobileData => 'このスマートフォンはモバイルデータに対応していません。';

  @override
  String get networksStopMobile => 'モバイルデータの使用を停止';

  @override
  String get networksUseMobileToo => 'モバイルデータも使用';

  @override
  String get networksFootnote =>
      'スマートフォンが一度に接続できる Wi-Fi は一つだけなので、二つの Wi-Fi で同じダウンロードを分担することはできません。Wi-Fi、モバイルデータ、イーサネットの組み合わせなら可能です。';

  @override
  String networksStopUsing(String network) {
    return '$networkの使用を停止';
  }

  @override
  String networksUse(String network) {
    return '$networkを使用';
  }

  @override
  String get speedPickerTypeSpeed => '速度を入力';

  @override
  String get speedPickerLimitOn => '制限オン';

  @override
  String get speedPickerHintOn => 'ホイールを回すか、数字をタップして入力します。';

  @override
  String get speedPickerHintOff => '制限をオンにすると速度を設定できます。';

  @override
  String wheelNumberRange(String min, String max) {
    return '$minから$maxまでの数字を入力してください';
  }

  @override
  String get wheelTypeNumber => '数字を入力';

  @override
  String get shareTitle => '速度をシェア';

  @override
  String get shareSubtitle => 'ストーリーやフィード用の画像';

  @override
  String get shareShape => '形状';

  @override
  String get shareStory => 'ストーリー';

  @override
  String get shareSquare => '正方形';

  @override
  String get shareResults => 'カードに表示する結果';

  @override
  String get shareEvery => 'すべての結果';

  @override
  String get shareAllTogether => 'すべて同時';

  @override
  String get shareAllNetworks => '全ネットワーク同時';

  @override
  String get shareSpeedTest => '速度テスト';

  @override
  String get shareMaking => '画像を作成中';

  @override
  String get shareButtonTip => 'SNS やチャットにシェア';

  @override
  String shareFailed(String error) {
    return '画像を作成できませんでした：$error';
  }

  @override
  String get speedTestTitle => '速度テスト';

  @override
  String get speedTestSubtitle => 'ネットワークの実際の速さ';

  @override
  String get speedTestAllTogether => 'すべて同時';

  @override
  String get speedTestChooseHow => 'テスト方法を選んで開始';

  @override
  String get speedTestTapStart => '「開始」をタップして測定';

  @override
  String speedTestResult(String network) {
    return '結果：$network';
  }

  @override
  String speedTestSpeedForDownloads(String speed) {
    return '$speedでダウンロード';
  }

  @override
  String speedTestMobileDataUse(int megabytes) {
    String _temp0 = intl.Intl.pluralLogic(
      megabytes,
      locale: localeName,
      other: 'モバイルデータのテストでは、最大$megabytes MB のデータ通信量を使用します。',
    );
    return '$_temp0';
  }

  @override
  String get speedTestStop => '停止';

  @override
  String get speedTestStopTip => 'テストを停止';

  @override
  String get speedTestStart => '開始';

  @override
  String get speedTestAgain => '再テスト';

  @override
  String get speedTestStartTip => 'テストを開始';

  @override
  String get speedTestShare => '結果をシェア';

  @override
  String get speedTestShareTip => '画像としてシェア';

  @override
  String get speedTestFootnote =>
      'Cloudflare の速度テストサーバーで測定しています。結果はスマートフォン、ストレージ、時間帯によって変わります。';

  @override
  String get speedTestEveryNetwork => 'すべてのネットワーク';

  @override
  String get speedTestEveryNetworkSub => '個別に、その後すべて同時に';

  @override
  String get speedTestOneNetwork => '単一ネットワーク';

  @override
  String get speedTestOneNetworkSub => 'どれかを選択';

  @override
  String speedTestJump(int percent) {
    return '単独で最速のネットワークより+$percent%';
  }

  @override
  String get speedTestForDownloads => 'ダウンロード速度';

  @override
  String get speedTestNoInternet => 'このネットワークではインターネットに接続できませんでした。';

  @override
  String addCouldNotReadVideo(String error) {
    return 'この動画を読み込めませんでした：$error';
  }

  @override
  String get addVideoTitle => '動画';

  @override
  String get addTitle => 'ダウンロードを追加';

  @override
  String get addWayLink => 'リンク';

  @override
  String get addWayLinkFilesVideos => 'ファイルと動画';

  @override
  String get addWayLinkAnyFile => '任意のファイル';

  @override
  String get addWayMagnet => 'Magnet';

  @override
  String get addWayTorrentFile => 'トレントファイル';

  @override
  String get addHintTorrent => 'トレントです。共有しているユーザーからダウンロードします。';

  @override
  String get addHintMagnet => 'magnet: で始まるリンクを貼り付けてください';

  @override
  String get addHintWebFile => 'Web 上のファイルです。複数の接続で同時にダウンロードします。';

  @override
  String get addReadingVideo => '動画を読み込み中';

  @override
  String get addHintVideoPage => '動画ページです。下で画質を選んでください。';

  @override
  String get addHintPageNotFile => 'ファイルではなくページです。ページそのものを保存します。';

  @override
  String get addHintMovedToMagnet => 'Magnet リンクなので、「Magnet」に移動しました。';

  @override
  String get addHintLinks => 'リンクは https:// で始まります';

  @override
  String get addPasteLink => 'リンクを貼り付け';

  @override
  String get addWorking => '処理中';

  @override
  String get addChooseTorrent => '.torrent ファイルを選択';

  @override
  String get addChooseTorrentSub => '「ダウンロード」「ファイル」など、ファイルを保存するアプリから';

  @override
  String get addOpenFromOtherApp =>
      '他のアプリから .torrent ファイルを開くこともできます。その際、アプリの選択肢に Rustium が表示されます。';

  @override
  String get addFormatBest => '最高';

  @override
  String get addFormatBestSub => '最高画質';

  @override
  String get addFormatAudio => '音声のみ';

  @override
  String get addFormatAudioSub => '映像なしで音声だけ';

  @override
  String computerSentTo(String name) {
    return '$nameに送信しました';
  }

  @override
  String get computerTitle => 'パソコン連携';

  @override
  String get computerSubtitle => 'パソコンの Rustium にリンクを送信';

  @override
  String get computerForget => 'このパソコンとの連携を解除';

  @override
  String get computerNeedsUpdate =>
      'パソコンの Rustium Downloader の次回アップデートが必要です。公開後は、数秒でペアリングできます。';

  @override
  String get computerStep1 =>
      'パソコンで Rustium Downloader を開き、「スマートフォン」を押して「スマートフォンをペアリング」を選びます。';

  @override
  String get computerStep1Sub =>
      'Mac または Windows のパソコンを、このスマートフォンと同じ Wi-Fi に接続してください。';

  @override
  String get computerStep2 => 'コードが表示されます。';

  @override
  String get computerStep2Sub => 'コードは1回だけ、10分間使えます。';

  @override
  String get computerStep3 => 'スマートフォンのカメラをコードに向け、表示されたリンクをタップします。';

  @override
  String get computerStep3Sub => 'ここで Rustium が開き、ペアリングが完了します。インターネットは経由しません。';

  @override
  String get computerPastePairingLink => 'またはペアリング用リンクを貼り付け';

  @override
  String get computerPair => 'ペアリング';

  @override
  String get computerConnecting => '接続中';

  @override
  String computerDownloadingCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count件ダウンロード中',
    );
    return '$_temp0';
  }

  @override
  String get computerSendLinkHint => 'パソコンにリンクを送信';

  @override
  String get computerPasteLink => 'リンクを貼り付け';

  @override
  String get computerSending => '送信中';

  @override
  String get computerSendTip => 'パソコンに送信';

  @override
  String get computerOnTheComputer => 'パソコンのダウンロード';

  @override
  String computerSizeOf(String done, String total) {
    return '$done / $total';
  }

  @override
  String computerTimeLeft(String time) {
    return '残り$time';
  }

  @override
  String get computerPauseTip => 'パソコンで一時停止';

  @override
  String get computerResumeTip => 'パソコンで再開';

  @override
  String tvDidNotStart(String error) {
    return 'テレビで再生を開始できませんでした：$error';
  }

  @override
  String get tvTitle => '画面に送信';

  @override
  String get tvLooking => '同じ Wi-Fi 上のテレビを検索中';

  @override
  String get tvFound => '同じ Wi-Fi 上のテレビ';

  @override
  String get tvExplainer => 'スマートテレビ、Fire TV など、ネットワーク再生に対応した画面がここに表示されます。';

  @override
  String get tvStopTip => 'このテレビで停止';

  @override
  String get tvStop => '停止';

  @override
  String tvPlayOn(String name) {
    return '$nameで再生';
  }

  @override
  String get tvPlay => '再生';

  @override
  String get tvOtherDevice => 'ノートパソコン、タブレット、他のスマートフォン';

  @override
  String get tvScanOrType =>
      '他のデバイスのカメラでコードをスキャンするか、そのブラウザにリンクを入力してください。どちらもこの Wi-Fi に接続している必要があります。';

  @override
  String get tvTypeExactly => 'http:// から正確に入力してください';

  @override
  String get tvCopyLink => 'リンクをコピー';

  @override
  String get tvLinkCopied => 'リンクをコピーしました';

  @override
  String get tvSendLink => 'リンクを送信';

  @override
  String get tvSendLinkTip => 'リンクを他のデバイスに送信';

  @override
  String get addLookForVideo => 'このページの動画を探す';

  @override
  String get addLookForVideoTip => 'このページにダウンロードできる動画があるか yt-dlp で確認';

  @override
  String get addSubtitles => '字幕';

  @override
  String get addSubtitlesOff => 'オフ';

  @override
  String get addSubtitlesOffTip => '字幕なし';

  @override
  String get addSubtitlesAutoTip => 'サイトの音声認識で作成された字幕';

  @override
  String get addSubtitlesFileTip => '動画ファイルに埋め込み';

  @override
  String get addFormatMp3Tip => '音声のみ、mp3 ファイルとして保存';

  @override
  String get addFormatM4aTip => '音声のみ、m4a ファイルとして保存（音質の劣化なし）';

  @override
  String get settingsJustAsk => '質問する';

  @override
  String get settingsJustAskValue => '英語のコマンドのみ対応しています';

  @override
  String get computerNoAnswer =>
      'パソコンから応答がありません。同じ Wi-Fi に接続し、Rustium Downloader を開いていますか？';

  @override
  String get computerForgotten => 'パソコンはこのスマートフォンを認識しなくなりました。もう一度ペアリングしてください。';

  @override
  String get computerNeedsNewer =>
      'これを使うには、パソコンの Rustium Downloader を更新してください。';

  @override
  String get computerNotACode => 'これは Rustium のペアリングコードではありません。';

  @override
  String get computerPhoneTooOld =>
      'このパソコンとペアリングするには、このスマートフォンの Rustium Downloader を更新してください。';

  @override
  String get computerRememberHint =>
      'パソコンの Rustium Downloader を閉じた後もペアリングを残すには、スキャンする前にパソコンで「このスマートフォンを記憶」にチェックを入れてください。';

  @override
  String get streamPickTitle => 'ストリーミングするものを選択';

  @override
  String get streamPickNone => 'まだ何も選んでいません';

  @override
  String streamPicked(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count個のファイルを選択中（この順に再生）',
    );
    return '$_temp0';
  }

  @override
  String get streamSelectedVideo => '動画を1つ選択中';

  @override
  String get streamSelectedSong => '曲を1つ選択中';

  @override
  String get streamSelectedFile => 'ファイルを1つ選択中';

  @override
  String streamSelectedPhotos(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '写真を$count枚選択中',
    );
    return '$_temp0';
  }

  @override
  String get streamStartVideo => '動画をストリーミング';

  @override
  String get streamStartSong => '曲をストリーミング';

  @override
  String get streamStartFile => 'ファイルをストリーミング';

  @override
  String streamStartPhotos(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '写真$count枚をストリーミング',
    );
    return '$_temp0';
  }

  @override
  String streamStartAll(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count個のファイルをストリーミング',
    );
    return '$_temp0';
  }

  @override
  String get streamStartTip => 'ストリーミングを開始';

  @override
  String get streamCancel => 'キャンセル';

  @override
  String get streamCancelTip => 'ストリーミングモードを終了';

  @override
  String streamShareFileFailed(String name) {
    return '$nameを共有できませんでした';
  }

  @override
  String streamPhotosTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '写真$count枚',
    );
    return '$_temp0';
  }

  @override
  String streamFilesTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count個のファイル',
    );
    return '$_temp0';
  }

  @override
  String get streamStart => 'ストリーミング';

  @override
  String get streamPickHint =>
      'テレビや別の画面で再生したいものを、再生したい順にタップします。もう一度タップすると外れます。';
}
