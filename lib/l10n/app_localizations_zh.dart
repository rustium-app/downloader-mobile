// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Chinese (`zh`).
class AppLocalizationsZh extends AppLocalizations {
  AppLocalizationsZh([String locale = 'zh']) : super(locale);

  @override
  String get languageName => '简体中文';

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
  String get unknownSize => '大小未知';

  @override
  String durationSeconds(int s) {
    return '$s 秒';
  }

  @override
  String durationMinutes(int m) {
    return '$m 分钟';
  }

  @override
  String durationMinutesSeconds(int m, int s) {
    return '$m 分 $s 秒';
  }

  @override
  String durationHours(int h) {
    return '$h 小时';
  }

  @override
  String durationHoursMinutes(int h, int m) {
    return '$h 小时 $m 分钟';
  }

  @override
  String get agoJustNow => '刚刚';

  @override
  String agoMinutes(int m) {
    return '$m 分钟前';
  }

  @override
  String agoHours(int h) {
    return '$h 小时前';
  }

  @override
  String get agoYesterday => '昨天';

  @override
  String agoDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 天前',
    );
    return '$_temp0';
  }

  @override
  String get commonCancel => '取消';

  @override
  String get commonBack => '返回';

  @override
  String get commonSet => '确定';

  @override
  String get commonClear => '清除';

  @override
  String get commonDone => '完成';

  @override
  String get commonSettings => '设置';

  @override
  String get commonNoLimit => '不限速';

  @override
  String get commonAuto => '自动';

  @override
  String get commonOpen => '打开';

  @override
  String get commonSend => '发送';

  @override
  String get commonShare => '分享';

  @override
  String get commonRemove => '移除';

  @override
  String get commonPause => '暂停';

  @override
  String get commonResume => '继续';

  @override
  String get commonAdd => '添加';

  @override
  String get commonPaste => '粘贴';

  @override
  String get commonWifi => 'Wi-Fi';

  @override
  String get commonMobileData => '移动数据';

  @override
  String get commonEthernet => '以太网';

  @override
  String get commonDownload => '下载';

  @override
  String get addDownloadButton => '下载';

  @override
  String percentValue(int n) {
    return '$n%';
  }

  @override
  String get commonUpload => '上传';

  @override
  String get commonPing => '延迟';

  @override
  String get settingsLanguage => '语言';

  @override
  String get settingsLanguageSystem => '跟随系统';

  @override
  String get dashToday => '今天';

  @override
  String dashIn(String time) {
    return '用时 $time';
  }

  @override
  String get dashLast7Days => '最近 7 天';

  @override
  String dashOnDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 天有下载',
    );
    return '$_temp0';
  }

  @override
  String get dashAverageSpeed => '平均速度';

  @override
  String get dashWhileBusy => '今天下载期间';

  @override
  String get dashPeakSpeed => '最高速度';

  @override
  String get dashFastestToday => '今天最快';

  @override
  String get dashTimeLeft => '剩余时间';

  @override
  String get dashNone => '无';

  @override
  String get dashNothingRunning => '没有进行中的下载';

  @override
  String dashRunning(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count个进行中',
    );
    return '$_temp0';
  }

  @override
  String dashWaiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count个等待中',
    );
    return '$_temp0';
  }

  @override
  String get dashSavedAtMost => '最多节省';

  @override
  String get dashBySplitting => '通过分段下载';

  @override
  String get dashConnections => '连接数';

  @override
  String dashEach(String speed) {
    return '每个 $speed';
  }

  @override
  String get dashNoneOpen => '没有连接';

  @override
  String get dashTorrentPeers => '种子用户';

  @override
  String get dashNoTorrent => '没有进行中的种子';

  @override
  String dashInTorrents(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '来自$count个种子',
    );
    return '$_temp0';
  }

  @override
  String get dashUploadedToday => '今天上传';

  @override
  String get dashToPeers => '给种子用户';

  @override
  String get dashShareRatio => '回馈';

  @override
  String get dashSentPerReceived => '每下载 1 份';

  @override
  String get dashBusiestHour => '高峰时段';

  @override
  String get dashIn24Hours => '最近 24 小时';

  @override
  String get dashAddedToday => '今天添加';

  @override
  String dashInTheList(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '列表中共$count个',
    );
    return '$_temp0';
  }

  @override
  String get dashOverTime => '下载量趋势';

  @override
  String dashLastHours(String size) {
    return '最近 24 小时共 $size';
  }

  @override
  String dashLastDays(String size) {
    return '最近 7 天共 $size';
  }

  @override
  String get dashRange24Hours => '24 小时';

  @override
  String get dashRange7Days => '7 天';

  @override
  String get dashResults => '结果';

  @override
  String get dashFinished => '已完成';

  @override
  String get dashFailedOrStuck => '失败或卡住';

  @override
  String get dashNothingFinished => '还没有完成的下载';

  @override
  String get dashNothingStuck => '没有卡住的下载';

  @override
  String get dashSomeStuck => '有些需要查看';

  @override
  String get dashDownloadedAndLeft => '已下载与剩余';

  @override
  String get dashDownloaded => '已下载';

  @override
  String get dashLeftToGo => '剩余';

  @override
  String get dashNothingLeft => '没有剩余内容';

  @override
  String get dashWaitingForData => '等待数据';

  @override
  String dashAboutLeft(String time) {
    return '按当前速度约需 $time';
  }

  @override
  String get dashAddedEachDay => '每天添加';

  @override
  String get dashNothingAdded => '最近 7 天没有添加';

  @override
  String get dashKindVideo => '视频';

  @override
  String get dashKindMusic => '音乐';

  @override
  String get dashKindDocument => '文档';

  @override
  String get dashKindArchive => '压缩包';

  @override
  String get dashKindProgram => '程序';

  @override
  String get dashKindImage => '图片';

  @override
  String get dashKindTorrent => '种子';

  @override
  String get dashKindOther => '其他';

  @override
  String get dashWhenYouDownload => '下载时段';

  @override
  String get dashBrighterHours => '颜色越亮，该时段下载量越大';

  @override
  String get dashRidgeTitle => '最近 10 分钟的速度';

  @override
  String get dashRidgeNote => '越高表示在该速度停留越久';

  @override
  String get dashRidgeEmpty => '下载时这里会逐渐出现波峰';

  @override
  String get dashWhereFrom => '下载来源';

  @override
  String get dashSitesEmpty => '网站会显示在这里';

  @override
  String get dashByNetwork => '按网络';

  @override
  String get dashNoNetwork => '未找到网络';

  @override
  String get dashBiggest => '最大的下载';

  @override
  String get jobPageGone => '此下载任务已不存在';

  @override
  String get jobPageMoreTip => '更多';

  @override
  String get jobPageFinished => '已完成';

  @override
  String get jobPageStopped => '已停止';

  @override
  String jobPagePausedAt(String percent) {
    return '已暂停，进度 $percent';
  }

  @override
  String get jobPageWaitingSlot => '排队等待中';

  @override
  String get jobPageChecking => '正在检查已保存的部分';

  @override
  String get jobPageLookingForPeers => '正在寻找共享用户';

  @override
  String get jobPageConnecting => '正在连接';

  @override
  String get jobPageDownloading => '正在下载';

  @override
  String jobPageDoneOfTotal(String done, String total) {
    return '$done / $total';
  }

  @override
  String get jobPageSmallerGraph => '缩小图表';

  @override
  String get jobPageBiggerGraph => '放大图表';

  @override
  String get jobPageWholeDownload => '整个下载过程';

  @override
  String get jobPageLastMinute => '最近一分钟';

  @override
  String get jobPageTapForGraph => '点按查看图表';

  @override
  String get jobPageTimeLeft => '剩余时间';

  @override
  String get jobPageWorkingItOut => '正在计算';

  @override
  String get jobPageNotRunning => '未运行';

  @override
  String get jobPageSize => '大小';

  @override
  String get jobPageConnections => '连接数';

  @override
  String jobPageConnectionsOpen(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已打开$count个',
    );
    return '$_temp0';
  }

  @override
  String get jobPageNetworks => '网络';

  @override
  String get jobPageNoneYet => '暂无';

  @override
  String get jobPageServer => '服务器';

  @override
  String get jobPagePauseResume => '暂停与继续';

  @override
  String get jobPageSupported => '支持';

  @override
  String get jobPageStartsAgain => '从头开始';

  @override
  String get jobPageLimit => '限速';

  @override
  String jobPageLimitDown(String speed) {
    return '下载 $speed';
  }

  @override
  String jobPageLimitUp(String speed) {
    return '上传 $speed';
  }

  @override
  String get jobPageAdded => '添加时间';

  @override
  String get jobPagePlay => '播放';

  @override
  String get jobPageOnTv => '在电视上';

  @override
  String get jobPageSendToTv => '发送到电视或电脑';

  @override
  String get jobPageSendTip => '将文件发送到其他应用或给他人';

  @override
  String get jobPageTryAgain => '重试';

  @override
  String get jobPageForceStart => '强制开始';

  @override
  String get jobPageFindPeers => '查找用户';

  @override
  String get jobPageFindPeersTip => '重新查找用户';

  @override
  String get jobPageSpeedLimitTitle => '此下载的限速';

  @override
  String get jobPageDownloadLimit => '下载限速';

  @override
  String get jobPageDownloadLimitNote => '此下载的最高下载速度';

  @override
  String get jobPageUploadLimit => '上传限速';

  @override
  String get jobPageUploadLimitNote => '下载时，手机也会把此种子的片段发送给其他用户。这里限制发送速度。';

  @override
  String get jobPageConnectionsNote => '用于此下载，由你的各个网络分担。“自动”使用设置中的数值。';

  @override
  String get jobPageConnectionsWheel => '此下载的连接数';

  @override
  String get jobPagePeopleSharing => '共享用户';

  @override
  String get jobPageConnected => '已连接';

  @override
  String get jobPageHaveItAll => '拥有完整文件';

  @override
  String get jobPageKnown => '已发现';

  @override
  String jobPageCountries(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '国家/地区',
    );
    return '$_temp0';
  }

  @override
  String get jobPageNoOneYet => '还没有用户连接';

  @override
  String get jobPageGeoNote => '国家/地区数据来自 DB-IP，在本机查询';

  @override
  String jobPageTrackers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Tracker  $count',
    );
    return '$_temp0';
  }

  @override
  String get jobMenuSpeedLimit => '限速';

  @override
  String get jobMenuPlayOrOpen => '播放或打开';

  @override
  String get jobMenuCopyLink => '复制链接';

  @override
  String get jobMenuLinkCopied => '链接已复制';

  @override
  String get jobMenuDetails => '详情';

  @override
  String get jobMenuRemoveTitle => '要移除此下载任务吗？';

  @override
  String get jobMenuRemoveKeepOrDelete => '可以把文件保留在手机上，也可以一并删除。';

  @override
  String get jobMenuRemovePartDeleted => '已下载的部分将被删除。';

  @override
  String get jobMenuKeepFile => '保留文件';

  @override
  String get jobMenuDeleteFile => '删除文件';

  @override
  String get jobRowPaused => '已暂停';

  @override
  String get jobRowWaiting => '等待中';

  @override
  String get jobRowTorrent => '种子';

  @override
  String get jobRowVideoSite => '视频网站';

  @override
  String get jobRowGettingDetails => '正在获取种子详情';

  @override
  String jobRowPeers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count个用户',
    );
    return '$_temp0';
  }

  @override
  String get jobPartsPhone => '手机';

  @override
  String jobPartsFiles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '文件  $count',
    );
    return '$_temp0';
  }

  @override
  String get historyStart => '开始';

  @override
  String get historyFastest => '最快';

  @override
  String historyRan(String time) {
    return '用时 $time';
  }

  @override
  String get historyTitle => '速度记录';

  @override
  String get historyTapOne => '点按一项查看图表';

  @override
  String historyAtBest(String speed) {
    return '最快 $speed';
  }

  @override
  String get flowCardReady => '随时可以开始';

  @override
  String flowCardWaiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count个等待中',
    );
    return '$_temp0';
  }

  @override
  String get flowCardIdle => '当前没有下载';

  @override
  String flowCardDownloading(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count个下载中',
    );
    return '$_temp0';
  }

  @override
  String flowCardTimeLeft(String time) {
    return '剩余 $time';
  }

  @override
  String flowCardUp(String speed) {
    return '上传 $speed';
  }

  @override
  String get flowCardSpeed => '速度';

  @override
  String get flowCardLeftToGet => '待下载';

  @override
  String flowCardNetworks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '网络',
    );
    return '$_temp0';
  }

  @override
  String get downloadsFilterAll => '全部';

  @override
  String get downloadsFilterActive => '进行中';

  @override
  String get downloadsFilterDone => '已完成';

  @override
  String get downloadsFilterVideos => '视频';

  @override
  String get downloadsFilterMusic => '音乐';

  @override
  String get downloadsFilterOther => '其他';

  @override
  String get downloadsPasteHint => '粘贴链接即可下载';

  @override
  String get downloadsPasteLinkTip => '粘贴链接';

  @override
  String get downloadsAddTip => '添加下载';

  @override
  String downloadsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count个下载任务',
    );
    return '$_temp0';
  }

  @override
  String get downloadsPauseAll => '全部暂停';

  @override
  String get downloadsResumeAll => '全部继续';

  @override
  String get downloadsEmptyTitle => '这里还没有内容';

  @override
  String get downloadsEmptyFilteredTitle => '此列表为空';

  @override
  String get downloadsEmptyBody => '粘贴链接，或从任意应用分享过来。长按下载任务可查看所有选项。';

  @override
  String get downloadsEmptyFilteredBody => '这类下载会显示在这里。';

  @override
  String get dashboardNothingRunning => '没有进行中的下载';

  @override
  String get dashboardRunningNow => '正在进行';

  @override
  String get dashboardNotFinished => '尚未完成';

  @override
  String get dashboardAllDownloads => '全部下载';

  @override
  String get dashboardEmptyNoDownloads => '添加链接、从任意应用分享过来，或打开 Magnet 链接。';

  @override
  String get dashboardAllFinished => '所有下载均已完成。';

  @override
  String get dashboardAddTitle => '添加下载';

  @override
  String get dashboardAddSubtitle => '链接、Magnet 链接或 .torrent 文件';

  @override
  String get dashboardPasteLinkTip => '粘贴链接';

  @override
  String get dashboardDownloadedToday => '今天已下载';

  @override
  String dashboardFilesFinished(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已完成文件',
    );
    return '$_temp0';
  }

  @override
  String get dashboardFastestLastMinute => '最近一分钟最快';

  @override
  String get shellTorrentAdded => '已添加种子';

  @override
  String get shellTabDashboard => '仪表盘';

  @override
  String get shellTabDownloads => '下载';

  @override
  String get shellTabSpeedTest => '测速';

  @override
  String get widgetsFileTag => '文件';

  @override
  String get chartNow => '现在';

  @override
  String get gaugeOneGigabit => '1G';

  @override
  String get storeUnnamedDownload => '下载任务';

  @override
  String get nativePhoneName => '手机';

  @override
  String notificationDownloadingName(String name) {
    return '正在下载：$name';
  }

  @override
  String notificationDownloadingFiles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '正在下载$count个文件',
    );
    return '$_temp0';
  }

  @override
  String notificationWaiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count个等待中',
    );
    return '$_temp0';
  }

  @override
  String notificationPaused(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count个已暂停',
    );
    return '$_temp0';
  }

  @override
  String get notificationFinished => '下载已完成';

  @override
  String get notificationTapToOpen => '点按即可打开';

  @override
  String notificationTimeLeft(String time) {
    return '剩余 $time';
  }

  @override
  String get notificationPauseAll => '全部暂停';

  @override
  String get notificationResumeAll => '全部继续';

  @override
  String get notificationChannelProgress => '下载';

  @override
  String get notificationChannelProgressAbout => '文件下载时显示进度';

  @override
  String get notificationChannelDone => '已完成';

  @override
  String get notificationChannelDoneAbout => '下载完成时';

  @override
  String get settingsGroupDownloads => '下载';

  @override
  String get settingsDownloadFolder => '下载文件夹';

  @override
  String get settingsSpeedLimit => '限速';

  @override
  String settingsLimitEach(String speed) {
    return '每个下载 $speed';
  }

  @override
  String settingsLimitAll(String speed) {
    return '所有下载共 $speed';
  }

  @override
  String get settingsConnections => '连接数';

  @override
  String settingsConnsValue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '每个网络$count个',
    );
    return '$_temp0';
  }

  @override
  String get settingsDownloadsAtOnce => '同时下载数';

  @override
  String settingsAtOnceValue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '同时$count个',
    );
    return '$_temp0';
  }

  @override
  String get settingsNetworks => '网络';

  @override
  String get settingsNetworksBoth => 'Wi-Fi 和移动数据同时使用';

  @override
  String get settingsGroupApp => '应用';

  @override
  String get settingsNotifications => '通知';

  @override
  String get settingsNotifyAll => '进度和下载完成时';

  @override
  String get settingsNotifyProgressOnly => '仅进度';

  @override
  String get settingsTheme => '主题';

  @override
  String get settingsThemeLight => '浅色';

  @override
  String get settingsThemeBlack => '黑色';

  @override
  String get settingsSpeedHistory => '速度记录';

  @override
  String get settingsSpeedHistoryValue => '每个下载的图表，仅保存在本机';

  @override
  String get settingsCopiedLinks => '已复制的链接';

  @override
  String get settingsCopiedLinksValue => '用复制的链接打开“添加下载”';

  @override
  String get settingsGroupTools => '工具';

  @override
  String get settingsSpeedTest => '测速';

  @override
  String get settingsSpeedTestValue => '所有网络一起测，或单独测一个';

  @override
  String get settingsYourComputer => '你的电脑';

  @override
  String get settingsYourComputerValue => '将链接发送到电脑上的 Rustium';

  @override
  String get settingsGroupVideoSites => '视频网站';

  @override
  String get settingsAbout => '关于';

  @override
  String get settingsAboutValue => '版本、rustium.app、后续计划';

  @override
  String get settingsClearHistoryTitle => '要清除速度记录吗？';

  @override
  String get settingsClearHistoryBody => '本机上所有下载的图表都会被删除，下载任务不受影响。';

  @override
  String get settingsThisPhone => '本机';

  @override
  String get settingsVideoUpdating => '正在更新视频支持';

  @override
  String get settingsVideoUpdate => '更新视频支持';

  @override
  String get settingsVideoUpdateValue => '网站经常变化。某个网站无法下载时，请更新。';

  @override
  String get settingsVideoUpToDate => '已是最新';

  @override
  String settingsVideoUpdateFailed(String error) {
    return '无法更新：$error';
  }

  @override
  String get settingsFolderSavedIn => '文件保存在';

  @override
  String get settingsFolderPublicNote =>
      '你可以在“文件管理”的“下载/Rustium”中找到它们。照片和视频也会显示在相册中。';

  @override
  String get settingsFolderPrivateNote =>
      '此手机将文件保存在应用自己的文件夹中。要移到其他位置，请在已完成的下载上使用“发送”。';

  @override
  String get settingsNotifyProgress => '进度';

  @override
  String get settingsNotifyProgressValue => '下载时始终显示，这样关闭应用后手机仍会继续下载';

  @override
  String get settingsNotifyDone => '下载完成时';

  @override
  String get settingsNotifyPhoneSettings => '手机通知设置';

  @override
  String get tuningLimitSubtitle => '为通话和手机的其他用途留出带宽';

  @override
  String get tuningNoLimitNote => '以网络允许的最快速度下载';

  @override
  String get tuningEachTitle => '每个下载';

  @override
  String get tuningEachNote => '每个下载的限速相同。可在下载页面单独修改。';

  @override
  String get tuningAllTitle => '所有下载共用';

  @override
  String get tuningAllNote => '所有下载共用一个限速';

  @override
  String get tuningLimitEach => '每个下载的限速';

  @override
  String get tuningLimitAll => '所有下载的总限速';

  @override
  String tuningLimitUnits(String kb, String mb) {
    return '$kb 或 $mb，与你看到的速度单位相同';
  }

  @override
  String get tuningUploadTitle => '种子上传限速';

  @override
  String get tuningUploadNote => '下载种子时，手机也会把其中的片段发送给其他用户。这里限制发送速度。';

  @override
  String get tuningConnsSubtitle => '同时获取的分段数';

  @override
  String get tuningConnsBody =>
      '网页下载会被分成多个分段，在你使用的每个网络上通过多个连接同时获取。连接越多可能越快；但有些服务器只允许少量连接。';

  @override
  String get tuningConnsCardTitle => '每个网络';

  @override
  String tuningConnsNote(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '总计最多$count个。进行中的下载会在下次重新连接时使用。',
    );
    return '$_temp0';
  }

  @override
  String get tuningConnsTypeTitle => '每个网络的连接数';

  @override
  String tuningConnsStart(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '初始值为$count。',
    );
    return '$_temp0';
  }

  @override
  String get tuningAtOnceSubtitle => '其余的排队等待';

  @override
  String get tuningAtOnceBody =>
      '超过此数量的下载会排队，等其他下载完成后再开始。长按某个下载并选择“强制开始”即可跳过排队。';

  @override
  String get tuningAtOnceCardTitle => '同时进行';

  @override
  String get tuningAtOnceNote => '立即生效。点按数字可直接输入。';

  @override
  String get aboutVisit => '访问 rustium.app';

  @override
  String get aboutVisitTip => '在浏览器中打开 rustium.app';

  @override
  String get aboutVersion => '版本';

  @override
  String get aboutEdition => '版本类型';

  @override
  String get aboutEditionFull => '完整版：网页、种子和视频网站';

  @override
  String get aboutEditionPlay => 'Google Play 版：网页和种子';

  @override
  String get aboutEditionIphone => 'iPhone 版：网页下载、你的电脑、AirPlay';

  @override
  String get aboutOpenSource => '免费开源';

  @override
  String get aboutOpenSourceValue => 'Apache-2.0。使用 Rust 构建。';

  @override
  String get aboutPrivate => '隐私';

  @override
  String get aboutPrivateValue => '不会收集或向任何地方发送关于你的任何信息。';

  @override
  String get aboutPeerCountries => '用户所在国家/地区';

  @override
  String get aboutPeerCountriesValue =>
      'IP to Country Lite，由 DB-IP（db-ip.com）提供，CC BY 4.0';

  @override
  String get aboutLicences => '开源许可';

  @override
  String get aboutComingNext => '即将推出';

  @override
  String get aboutNextBody => '同系列的下一款应用。欢迎在 rustium.app 关注最新进展。';

  @override
  String get networksSubtitle => '每个下载都会使用你开启的所有网络';

  @override
  String get networksTotalCaption => '当前所有网络合计';

  @override
  String get networksNotConnected => '未连接';

  @override
  String get networksStarting => '正在开启';

  @override
  String get networksMobileOff => '已关闭，可在下方开启';

  @override
  String get networksEthernetHint => '插入 USB-C 以太网转接器';

  @override
  String get networksMobileWithWifi => '连接 Wi-Fi 时也使用移动数据';

  @override
  String get networksMobileWithWifiBody => '连接 Wi-Fi 时保持移动数据开启，两者一起下载。会消耗你的流量。';

  @override
  String get networksNoMobileData => '此手机不支持移动数据。';

  @override
  String get networksStopMobile => '停止使用移动数据';

  @override
  String get networksUseMobileToo => '同时使用移动数据';

  @override
  String get networksFootnote =>
      '手机同一时间只能连接一个 Wi-Fi 网络，所以两个 Wi-Fi 无法共同完成一个下载。Wi-Fi、移动数据和以太网可以。';

  @override
  String networksStopUsing(String network) {
    return '停止使用$network';
  }

  @override
  String networksUse(String network) {
    return '使用$network';
  }

  @override
  String get speedPickerTypeSpeed => '输入速度';

  @override
  String get speedPickerLimitOn => '已开启限速';

  @override
  String get speedPickerHintOn => '转动滚轮，或点按数字自行输入。';

  @override
  String get speedPickerHintOff => '开启限速后即可设置速度。';

  @override
  String wheelNumberRange(String min, String max) {
    return '请输入$min到$max之间的数字';
  }

  @override
  String get wheelTypeNumber => '输入数字';

  @override
  String get shareTitle => '分享你的速度';

  @override
  String get shareSubtitle => '一张适合发到动态的图片';

  @override
  String get shareShape => '比例';

  @override
  String get shareStory => '竖版';

  @override
  String get shareSquare => '方形';

  @override
  String get shareResults => '卡片上显示的结果';

  @override
  String get shareEvery => '全部结果';

  @override
  String get shareAllTogether => '全部一起';

  @override
  String get shareAllNetworks => '所有网络一起';

  @override
  String get shareSpeedTest => '测速';

  @override
  String get shareMaking => '正在生成图片';

  @override
  String get shareButtonTip => '分享到社交媒体或聊天';

  @override
  String shareFailed(String error) {
    return '无法生成图片：$error';
  }

  @override
  String get speedTestTitle => '测速';

  @override
  String get speedTestSubtitle => '你的网络到底有多快';

  @override
  String get speedTestAllTogether => '全部一起';

  @override
  String get speedTestChooseHow => '选择测速方式，然后开始';

  @override
  String get speedTestTapStart => '点按“开始”进行测速';

  @override
  String speedTestResult(String network) {
    return '结果：$network';
  }

  @override
  String speedTestSpeedForDownloads(String speed) {
    return '下载速度 $speed';
  }

  @override
  String speedTestMobileDataUse(int megabytes) {
    String _temp0 = intl.Intl.pluralLogic(
      megabytes,
      locale: localeName,
      other: '测试移动数据最多会消耗 $megabytes MB 流量。',
    );
    return '$_temp0';
  }

  @override
  String get speedTestStop => '停止';

  @override
  String get speedTestStopTip => '停止测试';

  @override
  String get speedTestStart => '开始';

  @override
  String get speedTestAgain => '再测一次';

  @override
  String get speedTestStartTip => '开始测试';

  @override
  String get speedTestShare => '分享结果';

  @override
  String get speedTestShareTip => '以图片形式分享';

  @override
  String get speedTestFootnote => '使用 Cloudflare 的测速服务器测量。结果受手机、存储空间和测试时段影响。';

  @override
  String get speedTestEveryNetwork => '所有网络';

  @override
  String get speedTestEveryNetworkSub => '先逐个测，再一起测';

  @override
  String get speedTestOneNetwork => '单个网络';

  @override
  String get speedTestOneNetworkSub => '选择一个';

  @override
  String speedTestJump(int percent) {
    return '比最快的单个网络快 $percent%';
  }

  @override
  String get speedTestForDownloads => '下载速度';

  @override
  String get speedTestNoInternet => '无法通过此网络连接到互联网。';

  @override
  String addCouldNotReadVideo(String error) {
    return '无法读取此视频：$error';
  }

  @override
  String get addVideoTitle => '视频';

  @override
  String get addTitle => '添加下载';

  @override
  String get addWayLink => '链接';

  @override
  String get addWayLinkFilesVideos => '文件和视频';

  @override
  String get addWayLinkAnyFile => '任意文件';

  @override
  String get addWayMagnet => 'Magnet';

  @override
  String get addWayTorrentFile => '种子文件';

  @override
  String get addHintTorrent => '这是种子，将从共享它的用户那里下载。';

  @override
  String get addHintMagnet => '粘贴以 magnet: 开头的链接';

  @override
  String get addHintWebFile => '这是网上的文件，将通过多个连接同时下载。';

  @override
  String get addReadingVideo => '正在读取视频';

  @override
  String get addHintVideoPage => '这是视频页面，请在下方选择画质。';

  @override
  String get addHintPageNotFile => '这是网页，不是文件。将保存网页本身。';

  @override
  String get addHintMovedToMagnet => '这是 Magnet 链接，已移到“Magnet”。';

  @override
  String get addHintLinks => '链接以 https:// 开头';

  @override
  String get addPasteLink => '粘贴链接';

  @override
  String get addWorking => '处理中';

  @override
  String get addChooseTorrent => '选择 .torrent 文件';

  @override
  String get addChooseTorrentSub => '从“下载”、“文件管理”或任何存放文件的应用中选择';

  @override
  String get addOpenFromOtherApp => '你也可以从其他应用打开 .torrent 文件，届时会出现 Rustium 选项。';

  @override
  String get addFormatBest => '最佳';

  @override
  String get addFormatBestSub => '最高画质';

  @override
  String get addFormatAudio => '仅音频';

  @override
  String get addFormatAudioSub => '只有声音，没有画面';

  @override
  String computerSentTo(String name) {
    return '已发送到$name';
  }

  @override
  String get computerTitle => '你的电脑';

  @override
  String get computerSubtitle => '将链接发送到电脑上的 Rustium';

  @override
  String get computerForget => '忘记此电脑';

  @override
  String get computerNeedsUpdate =>
      '这需要电脑上的 Rustium Downloader 下次更新后才能使用。更新发布后，几秒钟即可完成配对。';

  @override
  String get computerStep1 => '在电脑上打开 Rustium Downloader，点“你的手机”，再点“配对手机”。';

  @override
  String get computerStep1Sub => 'Mac 或 Windows，与此手机连接同一个 Wi-Fi。';

  @override
  String get computerStep2 => '会出现一个二维码。';

  @override
  String get computerStep2Sub => '二维码只能用一次，10 分钟内有效。';

  @override
  String get computerStep3 => '用手机相机对准它，然后点按出现的链接。';

  @override
  String get computerStep3Sub => 'Rustium 会在这里打开，两台设备即完成配对。数据不经过互联网。';

  @override
  String get computerPastePairingLink => '或粘贴配对链接';

  @override
  String get computerPair => '配对';

  @override
  String get computerConnecting => '正在连接';

  @override
  String computerDownloadingCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count个下载中',
    );
    return '$_temp0';
  }

  @override
  String get computerSendLinkHint => '将链接发送到电脑';

  @override
  String get computerPasteLink => '粘贴链接';

  @override
  String get computerSending => '正在发送';

  @override
  String get computerSendTip => '发送到电脑';

  @override
  String get computerOnTheComputer => '电脑上的下载';

  @override
  String computerSizeOf(String done, String total) {
    return '$done / $total';
  }

  @override
  String computerTimeLeft(String time) {
    return '剩余 $time';
  }

  @override
  String get computerPauseTip => '在电脑上暂停';

  @override
  String get computerResumeTip => '在电脑上继续';

  @override
  String tvDidNotStart(String error) {
    return '电视未能开始播放：$error';
  }

  @override
  String get tvTitle => '发送到屏幕';

  @override
  String get tvLooking => '正在查找同一 Wi-Fi 下的电视';

  @override
  String get tvFound => '同一 Wi-Fi 下的电视';

  @override
  String get tvExplainer => '智能电视、Fire TV 以及其他支持网络播放的屏幕会显示在这里。';

  @override
  String get tvStopTip => '在此电视上停止';

  @override
  String get tvStop => '停止';

  @override
  String tvPlayOn(String name) {
    return '在$name上播放';
  }

  @override
  String get tvPlay => '播放';

  @override
  String get tvOtherDevice => '笔记本电脑、平板或其他手机';

  @override
  String get tvScanOrType => '用另一台设备的相机扫描二维码，或在它的浏览器中输入链接。两台设备都必须连接此 Wi-Fi。';

  @override
  String get tvTypeExactly => '请准确输入，以 http:// 开头';

  @override
  String get tvCopyLink => '复制链接';

  @override
  String get tvLinkCopied => '链接已复制';

  @override
  String get tvSendLink => '发送链接';

  @override
  String get tvSendLinkTip => '将链接发送到其他设备';

  @override
  String get addLookForVideo => '在此页面上查找视频';

  @override
  String get addLookForVideoTip => '让 yt-dlp 检查此页面是否有可下载的视频';

  @override
  String get addSubtitles => '字幕';

  @override
  String get addSubtitlesOff => '关';

  @override
  String get addSubtitlesOffTip => '无字幕';

  @override
  String get addSubtitlesAutoTip => '由网站的语音识别生成';

  @override
  String get addSubtitlesFileTip => '嵌入视频文件中';

  @override
  String get addFormatMp3Tip => '仅音频，保存为 mp3 文件';

  @override
  String get addFormatM4aTip => '仅音频，保存为 m4a 文件（不损失音质）';

  @override
  String get settingsJustAsk => '直接问';

  @override
  String get settingsJustAskValue => '仅支持英文命令';

  @override
  String get computerNoAnswer =>
      '电脑没有回应。它是否连着同一个 Wi-Fi，并且打开了 Rustium Downloader？';

  @override
  String get computerForgotten => '电脑已不再认识这部手机。请重新配对。';

  @override
  String get computerNeedsNewer => '请在电脑上更新 Rustium Downloader 后再使用。';

  @override
  String get computerNotACode => '这不是 Rustium 配对码。';

  @override
  String get computerPhoneTooOld => '请更新这部手机上的 Rustium Downloader，才能与这台电脑配对。';

  @override
  String get computerRememberHint =>
      '若想在电脑上的 Rustium Downloader 关闭后仍保留配对，请在扫描前在电脑上勾选“记住这部手机”。';

  @override
  String get streamPickTitle => '选择要投屏的内容';

  @override
  String get streamPickNone => '尚未选择';

  @override
  String streamPicked(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已选择$count个文件，按此顺序播放',
    );
    return '$_temp0';
  }

  @override
  String get streamSelectedVideo => '已选择一个视频';

  @override
  String get streamSelectedSong => '已选择一首歌曲';

  @override
  String get streamSelectedFile => '已选择一个文件';

  @override
  String streamSelectedPhotos(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已选择$count张照片',
    );
    return '$_temp0';
  }

  @override
  String get streamStartVideo => '投屏视频';

  @override
  String get streamStartSong => '投屏歌曲';

  @override
  String get streamStartFile => '投屏文件';

  @override
  String streamStartPhotos(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '投屏$count张照片',
    );
    return '$_temp0';
  }

  @override
  String streamStartAll(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '投屏$count个文件',
    );
    return '$_temp0';
  }

  @override
  String get streamStartTip => '开始投屏';

  @override
  String get streamCancel => '取消';

  @override
  String get streamCancelTip => '退出投屏模式';

  @override
  String streamShareFileFailed(String name) {
    return '无法共享“$name”';
  }

  @override
  String streamPhotosTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count张照片',
    );
    return '$_temp0';
  }

  @override
  String streamFilesTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count个文件',
    );
    return '$_temp0';
  }

  @override
  String get streamStart => '投屏';

  @override
  String get streamPickHint => '按你想要的顺序点选要在电视或其他屏幕上播放的内容。再点一次即可取消。';
}
