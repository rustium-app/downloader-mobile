// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Turkish (`tr`).
class AppLocalizationsTr extends AppLocalizations {
  AppLocalizationsTr([String locale = 'tr']) : super(locale);

  @override
  String get languageName => 'Türkçe';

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
  String get unknownSize => 'Boyut bilinmiyor';

  @override
  String durationSeconds(int s) {
    return '$s sn.';
  }

  @override
  String durationMinutes(int m) {
    return '$m dk.';
  }

  @override
  String durationMinutesSeconds(int m, int s) {
    return '$m dk. $s sn.';
  }

  @override
  String durationHours(int h) {
    return '$h sa.';
  }

  @override
  String durationHoursMinutes(int h, int m) {
    return '$h sa. $m dk.';
  }

  @override
  String get agoJustNow => 'Az önce';

  @override
  String agoMinutes(int m) {
    return '$m dk. önce';
  }

  @override
  String agoHours(int h) {
    return '$h sa. önce';
  }

  @override
  String get agoYesterday => 'Dün';

  @override
  String agoDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count gün önce',
      one: '$count gün önce',
    );
    return '$_temp0';
  }

  @override
  String get commonCancel => 'İptal';

  @override
  String get commonBack => 'Geri';

  @override
  String get commonSet => 'Ayarla';

  @override
  String get commonClear => 'Temizle';

  @override
  String get commonDone => 'Tamam';

  @override
  String get commonSettings => 'Ayarlar';

  @override
  String get commonNoLimit => 'Sınır yok';

  @override
  String get commonAuto => 'Otomatik';

  @override
  String get commonOpen => 'Aç';

  @override
  String get commonSend => 'Gönder';

  @override
  String get commonShare => 'Paylaş';

  @override
  String get commonRemove => 'Kaldır';

  @override
  String get commonPause => 'Duraklat';

  @override
  String get commonResume => 'Devam ettir';

  @override
  String get commonAdd => 'Ekle';

  @override
  String get commonPaste => 'Yapıştır';

  @override
  String get commonWifi => 'Wi-Fi';

  @override
  String get commonMobileData => 'Mobil veri';

  @override
  String get commonEthernet => 'Ethernet';

  @override
  String get commonDownload => 'İndirme';

  @override
  String get addDownloadButton => 'İndir';

  @override
  String percentValue(int n) {
    return '%$n';
  }

  @override
  String get commonUpload => 'Yükleme';

  @override
  String get commonPing => 'Ping';

  @override
  String get settingsLanguage => 'Dil';

  @override
  String get settingsLanguageSystem => 'Telefonla aynı';

  @override
  String get dashToday => 'Bugün';

  @override
  String dashIn(String time) {
    return '$time içinde';
  }

  @override
  String get dashLast7Days => 'Son 7 gün';

  @override
  String dashOnDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count günde',
      one: '$count günde',
    );
    return '$_temp0';
  }

  @override
  String get dashAverageSpeed => 'Ortalama hız';

  @override
  String get dashWhileBusy => 'Bugün, indirirken';

  @override
  String get dashPeakSpeed => 'En yüksek hız';

  @override
  String get dashFastestToday => 'Bugünün en hızlısı';

  @override
  String get dashTimeLeft => 'Kalan süre';

  @override
  String get dashNone => 'Yok';

  @override
  String get dashNothingRunning => 'Devam eden indirme yok';

  @override
  String dashRunning(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count devam ediyor',
      one: '$count devam ediyor',
    );
    return '$_temp0';
  }

  @override
  String dashWaiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count bekliyor',
      one: '$count bekliyor',
    );
    return '$_temp0';
  }

  @override
  String get dashSavedAtMost => 'En fazla tasarruf';

  @override
  String get dashBySplitting => 'Dosyaları bölerek';

  @override
  String get dashConnections => 'Bağlantılar';

  @override
  String dashEach(String speed) {
    return 'Her biri $speed';
  }

  @override
  String get dashNoneOpen => 'Açık bağlantı yok';

  @override
  String get dashTorrentPeers => 'Torrent eşleri';

  @override
  String get dashNoTorrent => 'Çalışan torrent yok';

  @override
  String dashInTorrents(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count torrentte',
      one: '$count torrentte',
    );
    return '$_temp0';
  }

  @override
  String get dashUploadedToday => 'Bugün yüklenen';

  @override
  String get dashToPeers => 'Torrent eşlerine';

  @override
  String get dashShareRatio => 'Geri verilen';

  @override
  String get dashSentPerReceived => '1 indirme başına';

  @override
  String get dashBusiestHour => 'En yoğun saat';

  @override
  String get dashIn24Hours => 'Son 24 saatte';

  @override
  String get dashAddedToday => 'Bugün eklenen';

  @override
  String dashInTheList(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Listede $count',
      one: 'Listede $count',
    );
    return '$_temp0';
  }

  @override
  String get dashOverTime => 'Zaman içinde indirilen';

  @override
  String dashLastHours(String size) {
    return 'Son 24 saatte $size';
  }

  @override
  String dashLastDays(String size) {
    return 'Son 7 günde $size';
  }

  @override
  String get dashRange24Hours => '24 saat';

  @override
  String get dashRange7Days => '7 gün';

  @override
  String get dashResults => 'Sonuçlar';

  @override
  String get dashFinished => 'Tamamlanan';

  @override
  String get dashFailedOrStuck => 'Başarısız veya takılan';

  @override
  String get dashNothingFinished => 'Henüz tamamlanan yok';

  @override
  String get dashNothingStuck => 'Takılan indirme yok';

  @override
  String get dashSomeStuck => 'Bazılarına göz atın';

  @override
  String get dashDownloadedAndLeft => 'İndirilen ve kalan';

  @override
  String get dashDownloaded => 'İndirilen';

  @override
  String get dashLeftToGo => 'Kalan';

  @override
  String get dashNothingLeft => 'İndirilecek bir şey kalmadı';

  @override
  String get dashWaitingForData => 'Veri bekleniyor';

  @override
  String dashAboutLeft(String time) {
    return 'Bu hızla yaklaşık $time';
  }

  @override
  String get dashAddedEachDay => 'Günlük eklenenler';

  @override
  String get dashNothingAdded => 'Son 7 günde bir şey eklenmedi';

  @override
  String get dashKindVideo => 'Videolar';

  @override
  String get dashKindMusic => 'Müzik';

  @override
  String get dashKindDocument => 'Belgeler';

  @override
  String get dashKindArchive => 'Arşivler';

  @override
  String get dashKindProgram => 'Programlar';

  @override
  String get dashKindImage => 'Resimler';

  @override
  String get dashKindTorrent => 'Torrentler';

  @override
  String get dashKindOther => 'Diğer';

  @override
  String get dashWhenYouDownload => 'İndirme saatleriniz';

  @override
  String get dashBrighterHours => 'Daha parlak saatlerde daha çok veri indi';

  @override
  String get dashRidgeTitle => 'Son 10 dakikada hız';

  @override
  String get dashRidgeNote => 'Yükseklik, o hızda geçen süreyi gösterir';

  @override
  String get dashRidgeEmpty => 'Bir şey indirilirken tepeler oluşur';

  @override
  String get dashWhereFrom => 'Nereden geldi';

  @override
  String get dashSitesEmpty => 'Siteler burada görünür';

  @override
  String get dashByNetwork => 'Ağa göre';

  @override
  String get dashNoNetwork => 'Ağ bulunamadı';

  @override
  String get dashBiggest => 'En büyük indirmeler';

  @override
  String get jobPageGone => 'Bu indirme artık yok';

  @override
  String get jobPageMoreTip => 'Diğer';

  @override
  String get jobPageFinished => 'Tamamlandı';

  @override
  String get jobPageStopped => 'Durdu';

  @override
  String jobPagePausedAt(String percent) {
    return 'Duraklatıldı: $percent';
  }

  @override
  String get jobPageWaitingSlot => 'Sırasını bekliyor';

  @override
  String get jobPageChecking => 'Diskteki veriler kontrol ediliyor';

  @override
  String get jobPageLookingForPeers => 'Eşler aranıyor';

  @override
  String get jobPageConnecting => 'Bağlanıyor';

  @override
  String get jobPageDownloading => 'İndiriliyor';

  @override
  String jobPageDoneOfTotal(String done, String total) {
    return '$done / $total';
  }

  @override
  String get jobPageSmallerGraph => 'Grafiği küçült';

  @override
  String get jobPageBiggerGraph => 'Grafiği büyüt';

  @override
  String get jobPageWholeDownload => 'Tüm indirme';

  @override
  String get jobPageLastMinute => 'Son bir dakika';

  @override
  String get jobPageTapForGraph => 'Grafik için dokunun';

  @override
  String get jobPageTimeLeft => 'Kalan süre';

  @override
  String get jobPageWorkingItOut => 'Hesaplanıyor';

  @override
  String get jobPageNotRunning => 'Çalışmıyor';

  @override
  String get jobPageSize => 'Boyut';

  @override
  String get jobPageConnections => 'Bağlantılar';

  @override
  String jobPageConnectionsOpen(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count açık',
      one: '$count açık',
    );
    return '$_temp0';
  }

  @override
  String get jobPageNetworks => 'Ağlar';

  @override
  String get jobPageNoneYet => 'Henüz yok';

  @override
  String get jobPageServer => 'Sunucu';

  @override
  String get jobPagePauseResume => 'Kaldığı yerden devam';

  @override
  String get jobPageSupported => 'Destekleniyor';

  @override
  String get jobPageStartsAgain => 'Baştan başlar';

  @override
  String get jobPageLimit => 'Sınır';

  @override
  String jobPageLimitDown(String speed) {
    return 'İndirme $speed';
  }

  @override
  String jobPageLimitUp(String speed) {
    return 'Yükleme $speed';
  }

  @override
  String get jobPageAdded => 'Eklendi';

  @override
  String get jobPagePlay => 'Oynat';

  @override
  String get jobPageOnTv => 'TV\'de';

  @override
  String get jobPageSendToTv => 'TV\'ye veya bilgisayara gönder';

  @override
  String get jobPageSendTip => 'Dosyayı bir uygulamaya veya kişiye gönder';

  @override
  String get jobPageTryAgain => 'Tekrar dene';

  @override
  String get jobPageForceStart => 'Zorla başlat';

  @override
  String get jobPageFindPeers => 'Eş bul';

  @override
  String get jobPageFindPeersTip => 'Eşleri yeniden ara';

  @override
  String get jobPageSpeedLimitTitle => 'Bu indirmenin hız sınırı';

  @override
  String get jobPageDownloadLimit => 'İndirme sınırı';

  @override
  String get jobPageDownloadLimitNote => 'Bu indirmenin en yüksek hızı';

  @override
  String get jobPageUploadLimit => 'Yükleme sınırı';

  @override
  String get jobPageUploadLimitNote =>
      'İndirme sürerken telefon bu torrentin parçalarını başkalarına da gönderir. Bu ayar, gönderme hızını sınırlar.';

  @override
  String get jobPageConnectionsNote =>
      'Bu indirme için geçerlidir ve ağlarınıza dağıtılır. Otomatik, Ayarlar\'daki sayıyı kullanır.';

  @override
  String get jobPageConnectionsWheel => 'Bu indirme için bağlantı sayısı';

  @override
  String get jobPagePeopleSharing => 'Eşler';

  @override
  String get jobPageConnected => 'Bağlı';

  @override
  String get jobPageHaveItAll => 'Tamamına sahip';

  @override
  String get jobPageKnown => 'Bilinen';

  @override
  String jobPageCountries(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ülke',
      one: 'Ülke',
    );
    return '$_temp0';
  }

  @override
  String get jobPageNoOneYet => 'Henüz bağlanan yok';

  @override
  String get jobPageGeoNote => 'Ülkeler DB-IP verisiyle bu telefonda bulunur';

  @override
  String jobPageTrackers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'İzleyiciler  $count',
      one: 'İzleyiciler  $count',
    );
    return '$_temp0';
  }

  @override
  String get jobMenuSpeedLimit => 'Hız sınırı';

  @override
  String get jobMenuPlayOrOpen => 'Oynat veya aç';

  @override
  String get jobMenuCopyLink => 'Linki kopyala';

  @override
  String get jobMenuLinkCopied => 'Link kopyalandı';

  @override
  String get jobMenuDetails => 'Ayrıntılar';

  @override
  String get jobMenuRemoveTitle => 'Bu indirme kaldırılsın mı?';

  @override
  String get jobMenuRemoveKeepOrDelete =>
      'Dosyayı telefonda tutun veya onu da silin.';

  @override
  String get jobMenuRemovePartDeleted =>
      'Şimdiye kadar indirilen kısım silinir.';

  @override
  String get jobMenuKeepFile => 'Dosyayı tut';

  @override
  String get jobMenuDeleteFile => 'Dosyayı sil';

  @override
  String get jobRowPaused => 'Duraklatıldı';

  @override
  String get jobRowWaiting => 'Sırada';

  @override
  String get jobRowTorrent => 'Torrent';

  @override
  String get jobRowVideoSite => 'Video sitesi';

  @override
  String get jobRowGettingDetails => 'Torrent bilgileri alınıyor';

  @override
  String jobRowPeers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count eş',
      one: '$count eş',
    );
    return '$_temp0';
  }

  @override
  String get jobPartsPhone => 'Telefon';

  @override
  String jobPartsFiles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Dosyalar  $count',
      one: 'Dosyalar  $count',
    );
    return '$_temp0';
  }

  @override
  String get historyStart => 'Başlangıç';

  @override
  String get historyFastest => 'En hızlı';

  @override
  String historyRan(String time) {
    return 'Süre: $time';
  }

  @override
  String get historyTitle => 'Hız geçmişi';

  @override
  String get historyTapOne => 'Grafik için birine dokunun';

  @override
  String historyAtBest(String speed) {
    return 'En fazla $speed';
  }

  @override
  String get flowCardReady => 'Başlamaya hazır';

  @override
  String flowCardWaiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count bekliyor',
      one: '$count bekliyor',
    );
    return '$_temp0';
  }

  @override
  String get flowCardIdle => 'Şu an indirme yok';

  @override
  String flowCardDownloading(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count indiriliyor',
      one: '$count indiriliyor',
    );
    return '$_temp0';
  }

  @override
  String flowCardTimeLeft(String time) {
    return '$time kaldı';
  }

  @override
  String flowCardUp(String speed) {
    return 'yükleme $speed';
  }

  @override
  String get flowCardSpeed => 'Hız';

  @override
  String get flowCardLeftToGet => 'Kalan';

  @override
  String flowCardNetworks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ağ',
      one: 'Ağ',
    );
    return '$_temp0';
  }

  @override
  String get downloadsFilterAll => 'Tümü';

  @override
  String get downloadsFilterActive => 'Etkin';

  @override
  String get downloadsFilterDone => 'Tamamlanan';

  @override
  String get downloadsFilterVideos => 'Videolar';

  @override
  String get downloadsFilterMusic => 'Müzik';

  @override
  String get downloadsFilterOther => 'Diğer';

  @override
  String get downloadsPasteHint => 'İndirmek için link yapıştırın';

  @override
  String get downloadsPasteLinkTip => 'Link yapıştır';

  @override
  String get downloadsAddTip => 'İndirme ekle';

  @override
  String downloadsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count indirme',
      one: '$count indirme',
    );
    return '$_temp0';
  }

  @override
  String get downloadsPauseAll => 'Tümünü duraklat';

  @override
  String get downloadsResumeAll => 'Tümünü devam ettir';

  @override
  String get downloadsEmptyTitle => 'Henüz bir şey yok';

  @override
  String get downloadsEmptyFilteredTitle => 'Bu listede bir şey yok';

  @override
  String get downloadsEmptyBody =>
      'Bir link yapıştırın veya herhangi bir uygulamadan paylaşın. Tüm seçenekler için bir indirmeye basılı tutun.';

  @override
  String get downloadsEmptyFilteredBody =>
      'Bu türdeki indirmeler burada görünür.';

  @override
  String get dashboardNothingRunning => 'Devam eden indirme yok';

  @override
  String get dashboardRunningNow => 'Şu an devam edenler';

  @override
  String get dashboardNotFinished => 'Henüz tamamlanmayanlar';

  @override
  String get dashboardAllDownloads => 'Tüm indirmeler';

  @override
  String get dashboardEmptyNoDownloads =>
      'Bir link ekleyin, herhangi bir uygulamadan paylaşın veya bir Magnet linki açın.';

  @override
  String get dashboardAllFinished => 'Tüm indirmeler tamamlandı.';

  @override
  String get dashboardAddTitle => 'İndirme ekle';

  @override
  String get dashboardAddSubtitle =>
      'Bir link, Magnet linki veya .torrent dosyası';

  @override
  String get dashboardPasteLinkTip => 'Link yapıştır';

  @override
  String get dashboardDownloadedToday => 'Bugün indirilen';

  @override
  String dashboardFilesFinished(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Dosya tamamlandı',
      one: 'Dosya tamamlandı',
    );
    return '$_temp0';
  }

  @override
  String get dashboardFastestLastMinute => 'Son bir dakikada en hızlı';

  @override
  String get shellTorrentAdded => 'Torrent eklendi';

  @override
  String get shellTabDashboard => 'Panel';

  @override
  String get shellTabDownloads => 'İndirmeler';

  @override
  String get shellTabSpeedTest => 'Hız testi';

  @override
  String get widgetsFileTag => 'DOSYA';

  @override
  String get chartNow => 'Şimdi';

  @override
  String get gaugeOneGigabit => '1G';

  @override
  String get storeUnnamedDownload => 'İndirme';

  @override
  String get nativePhoneName => 'Telefon';

  @override
  String notificationDownloadingName(String name) {
    return '$name indiriliyor';
  }

  @override
  String notificationDownloadingFiles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dosya indiriliyor',
      one: '$count dosya indiriliyor',
    );
    return '$_temp0';
  }

  @override
  String notificationWaiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count indirme sırada',
      one: '$count indirme sırada',
    );
    return '$_temp0';
  }

  @override
  String notificationPaused(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count indirme duraklatıldı',
      one: '$count indirme duraklatıldı',
    );
    return '$_temp0';
  }

  @override
  String get notificationFinished => 'İndirmeler tamamlandı';

  @override
  String get notificationTapToOpen => 'Açmak için dokunun';

  @override
  String notificationTimeLeft(String time) {
    return '$time kaldı';
  }

  @override
  String get notificationPauseAll => 'Tümünü duraklat';

  @override
  String get notificationResumeAll => 'Tümünü devam ettir';

  @override
  String get notificationChannelProgress => 'İndirmeler';

  @override
  String get notificationChannelProgressAbout => 'İndirme sırasında ilerleme';

  @override
  String get notificationChannelDone => 'Tamamlananlar';

  @override
  String get notificationChannelDoneAbout => 'İndirmeler tamamlandığında';

  @override
  String get settingsGroupDownloads => 'İndirmeler';

  @override
  String get settingsDownloadFolder => 'İndirme klasörü';

  @override
  String get settingsSpeedLimit => 'Hız sınırı';

  @override
  String settingsLimitEach(String speed) {
    return 'Her indirmede $speed';
  }

  @override
  String settingsLimitAll(String speed) {
    return 'Tüm indirmelere toplam $speed';
  }

  @override
  String get settingsConnections => 'Bağlantılar';

  @override
  String settingsConnsValue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Her ağda $count',
      one: 'Her ağda $count',
    );
    return '$_temp0';
  }

  @override
  String get settingsDownloadsAtOnce => 'Aynı anda indirme';

  @override
  String settingsAtOnceValue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Aynı anda $count',
      one: 'Aynı anda $count',
    );
    return '$_temp0';
  }

  @override
  String get settingsNetworks => 'Ağlar';

  @override
  String get settingsNetworksBoth => 'Wi-Fi ve mobil veri birlikte';

  @override
  String get settingsGroupApp => 'Uygulama';

  @override
  String get settingsNotifications => 'Bildirimler';

  @override
  String get settingsNotifyAll => 'İlerleme ve indirmeler bitince';

  @override
  String get settingsNotifyProgressOnly => 'Yalnızca ilerleme';

  @override
  String get settingsTheme => 'Tema';

  @override
  String get settingsThemeLight => 'Açık';

  @override
  String get settingsThemeBlack => 'Siyah';

  @override
  String get settingsSpeedHistory => 'Hız geçmişi';

  @override
  String get settingsSpeedHistoryValue =>
      'Her indirmenin grafiği, yalnızca bu telefonda saklanır';

  @override
  String get settingsCopiedLinks => 'Kopyalanan linkler';

  @override
  String get settingsCopiedLinksValue =>
      'Kopyaladığınız linkle Ekle ekranını açar';

  @override
  String get settingsGroupTools => 'Araçlar';

  @override
  String get settingsSpeedTest => 'Hız testi';

  @override
  String get settingsSpeedTestValue => 'Tüm ağlar birlikte veya tek tek';

  @override
  String get settingsYourComputer => 'Bilgisayarınız';

  @override
  String get settingsYourComputerValue =>
      'Bilgisayarınızdaki Rustium\'a link gönderin';

  @override
  String get settingsGroupVideoSites => 'Video siteleri';

  @override
  String get settingsAbout => 'Hakkında';

  @override
  String get settingsAboutValue => 'Sürüm, rustium.app, sırada ne var';

  @override
  String get settingsClearHistoryTitle => 'Hız geçmişi temizlensin mi?';

  @override
  String get settingsClearHistoryBody =>
      'Her indirmenin grafiği bu telefondan silinir. İndirmeleriniz kalır.';

  @override
  String get settingsThisPhone => 'Bu telefon';

  @override
  String get settingsVideoUpdating => 'Video desteği güncelleniyor';

  @override
  String get settingsVideoUpdate => 'Video desteğini güncelle';

  @override
  String get settingsVideoUpdateValue =>
      'Siteler sık değişir. Biri çalışmazsa güncelleyin.';

  @override
  String get settingsVideoUpToDate => 'Güncel';

  @override
  String settingsVideoUpdateFailed(String error) {
    return 'Güncellenemedi: $error';
  }

  @override
  String get settingsFolderSavedIn => 'Dosyaların kaydedildiği yer';

  @override
  String get settingsFolderPublicNote =>
      'Bunları Dosyalar uygulamasında, İndirilenler içindeki Rustium klasöründe bulabilirsiniz. Fotoğraf ve videolar galerinizde de görünür.';

  @override
  String get settingsFolderPrivateNote =>
      'Bu telefon onları uygulamanın kendi klasöründe tutar. Birini başka bir yere taşımak için tamamlanan indirmede Gönder\'e dokunun.';

  @override
  String get settingsNotifyProgress => 'İlerleme';

  @override
  String get settingsNotifyProgressValue =>
      'İndirme sırasında hep gösterilir, böylece uygulama kapalıyken de indirmeler sürer';

  @override
  String get settingsNotifyDone => 'İndirmeler bitince';

  @override
  String get settingsNotifyPhoneSettings => 'Telefonun bildirim ayarları';

  @override
  String get tuningLimitSubtitle =>
      'Aramalara ve telefonun geri kalanına yer bırakın';

  @override
  String get tuningNoLimitNote =>
      'İndirmeler ağlarınızın izin verdiği kadar hızlı olur';

  @override
  String get tuningEachTitle => 'Her indirme';

  @override
  String get tuningEachNote =>
      'Her indirme aynı sınırı alır. Birini kendi ekranından değiştirin.';

  @override
  String get tuningAllTitle => 'Tüm indirmeler birlikte';

  @override
  String get tuningAllNote => 'Tüm indirmelerin ortak kullandığı tek sınır';

  @override
  String get tuningLimitEach => 'Her indirme için sınır';

  @override
  String get tuningLimitAll => 'Tüm indirmeler için sınır';

  @override
  String tuningLimitUnits(String kb, String mb) {
    return '$kb veya $mb, gördüğünüz hızlarla aynı birim';
  }

  @override
  String get tuningUploadTitle => 'Torrentler için yükleme sınırı';

  @override
  String get tuningUploadNote =>
      'Bir torrent inerken telefon onun parçalarını başkalarına da gönderir. Bu ayar, gönderme hızını sınırlar.';

  @override
  String get tuningConnsSubtitle => 'Aynı anda alınan parçalar';

  @override
  String get tuningConnsBody =>
      'Bir web indirmesi parçalara bölünür ve kullandığınız her ağda birkaç bağlantıyla aynı anda alınır. Daha fazlası daha hızlı olabilir; bazı sunucular yalnızca birkaçına izin verir.';

  @override
  String get tuningConnsCardTitle => 'Her ağda';

  @override
  String tuningConnsNote(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Toplamda en fazla $count. Devam eden indirmeler bunu yeniden bağlandıklarında kullanır.',
      one:
          'Toplamda en fazla $count. Devam eden indirmeler bunu yeniden bağlandıklarında kullanır.',
    );
    return '$_temp0';
  }

  @override
  String get tuningConnsTypeTitle => 'Her ağdaki bağlantı sayısı';

  @override
  String tuningConnsStart(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Başlangıç değeri: $count.',
      one: 'Başlangıç değeri: $count.',
    );
    return '$_temp0';
  }

  @override
  String get tuningAtOnceSubtitle => 'Diğerleri sırasını bekler';

  @override
  String get tuningAtOnceBody =>
      'Bu sayıyı aşan indirmeler sırada bekler ve diğerleri bittikçe başlar. Sırayı atlamak için bir indirmeye basılı tutup Zorla başlat\'ı seçin.';

  @override
  String get tuningAtOnceCardTitle => 'Aynı anda çalışan';

  @override
  String get tuningAtOnceNote =>
      'Hemen uygulanır. Kendiniz yazmak için sayıya dokunun.';

  @override
  String get aboutVisit => 'rustium.app\'i ziyaret et';

  @override
  String get aboutVisitTip => 'rustium.app\'i tarayıcınızda açar';

  @override
  String get aboutVersion => 'Sürüm';

  @override
  String get aboutEdition => 'Sürüm türü';

  @override
  String get aboutEditionFull => 'Tam: web, torrent ve video siteleri';

  @override
  String get aboutEditionPlay => 'Google Play: web ve torrent';

  @override
  String get aboutEditionIphone =>
      'iPhone: web indirmeleri, bilgisayarınız, AirPlay';

  @override
  String get aboutOpenSource => 'Ücretsiz ve açık kaynak';

  @override
  String get aboutOpenSourceValue => 'Apache-2.0. Rust ile yapıldı.';

  @override
  String get aboutPrivate => 'Gizlilik';

  @override
  String get aboutPrivateValue =>
      'Hakkınızda hiçbir şey toplanmaz ve hiçbir yere gönderilmez.';

  @override
  String get aboutPeerCountries => 'Eş ülkeleri';

  @override
  String get aboutPeerCountriesValue =>
      'DB-IP (db-ip.com) tarafından IP to Country Lite, CC BY 4.0';

  @override
  String get aboutLicences => 'Açık kaynak lisansları';

  @override
  String get aboutComingNext => 'Sırada';

  @override
  String get aboutNextBody =>
      'Ailedeki bir sonraki uygulama. rustium.app\'ten takip edin.';

  @override
  String get networksSubtitle =>
      'Her indirme açık bıraktığınız tüm ağları kullanır';

  @override
  String get networksTotalCaption => 'Şu an tüm ağlar birlikte';

  @override
  String get networksNotConnected => 'Bağlı değil';

  @override
  String get networksStarting => 'Açılıyor';

  @override
  String get networksMobileOff => 'Kapalı, aşağıdan açın';

  @override
  String get networksEthernetHint => 'Bir USB-C Ethernet adaptörü takın';

  @override
  String get networksMobileWithWifi => 'Wi-Fi ile birlikte mobil veri';

  @override
  String get networksMobileWithWifiBody =>
      'Wi-Fi açıkken mobil veriyi de açık tutar, böylece indirmeleriniz ikisini birden kullanır. Veri paketinizden harcar.';

  @override
  String get networksNoMobileData => 'Bu telefonda mobil veri yok.';

  @override
  String get networksStopMobile => 'Mobil veriyi kullanmayı bırak';

  @override
  String get networksUseMobileToo => 'Mobil veriyi de kullan';

  @override
  String get networksFootnote =>
      'Telefon aynı anda tek bir Wi-Fi ağına bağlanır, bu yüzden iki Wi-Fi ağı bir indirmeyi bölüşemez. Wi-Fi, mobil veri ve Ethernet bölüşebilir.';

  @override
  String networksStopUsing(String network) {
    return '$network kullanmayı bırak';
  }

  @override
  String networksUse(String network) {
    return '$network kullan';
  }

  @override
  String get speedPickerTypeSpeed => 'Hız yazın';

  @override
  String get speedPickerLimitOn => 'Sınır açık';

  @override
  String get speedPickerHintOn =>
      'Tekerlekleri çevirin veya kendi değerinizi yazmak için sayıya dokunun.';

  @override
  String get speedPickerHintOff => 'Hız ayarlamak için sınırı açın.';

  @override
  String wheelNumberRange(String min, String max) {
    return '$min ile $max arasında bir sayı';
  }

  @override
  String get wheelTypeNumber => 'Sayı yazın';

  @override
  String get shareTitle => 'Hızınızı paylaşın';

  @override
  String get shareSubtitle => 'Hikayeniz veya akışınız için bir resim';

  @override
  String get shareShape => 'Biçim';

  @override
  String get shareStory => 'Hikaye';

  @override
  String get shareSquare => 'Kare';

  @override
  String get shareResults => 'Karttaki sonuçlar';

  @override
  String get shareEvery => 'Tüm sonuçlar';

  @override
  String get shareAllTogether => 'Hepsi birlikte';

  @override
  String get shareAllNetworks => 'Tüm ağlar birlikte';

  @override
  String get shareSpeedTest => 'Hız testi';

  @override
  String get shareMaking => 'Resim hazırlanıyor';

  @override
  String get shareButtonTip => 'Sosyal medyada veya sohbette paylaş';

  @override
  String shareFailed(String error) {
    return 'Resim oluşturulamadı: $error';
  }

  @override
  String get speedTestTitle => 'Hız testi';

  @override
  String get speedTestSubtitle => 'Ağlarınız gerçekte ne kadar hızlı';

  @override
  String get speedTestAllTogether => 'Hepsi birlikte';

  @override
  String get speedTestChooseHow =>
      'Nasıl test edileceğini seçin, sonra başlatın';

  @override
  String get speedTestTapStart => 'Ölçmek için Başlat\'a dokunun';

  @override
  String speedTestResult(String network) {
    return 'Sonuç: $network';
  }

  @override
  String speedTestSpeedForDownloads(String speed) {
    return 'İndirmelerde $speed';
  }

  @override
  String speedTestMobileDataUse(int megabytes) {
    String _temp0 = intl.Intl.pluralLogic(
      megabytes,
      locale: localeName,
      other: 'Mobil veri testi tarifenizden en fazla $megabytes MB kullanır.',
      one: 'Mobil veri testi tarifenizden en fazla $megabytes MB kullanır.',
    );
    return '$_temp0';
  }

  @override
  String get speedTestStop => 'Durdur';

  @override
  String get speedTestStopTip => 'Testi durdur';

  @override
  String get speedTestStart => 'Başlat';

  @override
  String get speedTestAgain => 'Tekrar test et';

  @override
  String get speedTestStartTip => 'Testi başlat';

  @override
  String get speedTestShare => 'Sonucu paylaş';

  @override
  String get speedTestShareTip => 'Resim olarak paylaş';

  @override
  String get speedTestFootnote =>
      'Cloudflare hız testi sunucularıyla ölçülür. Sonuçlar telefona, depolamasına ve günün saatine bağlıdır.';

  @override
  String get speedTestEveryNetwork => 'Tüm ağlar';

  @override
  String get speedTestEveryNetworkSub => 'Önce tek tek, sonra hepsi birlikte';

  @override
  String get speedTestOneNetwork => 'Tek ağ';

  @override
  String get speedTestOneNetworkSub => 'Birini seçin';

  @override
  String speedTestJump(int percent) {
    return 'En hızlı tek ağa göre +%$percent';
  }

  @override
  String get speedTestForDownloads => 'İndirmeler için';

  @override
  String get speedTestNoInternet => 'Bu ağda internete ulaşılamadı.';

  @override
  String addCouldNotReadVideo(String error) {
    return 'Bu video okunamadı: $error';
  }

  @override
  String get addVideoTitle => 'Video';

  @override
  String get addTitle => 'İndirme ekle';

  @override
  String get addWayLink => 'Link';

  @override
  String get addWayLinkFilesVideos => 'Dosyalar ve videolar';

  @override
  String get addWayLinkAnyFile => 'Her tür dosya';

  @override
  String get addWayMagnet => 'Magnet';

  @override
  String get addWayTorrentFile => 'Torrent dosyası';

  @override
  String get addHintTorrent => 'Bir torrent. Eşlerden indirilir.';

  @override
  String get addHintMagnet => 'magnet: ile başlayan bir link yapıştırın';

  @override
  String get addHintWebFile =>
      'Web\'deki bir dosya. Aynı anda birkaç bağlantıyla indirilir.';

  @override
  String get addReadingVideo => 'Video okunuyor';

  @override
  String get addHintVideoPage => 'Bir video sayfası. Aşağıdan kalite seçin.';

  @override
  String get addHintPageNotFile =>
      'Bu bir sayfa, dosya değil. Sayfanın kendisi kaydedilir.';

  @override
  String get addHintMovedToMagnet => 'Bu bir Magnet linki: Magnet\'e taşındı.';

  @override
  String get addHintLinks => 'Linkler https:// ile başlar';

  @override
  String get addPasteLink => 'Link yapıştır';

  @override
  String get addWorking => 'İşleniyor';

  @override
  String get addChooseTorrent => '.torrent dosyası seçin';

  @override
  String get addChooseTorrentSub =>
      'İndirilenler, Dosyalar veya dosya tutan herhangi bir uygulamadan';

  @override
  String get addOpenFromOtherApp =>
      'Bir .torrent dosyasını başka bir uygulamadan da açabilirsiniz: orada Rustium seçeneği çıkar.';

  @override
  String get addFormatBest => 'En iyi';

  @override
  String get addFormatBestSub => 'En yüksek kalite';

  @override
  String get addFormatAudio => 'Yalnızca ses';

  @override
  String get addFormatAudioSub => 'Ses var, görüntü yok';

  @override
  String computerSentTo(String name) {
    return 'Gönderildi: $name';
  }

  @override
  String get computerTitle => 'Bilgisayarınız';

  @override
  String get computerSubtitle => 'Bilgisayarınızdaki Rustium\'a link gönderin';

  @override
  String get computerForget => 'Bu bilgisayarı unut';

  @override
  String get computerNeedsUpdate =>
      'Bunun için bilgisayarınızdaki Rustium Downloader\'ın bir sonraki güncellemesi gerekir. Güncelleme çıkınca eşleme birkaç saniye sürer.';

  @override
  String get computerStep1 =>
      'Bilgisayarınızda Rustium Downloader\'ı açın, Telefonunuz\'a, ardından Telefon eşle\'ye tıklayın.';

  @override
  String get computerStep1Sub =>
      'Mac veya Windows, bu telefonla aynı Wi-Fi ağında.';

  @override
  String get computerStep2 => 'Bir kod görünür.';

  @override
  String get computerStep2Sub => 'Kod bir kez ve 10 dakika boyunca çalışır.';

  @override
  String get computerStep3 =>
      'Telefonunuzun kamerasını koda tutun ve çıkan linke dokunun.';

  @override
  String get computerStep3Sub =>
      'Rustium burada açılır ve ikisi eşlenir. Hiçbir şey internetten geçmez.';

  @override
  String get computerPastePairingLink => 'Veya eşleme linkini yapıştırın';

  @override
  String get computerPair => 'Eşle';

  @override
  String get computerConnecting => 'Bağlanıyor';

  @override
  String computerDownloadingCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count indiriliyor',
      one: '$count indiriliyor',
    );
    return '$_temp0';
  }

  @override
  String get computerSendLinkHint => 'Bilgisayara link gönderin';

  @override
  String get computerPasteLink => 'Link yapıştır';

  @override
  String get computerSending => 'Gönderiliyor';

  @override
  String get computerSendTip => 'Bilgisayara gönder';

  @override
  String get computerOnTheComputer => 'Bilgisayarda';

  @override
  String computerSizeOf(String done, String total) {
    return '$done / $total';
  }

  @override
  String computerTimeLeft(String time) {
    return '$time kaldı';
  }

  @override
  String get computerPauseTip => 'Bilgisayarda duraklat';

  @override
  String get computerResumeTip => 'Bilgisayarda devam ettir';

  @override
  String tvDidNotStart(String error) {
    return 'TV oynatamadı: $error';
  }

  @override
  String get tvTitle => 'Ekrana gönder';

  @override
  String get tvLooking => 'Wi-Fi ağınızda TV aranıyor';

  @override
  String get tvFound => 'Wi-Fi ağınızdaki TV\'ler';

  @override
  String get tvExplainer =>
      'Smart TV\'ler, Fire TV ve ağdan oynatan diğer ekranlar burada görünür.';

  @override
  String get tvStopTip => 'Bu TV\'de durdur';

  @override
  String get tvStop => 'Durdur';

  @override
  String tvPlayOn(String name) {
    return '$name üzerinde oynat';
  }

  @override
  String get tvPlay => 'Oynat';

  @override
  String get tvOtherDevice => 'Dizüstü, tablet veya başka bir telefon';

  @override
  String get tvScanOrType =>
      'Kodu diğer cihazın kamerasıyla tarayın veya linki tarayıcısına yazın. İkisi de bu Wi-Fi ağında olmalı.';

  @override
  String get tvTypeExactly => 'http:// ile başlayarak tam olarak yazın';

  @override
  String get tvCopyLink => 'Linki kopyala';

  @override
  String get tvLinkCopied => 'Link kopyalandı';

  @override
  String get tvSendLink => 'Linki gönder';

  @override
  String get tvSendLinkTip => 'Linki başka bir cihaza gönder';

  @override
  String get addLookForVideo => 'Bu sayfada video ara';

  @override
  String get addLookForVideoTip =>
      'yt-dlp\'ye bu sayfada indirebileceği bir video olup olmadığını sor';

  @override
  String get addSubtitles => 'Altyazılar';

  @override
  String get addSubtitlesOff => 'Kapalı';

  @override
  String get addSubtitlesOffTip => 'Altyazı yok';

  @override
  String get addSubtitlesAutoTip =>
      'Sitenin konuşma tanıma özelliğiyle oluşturuldu';

  @override
  String get addSubtitlesFileTip => 'Video dosyasına eklenir';

  @override
  String get addFormatMp3Tip => 'Yalnızca ses, mp3 dosyası olarak';

  @override
  String get addFormatM4aTip =>
      'Yalnızca ses, m4a dosyası olarak (kalite kaybı yok)';

  @override
  String get settingsJustAsk => 'Sor yeter';

  @override
  String get settingsJustAskValue => 'Yalnızca İngilizce komutlar desteklenir';

  @override
  String get computerNoAnswer =>
      'Bilgisayar yanıt vermedi. Aynı Wi-Fi ağında ve Rustium Downloader açık mı?';

  @override
  String get computerForgotten =>
      'Bilgisayar artık bu telefonu tanımıyor. Yeniden eşleyin.';

  @override
  String get computerNeedsNewer =>
      'Bunu kullanmak için bilgisayardaki Rustium Downloader\'ı güncelleyin.';

  @override
  String get computerNotACode => 'Bu bir Rustium eşleme kodu değil.';

  @override
  String get computerPhoneTooOld =>
      'Bu bilgisayarla eşlemek için bu telefondaki Rustium Downloader\'ı güncelleyin.';

  @override
  String get computerRememberHint =>
      'Bilgisayarda Rustium Downloader kapandıktan sonra da eşleme kalsın diye, taramadan önce orada Bu telefonu hatırla kutusunu işaretleyin.';

  @override
  String get streamPickTitle => 'Ne yayınlanacağını seçin';

  @override
  String get streamPickNone => 'Henüz bir şey seçilmedi';

  @override
  String streamPicked(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dosya seçildi, bu sırayla oynatılır',
      one: '$count dosya seçildi, bu sırayla oynatılır',
    );
    return '$_temp0';
  }

  @override
  String get streamSelectedVideo => '1 video seçildi';

  @override
  String get streamSelectedSong => '1 şarkı seçildi';

  @override
  String get streamSelectedFile => '1 dosya seçildi';

  @override
  String streamSelectedPhotos(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fotoğraf seçildi',
      one: '$count fotoğraf seçildi',
    );
    return '$_temp0';
  }

  @override
  String get streamStartVideo => 'Videoyu yayınla';

  @override
  String get streamStartSong => 'Şarkıyı yayınla';

  @override
  String get streamStartFile => 'Dosyayı yayınla';

  @override
  String streamStartPhotos(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fotoğrafı yayınla',
      one: '$count fotoğrafı yayınla',
    );
    return '$_temp0';
  }

  @override
  String streamStartAll(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dosyayı yayınla',
      one: '$count dosyayı yayınla',
    );
    return '$_temp0';
  }

  @override
  String get streamStartTip => 'Yayını başlat';

  @override
  String get streamCancel => 'İptal';

  @override
  String get streamCancelTip => 'Yayın modundan çık';

  @override
  String streamShareFileFailed(String name) {
    return '$name yayınlanamadı';
  }

  @override
  String streamPhotosTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fotoğraf',
      one: '$count fotoğraf',
    );
    return '$_temp0';
  }

  @override
  String streamFilesTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dosya',
      one: '$count dosya',
    );
    return '$_temp0';
  }

  @override
  String get streamStart => 'Yayınla';

  @override
  String get streamPickHint =>
      'Bir TV\'de ya da başka bir ekranda oynatmak istediklerinize, istediğiniz sırayla dokunun. Çıkarmak için yeniden dokunun.';
}
