// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class AppLocalizationsRu extends AppLocalizations {
  AppLocalizationsRu([String locale = 'ru']) : super(locale);

  @override
  String get languageName => 'Русский';

  @override
  String get decimalPoint => ',';

  @override
  String get unitB => 'Б';

  @override
  String get unitKB => 'КБ';

  @override
  String get unitMB => 'МБ';

  @override
  String get unitGB => 'ГБ';

  @override
  String get unitTB => 'ТБ';

  @override
  String perSecond(String unit) {
    return '$unit/с';
  }

  @override
  String get unitMbps => 'Мбит/с';

  @override
  String get unitMs => 'мс';

  @override
  String get unknownSize => 'Размер неизвестен';

  @override
  String durationSeconds(int s) {
    return '$s с';
  }

  @override
  String durationMinutes(int m) {
    return '$m мин';
  }

  @override
  String durationMinutesSeconds(int m, int s) {
    return '$m мин $s с';
  }

  @override
  String durationHours(int h) {
    return '$h ч';
  }

  @override
  String durationHoursMinutes(int h, int m) {
    return '$h ч $m мин';
  }

  @override
  String get agoJustNow => 'Только что';

  @override
  String agoMinutes(int m) {
    return '$m мин назад';
  }

  @override
  String agoHours(int h) {
    return '$h ч назад';
  }

  @override
  String get agoYesterday => 'Вчера';

  @override
  String agoDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count дня назад',
      many: '$count дней назад',
      few: '$count дня назад',
      one: '$count день назад',
    );
    return '$_temp0';
  }

  @override
  String get commonCancel => 'Отмена';

  @override
  String get commonBack => 'Назад';

  @override
  String get commonSet => 'ОК';

  @override
  String get commonClear => 'Очистить';

  @override
  String get commonDone => 'Готово';

  @override
  String get commonSettings => 'Настройки';

  @override
  String get commonNoLimit => 'Без ограничений';

  @override
  String get commonAuto => 'Авто';

  @override
  String get commonOpen => 'Открыть';

  @override
  String get commonSend => 'Отправить';

  @override
  String get commonShare => 'Поделиться';

  @override
  String get commonRemove => 'Убрать';

  @override
  String get commonPause => 'Пауза';

  @override
  String get commonResume => 'Продолжить';

  @override
  String get commonAdd => 'Добавить';

  @override
  String get commonPaste => 'Вставить';

  @override
  String get commonWifi => 'Wi-Fi';

  @override
  String get commonMobileData => 'Мобильный интернет';

  @override
  String get commonEthernet => 'Ethernet';

  @override
  String get commonDownload => 'Загрузка';

  @override
  String get addDownloadButton => 'Скачать';

  @override
  String percentValue(int n) {
    return '$n%';
  }

  @override
  String get commonUpload => 'Отдача';

  @override
  String get commonPing => 'Пинг';

  @override
  String get settingsLanguage => 'Язык';

  @override
  String get settingsLanguageSystem => 'Как на телефоне';

  @override
  String get dashToday => 'Сегодня';

  @override
  String dashIn(String time) {
    return 'За $time';
  }

  @override
  String get dashLast7Days => 'Последние 7 дней';

  @override
  String dashOnDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Активных дней: $count',
      many: 'Активных дней: $count',
      few: 'Активных дней: $count',
      one: 'Активных дней: $count',
    );
    return '$_temp0';
  }

  @override
  String get dashAverageSpeed => 'Средняя скорость';

  @override
  String get dashWhileBusy => 'Сегодня, во время загрузки';

  @override
  String get dashPeakSpeed => 'Пиковая скорость';

  @override
  String get dashFastestToday => 'Максимум за сегодня';

  @override
  String get dashTimeLeft => 'Осталось';

  @override
  String get dashNone => 'Нет';

  @override
  String get dashNothingRunning => 'Ничего не загружается';

  @override
  String dashRunning(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count в работе',
      many: '$count в работе',
      few: '$count в работе',
      one: '$count в работе',
    );
    return '$_temp0';
  }

  @override
  String dashWaiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count в очереди',
      many: '$count в очереди',
      few: '$count в очереди',
      one: '$count в очереди',
    );
    return '$_temp0';
  }

  @override
  String get dashSavedAtMost => 'Экономия до';

  @override
  String get dashBySplitting => 'За счёт деления файлов';

  @override
  String get dashConnections => 'Соединения';

  @override
  String dashEach(String speed) {
    return 'По $speed на каждое';
  }

  @override
  String get dashNoneOpen => 'Нет открытых';

  @override
  String get dashTorrentPeers => 'Пиры торрентов';

  @override
  String get dashNoTorrent => 'Нет активных торрентов';

  @override
  String dashInTorrents(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'В $count торрентах',
      many: 'В $count торрентах',
      few: 'В $count торрентах',
      one: 'В $count торренте',
    );
    return '$_temp0';
  }

  @override
  String get dashUploadedToday => 'Отдано сегодня';

  @override
  String get dashToPeers => 'Пирам торрентов';

  @override
  String get dashShareRatio => 'Отдано';

  @override
  String get dashSentPerReceived => 'На 1 скачанное';

  @override
  String get dashBusiestHour => 'Самый активный час';

  @override
  String get dashIn24Hours => 'За 24 часа';

  @override
  String get dashAddedToday => 'Добавлено сегодня';

  @override
  String dashInTheList(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count в списке',
      many: '$count в списке',
      few: '$count в списке',
      one: '$count в списке',
    );
    return '$_temp0';
  }

  @override
  String get dashOverTime => 'Динамика загрузок';

  @override
  String dashLastHours(String size) {
    return '$size за последние 24 часа';
  }

  @override
  String dashLastDays(String size) {
    return '$size за последние 7 дней';
  }

  @override
  String get dashRange24Hours => '24 часа';

  @override
  String get dashRange7Days => '7 дней';

  @override
  String get dashResults => 'Итоги';

  @override
  String get dashFinished => 'Завершено';

  @override
  String get dashFailedOrStuck => 'С ошибкой или зависли';

  @override
  String get dashNothingFinished => 'Пока ничего не завершено';

  @override
  String get dashNothingStuck => 'Ничего не зависло';

  @override
  String get dashSomeStuck => 'Некоторые требуют внимания';

  @override
  String get dashDownloadedAndLeft => 'Загружено и осталось';

  @override
  String get dashDownloaded => 'Загружено';

  @override
  String get dashLeftToGo => 'Осталось';

  @override
  String get dashNothingLeft => 'Загружать больше нечего';

  @override
  String get dashWaitingForData => 'Ожидание данных';

  @override
  String dashAboutLeft(String time) {
    return 'Около $time при такой скорости';
  }

  @override
  String get dashAddedEachDay => 'Добавлено по дням';

  @override
  String get dashNothingAdded => 'За последние 7 дней ничего не добавлено';

  @override
  String get dashKindVideo => 'Видео';

  @override
  String get dashKindMusic => 'Музыка';

  @override
  String get dashKindDocument => 'Документы';

  @override
  String get dashKindArchive => 'Архивы';

  @override
  String get dashKindProgram => 'Программы';

  @override
  String get dashKindImage => 'Изображения';

  @override
  String get dashKindTorrent => 'Торренты';

  @override
  String get dashKindOther => 'Другое';

  @override
  String get dashWhenYouDownload => 'Когда вы скачиваете';

  @override
  String get dashBrighterHours => 'Чем ярче час, тем больше данных';

  @override
  String get dashRidgeTitle => 'Скорость за последние 10 минут';

  @override
  String get dashRidgeNote => 'Чем выше, тем дольше держалась эта скорость';

  @override
  String get dashRidgeEmpty => 'Гребни появляются во время загрузки';

  @override
  String get dashWhereFrom => 'Откуда скачано';

  @override
  String get dashSitesEmpty => 'Здесь появятся сайты';

  @override
  String get dashByNetwork => 'По сетям';

  @override
  String get dashNoNetwork => 'Сети не найдены';

  @override
  String get dashBiggest => 'Самые большие загрузки';

  @override
  String get jobPageGone => 'Этой загрузки больше нет';

  @override
  String get jobPageMoreTip => 'Ещё';

  @override
  String get jobPageFinished => 'Завершено';

  @override
  String get jobPageStopped => 'Остановлено';

  @override
  String jobPagePausedAt(String percent) {
    return 'Приостановлено на $percent';
  }

  @override
  String get jobPageWaitingSlot => 'Ждёт своей очереди';

  @override
  String get jobPageChecking => 'Проверка сохранённых данных';

  @override
  String get jobPageLookingForPeers => 'Поиск пиров';

  @override
  String get jobPageConnecting => 'Подключение';

  @override
  String get jobPageDownloading => 'Скачивание';

  @override
  String jobPageDoneOfTotal(String done, String total) {
    return '$done из $total';
  }

  @override
  String get jobPageSmallerGraph => 'Уменьшить график';

  @override
  String get jobPageBiggerGraph => 'Увеличить график';

  @override
  String get jobPageWholeDownload => 'Вся загрузка';

  @override
  String get jobPageLastMinute => 'Последняя минута';

  @override
  String get jobPageTapForGraph => 'Нажмите для графика';

  @override
  String get jobPageTimeLeft => 'Осталось';

  @override
  String get jobPageWorkingItOut => 'Расчёт';

  @override
  String get jobPageNotRunning => 'Не запущено';

  @override
  String get jobPageSize => 'Размер';

  @override
  String get jobPageConnections => 'Соединения';

  @override
  String jobPageConnectionsOpen(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count открытого',
      many: '$count открытых',
      few: '$count открытых',
      one: '$count открытое',
    );
    return '$_temp0';
  }

  @override
  String get jobPageNetworks => 'Сети';

  @override
  String get jobPageNoneYet => 'Пока нет';

  @override
  String get jobPageServer => 'Сервер';

  @override
  String get jobPagePauseResume => 'Докачка';

  @override
  String get jobPageSupported => 'Поддерживается';

  @override
  String get jobPageStartsAgain => 'Начнётся заново';

  @override
  String get jobPageLimit => 'Ограничение';

  @override
  String jobPageLimitDown(String speed) {
    return 'Загрузка $speed';
  }

  @override
  String jobPageLimitUp(String speed) {
    return 'Отдача $speed';
  }

  @override
  String get jobPageAdded => 'Добавлено';

  @override
  String get jobPagePlay => 'Воспроизвести';

  @override
  String get jobPageOnTv => 'На телевизор';

  @override
  String get jobPageSendToTv => 'Отправить на телевизор или компьютер';

  @override
  String get jobPageSendTip => 'Отправить файл в приложение или человеку';

  @override
  String get jobPageTryAgain => 'Повторить';

  @override
  String get jobPageForceStart => 'Запустить вне очереди';

  @override
  String get jobPageFindPeers => 'Найти пиров';

  @override
  String get jobPageFindPeersTip => 'Снова искать пиров';

  @override
  String get jobPageSpeedLimitTitle => 'Ограничение скорости для этой загрузки';

  @override
  String get jobPageDownloadLimit => 'Ограничение загрузки';

  @override
  String get jobPageDownloadLimitNote => 'Наибольшая скорость этой загрузки';

  @override
  String get jobPageUploadLimit => 'Ограничение отдачи';

  @override
  String get jobPageUploadLimitNote =>
      'Во время загрузки телефон также отдаёт части этого торрента другим людям. Здесь можно ограничить скорость отдачи.';

  @override
  String get jobPageConnectionsNote =>
      'Для этой загрузки, на все ваши сети вместе. Вариант «Авто» берёт число из настроек.';

  @override
  String get jobPageConnectionsWheel => 'Соединения для этой загрузки';

  @override
  String get jobPagePeopleSharing => 'Участники раздачи';

  @override
  String get jobPageConnected => 'Подключено';

  @override
  String get jobPageHaveItAll => 'С полным файлом';

  @override
  String get jobPageKnown => 'Известно';

  @override
  String jobPageCountries(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Страны',
      many: 'Стран',
      few: 'Страны',
      one: 'Страна',
    );
    return '$_temp0';
  }

  @override
  String get jobPageNoOneYet => 'Пока никто не подключён';

  @override
  String get jobPageGeoNote =>
      'Страны по данным DB-IP, определяются на этом телефоне';

  @override
  String jobPageTrackers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Трекеры  $count',
      many: 'Трекеры  $count',
      few: 'Трекеры  $count',
      one: 'Трекеры  $count',
    );
    return '$_temp0';
  }

  @override
  String get jobMenuSpeedLimit => 'Ограничение скорости';

  @override
  String get jobMenuPlayOrOpen => 'Воспроизвести или открыть';

  @override
  String get jobMenuCopyLink => 'Копировать ссылку';

  @override
  String get jobMenuLinkCopied => 'Ссылка скопирована';

  @override
  String get jobMenuDetails => 'Подробнее';

  @override
  String get jobMenuRemoveTitle => 'Убрать эту загрузку?';

  @override
  String get jobMenuRemoveKeepOrDelete =>
      'Оставьте файл на телефоне или удалите и его.';

  @override
  String get jobMenuRemovePartDeleted => 'Уже загруженная часть будет удалена.';

  @override
  String get jobMenuKeepFile => 'Оставить файл';

  @override
  String get jobMenuDeleteFile => 'Удалить файл';

  @override
  String get jobRowPaused => 'Приостановлено';

  @override
  String get jobRowWaiting => 'В очереди';

  @override
  String get jobRowTorrent => 'Торрент';

  @override
  String get jobRowVideoSite => 'Видеосайт';

  @override
  String get jobRowGettingDetails => 'Получение данных торрента';

  @override
  String jobRowPeers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count пира',
      many: '$count пиров',
      few: '$count пира',
      one: '$count пир',
    );
    return '$_temp0';
  }

  @override
  String get jobPartsPhone => 'Телефон';

  @override
  String jobPartsFiles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Файлы  $count',
      many: 'Файлы  $count',
      few: 'Файлы  $count',
      one: 'Файлы  $count',
    );
    return '$_temp0';
  }

  @override
  String get historyStart => 'Начало';

  @override
  String get historyFastest => 'Максимум';

  @override
  String historyRan(String time) {
    return 'Длилась $time';
  }

  @override
  String get historyTitle => 'История скорости';

  @override
  String get historyTapOne => 'Нажмите, чтобы увидеть график';

  @override
  String historyAtBest(String speed) {
    return 'До $speed';
  }

  @override
  String get flowCardReady => 'Готово к работе';

  @override
  String flowCardWaiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count в очереди',
      many: '$count в очереди',
      few: '$count в очереди',
      one: '$count в очереди',
    );
    return '$_temp0';
  }

  @override
  String get flowCardIdle => 'Ничего не загружается';

  @override
  String flowCardDownloading(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count скачивается',
      many: '$count скачиваются',
      few: '$count скачиваются',
      one: '$count скачивается',
    );
    return '$_temp0';
  }

  @override
  String flowCardTimeLeft(String time) {
    return 'осталось $time';
  }

  @override
  String flowCardUp(String speed) {
    return 'отдача $speed';
  }

  @override
  String get flowCardSpeed => 'Скорость';

  @override
  String get flowCardLeftToGet => 'Осталось';

  @override
  String flowCardNetworks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Сети',
      many: 'Сетей',
      few: 'Сети',
      one: 'Сеть',
    );
    return '$_temp0';
  }

  @override
  String get downloadsFilterAll => 'Все';

  @override
  String get downloadsFilterActive => 'Активные';

  @override
  String get downloadsFilterDone => 'Готово';

  @override
  String get downloadsFilterVideos => 'Видео';

  @override
  String get downloadsFilterMusic => 'Музыка';

  @override
  String get downloadsFilterOther => 'Другое';

  @override
  String get downloadsPasteHint => 'Вставьте ссылку для загрузки';

  @override
  String get downloadsPasteLinkTip => 'Вставить ссылку';

  @override
  String get downloadsAddTip => 'Добавить загрузку';

  @override
  String downloadsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count загрузки',
      many: '$count загрузок',
      few: '$count загрузки',
      one: '$count загрузка',
    );
    return '$_temp0';
  }

  @override
  String get downloadsPauseAll => 'Приостановить все';

  @override
  String get downloadsResumeAll => 'Продолжить все';

  @override
  String get downloadsEmptyTitle => 'Здесь пока пусто';

  @override
  String get downloadsEmptyFilteredTitle => 'В этом списке пусто';

  @override
  String get downloadsEmptyBody =>
      'Вставьте ссылку или поделитесь ею из любого приложения. Удерживайте загрузку, чтобы увидеть все действия.';

  @override
  String get downloadsEmptyFilteredBody =>
      'Здесь появятся загрузки этого типа.';

  @override
  String get dashboardNothingRunning => 'Ничего не загружается';

  @override
  String get dashboardRunningNow => 'Сейчас загружаются';

  @override
  String get dashboardNotFinished => 'Ещё не завершены';

  @override
  String get dashboardAllDownloads => 'Все загрузки';

  @override
  String get dashboardEmptyNoDownloads =>
      'Добавьте ссылку, поделитесь ею из любого приложения или откройте Magnet-ссылку.';

  @override
  String get dashboardAllFinished => 'Все загрузки завершены.';

  @override
  String get dashboardAddTitle => 'Добавить загрузку';

  @override
  String get dashboardAddSubtitle => 'Ссылка, Magnet-ссылка или файл .torrent';

  @override
  String get dashboardPasteLinkTip => 'Вставить ссылку';

  @override
  String get dashboardDownloadedToday => 'Загружено сегодня';

  @override
  String dashboardFilesFinished(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Файла готово',
      many: 'Файлов готово',
      few: 'Файла готово',
      one: 'Файл готов',
    );
    return '$_temp0';
  }

  @override
  String get dashboardFastestLastMinute => 'Максимум за минуту';

  @override
  String get shellTorrentAdded => 'Торрент добавлен';

  @override
  String get shellTabDashboard => 'Обзор';

  @override
  String get shellTabDownloads => 'Загрузки';

  @override
  String get shellTabSpeedTest => 'Тест скорости';

  @override
  String get widgetsFileTag => 'ФАЙЛ';

  @override
  String get chartNow => 'Сейчас';

  @override
  String get gaugeOneGigabit => '1G';

  @override
  String get storeUnnamedDownload => 'Загрузка';

  @override
  String get nativePhoneName => 'Телефон';

  @override
  String notificationDownloadingName(String name) {
    return 'Скачивается $name';
  }

  @override
  String notificationDownloadingFiles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Скачивается $count файла',
      many: 'Скачивается $count файлов',
      few: 'Скачиваются $count файла',
      one: 'Скачивается $count файл',
    );
    return '$_temp0';
  }

  @override
  String notificationWaiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count загрузки в очереди',
      many: '$count загрузок в очереди',
      few: '$count загрузки в очереди',
      one: '$count загрузка в очереди',
    );
    return '$_temp0';
  }

  @override
  String notificationPaused(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count загрузки приостановлено',
      many: '$count загрузок приостановлено',
      few: '$count загрузки приостановлены',
      one: '$count загрузка приостановлена',
    );
    return '$_temp0';
  }

  @override
  String get notificationFinished => 'Загрузки завершены';

  @override
  String get notificationTapToOpen => 'Нажмите, чтобы открыть';

  @override
  String notificationTimeLeft(String time) {
    return 'Осталось $time';
  }

  @override
  String get notificationPauseAll => 'Приостановить все';

  @override
  String get notificationResumeAll => 'Продолжить все';

  @override
  String get notificationChannelProgress => 'Загрузки';

  @override
  String get notificationChannelProgressAbout => 'Ход загрузки файлов';

  @override
  String get notificationChannelDone => 'Завершённые';

  @override
  String get notificationChannelDoneAbout => 'Когда загрузки завершаются';

  @override
  String get settingsGroupDownloads => 'Загрузки';

  @override
  String get settingsDownloadFolder => 'Папка загрузок';

  @override
  String get settingsSpeedLimit => 'Ограничение скорости';

  @override
  String settingsLimitEach(String speed) {
    return '$speed на каждую загрузку';
  }

  @override
  String settingsLimitAll(String speed) {
    return '$speed на все загрузки';
  }

  @override
  String get settingsConnections => 'Соединения';

  @override
  String settingsConnsValue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count в каждой сети',
      many: '$count в каждой сети',
      few: '$count в каждой сети',
      one: '$count в каждой сети',
    );
    return '$_temp0';
  }

  @override
  String get settingsDownloadsAtOnce => 'Загрузок одновременно';

  @override
  String settingsAtOnceValue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'По $count за раз',
      many: 'По $count за раз',
      few: 'По $count за раз',
      one: 'По $count за раз',
    );
    return '$_temp0';
  }

  @override
  String get settingsNetworks => 'Сети';

  @override
  String get settingsNetworksBoth => 'Wi-Fi и мобильный интернет вместе';

  @override
  String get settingsGroupApp => 'Приложение';

  @override
  String get settingsNotifications => 'Уведомления';

  @override
  String get settingsNotifyAll => 'Ход загрузки и завершение';

  @override
  String get settingsNotifyProgressOnly => 'Только ход загрузки';

  @override
  String get settingsTheme => 'Тема';

  @override
  String get settingsThemeLight => 'Светлая';

  @override
  String get settingsThemeBlack => 'Чёрная';

  @override
  String get settingsSpeedHistory => 'История скорости';

  @override
  String get settingsSpeedHistoryValue =>
      'График каждой загрузки, хранится только на этом телефоне';

  @override
  String get settingsCopiedLinks => 'Скопированные ссылки';

  @override
  String get settingsCopiedLinksValue =>
      'Открывать «Добавить» со скопированной ссылкой';

  @override
  String get settingsGroupTools => 'Инструменты';

  @override
  String get settingsSpeedTest => 'Тест скорости';

  @override
  String get settingsSpeedTestValue => 'Все сети вместе или по одной';

  @override
  String get settingsYourComputer => 'Ваш компьютер';

  @override
  String get settingsYourComputerValue =>
      'Отправляйте ссылки в Rustium на компьютере';

  @override
  String get settingsGroupVideoSites => 'Видеосайты';

  @override
  String get settingsAbout => 'О приложении';

  @override
  String get settingsAboutValue => 'Версия, rustium.app, что дальше';

  @override
  String get settingsClearHistoryTitle => 'Очистить историю скорости?';

  @override
  String get settingsClearHistoryBody =>
      'Графики всех загрузок будут удалены с этого телефона. Сами загрузки останутся.';

  @override
  String get settingsThisPhone => 'Этот телефон';

  @override
  String get settingsVideoUpdating => 'Обновление поддержки видео';

  @override
  String get settingsVideoUpdate => 'Обновить поддержку видео';

  @override
  String get settingsVideoUpdateValue =>
      'Сайты часто меняются. Обновите, если какой-то перестал работать.';

  @override
  String get settingsVideoUpToDate => 'Последняя версия';

  @override
  String settingsVideoUpdateFailed(String error) {
    return 'Не удалось обновить: $error';
  }

  @override
  String get settingsFolderSavedIn => 'Файлы сохраняются в';

  @override
  String get settingsFolderPublicNote =>
      'Их можно найти в приложении «Файлы»: папка «Загрузки», затем «Rustium». Фото и видео также видны в галерее.';

  @override
  String get settingsFolderPrivateNote =>
      'Телефон хранит их в собственной папке приложения. Чтобы переместить файл, нажмите «Отправить» на завершённой загрузке.';

  @override
  String get settingsNotifyProgress => 'Ход загрузки';

  @override
  String get settingsNotifyProgressValue =>
      'Показывается всегда во время загрузки, чтобы телефон не прерывал её при закрытом приложении';

  @override
  String get settingsNotifyDone => 'Когда загрузки завершены';

  @override
  String get settingsNotifyPhoneSettings => 'Настройки уведомлений телефона';

  @override
  String get tuningLimitSubtitle => 'Оставьте запас для звонков и остального';

  @override
  String get tuningNoLimitNote =>
      'Загрузки идут так быстро, как позволяют ваши сети';

  @override
  String get tuningEachTitle => 'Каждая загрузка';

  @override
  String get tuningEachNote =>
      'У каждой загрузки одинаковое ограничение. Его можно изменить на экране загрузки.';

  @override
  String get tuningAllTitle => 'Все загрузки вместе';

  @override
  String get tuningAllNote => 'Одно общее ограничение на все загрузки';

  @override
  String get tuningLimitEach => 'Ограничение для каждой загрузки';

  @override
  String get tuningLimitAll => 'Ограничение для всех загрузок';

  @override
  String tuningLimitUnits(String kb, String mb) {
    return '$kb или $mb, те же единицы, что и у скорости в приложении';
  }

  @override
  String get tuningUploadTitle => 'Ограничение отдачи для торрентов';

  @override
  String get tuningUploadNote =>
      'Пока торрент загружается, телефон также отдаёт его части другим людям. Здесь можно ограничить скорость отдачи.';

  @override
  String get tuningConnsSubtitle => 'Сколько частей загружать сразу';

  @override
  String get tuningConnsBody =>
      'Файл из интернета делится на части, которые загружаются сразу по нескольким соединениям во всех ваших сетях. Чем больше, тем может быть быстрее; некоторые серверы разрешают лишь несколько.';

  @override
  String get tuningConnsCardTitle => 'В каждой сети';

  @override
  String tuningConnsNote(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Всего не больше $count. Активные загрузки применят это при следующем переподключении.',
      many:
          'Всего не больше $count. Активные загрузки применят это при следующем переподключении.',
      few:
          'Всего не больше $count. Активные загрузки применят это при следующем переподключении.',
      one:
          'Всего не больше $count. Активные загрузки применят это при следующем переподключении.',
    );
    return '$_temp0';
  }

  @override
  String get tuningConnsTypeTitle => 'Соединения в каждой сети';

  @override
  String tuningConnsStart(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Начальное значение: $count.',
      many: 'Начальное значение: $count.',
      few: 'Начальное значение: $count.',
      one: 'Начальное значение: $count.',
    );
    return '$_temp0';
  }

  @override
  String get tuningAtOnceSubtitle => 'Остальные ждут своей очереди';

  @override
  String get tuningAtOnceBody =>
      'Загрузки сверх этого числа ждут в очереди и начинаются, когда другие завершатся. Чтобы пропустить очередь, удерживайте загрузку и выберите «Запустить вне очереди».';

  @override
  String get tuningAtOnceCardTitle => 'Одновременно';

  @override
  String get tuningAtOnceNote =>
      'Применяется сразу. Нажмите на число, чтобы ввести своё.';

  @override
  String get aboutVisit => 'Перейти на rustium.app';

  @override
  String get aboutVisitTip => 'Открывает rustium.app в браузере';

  @override
  String get aboutVersion => 'Версия';

  @override
  String get aboutEdition => 'Выпуск';

  @override
  String get aboutEditionFull => 'Полный: веб, торренты и видеосайты';

  @override
  String get aboutEditionPlay => 'Google Play: веб и торренты';

  @override
  String get aboutEditionIphone =>
      'iPhone: веб-загрузки, ваш компьютер, AirPlay';

  @override
  String get aboutOpenSource => 'Бесплатно, с открытым кодом';

  @override
  String get aboutOpenSourceValue => 'Apache-2.0. Написано на Rust.';

  @override
  String get aboutPrivate => 'Конфиденциальность';

  @override
  String get aboutPrivateValue =>
      'О вас ничего не собирается и никуда не отправляется.';

  @override
  String get aboutPeerCountries => 'Страны пиров';

  @override
  String get aboutPeerCountriesValue =>
      'IP to Country Lite от DB-IP (db-ip.com), CC BY 4.0';

  @override
  String get aboutLicences => 'Лицензии открытого ПО';

  @override
  String get aboutComingNext => 'Скоро';

  @override
  String get aboutNextBody =>
      'Следующее приложение в семействе. Следите за новостями на rustium.app.';

  @override
  String get networksSubtitle =>
      'Каждая загрузка использует все включённые сети';

  @override
  String get networksTotalCaption => 'Все сети вместе сейчас';

  @override
  String get networksNotConnected => 'Не подключено';

  @override
  String get networksStarting => 'Включение';

  @override
  String get networksMobileOff => 'Выключен, включите ниже';

  @override
  String get networksEthernetHint => 'Подключите адаптер USB-C Ethernet';

  @override
  String get networksMobileWithWifi => 'Мобильный интернет вместе с Wi-Fi';

  @override
  String get networksMobileWithWifiBody =>
      'Мобильный интернет остаётся включённым вместе с Wi-Fi, и загрузки идут через оба. Расходует трафик.';

  @override
  String get networksNoMobileData =>
      'На этом телефоне нет мобильного интернета.';

  @override
  String get networksStopMobile => 'Не использовать мобильный интернет';

  @override
  String get networksUseMobileToo => 'Использовать и мобильный интернет';

  @override
  String get networksFootnote =>
      'Телефон подключается только к одной сети Wi-Fi, поэтому две сети Wi-Fi не могут вместе вести одну загрузку. Wi-Fi, мобильный интернет и Ethernet могут.';

  @override
  String networksStopUsing(String network) {
    return 'Не использовать $network';
  }

  @override
  String networksUse(String network) {
    return 'Использовать $network';
  }

  @override
  String get speedPickerTypeSpeed => 'Введите скорость';

  @override
  String get speedPickerLimitOn => 'Ограничение вкл.';

  @override
  String get speedPickerHintOn =>
      'Крутите колёса или нажмите на число, чтобы ввести своё.';

  @override
  String get speedPickerHintOff =>
      'Включите ограничение, чтобы задать скорость.';

  @override
  String wheelNumberRange(String min, String max) {
    return 'Число от $min до $max';
  }

  @override
  String get wheelTypeNumber => 'Введите число';

  @override
  String get shareTitle => 'Поделитесь скоростью';

  @override
  String get shareSubtitle => 'Картинка для истории или ленты';

  @override
  String get shareShape => 'Формат';

  @override
  String get shareStory => 'История';

  @override
  String get shareSquare => 'Квадрат';

  @override
  String get shareResults => 'Результаты на карточке';

  @override
  String get shareEvery => 'Все результаты';

  @override
  String get shareAllTogether => 'Все вместе';

  @override
  String get shareAllNetworks => 'Все сети вместе';

  @override
  String get shareSpeedTest => 'Тест скорости';

  @override
  String get shareMaking => 'Создание картинки';

  @override
  String get shareButtonTip => 'Поделиться в соцсетях или чате';

  @override
  String shareFailed(String error) {
    return 'Не удалось создать картинку: $error';
  }

  @override
  String get speedTestTitle => 'Тест скорости';

  @override
  String get speedTestSubtitle => 'Насколько быстры ваши сети на самом деле';

  @override
  String get speedTestAllTogether => 'Все вместе';

  @override
  String get speedTestChooseHow => 'Выберите режим и начните';

  @override
  String get speedTestTapStart => 'Нажмите «Начать», чтобы измерить';

  @override
  String speedTestResult(String network) {
    return 'Результат: $network';
  }

  @override
  String speedTestSpeedForDownloads(String speed) {
    return '$speed для загрузок';
  }

  @override
  String speedTestMobileDataUse(int megabytes) {
    String _temp0 = intl.Intl.pluralLogic(
      megabytes,
      locale: localeName,
      other:
          'Тест через мобильный интернет израсходует до $megabytes МБ трафика.',
      many:
          'Тест через мобильный интернет израсходует до $megabytes МБ трафика.',
      few:
          'Тест через мобильный интернет израсходует до $megabytes МБ трафика.',
      one:
          'Тест через мобильный интернет израсходует до $megabytes МБ трафика.',
    );
    return '$_temp0';
  }

  @override
  String get speedTestStop => 'Остановить';

  @override
  String get speedTestStopTip => 'Остановить тест';

  @override
  String get speedTestStart => 'Начать';

  @override
  String get speedTestAgain => 'Повторить тест';

  @override
  String get speedTestStartTip => 'Начать тест';

  @override
  String get speedTestShare => 'Поделиться результатом';

  @override
  String get speedTestShareTip => 'Поделиться картинкой';

  @override
  String get speedTestFootnote =>
      'Измеряется на серверах теста скорости Cloudflare. Результат зависит от телефона, его памяти и времени суток.';

  @override
  String get speedTestEveryNetwork => 'Все сети';

  @override
  String get speedTestEveryNetworkSub => 'По очереди, затем все вместе';

  @override
  String get speedTestOneNetwork => 'Одна сеть';

  @override
  String get speedTestOneNetworkSub => 'Выберите какую';

  @override
  String speedTestJump(int percent) {
    return '+$percent% к самой быстрой сети';
  }

  @override
  String get speedTestForDownloads => 'Для загрузок';

  @override
  String get speedTestNoInternet => 'В этой сети нет доступа к интернету.';

  @override
  String addCouldNotReadVideo(String error) {
    return 'Не удалось получить видео: $error';
  }

  @override
  String get addVideoTitle => 'Видео';

  @override
  String get addTitle => 'Добавить загрузку';

  @override
  String get addWayLink => 'Ссылка';

  @override
  String get addWayLinkFilesVideos => 'Файлы и видео';

  @override
  String get addWayLinkAnyFile => 'Любой файл';

  @override
  String get addWayMagnet => 'Magnet';

  @override
  String get addWayTorrentFile => 'Торрент-файл';

  @override
  String get addHintTorrent => 'Торрент. Загружается от тех, кто его раздаёт.';

  @override
  String get addHintMagnet => 'Вставьте ссылку, которая начинается с magnet:';

  @override
  String get addHintWebFile =>
      'Файл в интернете. Загружается сразу по нескольким соединениям.';

  @override
  String get addReadingVideo => 'Получение видео';

  @override
  String get addHintVideoPage => 'Страница с видео. Выберите качество ниже.';

  @override
  String get addHintPageNotFile =>
      'Это страница, а не файл. Будет сохранена сама страница.';

  @override
  String get addHintMovedToMagnet =>
      'Это Magnet-ссылка: она перенесена в «Magnet».';

  @override
  String get addHintLinks => 'Ссылки начинаются с https://';

  @override
  String get addPasteLink => 'Вставить ссылку';

  @override
  String get addWorking => 'Обработка';

  @override
  String get addChooseTorrent => 'Выбрать файл .torrent';

  @override
  String get addChooseTorrentSub =>
      'Из «Загрузок», «Файлов» или любого приложения с файлами';

  @override
  String get addOpenFromOtherApp =>
      'Файл .torrent можно открыть и из другого приложения: там будет предложен Rustium.';

  @override
  String get addFormatBest => 'Лучшее';

  @override
  String get addFormatBestSub => 'Максимальное качество';

  @override
  String get addFormatAudio => 'Только звук';

  @override
  String get addFormatAudioSub => 'Звук без картинки';

  @override
  String computerSentTo(String name) {
    return 'Отправлено: $name';
  }

  @override
  String get computerTitle => 'Ваш компьютер';

  @override
  String get computerSubtitle => 'Отправляйте ссылки в Rustium на компьютере';

  @override
  String get computerForget => 'Забыть этот компьютер';

  @override
  String get computerNeedsUpdate =>
      'Для этого нужно следующее обновление Rustium Downloader на компьютере. Когда оно выйдет, сопряжение займёт пару секунд.';

  @override
  String get computerStep1 =>
      'На компьютере откройте Rustium Downloader, нажмите «Ваш телефон», затем «Подключить телефон».';

  @override
  String get computerStep1Sub =>
      'Mac или Windows, в той же сети Wi-Fi, что и этот телефон.';

  @override
  String get computerStep2 => 'Появится код.';

  @override
  String get computerStep2Sub =>
      'Код можно использовать один раз в течение 10 минут.';

  @override
  String get computerStep3 =>
      'Наведите камеру телефона на код и нажмите на появившуюся ссылку.';

  @override
  String get computerStep3Sub =>
      'Здесь откроется Rustium, и устройства будут сопряжены. Ничего не идёт через интернет.';

  @override
  String get computerPastePairingLink => 'Или вставьте ссылку для сопряжения';

  @override
  String get computerPair => 'Подключить';

  @override
  String get computerConnecting => 'Подключение';

  @override
  String computerDownloadingCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count скачивается',
      many: '$count скачиваются',
      few: '$count скачиваются',
      one: '$count скачивается',
    );
    return '$_temp0';
  }

  @override
  String get computerSendLinkHint => 'Отправить ссылку на компьютер';

  @override
  String get computerPasteLink => 'Вставить ссылку';

  @override
  String get computerSending => 'Отправка';

  @override
  String get computerSendTip => 'Отправить на компьютер';

  @override
  String get computerOnTheComputer => 'На компьютере';

  @override
  String computerSizeOf(String done, String total) {
    return '$done из $total';
  }

  @override
  String computerTimeLeft(String time) {
    return 'Осталось $time';
  }

  @override
  String get computerPauseTip => 'Приостановить на компьютере';

  @override
  String get computerResumeTip => 'Продолжить на компьютере';

  @override
  String tvDidNotStart(String error) {
    return 'Не удалось включить на телевизоре: $error';
  }

  @override
  String get tvTitle => 'Отправить на экран';

  @override
  String get tvLooking => 'Поиск телевизоров в вашей сети Wi-Fi';

  @override
  String get tvFound => 'Телевизоры в вашей сети Wi-Fi';

  @override
  String get tvExplainer =>
      'Здесь появятся телевизоры Smart TV, Fire TV и другие экраны, которые воспроизводят из сети.';

  @override
  String get tvStopTip => 'Остановить на этом телевизоре';

  @override
  String get tvStop => 'Остановить';

  @override
  String tvPlayOn(String name) {
    return 'Воспроизвести на устройстве $name';
  }

  @override
  String get tvPlay => 'Воспроизвести';

  @override
  String get tvOtherDevice => 'Ноутбук, планшет или другой телефон';

  @override
  String get tvScanOrType =>
      'Отсканируйте код камерой другого устройства или введите ссылку в его браузере. Оба устройства должны быть в этой сети Wi-Fi.';

  @override
  String get tvTypeExactly => 'Вводите точно, начиная с http://';

  @override
  String get tvCopyLink => 'Копировать ссылку';

  @override
  String get tvLinkCopied => 'Ссылка скопирована';

  @override
  String get tvSendLink => 'Отправить ссылку';

  @override
  String get tvSendLinkTip => 'Отправить ссылку на другое устройство';

  @override
  String get addLookForVideo => 'Найти видео на этой странице';

  @override
  String get addLookForVideoTip =>
      'Спросить yt-dlp, есть ли на странице видео, которое можно скачать';

  @override
  String get addSubtitles => 'Субтитры';

  @override
  String get addSubtitlesOff => 'Выкл.';

  @override
  String get addSubtitlesOffTip => 'Без субтитров';

  @override
  String get addSubtitlesAutoTip => 'Созданы распознаванием речи на сайте';

  @override
  String get addSubtitlesFileTip => 'Встроить в видеофайл';

  @override
  String get addFormatMp3Tip => 'Только звук, файл mp3';

  @override
  String get addFormatM4aTip => 'Только звук, файл m4a (без потери качества)';

  @override
  String get settingsJustAsk => 'Просто спросите';

  @override
  String get settingsJustAskValue =>
      'Поддерживаются только команды на английском';

  @override
  String get computerNoAnswer =>
      'Компьютер не ответил. Он в той же сети Wi-Fi и Rustium Downloader открыт?';

  @override
  String get computerForgotten =>
      'Компьютер больше не знает этот телефон. Подключите его снова.';

  @override
  String get computerNeedsNewer =>
      'Чтобы пользоваться этим, обновите Rustium Downloader на компьютере.';

  @override
  String get computerNotACode => 'Это не код подключения Rustium.';

  @override
  String get computerPhoneTooOld =>
      'Обновите Rustium Downloader на этом телефоне, чтобы подключить его к этому компьютеру.';

  @override
  String get computerRememberHint =>
      'Чтобы подключение сохранилось после закрытия Rustium Downloader на компьютере, перед сканированием отметьте там «Запомнить этот телефон».';

  @override
  String get streamPickTitle => 'Выберите, что транслировать';

  @override
  String get streamPickNone => 'Пока ничего не выбрано';

  @override
  String streamPicked(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Выбрано $count файла, воспроизведение по порядку',
      many: 'Выбрано $count файлов, воспроизведение по порядку',
      few: 'Выбрано $count файла, воспроизведение по порядку',
      one: 'Выбран $count файл, воспроизведение по порядку',
    );
    return '$_temp0';
  }

  @override
  String get streamSelectedVideo => 'Выбрано 1 видео';

  @override
  String get streamSelectedSong => 'Выбрана 1 песня';

  @override
  String get streamSelectedFile => 'Выбран 1 файл';

  @override
  String streamSelectedPhotos(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Выбрано $count фото',
      many: 'Выбрано $count фото',
      few: 'Выбрано $count фото',
      one: 'Выбрано $count фото',
    );
    return '$_temp0';
  }

  @override
  String get streamStartVideo => 'Транслировать видео';

  @override
  String get streamStartSong => 'Транслировать песню';

  @override
  String get streamStartFile => 'Транслировать файл';

  @override
  String streamStartPhotos(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Транслировать $count фото',
      many: 'Транслировать $count фото',
      few: 'Транслировать $count фото',
      one: 'Транслировать $count фото',
    );
    return '$_temp0';
  }

  @override
  String streamStartAll(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Транслировать $count файла',
      many: 'Транслировать $count файлов',
      few: 'Транслировать $count файла',
      one: 'Транслировать $count файл',
    );
    return '$_temp0';
  }

  @override
  String get streamStartTip => 'Начать трансляцию';

  @override
  String get streamCancel => 'Отмена';

  @override
  String get streamCancelTip => 'Выйти из режима трансляции';

  @override
  String streamShareFileFailed(String name) {
    return 'Не удалось открыть доступ к «$name»';
  }

  @override
  String streamPhotosTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count фото',
      many: '$count фото',
      few: '$count фото',
      one: '$count фото',
    );
    return '$_temp0';
  }

  @override
  String streamFilesTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count файла',
      many: '$count файлов',
      few: '$count файла',
      one: '$count файл',
    );
    return '$_temp0';
  }

  @override
  String get streamStart => 'Транслировать';

  @override
  String get streamPickHint =>
      'Нажимайте то, что хотите воспроизвести на телевизоре или другом экране, в нужном порядке. Нажмите ещё раз, чтобы убрать.';
}
