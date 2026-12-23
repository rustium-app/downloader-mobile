// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Vietnamese (`vi`).
class AppLocalizationsVi extends AppLocalizations {
  AppLocalizationsVi([String locale = 'vi']) : super(locale);

  @override
  String get languageName => 'Tiếng Việt';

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
  String get unitMbps => 'Mbps';

  @override
  String get unitMs => 'ms';

  @override
  String get unknownSize => 'Không rõ kích thước';

  @override
  String durationSeconds(int s) {
    return '$s giây';
  }

  @override
  String durationMinutes(int m) {
    return '$m phút';
  }

  @override
  String durationMinutesSeconds(int m, int s) {
    return '$m phút $s giây';
  }

  @override
  String durationHours(int h) {
    return '$h giờ';
  }

  @override
  String durationHoursMinutes(int h, int m) {
    return '$h giờ $m phút';
  }

  @override
  String get agoJustNow => 'Vừa xong';

  @override
  String agoMinutes(int m) {
    return '$m phút trước';
  }

  @override
  String agoHours(int h) {
    return '$h giờ trước';
  }

  @override
  String get agoYesterday => 'Hôm qua';

  @override
  String agoDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ngày trước',
    );
    return '$_temp0';
  }

  @override
  String get commonCancel => 'Hủy';

  @override
  String get commonBack => 'Quay lại';

  @override
  String get commonSet => 'Đặt';

  @override
  String get commonClear => 'Xóa';

  @override
  String get commonDone => 'Xong';

  @override
  String get commonSettings => 'Cài đặt';

  @override
  String get commonNoLimit => 'Không giới hạn';

  @override
  String get commonAuto => 'Tự động';

  @override
  String get commonOpen => 'Mở';

  @override
  String get commonSend => 'Gửi';

  @override
  String get commonShare => 'Chia sẻ';

  @override
  String get commonRemove => 'Xóa khỏi danh sách';

  @override
  String get commonPause => 'Tạm dừng';

  @override
  String get commonResume => 'Tiếp tục';

  @override
  String get commonAdd => 'Thêm';

  @override
  String get commonPaste => 'Dán';

  @override
  String get commonWifi => 'Wi-Fi';

  @override
  String get commonMobileData => 'Dữ liệu di động';

  @override
  String get commonEthernet => 'Ethernet';

  @override
  String get commonDownload => 'Tải xuống';

  @override
  String get addDownloadButton => 'Tải xuống';

  @override
  String percentValue(int n) {
    return '$n%';
  }

  @override
  String get commonUpload => 'Tải lên';

  @override
  String get commonPing => 'Ping';

  @override
  String get settingsLanguage => 'Ngôn ngữ';

  @override
  String get settingsLanguageSystem => 'Theo điện thoại';

  @override
  String get dashToday => 'Hôm nay';

  @override
  String dashIn(String time) {
    return 'Trong $time';
  }

  @override
  String get dashLast7Days => '7 ngày qua';

  @override
  String dashOnDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ngày có tải',
    );
    return '$_temp0';
  }

  @override
  String get dashAverageSpeed => 'Tốc độ trung bình';

  @override
  String get dashWhileBusy => 'Hôm nay, lúc đang tải';

  @override
  String get dashPeakSpeed => 'Tốc độ cao nhất';

  @override
  String get dashFastestToday => 'Nhanh nhất hôm nay';

  @override
  String get dashTimeLeft => 'Còn lại';

  @override
  String get dashNone => 'Không có';

  @override
  String get dashNothingRunning => 'Không có gì đang chạy';

  @override
  String dashRunning(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count đang chạy',
    );
    return '$_temp0';
  }

  @override
  String dashWaiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count đang chờ',
    );
    return '$_temp0';
  }

  @override
  String get dashSavedAtMost => 'Tiết kiệm tối đa';

  @override
  String get dashBySplitting => 'Nhờ chia nhỏ tệp';

  @override
  String get dashConnections => 'Kết nối';

  @override
  String dashEach(String speed) {
    return 'Mỗi kết nối $speed';
  }

  @override
  String get dashNoneOpen => 'Chưa có kết nối';

  @override
  String get dashTorrentPeers => 'Máy ngang hàng torrent';

  @override
  String get dashNoTorrent => 'Không có torrent nào đang chạy';

  @override
  String dashInTorrents(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Trong $count torrent',
    );
    return '$_temp0';
  }

  @override
  String get dashUploadedToday => 'Đã tải lên hôm nay';

  @override
  String get dashToPeers => 'Đến máy ngang hàng torrent';

  @override
  String get dashShareRatio => 'Đã trả lại';

  @override
  String get dashSentPerReceived => 'Trên mỗi 1 đã tải';

  @override
  String get dashBusiestHour => 'Giờ cao điểm';

  @override
  String get dashIn24Hours => 'Trong 24 giờ';

  @override
  String get dashAddedToday => 'Đã thêm hôm nay';

  @override
  String dashInTheList(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count trong danh sách',
    );
    return '$_temp0';
  }

  @override
  String get dashOverTime => 'Đã tải theo thời gian';

  @override
  String dashLastHours(String size) {
    return '$size trong 24 giờ qua';
  }

  @override
  String dashLastDays(String size) {
    return '$size trong 7 ngày qua';
  }

  @override
  String get dashRange24Hours => '24 giờ';

  @override
  String get dashRange7Days => '7 ngày';

  @override
  String get dashResults => 'Kết quả';

  @override
  String get dashFinished => 'Đã xong';

  @override
  String get dashFailedOrStuck => 'Lỗi hoặc bị kẹt';

  @override
  String get dashNothingFinished => 'Chưa có gì xong';

  @override
  String get dashNothingStuck => 'Không có gì bị kẹt';

  @override
  String get dashSomeStuck => 'Một số cần xem lại';

  @override
  String get dashDownloadedAndLeft => 'Đã tải và còn lại';

  @override
  String get dashDownloaded => 'Đã tải';

  @override
  String get dashLeftToGo => 'Còn lại';

  @override
  String get dashNothingLeft => 'Không còn gì để tải';

  @override
  String get dashWaitingForData => 'Đang chờ dữ liệu';

  @override
  String dashAboutLeft(String time) {
    return 'Khoảng $time với tốc độ này';
  }

  @override
  String get dashAddedEachDay => 'Đã thêm mỗi ngày';

  @override
  String get dashNothingAdded => 'Không thêm gì trong 7 ngày qua';

  @override
  String get dashKindVideo => 'Video';

  @override
  String get dashKindMusic => 'Nhạc';

  @override
  String get dashKindDocument => 'Tài liệu';

  @override
  String get dashKindArchive => 'Tệp nén';

  @override
  String get dashKindProgram => 'Chương trình';

  @override
  String get dashKindImage => 'Hình ảnh';

  @override
  String get dashKindTorrent => 'Torrent';

  @override
  String get dashKindOther => 'Khác';

  @override
  String get dashWhenYouDownload => 'Lúc bạn tải xuống';

  @override
  String get dashBrighterHours => 'Giờ càng sáng, càng tải nhiều dữ liệu';

  @override
  String get dashRidgeTitle => 'Tốc độ trong 10 phút qua';

  @override
  String get dashRidgeNote => 'Càng cao là càng lâu ở tốc độ đó';

  @override
  String get dashRidgeEmpty => 'Biểu đồ hiện dần khi có tệp đang tải';

  @override
  String get dashWhereFrom => 'Nguồn tải';

  @override
  String get dashSitesEmpty => 'Các trang web sẽ hiện ở đây';

  @override
  String get dashByNetwork => 'Theo mạng';

  @override
  String get dashNoNetwork => 'Không tìm thấy mạng';

  @override
  String get dashBiggest => 'Lượt tải lớn nhất';

  @override
  String get jobPageGone => 'Lượt tải này không còn nữa';

  @override
  String get jobPageMoreTip => 'Tùy chọn khác';

  @override
  String get jobPageFinished => 'Đã xong';

  @override
  String get jobPageStopped => 'Đã dừng';

  @override
  String jobPagePausedAt(String percent) {
    return 'Đã tạm dừng ở $percent';
  }

  @override
  String get jobPageWaitingSlot => 'Đang chờ đến lượt';

  @override
  String get jobPageChecking => 'Đang kiểm tra dữ liệu đã lưu';

  @override
  String get jobPageLookingForPeers => 'Đang tìm người có tệp này';

  @override
  String get jobPageConnecting => 'Đang kết nối';

  @override
  String get jobPageDownloading => 'Đang tải xuống';

  @override
  String jobPageDoneOfTotal(String done, String total) {
    return '$done trên $total';
  }

  @override
  String get jobPageSmallerGraph => 'Thu nhỏ biểu đồ';

  @override
  String get jobPageBiggerGraph => 'Phóng to biểu đồ';

  @override
  String get jobPageWholeDownload => 'Toàn bộ lượt tải';

  @override
  String get jobPageLastMinute => 'Phút vừa qua';

  @override
  String get jobPageTapForGraph => 'Nhấn để xem biểu đồ';

  @override
  String get jobPageTimeLeft => 'Còn lại';

  @override
  String get jobPageWorkingItOut => 'Đang tính';

  @override
  String get jobPageNotRunning => 'Không chạy';

  @override
  String get jobPageSize => 'Kích thước';

  @override
  String get jobPageConnections => 'Kết nối';

  @override
  String jobPageConnectionsOpen(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count đang mở',
    );
    return '$_temp0';
  }

  @override
  String get jobPageNetworks => 'Mạng';

  @override
  String get jobPageNoneYet => 'Chưa có';

  @override
  String get jobPageServer => 'Máy chủ';

  @override
  String get jobPagePauseResume => 'Tạm dừng và tiếp tục';

  @override
  String get jobPageSupported => 'Có hỗ trợ';

  @override
  String get jobPageStartsAgain => 'Tải lại từ đầu';

  @override
  String get jobPageLimit => 'Giới hạn';

  @override
  String jobPageLimitDown(String speed) {
    return 'Tải xuống $speed';
  }

  @override
  String jobPageLimitUp(String speed) {
    return 'Tải lên $speed';
  }

  @override
  String get jobPageAdded => 'Đã thêm';

  @override
  String get jobPagePlay => 'Phát';

  @override
  String get jobPageOnTv => 'Lên TV';

  @override
  String get jobPageSendToTv => 'Gửi tới TV hoặc máy tính';

  @override
  String get jobPageSendTip => 'Gửi tệp tới ứng dụng hoặc người khác';

  @override
  String get jobPageTryAgain => 'Thử lại';

  @override
  String get jobPageForceStart => 'Buộc bắt đầu';

  @override
  String get jobPageFindPeers => 'Tìm máy ngang hàng';

  @override
  String get jobPageFindPeersTip => 'Tìm lại máy ngang hàng';

  @override
  String get jobPageSpeedLimitTitle => 'Giới hạn tốc độ cho lượt tải này';

  @override
  String get jobPageDownloadLimit => 'Giới hạn tải xuống';

  @override
  String get jobPageDownloadLimitNote => 'Tốc độ tối đa cho lượt tải này';

  @override
  String get jobPageUploadLimit => 'Giới hạn tải lên';

  @override
  String get jobPageUploadLimitNote =>
      'Khi đang tải, điện thoại cũng gửi các phần của torrent này cho người khác. Mục này giới hạn tốc độ gửi.';

  @override
  String get jobPageConnectionsNote =>
      'Cho lượt tải này, dùng chung trên các mạng của bạn. Tự động sẽ dùng số trong Cài đặt.';

  @override
  String get jobPageConnectionsWheel => 'Số kết nối cho lượt tải này';

  @override
  String get jobPagePeopleSharing => 'Người tham gia';

  @override
  String get jobPageConnected => 'Đã kết nối';

  @override
  String get jobPageHaveItAll => 'Có đủ tệp';

  @override
  String get jobPageKnown => 'Đã biết';

  @override
  String jobPageCountries(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Quốc gia',
    );
    return '$_temp0';
  }

  @override
  String get jobPageNoOneYet => 'Chưa có ai kết nối';

  @override
  String get jobPageGeoNote =>
      'Quốc gia lấy từ DB-IP, tra cứu ngay trên điện thoại này';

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
  String get jobMenuSpeedLimit => 'Giới hạn tốc độ';

  @override
  String get jobMenuPlayOrOpen => 'Phát hoặc mở';

  @override
  String get jobMenuCopyLink => 'Sao chép liên kết';

  @override
  String get jobMenuLinkCopied => 'Đã sao chép liên kết';

  @override
  String get jobMenuDetails => 'Chi tiết';

  @override
  String get jobMenuRemoveTitle => 'Xóa lượt tải này khỏi danh sách?';

  @override
  String get jobMenuRemoveKeepOrDelete =>
      'Giữ tệp trên điện thoại, hoặc xóa luôn cả tệp.';

  @override
  String get jobMenuRemovePartDeleted => 'Phần đã tải sẽ bị xóa.';

  @override
  String get jobMenuKeepFile => 'Giữ tệp';

  @override
  String get jobMenuDeleteFile => 'Xóa tệp';

  @override
  String get jobRowPaused => 'Đã tạm dừng';

  @override
  String get jobRowWaiting => 'Đang chờ';

  @override
  String get jobRowTorrent => 'Torrent';

  @override
  String get jobRowVideoSite => 'Trang video';

  @override
  String get jobRowGettingDetails => 'Đang lấy thông tin torrent';

  @override
  String jobRowPeers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count máy ngang hàng',
    );
    return '$_temp0';
  }

  @override
  String get jobPartsPhone => 'Điện thoại';

  @override
  String jobPartsFiles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Tệp  $count',
    );
    return '$_temp0';
  }

  @override
  String get historyStart => 'Bắt đầu';

  @override
  String get historyFastest => 'Nhanh nhất';

  @override
  String historyRan(String time) {
    return 'Đã chạy $time';
  }

  @override
  String get historyTitle => 'Lịch sử tốc độ';

  @override
  String get historyTapOne => 'Nhấn một mục để xem biểu đồ';

  @override
  String historyAtBest(String speed) {
    return 'Cao nhất $speed';
  }

  @override
  String get flowCardReady => 'Sẵn sàng khi bạn cần';

  @override
  String flowCardWaiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count đang chờ',
    );
    return '$_temp0';
  }

  @override
  String get flowCardIdle => 'Không có gì đang tải';

  @override
  String flowCardDownloading(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count đang tải',
    );
    return '$_temp0';
  }

  @override
  String flowCardTimeLeft(String time) {
    return 'còn $time';
  }

  @override
  String flowCardUp(String speed) {
    return 'tải lên $speed';
  }

  @override
  String get flowCardSpeed => 'Tốc độ';

  @override
  String get flowCardLeftToGet => 'Còn phải tải';

  @override
  String flowCardNetworks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Mạng',
    );
    return '$_temp0';
  }

  @override
  String get downloadsFilterAll => 'Tất cả';

  @override
  String get downloadsFilterActive => 'Đang tải';

  @override
  String get downloadsFilterDone => 'Đã xong';

  @override
  String get downloadsFilterVideos => 'Video';

  @override
  String get downloadsFilterMusic => 'Nhạc';

  @override
  String get downloadsFilterOther => 'Khác';

  @override
  String get downloadsPasteHint => 'Dán liên kết để tải xuống';

  @override
  String get downloadsPasteLinkTip => 'Dán liên kết';

  @override
  String get downloadsAddTip => 'Thêm lượt tải';

  @override
  String downloadsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count lượt tải',
    );
    return '$_temp0';
  }

  @override
  String get downloadsPauseAll => 'Tạm dừng tất cả';

  @override
  String get downloadsResumeAll => 'Tiếp tục tất cả';

  @override
  String get downloadsEmptyTitle => 'Chưa có gì';

  @override
  String get downloadsEmptyFilteredTitle => 'Danh sách này trống';

  @override
  String get downloadsEmptyBody =>
      'Dán liên kết hoặc chia sẻ từ bất kỳ ứng dụng nào. Nhấn giữ một lượt tải để xem mọi tùy chọn.';

  @override
  String get downloadsEmptyFilteredBody => 'Lượt tải loại này sẽ hiện ở đây.';

  @override
  String get dashboardNothingRunning => 'Không có gì đang chạy';

  @override
  String get dashboardRunningNow => 'Đang chạy';

  @override
  String get dashboardNotFinished => 'Chưa xong';

  @override
  String get dashboardAllDownloads => 'Tất cả lượt tải';

  @override
  String get dashboardEmptyNoDownloads =>
      'Thêm liên kết, chia sẻ từ bất kỳ ứng dụng nào, hoặc mở liên kết Magnet.';

  @override
  String get dashboardAllFinished => 'Mọi lượt tải đã xong.';

  @override
  String get dashboardAddTitle => 'Thêm lượt tải';

  @override
  String get dashboardAddSubtitle =>
      'Liên kết, liên kết Magnet hoặc tệp .torrent';

  @override
  String get dashboardPasteLinkTip => 'Dán liên kết';

  @override
  String get dashboardDownloadedToday => 'Đã tải hôm nay';

  @override
  String dashboardFilesFinished(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Tệp đã xong',
    );
    return '$_temp0';
  }

  @override
  String get dashboardFastestLastMinute => 'Nhanh nhất, phút vừa qua';

  @override
  String get shellTorrentAdded => 'Đã thêm torrent';

  @override
  String get shellTabDashboard => 'Tổng quan';

  @override
  String get shellTabDownloads => 'Tải xuống';

  @override
  String get shellTabSpeedTest => 'Kiểm tra tốc độ';

  @override
  String get widgetsFileTag => 'TỆP';

  @override
  String get chartNow => 'Bây giờ';

  @override
  String get gaugeOneGigabit => '1G';

  @override
  String get storeUnnamedDownload => 'Lượt tải';

  @override
  String get nativePhoneName => 'Điện thoại';

  @override
  String notificationDownloadingName(String name) {
    return 'Đang tải $name';
  }

  @override
  String notificationDownloadingFiles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Đang tải $count tệp',
    );
    return '$_temp0';
  }

  @override
  String notificationWaiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count đang chờ',
    );
    return '$_temp0';
  }

  @override
  String notificationPaused(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count đã tạm dừng',
    );
    return '$_temp0';
  }

  @override
  String get notificationFinished => 'Đã tải xong';

  @override
  String get notificationTapToOpen => 'Nhấn để mở';

  @override
  String notificationTimeLeft(String time) {
    return 'Còn $time';
  }

  @override
  String get notificationPauseAll => 'Tạm dừng tất cả';

  @override
  String get notificationResumeAll => 'Tiếp tục tất cả';

  @override
  String get notificationChannelProgress => 'Tải xuống';

  @override
  String get notificationChannelProgressAbout => 'Tiến trình khi đang tải tệp';

  @override
  String get notificationChannelDone => 'Đã tải xong';

  @override
  String get notificationChannelDoneAbout => 'Khi tải xong';

  @override
  String get settingsGroupDownloads => 'Tải xuống';

  @override
  String get settingsDownloadFolder => 'Thư mục tải xuống';

  @override
  String get settingsSpeedLimit => 'Giới hạn tốc độ';

  @override
  String settingsLimitEach(String speed) {
    return '$speed cho mỗi lượt tải';
  }

  @override
  String settingsLimitAll(String speed) {
    return '$speed cho tất cả lượt tải';
  }

  @override
  String get settingsConnections => 'Kết nối';

  @override
  String settingsConnsValue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count trên mỗi mạng',
    );
    return '$_temp0';
  }

  @override
  String get settingsDownloadsAtOnce => 'Số lượt tải cùng lúc';

  @override
  String settingsAtOnceValue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count cùng lúc',
    );
    return '$_temp0';
  }

  @override
  String get settingsNetworks => 'Mạng';

  @override
  String get settingsNetworksBoth => 'Wi-Fi và dữ liệu di động cùng lúc';

  @override
  String get settingsGroupApp => 'Ứng dụng';

  @override
  String get settingsNotifications => 'Thông báo';

  @override
  String get settingsNotifyAll => 'Tiến trình và khi tải xong';

  @override
  String get settingsNotifyProgressOnly => 'Chỉ tiến trình';

  @override
  String get settingsTheme => 'Giao diện';

  @override
  String get settingsThemeLight => 'Sáng';

  @override
  String get settingsThemeBlack => 'Đen';

  @override
  String get settingsSpeedHistory => 'Lịch sử tốc độ';

  @override
  String get settingsSpeedHistoryValue =>
      'Biểu đồ của từng lượt tải, chỉ lưu trên điện thoại này';

  @override
  String get settingsCopiedLinks => 'Liên kết đã sao chép';

  @override
  String get settingsCopiedLinksValue =>
      'Mở màn hình Thêm với liên kết bạn đã sao chép';

  @override
  String get settingsGroupTools => 'Công cụ';

  @override
  String get settingsSpeedTest => 'Kiểm tra tốc độ';

  @override
  String get settingsSpeedTestValue => 'Tất cả mạng cùng lúc hoặc từng mạng';

  @override
  String get settingsYourComputer => 'Máy tính của bạn';

  @override
  String get settingsYourComputerValue =>
      'Gửi liên kết tới Rustium trên máy tính của bạn';

  @override
  String get settingsGroupVideoSites => 'Trang video';

  @override
  String get settingsAbout => 'Giới thiệu';

  @override
  String get settingsAboutValue => 'Phiên bản, rustium.app, sắp ra mắt';

  @override
  String get settingsClearHistoryTitle => 'Xóa lịch sử tốc độ?';

  @override
  String get settingsClearHistoryBody =>
      'Biểu đồ của mọi lượt tải sẽ bị xóa khỏi điện thoại này. Các lượt tải vẫn được giữ.';

  @override
  String get settingsThisPhone => 'Điện thoại này';

  @override
  String get settingsVideoUpdating => 'Đang cập nhật hỗ trợ video';

  @override
  String get settingsVideoUpdate => 'Cập nhật hỗ trợ video';

  @override
  String get settingsVideoUpdateValue =>
      'Các trang thay đổi thường xuyên. Hãy cập nhật khi có trang không hoạt động.';

  @override
  String get settingsVideoUpToDate => 'Đã là bản mới nhất';

  @override
  String settingsVideoUpdateFailed(String error) {
    return 'Không cập nhật được: $error';
  }

  @override
  String get settingsFolderSavedIn => 'Tệp được lưu ở';

  @override
  String get settingsFolderPublicNote =>
      'Bạn tìm thấy chúng trong ứng dụng Tệp, mục Tải xuống, thư mục Rustium. Ảnh và video cũng hiện trong thư viện ảnh.';

  @override
  String get settingsFolderPrivateNote =>
      'Điện thoại này lưu chúng trong thư mục riêng của ứng dụng. Dùng Gửi trên lượt tải đã xong để chuyển tệp đi nơi khác.';

  @override
  String get settingsNotifyProgress => 'Tiến trình';

  @override
  String get settingsNotifyProgressValue =>
      'Luôn hiện khi đang tải, để điện thoại vẫn tải tiếp khi đã đóng ứng dụng';

  @override
  String get settingsNotifyDone => 'Khi tải xong';

  @override
  String get settingsNotifyPhoneSettings => 'Cài đặt thông báo của điện thoại';

  @override
  String get tuningLimitSubtitle =>
      'Chừa băng thông cho cuộc gọi và ứng dụng khác';

  @override
  String get tuningNoLimitNote => 'Tải nhanh nhất mà mạng của bạn cho phép';

  @override
  String get tuningEachTitle => 'Mỗi lượt tải';

  @override
  String get tuningEachNote =>
      'Mọi lượt tải có cùng giới hạn. Muốn đổi riêng, hãy vào màn hình của lượt tải đó.';

  @override
  String get tuningAllTitle => 'Tất cả lượt tải cùng lúc';

  @override
  String get tuningAllNote => 'Một giới hạn chung cho mọi lượt tải';

  @override
  String get tuningLimitEach => 'Giới hạn cho mỗi lượt tải';

  @override
  String get tuningLimitAll => 'Giới hạn cho tất cả lượt tải';

  @override
  String tuningLimitUnits(String kb, String mb) {
    return '$kb hoặc $mb, cùng đơn vị với tốc độ bạn thấy';
  }

  @override
  String get tuningUploadTitle => 'Giới hạn tải lên cho torrent';

  @override
  String get tuningUploadNote =>
      'Khi torrent đang tải, điện thoại cũng gửi các phần của nó cho người khác. Mục này giới hạn tốc độ gửi.';

  @override
  String get tuningConnsSubtitle => 'Số phần tải cùng lúc';

  @override
  String get tuningConnsBody =>
      'Lượt tải từ web được chia thành nhiều phần, tải qua nhiều kết nối cùng lúc trên mọi mạng bạn dùng. Nhiều hơn có thể nhanh hơn; một số máy chủ chỉ cho phép vài kết nối.';

  @override
  String get tuningConnsCardTitle => 'Trên mỗi mạng';

  @override
  String tuningConnsNote(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Tổng cộng tối đa $count. Các lượt tải đang chạy sẽ áp dụng khi kết nối lại.',
    );
    return '$_temp0';
  }

  @override
  String get tuningConnsTypeTitle => 'Kết nối trên mỗi mạng';

  @override
  String tuningConnsStart(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Giá trị ban đầu là $count.',
    );
    return '$_temp0';
  }

  @override
  String get tuningAtOnceSubtitle => 'Số còn lại chờ đến lượt';

  @override
  String get tuningAtOnceBody =>
      'Lượt tải vượt quá số này sẽ xếp hàng và bắt đầu khi lượt khác xong. Nhấn giữ một lượt tải và chọn Buộc bắt đầu để không phải chờ.';

  @override
  String get tuningAtOnceCardTitle => 'Chạy cùng lúc';

  @override
  String get tuningAtOnceNote => 'Áp dụng ngay. Nhấn vào số để tự nhập.';

  @override
  String get aboutVisit => 'Truy cập rustium.app';

  @override
  String get aboutVisitTip => 'Mở rustium.app trong trình duyệt';

  @override
  String get aboutVersion => 'Phiên bản';

  @override
  String get aboutEdition => 'Ấn bản';

  @override
  String get aboutEditionFull => 'Đầy đủ: web, torrent và trang video';

  @override
  String get aboutEditionPlay => 'Google Play: web và torrent';

  @override
  String get aboutEditionIphone =>
      'iPhone: tải từ web, máy tính của bạn, AirPlay';

  @override
  String get aboutOpenSource => 'Miễn phí và nguồn mở';

  @override
  String get aboutOpenSourceValue => 'Apache-2.0. Viết bằng Rust.';

  @override
  String get aboutPrivate => 'Riêng tư';

  @override
  String get aboutPrivateValue =>
      'Không thu thập hay gửi đi bất kỳ thông tin nào về bạn.';

  @override
  String get aboutPeerCountries => 'Quốc gia của máy ngang hàng';

  @override
  String get aboutPeerCountriesValue =>
      'IP to Country Lite của DB-IP (db-ip.com), CC BY 4.0';

  @override
  String get aboutLicences => 'Giấy phép nguồn mở';

  @override
  String get aboutComingNext => 'Sắp ra mắt';

  @override
  String get aboutNextBody =>
      'Ứng dụng tiếp theo của Rustium. Theo dõi tin tức tại rustium.app.';

  @override
  String get networksSubtitle => 'Mỗi lượt tải dùng mọi mạng mà bạn để bật';

  @override
  String get networksTotalCaption => 'Tất cả mạng cùng lúc, ngay bây giờ';

  @override
  String get networksNotConnected => 'Chưa kết nối';

  @override
  String get networksStarting => 'Đang bật';

  @override
  String get networksMobileOff => 'Đang tắt, bật ở bên dưới';

  @override
  String get networksEthernetHint => 'Cắm bộ chuyển đổi Ethernet USB-C';

  @override
  String get networksMobileWithWifi => 'Dữ liệu di động cùng Wi-Fi';

  @override
  String get networksMobileWithWifiBody =>
      'Giữ dữ liệu di động bật cùng Wi-Fi để cả hai cùng tải. Sẽ dùng dung lượng gói cước của bạn.';

  @override
  String get networksNoMobileData => 'Điện thoại này không có dữ liệu di động.';

  @override
  String get networksStopMobile => 'Ngừng dùng dữ liệu di động';

  @override
  String get networksUseMobileToo => 'Dùng cả dữ liệu di động';

  @override
  String get networksFootnote =>
      'Điện thoại chỉ kết nối một mạng Wi-Fi mỗi lúc, nên hai mạng Wi-Fi không thể cùng tải một tệp. Wi-Fi, dữ liệu di động và Ethernet thì được.';

  @override
  String networksStopUsing(String network) {
    return 'Ngừng dùng $network';
  }

  @override
  String networksUse(String network) {
    return 'Dùng $network';
  }

  @override
  String get speedPickerTypeSpeed => 'Nhập tốc độ';

  @override
  String get speedPickerLimitOn => 'Đã bật giới hạn';

  @override
  String get speedPickerHintOn => 'Xoay bánh xe, hoặc nhấn vào số để tự nhập.';

  @override
  String get speedPickerHintOff => 'Bật giới hạn để đặt tốc độ.';

  @override
  String wheelNumberRange(String min, String max) {
    return 'Nhập số từ $min đến $max';
  }

  @override
  String get wheelTypeNumber => 'Nhập số';

  @override
  String get shareTitle => 'Chia sẻ tốc độ của bạn';

  @override
  String get shareSubtitle => 'Ảnh cho tin hoặc bảng feed của bạn';

  @override
  String get shareShape => 'Khung hình';

  @override
  String get shareStory => 'Tin';

  @override
  String get shareSquare => 'Vuông';

  @override
  String get shareResults => 'Kết quả trên ảnh';

  @override
  String get shareEvery => 'Mọi kết quả';

  @override
  String get shareAllTogether => 'Tất cả cùng lúc';

  @override
  String get shareAllNetworks => 'Tất cả mạng cùng lúc';

  @override
  String get shareSpeedTest => 'Kiểm tra tốc độ';

  @override
  String get shareMaking => 'Đang tạo ảnh';

  @override
  String get shareButtonTip => 'Chia sẻ lên mạng xã hội hoặc cuộc trò chuyện';

  @override
  String shareFailed(String error) {
    return 'Không tạo được ảnh: $error';
  }

  @override
  String get speedTestTitle => 'Kiểm tra tốc độ';

  @override
  String get speedTestSubtitle => 'Mạng của bạn thực sự nhanh đến đâu';

  @override
  String get speedTestAllTogether => 'Tất cả cùng lúc';

  @override
  String get speedTestChooseHow => 'Chọn cách kiểm tra, rồi bắt đầu';

  @override
  String get speedTestTapStart => 'Nhấn Bắt đầu để đo';

  @override
  String speedTestResult(String network) {
    return 'Kết quả: $network';
  }

  @override
  String speedTestSpeedForDownloads(String speed) {
    return '$speed khi tải tệp';
  }

  @override
  String speedTestMobileDataUse(int megabytes) {
    String _temp0 = intl.Intl.pluralLogic(
      megabytes,
      locale: localeName,
      other:
          'Kiểm tra bằng dữ liệu di động dùng tới $megabytes MB trong gói cước của bạn.',
    );
    return '$_temp0';
  }

  @override
  String get speedTestStop => 'Dừng';

  @override
  String get speedTestStopTip => 'Dừng kiểm tra';

  @override
  String get speedTestStart => 'Bắt đầu';

  @override
  String get speedTestAgain => 'Kiểm tra lại';

  @override
  String get speedTestStartTip => 'Bắt đầu kiểm tra';

  @override
  String get speedTestShare => 'Chia sẻ kết quả';

  @override
  String get speedTestShareTip => 'Chia sẻ dưới dạng ảnh';

  @override
  String get speedTestFootnote =>
      'Đo bằng máy chủ kiểm tra tốc độ của Cloudflare. Kết quả phụ thuộc vào điện thoại, bộ nhớ của máy và thời điểm trong ngày.';

  @override
  String get speedTestEveryNetwork => 'Mọi mạng';

  @override
  String get speedTestEveryNetworkSub => 'Từng mạng, rồi tất cả cùng lúc';

  @override
  String get speedTestOneNetwork => 'Một mạng';

  @override
  String get speedTestOneNetworkSub => 'Chọn mạng nào';

  @override
  String speedTestJump(int percent) {
    return '+$percent% so với mạng nhanh nhất';
  }

  @override
  String get speedTestForDownloads => 'Khi tải tệp';

  @override
  String get speedTestNoInternet =>
      'Không kết nối được internet trên mạng này.';

  @override
  String addCouldNotReadVideo(String error) {
    return 'Không đọc được video này: $error';
  }

  @override
  String get addVideoTitle => 'Video';

  @override
  String get addTitle => 'Thêm lượt tải';

  @override
  String get addWayLink => 'Liên kết';

  @override
  String get addWayLinkFilesVideos => 'Tệp và video';

  @override
  String get addWayLinkAnyFile => 'Mọi loại tệp';

  @override
  String get addWayMagnet => 'Magnet';

  @override
  String get addWayTorrentFile => 'Tệp torrent';

  @override
  String get addHintTorrent =>
      'Một torrent. Tải trực tiếp từ những người khác.';

  @override
  String get addHintMagnet => 'Dán liên kết bắt đầu bằng magnet:';

  @override
  String get addHintWebFile =>
      'Một tệp trên web. Tải qua nhiều kết nối cùng lúc.';

  @override
  String get addReadingVideo => 'Đang đọc video';

  @override
  String get addHintVideoPage => 'Một trang video. Chọn chất lượng bên dưới.';

  @override
  String get addHintPageNotFile =>
      'Đây là trang web, không phải tệp. Ứng dụng sẽ lưu chính trang đó.';

  @override
  String get addHintMovedToMagnet =>
      'Đó là liên kết Magnet: đã chuyển sang Magnet.';

  @override
  String get addHintLinks => 'Liên kết bắt đầu bằng https://';

  @override
  String get addPasteLink => 'Dán liên kết';

  @override
  String get addWorking => 'Đang xử lý';

  @override
  String get addChooseTorrent => 'Chọn tệp .torrent';

  @override
  String get addChooseTorrentSub =>
      'Từ Tải xuống, Tệp hoặc ứng dụng bất kỳ có lưu tệp';

  @override
  String get addOpenFromOtherApp =>
      'Bạn cũng có thể mở tệp .torrent từ ứng dụng khác: Rustium sẽ có trong danh sách.';

  @override
  String get addFormatBest => 'Tốt nhất';

  @override
  String get addFormatBestSub => 'Chất lượng cao nhất';

  @override
  String get addFormatAudio => 'Chỉ âm thanh';

  @override
  String get addFormatAudioSub => 'Có tiếng, không hình';

  @override
  String computerSentTo(String name) {
    return 'Đã gửi tới $name';
  }

  @override
  String get computerTitle => 'Máy tính của bạn';

  @override
  String get computerSubtitle =>
      'Gửi liên kết tới Rustium trên máy tính của bạn';

  @override
  String get computerForget => 'Hủy ghép nối máy tính này';

  @override
  String get computerNeedsUpdate =>
      'Tính năng này cần bản cập nhật tới của Rustium Downloader trên máy tính. Khi có bản đó, ghép nối chỉ mất vài giây.';

  @override
  String get computerStep1 =>
      'Trên máy tính, mở Rustium Downloader, nhấn Điện thoại của bạn, rồi chọn Ghép nối điện thoại.';

  @override
  String get computerStep1Sub =>
      'Mac hoặc Windows, cùng mạng Wi-Fi với điện thoại này.';

  @override
  String get computerStep2 => 'Một mã sẽ hiện ra.';

  @override
  String get computerStep2Sub => 'Mã chỉ dùng được một lần, trong 10 phút.';

  @override
  String get computerStep3 =>
      'Hướng camera điện thoại vào mã và nhấn vào liên kết hiện ra.';

  @override
  String get computerStep3Sub =>
      'Rustium sẽ mở ở đây và hai máy được ghép nối. Không có gì đi qua internet.';

  @override
  String get computerPastePairingLink => 'Hoặc dán liên kết ghép nối';

  @override
  String get computerPair => 'Ghép nối';

  @override
  String get computerConnecting => 'Đang kết nối';

  @override
  String computerDownloadingCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count đang tải',
    );
    return '$_temp0';
  }

  @override
  String get computerSendLinkHint => 'Gửi liên kết tới máy tính';

  @override
  String get computerPasteLink => 'Dán liên kết';

  @override
  String get computerSending => 'Đang gửi';

  @override
  String get computerSendTip => 'Gửi tới máy tính';

  @override
  String get computerOnTheComputer => 'Trên máy tính';

  @override
  String computerSizeOf(String done, String total) {
    return '$done trên $total';
  }

  @override
  String computerTimeLeft(String time) {
    return 'Còn $time';
  }

  @override
  String get computerPauseTip => 'Tạm dừng trên máy tính';

  @override
  String get computerResumeTip => 'Tiếp tục trên máy tính';

  @override
  String tvDidNotStart(String error) {
    return 'TV đó không phát được: $error';
  }

  @override
  String get tvTitle => 'Gửi tới màn hình';

  @override
  String get tvLooking => 'Đang tìm TV trên Wi-Fi của bạn';

  @override
  String get tvFound => 'TV trên Wi-Fi của bạn';

  @override
  String get tvExplainer =>
      'Smart TV, Fire TV và các màn hình khác phát được qua mạng sẽ hiện ở đây.';

  @override
  String get tvStopTip => 'Dừng trên TV này';

  @override
  String get tvStop => 'Dừng';

  @override
  String tvPlayOn(String name) {
    return 'Phát trên $name';
  }

  @override
  String get tvPlay => 'Phát';

  @override
  String get tvOtherDevice => 'Laptop, máy tính bảng hoặc điện thoại khác';

  @override
  String get tvScanOrType =>
      'Quét mã bằng camera của thiết bị kia, hoặc nhập liên kết vào trình duyệt của nó. Cả hai phải dùng Wi-Fi này.';

  @override
  String get tvTypeExactly => 'Nhập chính xác, bắt đầu bằng http://';

  @override
  String get tvCopyLink => 'Sao chép liên kết';

  @override
  String get tvLinkCopied => 'Đã sao chép liên kết';

  @override
  String get tvSendLink => 'Gửi liên kết';

  @override
  String get tvSendLinkTip => 'Gửi liên kết tới thiết bị khác';

  @override
  String get addLookForVideo => 'Tìm video trên trang này';

  @override
  String get addLookForVideoTip =>
      'Hỏi yt-dlp xem trang này có video nào tải được không';

  @override
  String get addSubtitles => 'Phụ đề';

  @override
  String get addSubtitlesOff => 'Tắt';

  @override
  String get addSubtitlesOffTip => 'Không có phụ đề';

  @override
  String get addSubtitlesAutoTip =>
      'Do tính năng nhận dạng giọng nói của trang tạo ra';

  @override
  String get addSubtitlesFileTip => 'Gắn vào tệp video';

  @override
  String get addFormatMp3Tip => 'Chỉ âm thanh, dạng tệp mp3';

  @override
  String get addFormatM4aTip =>
      'Chỉ âm thanh, dạng tệp m4a (không giảm chất lượng)';

  @override
  String get settingsJustAsk => 'Cứ hỏi';

  @override
  String get settingsJustAskValue => 'Chỉ hỗ trợ lệnh bằng tiếng Anh';

  @override
  String get computerNoAnswer =>
      'Máy tính không phản hồi. Máy có dùng cùng Wi-Fi và đang mở Rustium Downloader không?';

  @override
  String get computerForgotten =>
      'Máy tính không còn nhận ra điện thoại này. Hãy ghép nối lại.';

  @override
  String get computerNeedsNewer =>
      'Hãy cập nhật Rustium Downloader trên máy tính để dùng tính năng này.';

  @override
  String get computerNotACode => 'Đây không phải mã ghép nối của Rustium.';

  @override
  String get computerPhoneTooOld =>
      'Hãy cập nhật Rustium Downloader trên điện thoại này để ghép nối với máy tính này.';

  @override
  String get computerRememberHint =>
      'Để giữ ghép nối sau khi đóng Rustium Downloader trên máy tính, hãy đánh dấu Ghi nhớ điện thoại này ở đó trước khi quét.';

  @override
  String get streamPickTitle => 'Chọn nội dung để phát';

  @override
  String get streamPickNone => 'Chưa chọn gì';

  @override
  String streamPicked(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Đã chọn $count tệp, phát theo thứ tự này',
    );
    return '$_temp0';
  }

  @override
  String get streamSelectedVideo => 'Đã chọn 1 video';

  @override
  String get streamSelectedSong => 'Đã chọn 1 bài hát';

  @override
  String get streamSelectedFile => 'Đã chọn 1 tệp';

  @override
  String streamSelectedPhotos(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Đã chọn $count ảnh',
    );
    return '$_temp0';
  }

  @override
  String get streamStartVideo => 'Phát video';

  @override
  String get streamStartSong => 'Phát bài hát';

  @override
  String get streamStartFile => 'Phát tệp';

  @override
  String streamStartPhotos(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Phát $count ảnh',
    );
    return '$_temp0';
  }

  @override
  String streamStartAll(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Phát $count tệp',
    );
    return '$_temp0';
  }

  @override
  String get streamStartTip => 'Bắt đầu phát';

  @override
  String get streamCancel => 'Hủy';

  @override
  String get streamCancelTip => 'Thoát chế độ phát';

  @override
  String streamShareFileFailed(String name) {
    return 'Không phát được $name';
  }

  @override
  String streamPhotosTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ảnh',
    );
    return '$_temp0';
  }

  @override
  String streamFilesTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tệp',
    );
    return '$_temp0';
  }

  @override
  String get streamStart => 'Phát';

  @override
  String get streamPickHint =>
      'Chạm vào những gì muốn phát trên TV hoặc màn hình khác, theo thứ tự bạn muốn. Chạm lại để bỏ ra.';
}
