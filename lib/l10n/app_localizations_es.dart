// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get languageName => 'Español';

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
  String get unknownSize => 'Tamaño desconocido';

  @override
  String durationSeconds(int s) {
    return '$s s';
  }

  @override
  String durationMinutes(int m) {
    return '$m min';
  }

  @override
  String durationMinutesSeconds(int m, int s) {
    return '$m min $s s';
  }

  @override
  String durationHours(int h) {
    return '$h h';
  }

  @override
  String durationHoursMinutes(int h, int m) {
    return '$h h $m min';
  }

  @override
  String get agoJustNow => 'Hace un momento';

  @override
  String agoMinutes(int m) {
    return 'Hace $m min';
  }

  @override
  String agoHours(int h) {
    return 'Hace $h h';
  }

  @override
  String get agoYesterday => 'Ayer';

  @override
  String agoDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Hace $count días',
      one: 'Hace $count día',
    );
    return '$_temp0';
  }

  @override
  String get commonCancel => 'Cancelar';

  @override
  String get commonBack => 'Atrás';

  @override
  String get commonSet => 'Aceptar';

  @override
  String get commonClear => 'Borrar';

  @override
  String get commonDone => 'Listo';

  @override
  String get commonSettings => 'Configuración';

  @override
  String get commonNoLimit => 'Sin límite';

  @override
  String get commonAuto => 'Automático';

  @override
  String get commonOpen => 'Abrir';

  @override
  String get commonSend => 'Enviar';

  @override
  String get commonShare => 'Compartir';

  @override
  String get commonRemove => 'Quitar';

  @override
  String get commonPause => 'Pausar';

  @override
  String get commonResume => 'Reanudar';

  @override
  String get commonAdd => 'Agregar';

  @override
  String get commonPaste => 'Pegar';

  @override
  String get commonWifi => 'Wi-Fi';

  @override
  String get commonMobileData => 'Datos móviles';

  @override
  String get commonEthernet => 'Ethernet';

  @override
  String get commonDownload => 'Descarga';

  @override
  String get addDownloadButton => 'Descargar';

  @override
  String percentValue(int n) {
    return '$n%';
  }

  @override
  String get commonUpload => 'Subida';

  @override
  String get commonPing => 'Ping';

  @override
  String get settingsLanguage => 'Idioma';

  @override
  String get settingsLanguageSystem => 'Idioma del teléfono';

  @override
  String get dashToday => 'Hoy';

  @override
  String dashIn(String time) {
    return 'En $time';
  }

  @override
  String get dashLast7Days => 'Últimos 7 días';

  @override
  String dashOnDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'En $count días',
      one: 'En $count día',
    );
    return '$_temp0';
  }

  @override
  String get dashAverageSpeed => 'Velocidad promedio';

  @override
  String get dashWhileBusy => 'Hoy, mientras descargaba';

  @override
  String get dashPeakSpeed => 'Velocidad máxima';

  @override
  String get dashFastestToday => 'La más alta de hoy';

  @override
  String get dashTimeLeft => 'Tiempo restante';

  @override
  String get dashNone => 'Ninguno';

  @override
  String get dashNothingRunning => 'Nada en curso';

  @override
  String dashRunning(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count en curso',
      one: '$count en curso',
    );
    return '$_temp0';
  }

  @override
  String dashWaiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count en cola',
      one: '$count en cola',
    );
    return '$_temp0';
  }

  @override
  String get dashSavedAtMost => 'Ahorrado, como máximo';

  @override
  String get dashBySplitting => 'Al dividir los archivos';

  @override
  String get dashConnections => 'Conexiones';

  @override
  String dashEach(String speed) {
    return '$speed cada una';
  }

  @override
  String get dashNoneOpen => 'Ninguna abierta';

  @override
  String get dashTorrentPeers => 'Pares de torrent';

  @override
  String get dashNoTorrent => 'Ningún torrent activo';

  @override
  String dashInTorrents(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'En $count torrents',
      one: 'En $count torrent',
    );
    return '$_temp0';
  }

  @override
  String get dashUploadedToday => 'Subido hoy';

  @override
  String get dashToPeers => 'A pares de torrent';

  @override
  String get dashShareRatio => 'Devuelto';

  @override
  String get dashSentPerReceived => 'Por 1 descargado';

  @override
  String get dashBusiestHour => 'Hora más activa';

  @override
  String get dashIn24Hours => 'En 24 horas';

  @override
  String get dashAddedToday => 'Agregadas hoy';

  @override
  String dashInTheList(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count en la lista',
      one: '$count en la lista',
    );
    return '$_temp0';
  }

  @override
  String get dashOverTime => 'Descargado a lo largo del tiempo';

  @override
  String dashLastHours(String size) {
    return '$size en las últimas 24 horas';
  }

  @override
  String dashLastDays(String size) {
    return '$size en los últimos 7 días';
  }

  @override
  String get dashRange24Hours => '24 horas';

  @override
  String get dashRange7Days => '7 días';

  @override
  String get dashResults => 'Resultados';

  @override
  String get dashFinished => 'Completadas';

  @override
  String get dashFailedOrStuck => 'Fallidas o atascadas';

  @override
  String get dashNothingFinished => 'Nada completado aún';

  @override
  String get dashNothingStuck => 'Nada atascado';

  @override
  String get dashSomeStuck => 'Algunas necesitan atención';

  @override
  String get dashDownloadedAndLeft => 'Descargado y restante';

  @override
  String get dashDownloaded => 'Descargado';

  @override
  String get dashLeftToGo => 'Por descargar';

  @override
  String get dashNothingLeft => 'Nada más por descargar';

  @override
  String get dashWaitingForData => 'Esperando datos';

  @override
  String dashAboutLeft(String time) {
    return 'Cerca de $time a esta velocidad';
  }

  @override
  String get dashAddedEachDay => 'Agregadas por día';

  @override
  String get dashNothingAdded => 'Nada agregado en los últimos 7 días';

  @override
  String get dashKindVideo => 'Videos';

  @override
  String get dashKindMusic => 'Música';

  @override
  String get dashKindDocument => 'Documentos';

  @override
  String get dashKindArchive => 'Comprimidos';

  @override
  String get dashKindProgram => 'Programas';

  @override
  String get dashKindImage => 'Imágenes';

  @override
  String get dashKindTorrent => 'Torrents';

  @override
  String get dashKindOther => 'Otros';

  @override
  String get dashWhenYouDownload => 'Cuándo descargas';

  @override
  String get dashBrighterHours => 'Cuanto más clara la hora, más datos';

  @override
  String get dashRidgeTitle => 'Velocidad en los últimos 10 minutos';

  @override
  String get dashRidgeNote => 'Más alto, más tiempo a esa velocidad';

  @override
  String get dashRidgeEmpty => 'Las crestas aparecen mientras algo se descarga';

  @override
  String get dashWhereFrom => 'De dónde vino';

  @override
  String get dashSitesEmpty => 'Los sitios aparecen aquí';

  @override
  String get dashByNetwork => 'Por red';

  @override
  String get dashNoNetwork => 'Ninguna red encontrada';

  @override
  String get dashBiggest => 'Descargas más grandes';

  @override
  String get jobPageGone => 'Esta descarga ya no existe';

  @override
  String get jobPageMoreTip => 'Más';

  @override
  String get jobPageFinished => 'Completada';

  @override
  String get jobPageStopped => 'Interrumpida';

  @override
  String jobPagePausedAt(String percent) {
    return 'En pausa al $percent';
  }

  @override
  String get jobPageWaitingSlot => 'Esperando un lugar libre';

  @override
  String get jobPageChecking => 'Verificando lo ya guardado';

  @override
  String get jobPageLookingForPeers => 'Buscando personas con el archivo';

  @override
  String get jobPageConnecting => 'Conectando';

  @override
  String get jobPageDownloading => 'Descargando';

  @override
  String jobPageDoneOfTotal(String done, String total) {
    return '$done de $total';
  }

  @override
  String get jobPageSmallerGraph => 'Gráfico más pequeño';

  @override
  String get jobPageBiggerGraph => 'Gráfico más grande';

  @override
  String get jobPageWholeDownload => 'Descarga completa';

  @override
  String get jobPageLastMinute => 'Último minuto';

  @override
  String get jobPageTapForGraph => 'Toca para ver el gráfico';

  @override
  String get jobPageTimeLeft => 'Tiempo restante';

  @override
  String get jobPageWorkingItOut => 'Calculando';

  @override
  String get jobPageNotRunning => 'Detenida';

  @override
  String get jobPageSize => 'Tamaño';

  @override
  String get jobPageConnections => 'Conexiones';

  @override
  String jobPageConnectionsOpen(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count abiertas',
      one: '$count abierta',
    );
    return '$_temp0';
  }

  @override
  String get jobPageNetworks => 'Redes';

  @override
  String get jobPageNoneYet => 'Ninguna aún';

  @override
  String get jobPageServer => 'Servidor';

  @override
  String get jobPagePauseResume => 'Pausar y reanudar';

  @override
  String get jobPageSupported => 'Disponible';

  @override
  String get jobPageStartsAgain => 'Vuelve a empezar';

  @override
  String get jobPageLimit => 'Límite';

  @override
  String jobPageLimitDown(String speed) {
    return 'Descarga $speed';
  }

  @override
  String jobPageLimitUp(String speed) {
    return 'Subida $speed';
  }

  @override
  String get jobPageAdded => 'Agregada';

  @override
  String get jobPagePlay => 'Reproducir';

  @override
  String get jobPageOnTv => 'En la TV';

  @override
  String get jobPageSendToTv => 'Enviar a TV o computadora';

  @override
  String get jobPageSendTip => 'Enviar el archivo a una app o a una persona';

  @override
  String get jobPageTryAgain => 'Reintentar';

  @override
  String get jobPageForceStart => 'Forzar inicio';

  @override
  String get jobPageFindPeers => 'Buscar pares';

  @override
  String get jobPageFindPeersTip => 'Buscar pares otra vez';

  @override
  String get jobPageSpeedLimitTitle => 'Límite de velocidad de esta descarga';

  @override
  String get jobPageDownloadLimit => 'Límite de descarga';

  @override
  String get jobPageDownloadLimitNote => 'La velocidad máxima de esta descarga';

  @override
  String get jobPageUploadLimit => 'Límite de subida';

  @override
  String get jobPageUploadLimitNote =>
      'Mientras se descarga, el teléfono también envía partes de este torrent a otras personas. Esto limita qué tan rápido las envía.';

  @override
  String get jobPageConnectionsNote =>
      'Para esta descarga, repartidas entre tus redes. Automático usa el número de Configuración.';

  @override
  String get jobPageConnectionsWheel => 'Conexiones para esta descarga';

  @override
  String get jobPagePeopleSharing => 'Personas con el archivo';

  @override
  String get jobPageConnected => 'Conectadas';

  @override
  String get jobPageHaveItAll => 'Lo tienen todo';

  @override
  String get jobPageKnown => 'Conocidas';

  @override
  String jobPageCountries(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Países',
      one: 'País',
    );
    return '$_temp0';
  }

  @override
  String get jobPageNoOneYet => 'Nadie conectado aún';

  @override
  String get jobPageGeoNote =>
      'Países según DB-IP, consultados en este teléfono';

  @override
  String jobPageTrackers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Trackers  $count',
      one: 'Trackers  $count',
    );
    return '$_temp0';
  }

  @override
  String get jobMenuSpeedLimit => 'Límite de velocidad';

  @override
  String get jobMenuPlayOrOpen => 'Reproducir o abrir';

  @override
  String get jobMenuCopyLink => 'Copiar enlace';

  @override
  String get jobMenuLinkCopied => 'Enlace copiado';

  @override
  String get jobMenuDetails => 'Detalles';

  @override
  String get jobMenuRemoveTitle => '¿Quitar esta descarga?';

  @override
  String get jobMenuRemoveKeepOrDelete =>
      'Puedes mantener el archivo en el teléfono o eliminarlo también.';

  @override
  String get jobMenuRemovePartDeleted =>
      'Se eliminará la parte descargada hasta ahora.';

  @override
  String get jobMenuKeepFile => 'Mantener archivo';

  @override
  String get jobMenuDeleteFile => 'Eliminar archivo';

  @override
  String get jobRowPaused => 'En pausa';

  @override
  String get jobRowWaiting => 'En cola';

  @override
  String get jobRowTorrent => 'Torrent';

  @override
  String get jobRowVideoSite => 'Sitio de video';

  @override
  String get jobRowGettingDetails => 'Obteniendo los detalles del torrent';

  @override
  String jobRowPeers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pares',
      one: '$count par',
    );
    return '$_temp0';
  }

  @override
  String get jobPartsPhone => 'Teléfono';

  @override
  String jobPartsFiles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Archivos  $count',
      one: 'Archivos  $count',
    );
    return '$_temp0';
  }

  @override
  String get historyStart => 'Inicio';

  @override
  String get historyFastest => 'Máxima';

  @override
  String historyRan(String time) {
    return 'Duró $time';
  }

  @override
  String get historyTitle => 'Historial de velocidad';

  @override
  String get historyTapOne => 'Toca una para ver su gráfico';

  @override
  String historyAtBest(String speed) {
    return 'Hasta $speed';
  }

  @override
  String get flowCardReady => 'Listo cuando quieras';

  @override
  String flowCardWaiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count en cola',
      one: '$count en cola',
    );
    return '$_temp0';
  }

  @override
  String get flowCardIdle => 'Ninguna descarga activa';

  @override
  String flowCardDownloading(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count descargando',
      one: '$count descargando',
    );
    return '$_temp0';
  }

  @override
  String flowCardTimeLeft(String time) {
    return '$time para terminar';
  }

  @override
  String flowCardUp(String speed) {
    return 'subida $speed';
  }

  @override
  String get flowCardSpeed => 'Velocidad';

  @override
  String get flowCardLeftToGet => 'Por descargar';

  @override
  String flowCardNetworks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Redes',
      one: 'Red',
    );
    return '$_temp0';
  }

  @override
  String get downloadsFilterAll => 'Todas';

  @override
  String get downloadsFilterActive => 'Activas';

  @override
  String get downloadsFilterDone => 'Completadas';

  @override
  String get downloadsFilterVideos => 'Videos';

  @override
  String get downloadsFilterMusic => 'Música';

  @override
  String get downloadsFilterOther => 'Otras';

  @override
  String get downloadsPasteHint => 'Pega un enlace para descargar';

  @override
  String get downloadsPasteLinkTip => 'Pegar enlace';

  @override
  String get downloadsAddTip => 'Agregar descarga';

  @override
  String downloadsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count descargas',
      one: '$count descarga',
    );
    return '$_temp0';
  }

  @override
  String get downloadsPauseAll => 'Pausar todo';

  @override
  String get downloadsResumeAll => 'Reanudar todo';

  @override
  String get downloadsEmptyTitle => 'Aún no hay nada aquí';

  @override
  String get downloadsEmptyFilteredTitle => 'Nada en esta lista';

  @override
  String get downloadsEmptyBody =>
      'Pega un enlace o compártelo desde cualquier app. Mantén presionada una descarga para ver sus opciones.';

  @override
  String get downloadsEmptyFilteredBody =>
      'Las descargas de este tipo aparecen aquí.';

  @override
  String get dashboardNothingRunning => 'Nada en curso';

  @override
  String get dashboardRunningNow => 'En curso';

  @override
  String get dashboardNotFinished => 'Aún sin completar';

  @override
  String get dashboardAllDownloads => 'Todas las descargas';

  @override
  String get dashboardEmptyNoDownloads =>
      'Agrega un enlace, compártelo desde cualquier app o abre un enlace Magnet.';

  @override
  String get dashboardAllFinished => 'Todas las descargas se completaron.';

  @override
  String get dashboardAddTitle => 'Agregar descarga';

  @override
  String get dashboardAddSubtitle =>
      'Un enlace, un enlace Magnet o un archivo .torrent';

  @override
  String get dashboardPasteLinkTip => 'Pegar enlace';

  @override
  String get dashboardDownloadedToday => 'Descargado hoy';

  @override
  String dashboardFilesFinished(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Archivos completados',
      one: 'Archivo completado',
    );
    return '$_temp0';
  }

  @override
  String get dashboardFastestLastMinute => 'Máxima del último minuto';

  @override
  String get shellTorrentAdded => 'Torrent agregado';

  @override
  String get shellTabDashboard => 'Panel';

  @override
  String get shellTabDownloads => 'Descargas';

  @override
  String get shellTabSpeedTest => 'Prueba de velocidad';

  @override
  String get widgetsFileTag => 'ARCH';

  @override
  String get chartNow => 'Ahora';

  @override
  String get gaugeOneGigabit => '1G';

  @override
  String get storeUnnamedDownload => 'Descarga';

  @override
  String get nativePhoneName => 'Teléfono';

  @override
  String notificationDownloadingName(String name) {
    return 'Descargando $name';
  }

  @override
  String notificationDownloadingFiles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Descargando $count archivos',
      one: 'Descargando $count archivo',
    );
    return '$_temp0';
  }

  @override
  String notificationWaiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count en cola',
      one: '$count en cola',
    );
    return '$_temp0';
  }

  @override
  String notificationPaused(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count en pausa',
      one: '$count en pausa',
    );
    return '$_temp0';
  }

  @override
  String get notificationFinished => 'Descargas completadas';

  @override
  String get notificationTapToOpen => 'Toca para abrirlas';

  @override
  String notificationTimeLeft(String time) {
    return '$time para terminar';
  }

  @override
  String get notificationPauseAll => 'Pausar todo';

  @override
  String get notificationResumeAll => 'Reanudar todo';

  @override
  String get notificationChannelProgress => 'Descargas';

  @override
  String get notificationChannelProgressAbout => 'Progreso de las descargas';

  @override
  String get notificationChannelDone => 'Completadas';

  @override
  String get notificationChannelDoneAbout => 'Cuando terminan las descargas';

  @override
  String get settingsGroupDownloads => 'Descargas';

  @override
  String get settingsDownloadFolder => 'Carpeta de descargas';

  @override
  String get settingsSpeedLimit => 'Límite de velocidad';

  @override
  String settingsLimitEach(String speed) {
    return '$speed en cada descarga';
  }

  @override
  String settingsLimitAll(String speed) {
    return '$speed para todas las descargas';
  }

  @override
  String get settingsConnections => 'Conexiones';

  @override
  String settingsConnsValue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count en cada red',
      one: '$count en cada red',
    );
    return '$_temp0';
  }

  @override
  String get settingsDownloadsAtOnce => 'Descargas a la vez';

  @override
  String settingsAtOnceValue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count a la vez',
      one: '$count a la vez',
    );
    return '$_temp0';
  }

  @override
  String get settingsNetworks => 'Redes';

  @override
  String get settingsNetworksBoth => 'Wi-Fi y datos móviles juntos';

  @override
  String get settingsGroupApp => 'App';

  @override
  String get settingsNotifications => 'Notificaciones';

  @override
  String get settingsNotifyAll => 'Progreso y descargas completadas';

  @override
  String get settingsNotifyProgressOnly => 'Solo el progreso';

  @override
  String get settingsTheme => 'Tema';

  @override
  String get settingsThemeLight => 'Claro';

  @override
  String get settingsThemeBlack => 'Negro';

  @override
  String get settingsSpeedHistory => 'Historial de velocidad';

  @override
  String get settingsSpeedHistoryValue =>
      'El gráfico de cada descarga, guardado solo en este teléfono';

  @override
  String get settingsCopiedLinks => 'Enlaces copiados';

  @override
  String get settingsCopiedLinksValue => 'Ir a Agregar con el enlace copiado';

  @override
  String get settingsGroupTools => 'Herramientas';

  @override
  String get settingsSpeedTest => 'Prueba de velocidad';

  @override
  String get settingsSpeedTestValue => 'Todas las redes juntas o una sola';

  @override
  String get settingsYourComputer => 'Tu computadora';

  @override
  String get settingsYourComputerValue =>
      'Envía enlaces a Rustium en tu computadora';

  @override
  String get settingsGroupVideoSites => 'Sitios de video';

  @override
  String get settingsAbout => 'Acerca de';

  @override
  String get settingsAboutValue => 'Versión, rustium.app, lo que viene';

  @override
  String get settingsClearHistoryTitle => '¿Borrar el historial de velocidad?';

  @override
  String get settingsClearHistoryBody =>
      'Se eliminará de este teléfono el gráfico de cada descarga. Tus descargas se conservan.';

  @override
  String get settingsThisPhone => 'Este teléfono';

  @override
  String get settingsVideoUpdating => 'Actualizando el soporte de video';

  @override
  String get settingsVideoUpdate => 'Actualizar el soporte de video';

  @override
  String get settingsVideoUpdateValue =>
      'Los sitios cambian a menudo. Actualiza cuando uno deje de funcionar.';

  @override
  String get settingsVideoUpToDate => 'Actualizado';

  @override
  String settingsVideoUpdateFailed(String error) {
    return 'No se pudo actualizar: $error';
  }

  @override
  String get settingsFolderSavedIn => 'Los archivos se guardan en';

  @override
  String get settingsFolderPublicNote =>
      'Los encuentras en la app Archivos, en Descargas > Rustium. Las fotos y los videos también aparecen en tu galería.';

  @override
  String get settingsFolderPrivateNote =>
      'Este teléfono los guarda en la carpeta propia de la app. Usa Enviar en una descarga completada para moverla a otro lugar.';

  @override
  String get settingsNotifyProgress => 'Progreso';

  @override
  String get settingsNotifyProgressValue =>
      'Siempre visible mientras descarga, para que el teléfono siga descargando con la app cerrada';

  @override
  String get settingsNotifyDone => 'Cuando terminan las descargas';

  @override
  String get settingsNotifyPhoneSettings =>
      'Configuración de notificaciones del teléfono';

  @override
  String get tuningLimitSubtitle =>
      'Deja espacio para llamadas y el resto del teléfono';

  @override
  String get tuningNoLimitNote =>
      'Las descargas van tan rápido como lo permitan tus redes';

  @override
  String get tuningEachTitle => 'Cada descarga';

  @override
  String get tuningEachNote =>
      'Todas las descargas tienen el mismo límite. Para cambiar una, abre su pantalla.';

  @override
  String get tuningAllTitle => 'Todas las descargas juntas';

  @override
  String get tuningAllNote => 'Un límite repartido entre todas las descargas';

  @override
  String get tuningLimitEach => 'Límite para cada descarga';

  @override
  String get tuningLimitAll => 'Límite para todas las descargas';

  @override
  String tuningLimitUnits(String kb, String mb) {
    return '$kb o $mb, las mismas unidades de las velocidades que ves';
  }

  @override
  String get tuningUploadTitle => 'Límite de subida para torrents';

  @override
  String get tuningUploadNote =>
      'Mientras se descarga un torrent, el teléfono también envía partes a otras personas. Esto limita qué tan rápido las envía.';

  @override
  String get tuningConnsSubtitle => 'Partes descargadas a la vez';

  @override
  String get tuningConnsBody =>
      'Una descarga web se divide en partes que llegan por varias conexiones a la vez, en cada red que uses. Más puede ser más rápido, pero algunos servidores solo permiten unas pocas.';

  @override
  String get tuningConnsCardTitle => 'En cada red';

  @override
  String tuningConnsNote(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Como máximo $count en total. Las descargas en curso lo aplican la próxima vez que se reconecten.',
      one:
          'Como máximo $count en total. Las descargas en curso lo aplican la próxima vez que se reconecten.',
    );
    return '$_temp0';
  }

  @override
  String get tuningConnsTypeTitle => 'Conexiones en cada red';

  @override
  String tuningConnsStart(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count es el valor inicial.',
      one: '$count es el valor inicial.',
    );
    return '$_temp0';
  }

  @override
  String get tuningAtOnceSubtitle => 'Las demás esperan su turno';

  @override
  String get tuningAtOnceBody =>
      'Las descargas que superen este número esperan en cola y empiezan cuando otras terminan. Mantén presionada una descarga y elige Forzar inicio para saltarte la cola.';

  @override
  String get tuningAtOnceCardTitle => 'Descargar a la vez';

  @override
  String get tuningAtOnceNote =>
      'Se aplica al instante. Toca el número para escribir uno.';

  @override
  String get aboutVisit => 'Visitar rustium.app';

  @override
  String get aboutVisitTip => 'Abre rustium.app en tu navegador';

  @override
  String get aboutVersion => 'Versión';

  @override
  String get aboutEdition => 'Edición';

  @override
  String get aboutEditionFull => 'Completa: web, torrents y sitios de video';

  @override
  String get aboutEditionPlay => 'Google Play: web y torrents';

  @override
  String get aboutEditionIphone =>
      'iPhone: descargas web, tu computadora, AirPlay';

  @override
  String get aboutOpenSource => 'Gratis y de código abierto';

  @override
  String get aboutOpenSourceValue => 'Apache-2.0. Hecho en Rust.';

  @override
  String get aboutPrivate => 'Privado';

  @override
  String get aboutPrivateValue =>
      'No se recopila ni se envía nada sobre ti a ningún lugar.';

  @override
  String get aboutPeerCountries => 'Países de los pares';

  @override
  String get aboutPeerCountriesValue =>
      'IP to Country Lite de DB-IP (db-ip.com), CC BY 4.0';

  @override
  String get aboutLicences => 'Licencias de código abierto';

  @override
  String get aboutComingNext => 'Próximamente';

  @override
  String get aboutNextBody =>
      'La próxima app de la familia. Síguela en rustium.app.';

  @override
  String get networksSubtitle =>
      'Cada descarga usa todas las redes que dejes activadas';

  @override
  String get networksTotalCaption => 'Todas las redes juntas ahora';

  @override
  String get networksNotConnected => 'Desconectado';

  @override
  String get networksStarting => 'Activando';

  @override
  String get networksMobileOff => 'Desactivados, actívalos abajo';

  @override
  String get networksEthernetHint => 'Conecta un adaptador Ethernet USB-C';

  @override
  String get networksMobileWithWifi => 'Datos móviles con Wi-Fi';

  @override
  String get networksMobileWithWifiBody =>
      'Mantiene los datos móviles activos junto al Wi-Fi para que ambos descarguen tus archivos. Consume tu plan de datos.';

  @override
  String get networksNoMobileData => 'Este teléfono no tiene datos móviles.';

  @override
  String get networksStopMobile => 'Dejar de usar datos móviles';

  @override
  String get networksUseMobileToo => 'Usar también datos móviles';

  @override
  String get networksFootnote =>
      'Un teléfono se conecta a una sola red Wi-Fi a la vez, así que dos redes Wi-Fi no pueden repartirse una descarga. Wi-Fi, datos móviles y Ethernet sí pueden.';

  @override
  String networksStopUsing(String network) {
    return 'Dejar de usar $network';
  }

  @override
  String networksUse(String network) {
    return 'Usar $network';
  }

  @override
  String get speedPickerTypeSpeed => 'Escribe una velocidad';

  @override
  String get speedPickerLimitOn => 'Límite activado';

  @override
  String get speedPickerHintOn =>
      'Gira las ruedas o toca el número para escribir un valor.';

  @override
  String get speedPickerHintOff =>
      'Activa el límite para establecer una velocidad.';

  @override
  String wheelNumberRange(String min, String max) {
    return 'Un número de $min a $max';
  }

  @override
  String get wheelTypeNumber => 'Escribe un número';

  @override
  String get shareTitle => 'Comparte tu velocidad';

  @override
  String get shareSubtitle => 'Una imagen para tu historia o feed';

  @override
  String get shareShape => 'Formato';

  @override
  String get shareStory => 'Historia';

  @override
  String get shareSquare => 'Cuadrado';

  @override
  String get shareResults => 'Resultados en la imagen';

  @override
  String get shareEvery => 'Todos los resultados';

  @override
  String get shareAllTogether => 'Todas juntas';

  @override
  String get shareAllNetworks => 'Todas las redes juntas';

  @override
  String get shareSpeedTest => 'Prueba de velocidad';

  @override
  String get shareMaking => 'Creando la imagen';

  @override
  String get shareButtonTip => 'Compartir en redes sociales o en un chat';

  @override
  String shareFailed(String error) {
    return 'No se pudo crear la imagen: $error';
  }

  @override
  String get speedTestTitle => 'Prueba de velocidad';

  @override
  String get speedTestSubtitle => 'La velocidad real de tus redes';

  @override
  String get speedTestAllTogether => 'Todas juntas';

  @override
  String get speedTestChooseHow => 'Elige cómo probar y empieza';

  @override
  String get speedTestTapStart => 'Toca Iniciar para medir';

  @override
  String speedTestResult(String network) {
    return 'Resultado: $network';
  }

  @override
  String speedTestSpeedForDownloads(String speed) {
    return '$speed para descargas';
  }

  @override
  String speedTestMobileDataUse(int megabytes) {
    String _temp0 = intl.Intl.pluralLogic(
      megabytes,
      locale: localeName,
      other: 'La prueba con datos móviles usa hasta $megabytes MB de tu plan.',
    );
    return '$_temp0';
  }

  @override
  String get speedTestStop => 'Detener';

  @override
  String get speedTestStopTip => 'Detener la prueba';

  @override
  String get speedTestStart => 'Iniciar';

  @override
  String get speedTestAgain => 'Probar de nuevo';

  @override
  String get speedTestStartTip => 'Iniciar la prueba';

  @override
  String get speedTestShare => 'Compartir resultado';

  @override
  String get speedTestShareTip => 'Compartir como imagen';

  @override
  String get speedTestFootnote =>
      'Medido con los servidores de prueba de velocidad de Cloudflare. Los resultados dependen del teléfono, su almacenamiento y la hora del día.';

  @override
  String get speedTestEveryNetwork => 'Todas las redes';

  @override
  String get speedTestEveryNetworkSub => 'Cada una sola y luego todas juntas';

  @override
  String get speedTestOneNetwork => 'Una red';

  @override
  String get speedTestOneNetworkSub => 'Elige cuál';

  @override
  String speedTestJump(int percent) {
    return '+$percent% sobre la mejor red sola';
  }

  @override
  String get speedTestForDownloads => 'Para descargas';

  @override
  String get speedTestNoInternet =>
      'No se pudo acceder a internet en esta red.';

  @override
  String addCouldNotReadVideo(String error) {
    return 'No se pudo leer este video: $error';
  }

  @override
  String get addVideoTitle => 'Video';

  @override
  String get addTitle => 'Agregar descarga';

  @override
  String get addWayLink => 'Enlace';

  @override
  String get addWayLinkFilesVideos => 'Archivos y videos';

  @override
  String get addWayLinkAnyFile => 'Cualquier archivo';

  @override
  String get addWayMagnet => 'Magnet';

  @override
  String get addWayTorrentFile => 'Archivo torrent';

  @override
  String get addHintTorrent =>
      'Un torrent. Se descarga de quienes tienen el archivo.';

  @override
  String get addHintMagnet => 'Pega un enlace que empiece con magnet:';

  @override
  String get addHintWebFile =>
      'Un archivo en la web. Se descarga por varias conexiones a la vez.';

  @override
  String get addReadingVideo => 'Leyendo el video';

  @override
  String get addHintVideoPage =>
      'Una página de video. Elige una calidad abajo.';

  @override
  String get addHintPageNotFile =>
      'Esto es una página, no un archivo. Se guardará la página en sí.';

  @override
  String get addHintMovedToMagnet => 'Es un enlace Magnet: se movió a Magnet.';

  @override
  String get addHintLinks => 'Los enlaces empiezan con https://';

  @override
  String get addPasteLink => 'Pegar enlace';

  @override
  String get addWorking => 'Procesando';

  @override
  String get addChooseTorrent => 'Elige un archivo .torrent';

  @override
  String get addChooseTorrentSub =>
      'Desde Descargas, Archivos o cualquier app que guarde archivos';

  @override
  String get addOpenFromOtherApp =>
      'También puedes abrir un archivo .torrent desde otra app: ahí aparece Rustium.';

  @override
  String get addFormatBest => 'Mejor';

  @override
  String get addFormatBestSub => 'Máxima calidad';

  @override
  String get addFormatAudio => 'Solo audio';

  @override
  String get addFormatAudioSub => 'Sonido, sin imagen';

  @override
  String computerSentTo(String name) {
    return 'Enviado a $name';
  }

  @override
  String get computerTitle => 'Tu computadora';

  @override
  String get computerSubtitle => 'Envía enlaces a Rustium en tu computadora';

  @override
  String get computerForget => 'Olvidar esta computadora';

  @override
  String get computerNeedsUpdate =>
      'Esto requiere la próxima actualización de Rustium Downloader en tu computadora. Cuando salga, la vinculación tomará unos segundos.';

  @override
  String get computerStep1 =>
      'En tu computadora, abre Rustium Downloader, pulsa Tu teléfono y luego Vincular un teléfono.';

  @override
  String get computerStep1Sub =>
      'Mac o Windows, en la misma red Wi-Fi que este teléfono.';

  @override
  String get computerStep2 => 'Aparece un código.';

  @override
  String get computerStep2Sub =>
      'El código sirve una sola vez, durante 10 minutos.';

  @override
  String get computerStep3 =>
      'Apunta la cámara del teléfono hacia el código y toca el enlace que aparezca.';

  @override
  String get computerStep3Sub =>
      'Rustium se abre aquí y quedan vinculados. Nada pasa por internet.';

  @override
  String get computerPastePairingLink => 'O pega el enlace de vinculación';

  @override
  String get computerPair => 'Vincular';

  @override
  String get computerConnecting => 'Conectando';

  @override
  String computerDownloadingCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count descargando',
      one: '$count descargando',
    );
    return '$_temp0';
  }

  @override
  String get computerSendLinkHint => 'Envía un enlace a la computadora';

  @override
  String get computerPasteLink => 'Pegar enlace';

  @override
  String get computerSending => 'Enviando';

  @override
  String get computerSendTip => 'Enviar a la computadora';

  @override
  String get computerOnTheComputer => 'En la computadora';

  @override
  String computerSizeOf(String done, String total) {
    return '$done de $total';
  }

  @override
  String computerTimeLeft(String time) {
    return '$time para terminar';
  }

  @override
  String get computerPauseTip => 'Pausar en la computadora';

  @override
  String get computerResumeTip => 'Reanudar en la computadora';

  @override
  String tvDidNotStart(String error) {
    return 'Esa TV no inició la reproducción: $error';
  }

  @override
  String get tvTitle => 'Enviar a una pantalla';

  @override
  String get tvLooking => 'Buscando TVs en tu Wi-Fi';

  @override
  String get tvFound => 'TVs en tu Wi-Fi';

  @override
  String get tvExplainer =>
      'Las smart TV, Fire TV y otras pantallas que reproducen desde la red aparecen aquí.';

  @override
  String get tvStopTip => 'Detener en esta TV';

  @override
  String get tvStop => 'Detener';

  @override
  String tvPlayOn(String name) {
    return 'Reproducir en $name';
  }

  @override
  String get tvPlay => 'Reproducir';

  @override
  String get tvOtherDevice => 'Una laptop, tablet u otro teléfono';

  @override
  String get tvScanOrType =>
      'Escanea el código con la cámara del otro dispositivo o escribe el enlace en su navegador. Ambos deben estar en este Wi-Fi.';

  @override
  String get tvTypeExactly => 'Escríbelo tal cual, empezando con http://';

  @override
  String get tvCopyLink => 'Copiar enlace';

  @override
  String get tvLinkCopied => 'Enlace copiado';

  @override
  String get tvSendLink => 'Enviar enlace';

  @override
  String get tvSendLinkTip => 'Enviar el enlace a otro dispositivo';

  @override
  String get addLookForVideo => 'Buscar un video en esta página';

  @override
  String get addLookForVideoTip =>
      'Preguntar a yt-dlp si esta página tiene un video que pueda descargar';

  @override
  String get addSubtitles => 'Subtítulos';

  @override
  String get addSubtitlesOff => 'Desactivados';

  @override
  String get addSubtitlesOffTip => 'Sin subtítulos';

  @override
  String get addSubtitlesAutoTip =>
      'Creados por el reconocimiento de voz del sitio';

  @override
  String get addSubtitlesFileTip => 'Incluidos en el archivo de video';

  @override
  String get addFormatMp3Tip => 'Solo sonido, como archivo mp3';

  @override
  String get addFormatM4aTip =>
      'Solo sonido, como archivo m4a (sin pérdida de calidad)';

  @override
  String get settingsJustAsk => 'Solo pregunta';

  @override
  String get settingsJustAskValue => 'Solo se admiten comandos en inglés';

  @override
  String get computerNoAnswer =>
      'La computadora no respondió. ¿Está en el mismo Wi-Fi y con Rustium Downloader abierto?';

  @override
  String get computerForgotten =>
      'La computadora ya no reconoce este teléfono. Vuelve a vincularlo.';

  @override
  String get computerNeedsNewer =>
      'Actualiza Rustium Downloader en la computadora para usar esto.';

  @override
  String get computerNotACode =>
      'Esto no es un código de vinculación de Rustium.';

  @override
  String get computerPhoneTooOld =>
      'Actualiza Rustium Downloader en este teléfono para vincularlo con esta computadora.';

  @override
  String get computerRememberHint =>
      'Para que la vinculación siga después de cerrar Rustium Downloader en la computadora, marca allí Recordar este teléfono antes de escanear.';

  @override
  String get streamPickTitle => 'Elige qué transmitir';

  @override
  String get streamPickNone => 'Aún no has elegido nada';

  @override
  String streamPicked(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count archivos elegidos, se reproducen en este orden',
      one: '$count archivo elegido, se reproduce en este orden',
    );
    return '$_temp0';
  }

  @override
  String get streamSelectedVideo => '1 video seleccionado';

  @override
  String get streamSelectedSong => '1 canción seleccionada';

  @override
  String get streamSelectedFile => '1 archivo seleccionado';

  @override
  String streamSelectedPhotos(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fotos seleccionadas',
      one: '$count foto seleccionada',
    );
    return '$_temp0';
  }

  @override
  String get streamStartVideo => 'Transmitir video';

  @override
  String get streamStartSong => 'Transmitir canción';

  @override
  String get streamStartFile => 'Transmitir archivo';

  @override
  String streamStartPhotos(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Transmitir $count fotos',
      one: 'Transmitir $count foto',
    );
    return '$_temp0';
  }

  @override
  String streamStartAll(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Transmitir $count archivos',
      one: 'Transmitir $count archivo',
    );
    return '$_temp0';
  }

  @override
  String get streamStartTip => 'Empezar a transmitir';

  @override
  String get streamCancel => 'Cancelar';

  @override
  String get streamCancelTip => 'Salir del modo de transmisión';

  @override
  String streamShareFileFailed(String name) {
    return 'No se pudo transmitir $name';
  }

  @override
  String streamPhotosTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fotos',
      one: '$count foto',
    );
    return '$_temp0';
  }

  @override
  String streamFilesTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count archivos',
      one: '$count archivo',
    );
    return '$_temp0';
  }

  @override
  String get streamStart => 'Transmitir';

  @override
  String get streamPickHint =>
      'Toca lo que quieras ver en una tele u otra pantalla, en el orden que prefieras. Vuelve a tocar para quitarlo.';
}
