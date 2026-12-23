// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Indonesian (`id`).
class AppLocalizationsId extends AppLocalizations {
  AppLocalizationsId([String locale = 'id']) : super(locale);

  @override
  String get languageName => 'Bahasa Indonesia';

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
  String get unknownSize => 'Ukuran tidak diketahui';

  @override
  String durationSeconds(int s) {
    return '$s dtk';
  }

  @override
  String durationMinutes(int m) {
    return '$m mnt';
  }

  @override
  String durationMinutesSeconds(int m, int s) {
    return '$m mnt $s dtk';
  }

  @override
  String durationHours(int h) {
    return '$h jam';
  }

  @override
  String durationHoursMinutes(int h, int m) {
    return '$h jam $m mnt';
  }

  @override
  String get agoJustNow => 'Baru saja';

  @override
  String agoMinutes(int m) {
    return '$m mnt lalu';
  }

  @override
  String agoHours(int h) {
    return '$h jam lalu';
  }

  @override
  String get agoYesterday => 'Kemarin';

  @override
  String agoDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hari lalu',
    );
    return '$_temp0';
  }

  @override
  String get commonCancel => 'Batal';

  @override
  String get commonBack => 'Kembali';

  @override
  String get commonSet => 'Setel';

  @override
  String get commonClear => 'Hapus';

  @override
  String get commonDone => 'Selesai';

  @override
  String get commonSettings => 'Pengaturan';

  @override
  String get commonNoLimit => 'Tanpa batas';

  @override
  String get commonAuto => 'Otomatis';

  @override
  String get commonOpen => 'Buka';

  @override
  String get commonSend => 'Kirim';

  @override
  String get commonShare => 'Bagikan';

  @override
  String get commonRemove => 'Hapus dari daftar';

  @override
  String get commonPause => 'Jeda';

  @override
  String get commonResume => 'Lanjutkan';

  @override
  String get commonAdd => 'Tambah';

  @override
  String get commonPaste => 'Tempel';

  @override
  String get commonWifi => 'Wi-Fi';

  @override
  String get commonMobileData => 'Data seluler';

  @override
  String get commonEthernet => 'Ethernet';

  @override
  String get commonDownload => 'Unduh';

  @override
  String get addDownloadButton => 'Unduh';

  @override
  String percentValue(int n) {
    return '$n%';
  }

  @override
  String get commonUpload => 'Unggah';

  @override
  String get commonPing => 'Ping';

  @override
  String get settingsLanguage => 'Bahasa';

  @override
  String get settingsLanguageSystem => 'Sama dengan ponsel';

  @override
  String get dashToday => 'Hari ini';

  @override
  String dashIn(String time) {
    return 'Dalam $time';
  }

  @override
  String get dashLast7Days => '7 hari terakhir';

  @override
  String dashOnDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hari aktif',
    );
    return '$_temp0';
  }

  @override
  String get dashAverageSpeed => 'Kecepatan rata-rata';

  @override
  String get dashWhileBusy => 'Hari ini, saat mengunduh';

  @override
  String get dashPeakSpeed => 'Kecepatan tertinggi';

  @override
  String get dashFastestToday => 'Tercepat hari ini';

  @override
  String get dashTimeLeft => 'Sisa waktu';

  @override
  String get dashNone => 'Tidak ada';

  @override
  String get dashNothingRunning => 'Tidak ada yang berjalan';

  @override
  String dashRunning(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count berjalan',
    );
    return '$_temp0';
  }

  @override
  String dashWaiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count menunggu',
    );
    return '$_temp0';
  }

  @override
  String get dashSavedAtMost => 'Hemat hingga';

  @override
  String get dashBySplitting => 'Dengan membagi file';

  @override
  String get dashConnections => 'Koneksi';

  @override
  String dashEach(String speed) {
    return '$speed per koneksi';
  }

  @override
  String get dashNoneOpen => 'Tidak ada';

  @override
  String get dashTorrentPeers => 'Peer torrent';

  @override
  String get dashNoTorrent => 'Tidak ada torrent berjalan';

  @override
  String dashInTorrents(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Di $count torrent',
    );
    return '$_temp0';
  }

  @override
  String get dashUploadedToday => 'Diunggah hari ini';

  @override
  String get dashToPeers => 'Ke peer torrent';

  @override
  String get dashShareRatio => 'Dikembalikan';

  @override
  String get dashSentPerReceived => 'Per 1 diunduh';

  @override
  String get dashBusiestHour => 'Jam tersibuk';

  @override
  String get dashIn24Hours => 'Dalam 24 jam';

  @override
  String get dashAddedToday => 'Ditambahkan hari ini';

  @override
  String dashInTheList(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count di daftar',
    );
    return '$_temp0';
  }

  @override
  String get dashOverTime => 'Unduhan dari waktu ke waktu';

  @override
  String dashLastHours(String size) {
    return '$size dalam 24 jam terakhir';
  }

  @override
  String dashLastDays(String size) {
    return '$size dalam 7 hari terakhir';
  }

  @override
  String get dashRange24Hours => '24 jam';

  @override
  String get dashRange7Days => '7 hari';

  @override
  String get dashResults => 'Hasil';

  @override
  String get dashFinished => 'Selesai';

  @override
  String get dashFailedOrStuck => 'Gagal atau macet';

  @override
  String get dashNothingFinished => 'Belum ada yang selesai';

  @override
  String get dashNothingStuck => 'Tidak ada yang macet';

  @override
  String get dashSomeStuck => 'Beberapa perlu dicek';

  @override
  String get dashDownloadedAndLeft => 'Terunduh dan tersisa';

  @override
  String get dashDownloaded => 'Terunduh';

  @override
  String get dashLeftToGo => 'Tersisa';

  @override
  String get dashNothingLeft => 'Semua sudah terunduh';

  @override
  String get dashWaitingForData => 'Menunggu data';

  @override
  String dashAboutLeft(String time) {
    return 'Sekitar $time dengan kecepatan ini';
  }

  @override
  String get dashAddedEachDay => 'Ditambahkan per hari';

  @override
  String get dashNothingAdded => 'Tidak ada tambahan dalam 7 hari terakhir';

  @override
  String get dashKindVideo => 'Video';

  @override
  String get dashKindMusic => 'Musik';

  @override
  String get dashKindDocument => 'Dokumen';

  @override
  String get dashKindArchive => 'Arsip';

  @override
  String get dashKindProgram => 'Program';

  @override
  String get dashKindImage => 'Gambar';

  @override
  String get dashKindTorrent => 'Torrent';

  @override
  String get dashKindOther => 'Lainnya';

  @override
  String get dashWhenYouDownload => 'Kapan Anda mengunduh';

  @override
  String get dashBrighterHours => 'Jam lebih terang, data lebih banyak';

  @override
  String get dashRidgeTitle => 'Kecepatan 10 menit terakhir';

  @override
  String get dashRidgeNote => 'Makin tinggi, makin lama di kecepatan itu';

  @override
  String get dashRidgeEmpty => 'Grafik terbentuk saat ada yang diunduh';

  @override
  String get dashWhereFrom => 'Asal unduhan';

  @override
  String get dashSitesEmpty => 'Situs akan muncul di sini';

  @override
  String get dashByNetwork => 'Per jaringan';

  @override
  String get dashNoNetwork => 'Tidak ada jaringan';

  @override
  String get dashBiggest => 'Unduhan terbesar';

  @override
  String get jobPageGone => 'Unduhan ini sudah tidak ada';

  @override
  String get jobPageMoreTip => 'Lainnya';

  @override
  String get jobPageFinished => 'Selesai';

  @override
  String get jobPageStopped => 'Terhenti';

  @override
  String jobPagePausedAt(String percent) {
    return 'Dijeda di $percent';
  }

  @override
  String get jobPageWaitingSlot => 'Menunggu giliran';

  @override
  String get jobPageChecking => 'Memeriksa file yang tersimpan';

  @override
  String get jobPageLookingForPeers => 'Mencari orang yang punya file ini';

  @override
  String get jobPageConnecting => 'Menghubungkan';

  @override
  String get jobPageDownloading => 'Mengunduh';

  @override
  String jobPageDoneOfTotal(String done, String total) {
    return '$done dari $total';
  }

  @override
  String get jobPageSmallerGraph => 'Perkecil grafik';

  @override
  String get jobPageBiggerGraph => 'Perbesar grafik';

  @override
  String get jobPageWholeDownload => 'Seluruh unduhan';

  @override
  String get jobPageLastMinute => 'Menit terakhir';

  @override
  String get jobPageTapForGraph => 'Ketuk untuk lihat grafik';

  @override
  String get jobPageTimeLeft => 'Sisa waktu';

  @override
  String get jobPageWorkingItOut => 'Menghitung';

  @override
  String get jobPageNotRunning => 'Tidak berjalan';

  @override
  String get jobPageSize => 'Ukuran';

  @override
  String get jobPageConnections => 'Koneksi';

  @override
  String jobPageConnectionsOpen(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count terbuka',
    );
    return '$_temp0';
  }

  @override
  String get jobPageNetworks => 'Jaringan';

  @override
  String get jobPageNoneYet => 'Belum ada';

  @override
  String get jobPageServer => 'Server';

  @override
  String get jobPagePauseResume => 'Jeda dan lanjutkan';

  @override
  String get jobPageSupported => 'Didukung';

  @override
  String get jobPageStartsAgain => 'Mulai dari awal';

  @override
  String get jobPageLimit => 'Batas';

  @override
  String jobPageLimitDown(String speed) {
    return 'Unduh $speed';
  }

  @override
  String jobPageLimitUp(String speed) {
    return 'Unggah $speed';
  }

  @override
  String get jobPageAdded => 'Ditambahkan';

  @override
  String get jobPagePlay => 'Putar';

  @override
  String get jobPageOnTv => 'Ke TV';

  @override
  String get jobPageSendToTv => 'Kirim ke TV atau komputer';

  @override
  String get jobPageSendTip => 'Kirim file ke aplikasi atau orang lain';

  @override
  String get jobPageTryAgain => 'Coba lagi';

  @override
  String get jobPageForceStart => 'Paksa mulai';

  @override
  String get jobPageFindPeers => 'Cari peer';

  @override
  String get jobPageFindPeersTip => 'Cari peer lagi';

  @override
  String get jobPageSpeedLimitTitle => 'Batas kecepatan unduhan ini';

  @override
  String get jobPageDownloadLimit => 'Batas unduh';

  @override
  String get jobPageDownloadLimitNote => 'Kecepatan maksimal unduhan ini';

  @override
  String get jobPageUploadLimit => 'Batas unggah';

  @override
  String get jobPageUploadLimitNote =>
      'Selama mengunduh, ponsel juga mengirim bagian torrent ini ke orang lain. Ini membatasi kecepatan kirimnya.';

  @override
  String get jobPageConnectionsNote =>
      'Untuk unduhan ini, dibagi ke semua jaringan Anda. Otomatis memakai angka di Pengaturan.';

  @override
  String get jobPageConnectionsWheel => 'Koneksi untuk unduhan ini';

  @override
  String get jobPagePeopleSharing => 'Orang di torrent ini';

  @override
  String get jobPageConnected => 'Terhubung';

  @override
  String get jobPageHaveItAll => 'Punya semua';

  @override
  String get jobPageKnown => 'Diketahui';

  @override
  String jobPageCountries(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Negara',
    );
    return '$_temp0';
  }

  @override
  String get jobPageNoOneYet => 'Belum ada yang terhubung';

  @override
  String get jobPageGeoNote => 'Negara dari DB-IP, dicari di ponsel ini';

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
  String get jobMenuSpeedLimit => 'Batas kecepatan';

  @override
  String get jobMenuPlayOrOpen => 'Putar atau buka';

  @override
  String get jobMenuCopyLink => 'Salin link';

  @override
  String get jobMenuLinkCopied => 'Link disalin';

  @override
  String get jobMenuDetails => 'Detail';

  @override
  String get jobMenuRemoveTitle => 'Hapus unduhan ini dari daftar?';

  @override
  String get jobMenuRemoveKeepOrDelete =>
      'Simpan file di ponsel, atau hapus juga.';

  @override
  String get jobMenuRemovePartDeleted =>
      'Bagian yang sudah terunduh akan dihapus.';

  @override
  String get jobMenuKeepFile => 'Simpan file';

  @override
  String get jobMenuDeleteFile => 'Hapus file';

  @override
  String get jobRowPaused => 'Dijeda';

  @override
  String get jobRowWaiting => 'Menunggu';

  @override
  String get jobRowTorrent => 'Torrent';

  @override
  String get jobRowVideoSite => 'Situs video';

  @override
  String get jobRowGettingDetails => 'Mengambil detail torrent';

  @override
  String jobRowPeers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count peer',
    );
    return '$_temp0';
  }

  @override
  String get jobPartsPhone => 'Ponsel';

  @override
  String jobPartsFiles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'File  $count',
    );
    return '$_temp0';
  }

  @override
  String get historyStart => 'Mulai';

  @override
  String get historyFastest => 'Tercepat';

  @override
  String historyRan(String time) {
    return 'Berjalan $time';
  }

  @override
  String get historyTitle => 'Riwayat kecepatan';

  @override
  String get historyTapOne => 'Ketuk salah satu untuk lihat grafik';

  @override
  String historyAtBest(String speed) {
    return 'Tertinggi $speed';
  }

  @override
  String get flowCardReady => 'Siap kapan saja';

  @override
  String flowCardWaiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count menunggu',
    );
    return '$_temp0';
  }

  @override
  String get flowCardIdle => 'Tidak ada yang diunduh';

  @override
  String flowCardDownloading(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sedang diunduh',
    );
    return '$_temp0';
  }

  @override
  String flowCardTimeLeft(String time) {
    return '$time lagi';
  }

  @override
  String flowCardUp(String speed) {
    return 'unggah $speed';
  }

  @override
  String get flowCardSpeed => 'Kecepatan';

  @override
  String get flowCardLeftToGet => 'Belum terunduh';

  @override
  String flowCardNetworks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Jaringan',
    );
    return '$_temp0';
  }

  @override
  String get downloadsFilterAll => 'Semua';

  @override
  String get downloadsFilterActive => 'Aktif';

  @override
  String get downloadsFilterDone => 'Selesai';

  @override
  String get downloadsFilterVideos => 'Video';

  @override
  String get downloadsFilterMusic => 'Musik';

  @override
  String get downloadsFilterOther => 'Lainnya';

  @override
  String get downloadsPasteHint => 'Tempel link untuk mengunduh';

  @override
  String get downloadsPasteLinkTip => 'Tempel link';

  @override
  String get downloadsAddTip => 'Tambah unduhan';

  @override
  String downloadsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count unduhan',
    );
    return '$_temp0';
  }

  @override
  String get downloadsPauseAll => 'Jeda semua';

  @override
  String get downloadsResumeAll => 'Lanjutkan semua';

  @override
  String get downloadsEmptyTitle => 'Belum ada apa-apa';

  @override
  String get downloadsEmptyFilteredTitle => 'Daftar ini kosong';

  @override
  String get downloadsEmptyBody =>
      'Tempel link atau bagikan dari aplikasi apa pun. Tekan lama unduhan untuk semua opsi.';

  @override
  String get downloadsEmptyFilteredBody =>
      'Unduhan jenis ini akan muncul di sini.';

  @override
  String get dashboardNothingRunning => 'Tidak ada yang berjalan';

  @override
  String get dashboardRunningNow => 'Sedang berjalan';

  @override
  String get dashboardNotFinished => 'Belum selesai';

  @override
  String get dashboardAllDownloads => 'Semua unduhan';

  @override
  String get dashboardEmptyNoDownloads =>
      'Tambahkan link, bagikan dari aplikasi apa pun, atau buka link Magnet.';

  @override
  String get dashboardAllFinished => 'Semua unduhan sudah selesai.';

  @override
  String get dashboardAddTitle => 'Tambah unduhan';

  @override
  String get dashboardAddSubtitle => 'Link, link Magnet, atau file .torrent';

  @override
  String get dashboardPasteLinkTip => 'Tempel link';

  @override
  String get dashboardDownloadedToday => 'Terunduh hari ini';

  @override
  String dashboardFilesFinished(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'File selesai',
    );
    return '$_temp0';
  }

  @override
  String get dashboardFastestLastMinute => 'Tercepat, menit terakhir';

  @override
  String get shellTorrentAdded => 'Torrent ditambahkan';

  @override
  String get shellTabDashboard => 'Dasbor';

  @override
  String get shellTabDownloads => 'Unduhan';

  @override
  String get shellTabSpeedTest => 'Tes kecepatan';

  @override
  String get widgetsFileTag => 'FILE';

  @override
  String get chartNow => 'Sekarang';

  @override
  String get gaugeOneGigabit => '1G';

  @override
  String get storeUnnamedDownload => 'Unduhan';

  @override
  String get nativePhoneName => 'Ponsel';

  @override
  String notificationDownloadingName(String name) {
    return 'Mengunduh $name';
  }

  @override
  String notificationDownloadingFiles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Mengunduh $count file',
    );
    return '$_temp0';
  }

  @override
  String notificationWaiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count menunggu',
    );
    return '$_temp0';
  }

  @override
  String notificationPaused(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dijeda',
    );
    return '$_temp0';
  }

  @override
  String get notificationFinished => 'Unduhan selesai';

  @override
  String get notificationTapToOpen => 'Ketuk untuk membuka';

  @override
  String notificationTimeLeft(String time) {
    return '$time lagi';
  }

  @override
  String get notificationPauseAll => 'Jeda semua';

  @override
  String get notificationResumeAll => 'Lanjutkan semua';

  @override
  String get notificationChannelProgress => 'Unduhan';

  @override
  String get notificationChannelProgressAbout => 'Progres saat file diunduh';

  @override
  String get notificationChannelDone => 'Selesai';

  @override
  String get notificationChannelDoneAbout => 'Saat unduhan selesai';

  @override
  String get settingsGroupDownloads => 'Unduhan';

  @override
  String get settingsDownloadFolder => 'Folder unduhan';

  @override
  String get settingsSpeedLimit => 'Batas kecepatan';

  @override
  String settingsLimitEach(String speed) {
    return '$speed untuk tiap unduhan';
  }

  @override
  String settingsLimitAll(String speed) {
    return '$speed untuk semua unduhan';
  }

  @override
  String get settingsConnections => 'Koneksi';

  @override
  String settingsConnsValue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count di tiap jaringan',
    );
    return '$_temp0';
  }

  @override
  String get settingsDownloadsAtOnce => 'Unduhan sekaligus';

  @override
  String settingsAtOnceValue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sekaligus',
    );
    return '$_temp0';
  }

  @override
  String get settingsNetworks => 'Jaringan';

  @override
  String get settingsNetworksBoth => 'Wi-Fi dan data seluler bersamaan';

  @override
  String get settingsGroupApp => 'Aplikasi';

  @override
  String get settingsNotifications => 'Notifikasi';

  @override
  String get settingsNotifyAll => 'Progres dan saat unduhan selesai';

  @override
  String get settingsNotifyProgressOnly => 'Hanya progres';

  @override
  String get settingsTheme => 'Tema';

  @override
  String get settingsThemeLight => 'Terang';

  @override
  String get settingsThemeBlack => 'Hitam';

  @override
  String get settingsSpeedHistory => 'Riwayat kecepatan';

  @override
  String get settingsSpeedHistoryValue =>
      'Grafik tiap unduhan, hanya disimpan di ponsel ini';

  @override
  String get settingsCopiedLinks => 'Link yang disalin';

  @override
  String get settingsCopiedLinksValue =>
      'Buka layar Tambah dengan link yang Anda salin';

  @override
  String get settingsGroupTools => 'Alat';

  @override
  String get settingsSpeedTest => 'Tes kecepatan';

  @override
  String get settingsSpeedTestValue =>
      'Semua jaringan sekaligus atau satu saja';

  @override
  String get settingsYourComputer => 'Komputer Anda';

  @override
  String get settingsYourComputerValue =>
      'Kirim link ke Rustium di komputer Anda';

  @override
  String get settingsGroupVideoSites => 'Situs video';

  @override
  String get settingsAbout => 'Tentang';

  @override
  String get settingsAboutValue => 'Versi, rustium.app, aplikasi berikutnya';

  @override
  String get settingsClearHistoryTitle => 'Hapus riwayat kecepatan?';

  @override
  String get settingsClearHistoryBody =>
      'Grafik semua unduhan dihapus dari ponsel ini. Unduhan Anda tetap ada.';

  @override
  String get settingsThisPhone => 'Ponsel ini';

  @override
  String get settingsVideoUpdating => 'Memperbarui dukungan video';

  @override
  String get settingsVideoUpdate => 'Perbarui dukungan video';

  @override
  String get settingsVideoUpdateValue =>
      'Situs sering berubah. Perbarui jika ada yang tidak berfungsi.';

  @override
  String get settingsVideoUpToDate => 'Sudah versi terbaru';

  @override
  String settingsVideoUpdateFailed(String error) {
    return 'Tidak dapat memperbarui: $error';
  }

  @override
  String get settingsFolderSavedIn => 'File disimpan di';

  @override
  String get settingsFolderPublicNote =>
      'Temukan di aplikasi File, folder Download, lalu Rustium. Foto dan video juga muncul di galeri Anda.';

  @override
  String get settingsFolderPrivateNote =>
      'Ponsel ini menyimpannya di folder milik aplikasi. Gunakan Kirim pada unduhan yang selesai untuk memindahkannya ke tempat lain.';

  @override
  String get settingsNotifyProgress => 'Progres';

  @override
  String get settingsNotifyProgressValue =>
      'Selalu tampil saat mengunduh, agar ponsel tetap mengunduh walau aplikasi ditutup';

  @override
  String get settingsNotifyDone => 'Saat unduhan selesai';

  @override
  String get settingsNotifyPhoneSettings => 'Pengaturan notifikasi ponsel';

  @override
  String get tuningLimitSubtitle =>
      'Sisakan ruang untuk panggilan dan aplikasi lain';

  @override
  String get tuningNoLimitNote =>
      'Unduhan berjalan secepat yang diizinkan jaringan Anda';

  @override
  String get tuningEachTitle => 'Tiap unduhan';

  @override
  String get tuningEachNote =>
      'Tiap unduhan mendapat batas yang sama. Ubah satu unduhan di layarnya sendiri.';

  @override
  String get tuningAllTitle => 'Semua unduhan sekaligus';

  @override
  String get tuningAllNote => 'Satu batas bersama untuk semua unduhan';

  @override
  String get tuningLimitEach => 'Batas untuk tiap unduhan';

  @override
  String get tuningLimitAll => 'Batas untuk semua unduhan';

  @override
  String tuningLimitUnits(String kb, String mb) {
    return '$kb atau $mb, satuan yang sama dengan kecepatan yang Anda lihat';
  }

  @override
  String get tuningUploadTitle => 'Batas unggah torrent';

  @override
  String get tuningUploadNote =>
      'Selama torrent diunduh, ponsel juga mengirim bagiannya ke orang lain. Ini membatasi kecepatan kirimnya.';

  @override
  String get tuningConnsSubtitle => 'Bagian yang diambil sekaligus';

  @override
  String get tuningConnsBody =>
      'Unduhan web dipecah menjadi beberapa bagian yang diambil lewat beberapa koneksi sekaligus, di tiap jaringan yang Anda pakai. Lebih banyak bisa lebih cepat; sebagian server hanya mengizinkan sedikit.';

  @override
  String get tuningConnsCardTitle => 'Di tiap jaringan';

  @override
  String tuningConnsNote(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Total maksimal $count. Unduhan yang berjalan memakainya saat tersambung ulang.',
    );
    return '$_temp0';
  }

  @override
  String get tuningConnsTypeTitle => 'Koneksi di tiap jaringan';

  @override
  String tuningConnsStart(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Nilai awalnya $count.',
    );
    return '$_temp0';
  }

  @override
  String get tuningAtOnceSubtitle => 'Sisanya menunggu giliran';

  @override
  String get tuningAtOnceBody =>
      'Unduhan di atas angka ini akan mengantre dan mulai saat yang lain selesai. Tekan lama unduhan lalu pilih Paksa mulai untuk melewati antrean.';

  @override
  String get tuningAtOnceCardTitle => 'Berjalan bersamaan';

  @override
  String get tuningAtOnceNote =>
      'Langsung berlaku. Ketuk angka untuk mengetik sendiri.';

  @override
  String get aboutVisit => 'Kunjungi rustium.app';

  @override
  String get aboutVisitTip => 'Membuka rustium.app di browser Anda';

  @override
  String get aboutVersion => 'Versi';

  @override
  String get aboutEdition => 'Edisi';

  @override
  String get aboutEditionFull => 'Lengkap: web, torrent, dan situs video';

  @override
  String get aboutEditionPlay => 'Google Play: web dan torrent';

  @override
  String get aboutEditionIphone =>
      'iPhone: unduhan web, komputer Anda, AirPlay';

  @override
  String get aboutOpenSource => 'Gratis dan open source';

  @override
  String get aboutOpenSourceValue => 'Apache-2.0. Dibuat dengan Rust.';

  @override
  String get aboutPrivate => 'Privasi';

  @override
  String get aboutPrivateValue =>
      'Tidak ada data tentang Anda yang dikumpulkan atau dikirim ke mana pun.';

  @override
  String get aboutPeerCountries => 'Negara peer';

  @override
  String get aboutPeerCountriesValue =>
      'IP to Country Lite oleh DB-IP (db-ip.com), CC BY 4.0';

  @override
  String get aboutLicences => 'Lisensi open source';

  @override
  String get aboutComingNext => 'Berikutnya';

  @override
  String get aboutNextBody =>
      'Aplikasi Rustium berikutnya. Ikuti kabarnya di rustium.app.';

  @override
  String get networksSubtitle =>
      'Tiap unduhan memakai semua jaringan yang Anda aktifkan';

  @override
  String get networksTotalCaption => 'Semua jaringan sekaligus saat ini';

  @override
  String get networksNotConnected => 'Tidak terhubung';

  @override
  String get networksStarting => 'Mengaktifkan';

  @override
  String get networksMobileOff => 'Nonaktif, aktifkan di bawah';

  @override
  String get networksEthernetHint => 'Colokkan adaptor Ethernet USB-C';

  @override
  String get networksMobileWithWifi => 'Data seluler dengan Wi-Fi';

  @override
  String get networksMobileWithWifiBody =>
      'Data seluler tetap aktif bersama Wi-Fi agar keduanya ikut mengunduh. Memakai kuota data Anda.';

  @override
  String get networksNoMobileData => 'Ponsel ini tidak punya data seluler.';

  @override
  String get networksStopMobile => 'Berhenti memakai data seluler';

  @override
  String get networksUseMobileToo => 'Pakai data seluler juga';

  @override
  String get networksFootnote =>
      'Ponsel hanya tersambung ke satu Wi-Fi dalam satu waktu, jadi dua Wi-Fi tidak bisa dipakai bersama untuk satu unduhan. Wi-Fi, data seluler, dan Ethernet bisa.';

  @override
  String networksStopUsing(String network) {
    return 'Berhenti memakai $network';
  }

  @override
  String networksUse(String network) {
    return 'Pakai $network';
  }

  @override
  String get speedPickerTypeSpeed => 'Ketik kecepatan';

  @override
  String get speedPickerLimitOn => 'Batas aktif';

  @override
  String get speedPickerHintOn =>
      'Putar roda, atau ketuk angka untuk mengetik sendiri.';

  @override
  String get speedPickerHintOff => 'Aktifkan batas untuk mengatur kecepatan.';

  @override
  String wheelNumberRange(String min, String max) {
    return 'Angka dari $min sampai $max';
  }

  @override
  String get wheelTypeNumber => 'Ketik angka';

  @override
  String get shareTitle => 'Bagikan kecepatan Anda';

  @override
  String get shareSubtitle => 'Gambar untuk cerita atau postingan Anda';

  @override
  String get shareShape => 'Bentuk';

  @override
  String get shareStory => 'Cerita';

  @override
  String get shareSquare => 'Persegi';

  @override
  String get shareResults => 'Hasil di gambar';

  @override
  String get shareEvery => 'Semua hasil';

  @override
  String get shareAllTogether => 'Semua sekaligus';

  @override
  String get shareAllNetworks => 'Semua jaringan sekaligus';

  @override
  String get shareSpeedTest => 'Tes kecepatan';

  @override
  String get shareMaking => 'Membuat gambar';

  @override
  String get shareButtonTip => 'Bagikan ke media sosial atau chat';

  @override
  String shareFailed(String error) {
    return 'Tidak dapat membuat gambar: $error';
  }

  @override
  String get speedTestTitle => 'Tes kecepatan';

  @override
  String get speedTestSubtitle => 'Seberapa cepat jaringan Anda sebenarnya';

  @override
  String get speedTestAllTogether => 'Semua sekaligus';

  @override
  String get speedTestChooseHow => 'Pilih cara tes, lalu mulai';

  @override
  String get speedTestTapStart => 'Ketuk Mulai untuk mengukur';

  @override
  String speedTestResult(String network) {
    return 'Hasil: $network';
  }

  @override
  String speedTestSpeedForDownloads(String speed) {
    return '$speed untuk unduhan';
  }

  @override
  String speedTestMobileDataUse(int megabytes) {
    String _temp0 = intl.Intl.pluralLogic(
      megabytes,
      locale: localeName,
      other:
          'Tes dengan data seluler memakai hingga $megabytes MB dari kuota Anda.',
    );
    return '$_temp0';
  }

  @override
  String get speedTestStop => 'Hentikan';

  @override
  String get speedTestStopTip => 'Hentikan tes';

  @override
  String get speedTestStart => 'Mulai';

  @override
  String get speedTestAgain => 'Tes lagi';

  @override
  String get speedTestStartTip => 'Mulai tes';

  @override
  String get speedTestShare => 'Bagikan hasil';

  @override
  String get speedTestShareTip => 'Bagikan sebagai gambar';

  @override
  String get speedTestFootnote =>
      'Diukur dengan server tes kecepatan Cloudflare. Hasilnya bergantung pada ponsel, penyimpanannya, dan waktu dalam sehari.';

  @override
  String get speedTestEveryNetwork => 'Semua jaringan';

  @override
  String get speedTestEveryNetworkSub => 'Satu per satu, lalu sekaligus';

  @override
  String get speedTestOneNetwork => 'Satu jaringan';

  @override
  String get speedTestOneNetworkSub => 'Pilih yang mana';

  @override
  String speedTestJump(int percent) {
    return '+$percent% dibanding jaringan tercepat';
  }

  @override
  String get speedTestForDownloads => 'Untuk unduhan';

  @override
  String get speedTestNoInternet =>
      'Tidak dapat terhubung ke internet di jaringan ini.';

  @override
  String addCouldNotReadVideo(String error) {
    return 'Tidak dapat membaca video ini: $error';
  }

  @override
  String get addVideoTitle => 'Video';

  @override
  String get addTitle => 'Tambah unduhan';

  @override
  String get addWayLink => 'Link';

  @override
  String get addWayLinkFilesVideos => 'File dan video';

  @override
  String get addWayLinkAnyFile => 'File apa saja';

  @override
  String get addWayMagnet => 'Magnet';

  @override
  String get addWayTorrentFile => 'File torrent';

  @override
  String get addHintTorrent => 'Torrent. Diunduh langsung dari orang lain.';

  @override
  String get addHintMagnet => 'Tempel link yang diawali magnet:';

  @override
  String get addHintWebFile =>
      'File di web. Diunduh lewat beberapa koneksi sekaligus.';

  @override
  String get addReadingVideo => 'Membaca video';

  @override
  String get addHintVideoPage => 'Halaman video. Pilih kualitas di bawah.';

  @override
  String get addHintPageNotFile =>
      'Ini halaman, bukan file. Yang disimpan adalah halamannya.';

  @override
  String get addHintMovedToMagnet =>
      'Itu link Magnet: sudah dipindah ke Magnet.';

  @override
  String get addHintLinks => 'Link diawali https://';

  @override
  String get addPasteLink => 'Tempel link';

  @override
  String get addWorking => 'Memproses';

  @override
  String get addChooseTorrent => 'Pilih file .torrent';

  @override
  String get addChooseTorrentSub =>
      'Dari Download, File, atau aplikasi lain yang menyimpan file';

  @override
  String get addOpenFromOtherApp =>
      'Anda juga bisa membuka file .torrent dari aplikasi lain: pilih Rustium di sana.';

  @override
  String get addFormatBest => 'Terbaik';

  @override
  String get addFormatBestSub => 'Kualitas tertinggi';

  @override
  String get addFormatAudio => 'Audio saja';

  @override
  String get addFormatAudioSub => 'Suara, tanpa gambar';

  @override
  String computerSentTo(String name) {
    return 'Terkirim ke $name';
  }

  @override
  String get computerTitle => 'Komputer Anda';

  @override
  String get computerSubtitle => 'Kirim link ke Rustium di komputer Anda';

  @override
  String get computerForget => 'Lupakan komputer ini';

  @override
  String get computerNeedsUpdate =>
      'Fitur ini memerlukan pembaruan Rustium Downloader berikutnya di komputer Anda. Setelah tersedia, penyambungan hanya perlu beberapa detik.';

  @override
  String get computerStep1 =>
      'Di komputer, buka Rustium Downloader, klik Ponsel Anda, lalu Sambungkan ponsel.';

  @override
  String get computerStep1Sub =>
      'Mac atau Windows, di Wi-Fi yang sama dengan ponsel ini.';

  @override
  String get computerStep2 => 'Kode akan muncul.';

  @override
  String get computerStep2Sub =>
      'Kode ini hanya berlaku sekali, selama 10 menit.';

  @override
  String get computerStep3 =>
      'Arahkan kamera ponsel ke kode itu dan ketuk link yang muncul.';

  @override
  String get computerStep3Sub =>
      'Rustium terbuka di sini dan keduanya tersambung. Tidak ada yang lewat internet.';

  @override
  String get computerPastePairingLink => 'Atau tempel link penyambungan';

  @override
  String get computerPair => 'Sambungkan';

  @override
  String get computerConnecting => 'Menghubungkan';

  @override
  String computerDownloadingCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sedang diunduh',
    );
    return '$_temp0';
  }

  @override
  String get computerSendLinkHint => 'Kirim link ke komputer';

  @override
  String get computerPasteLink => 'Tempel link';

  @override
  String get computerSending => 'Mengirim';

  @override
  String get computerSendTip => 'Kirim ke komputer';

  @override
  String get computerOnTheComputer => 'Di komputer';

  @override
  String computerSizeOf(String done, String total) {
    return '$done dari $total';
  }

  @override
  String computerTimeLeft(String time) {
    return '$time lagi';
  }

  @override
  String get computerPauseTip => 'Jeda di komputer';

  @override
  String get computerResumeTip => 'Lanjutkan di komputer';

  @override
  String tvDidNotStart(String error) {
    return 'Gagal memutar di TV: $error';
  }

  @override
  String get tvTitle => 'Kirim ke layar';

  @override
  String get tvLooking => 'Mencari TV di Wi-Fi Anda';

  @override
  String get tvFound => 'TV di Wi-Fi Anda';

  @override
  String get tvExplainer =>
      'Smart TV, Fire TV, dan layar lain yang bisa memutar dari jaringan akan muncul di sini.';

  @override
  String get tvStopTip => 'Hentikan di TV ini';

  @override
  String get tvStop => 'Hentikan';

  @override
  String tvPlayOn(String name) {
    return 'Putar di $name';
  }

  @override
  String get tvPlay => 'Putar';

  @override
  String get tvOtherDevice => 'Laptop, tablet, atau ponsel lain';

  @override
  String get tvScanOrType =>
      'Pindai kode dengan kamera perangkat lain, atau ketik link di browsernya. Keduanya harus terhubung ke Wi-Fi ini.';

  @override
  String get tvTypeExactly => 'Ketik persis, diawali http://';

  @override
  String get tvCopyLink => 'Salin link';

  @override
  String get tvLinkCopied => 'Link disalin';

  @override
  String get tvSendLink => 'Kirim link';

  @override
  String get tvSendLinkTip => 'Kirim link ke perangkat lain';

  @override
  String get addLookForVideo => 'Cari video di halaman ini';

  @override
  String get addLookForVideoTip =>
      'Tanya yt-dlp apakah halaman ini punya video yang bisa diunduh';

  @override
  String get addSubtitles => 'Subtitel';

  @override
  String get addSubtitlesOff => 'Nonaktif';

  @override
  String get addSubtitlesOffTip => 'Tanpa subtitel';

  @override
  String get addSubtitlesAutoTip =>
      'Dibuat otomatis oleh pengenalan ucapan situs';

  @override
  String get addSubtitlesFileTip => 'Dimasukkan ke file video';

  @override
  String get addFormatMp3Tip => 'Audio saja, sebagai file mp3';

  @override
  String get addFormatM4aTip =>
      'Audio saja, sebagai file m4a (kualitas tidak berkurang)';

  @override
  String get settingsJustAsk => 'Tanya saja';

  @override
  String get settingsJustAskValue =>
      'Hanya perintah bahasa Inggris yang didukung';

  @override
  String get computerNoAnswer =>
      'Komputer tidak menjawab. Apakah komputer di Wi-Fi yang sama dan Rustium Downloader terbuka?';

  @override
  String get computerForgotten =>
      'Komputer tidak lagi mengenali ponsel ini. Sambungkan lagi.';

  @override
  String get computerNeedsNewer =>
      'Perbarui Rustium Downloader di komputer untuk memakai ini.';

  @override
  String get computerNotACode => 'Ini bukan kode sambungan Rustium.';

  @override
  String get computerPhoneTooOld =>
      'Perbarui Rustium Downloader di ponsel ini untuk menyambungkannya dengan komputer ini.';

  @override
  String get computerRememberHint =>
      'Agar sambungan tetap ada setelah Rustium Downloader di komputer ditutup, centang Ingat ponsel ini di sana sebelum memindai.';

  @override
  String get streamPickTitle => 'Pilih yang akan di-streaming';

  @override
  String get streamPickNone => 'Belum ada yang dipilih';

  @override
  String streamPicked(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count file dipilih, diputar sesuai urutan ini',
    );
    return '$_temp0';
  }

  @override
  String get streamSelectedVideo => '1 video dipilih';

  @override
  String get streamSelectedSong => '1 lagu dipilih';

  @override
  String get streamSelectedFile => '1 file dipilih';

  @override
  String streamSelectedPhotos(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count foto dipilih',
    );
    return '$_temp0';
  }

  @override
  String get streamStartVideo => 'Streaming video';

  @override
  String get streamStartSong => 'Streaming lagu';

  @override
  String get streamStartFile => 'Streaming file';

  @override
  String streamStartPhotos(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Streaming $count foto',
    );
    return '$_temp0';
  }

  @override
  String streamStartAll(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Streaming $count file',
    );
    return '$_temp0';
  }

  @override
  String get streamStartTip => 'Mulai streaming';

  @override
  String get streamCancel => 'Batal';

  @override
  String get streamCancelTip => 'Keluar dari mode streaming';

  @override
  String streamShareFileFailed(String name) {
    return 'Tidak dapat streaming $name';
  }

  @override
  String streamPhotosTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count foto',
    );
    return '$_temp0';
  }

  @override
  String streamFilesTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count file',
    );
    return '$_temp0';
  }

  @override
  String get streamStart => 'Streaming';

  @override
  String get streamPickHint =>
      'Ketuk yang ingin diputar di TV atau layar lain, sesuai urutan yang Anda mau. Ketuk lagi untuk mengeluarkannya.';
}
