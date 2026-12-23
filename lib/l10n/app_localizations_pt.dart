// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Portuguese (`pt`).
class AppLocalizationsPt extends AppLocalizations {
  AppLocalizationsPt([String locale = 'pt']) : super(locale);

  @override
  String get languageName => 'Português (Brasil)';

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
  String get unknownSize => 'Tamanho desconhecido';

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
  String get agoJustNow => 'Agora mesmo';

  @override
  String agoMinutes(int m) {
    return 'Há $m min';
  }

  @override
  String agoHours(int h) {
    return 'Há $h h';
  }

  @override
  String get agoYesterday => 'Ontem';

  @override
  String agoDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Há $count dias',
      one: 'Há $count dia',
    );
    return '$_temp0';
  }

  @override
  String get commonCancel => 'Cancelar';

  @override
  String get commonBack => 'Voltar';

  @override
  String get commonSet => 'Definir';

  @override
  String get commonClear => 'Limpar';

  @override
  String get commonDone => 'Concluído';

  @override
  String get commonSettings => 'Configurações';

  @override
  String get commonNoLimit => 'Sem limite';

  @override
  String get commonAuto => 'Automático';

  @override
  String get commonOpen => 'Abrir';

  @override
  String get commonSend => 'Enviar';

  @override
  String get commonShare => 'Compartilhar';

  @override
  String get commonRemove => 'Remover';

  @override
  String get commonPause => 'Pausar';

  @override
  String get commonResume => 'Retomar';

  @override
  String get commonAdd => 'Adicionar';

  @override
  String get commonPaste => 'Colar';

  @override
  String get commonWifi => 'Wi-Fi';

  @override
  String get commonMobileData => 'Dados móveis';

  @override
  String get commonEthernet => 'Ethernet';

  @override
  String get commonDownload => 'Download';

  @override
  String get addDownloadButton => 'Baixar';

  @override
  String percentValue(int n) {
    return '$n%';
  }

  @override
  String get commonUpload => 'Upload';

  @override
  String get commonPing => 'Ping';

  @override
  String get settingsLanguage => 'Idioma';

  @override
  String get settingsLanguageSystem => 'Idioma do celular';

  @override
  String get dashToday => 'Hoje';

  @override
  String dashIn(String time) {
    return 'Em $time';
  }

  @override
  String get dashLast7Days => 'Últimos 7 dias';

  @override
  String dashOnDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Em $count dias',
      one: 'Em $count dia',
    );
    return '$_temp0';
  }

  @override
  String get dashAverageSpeed => 'Velocidade média';

  @override
  String get dashWhileBusy => 'Hoje, enquanto baixava';

  @override
  String get dashPeakSpeed => 'Velocidade máxima';

  @override
  String get dashFastestToday => 'A mais alta de hoje';

  @override
  String get dashTimeLeft => 'Tempo restante';

  @override
  String get dashNone => 'Nenhum';

  @override
  String get dashNothingRunning => 'Nada em andamento';

  @override
  String dashRunning(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count em andamento',
      one: '$count em andamento',
    );
    return '$_temp0';
  }

  @override
  String dashWaiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count na fila',
      one: '$count na fila',
    );
    return '$_temp0';
  }

  @override
  String get dashSavedAtMost => 'Economizado, no máximo';

  @override
  String get dashBySplitting => 'Ao dividir os arquivos';

  @override
  String get dashConnections => 'Conexões';

  @override
  String dashEach(String speed) {
    return '$speed cada uma';
  }

  @override
  String get dashNoneOpen => 'Nenhuma aberta';

  @override
  String get dashTorrentPeers => 'Pares de torrent';

  @override
  String get dashNoTorrent => 'Nenhum torrent ativo';

  @override
  String dashInTorrents(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Em $count torrents',
      one: 'Em $count torrent',
    );
    return '$_temp0';
  }

  @override
  String get dashUploadedToday => 'Upload de hoje';

  @override
  String get dashToPeers => 'Para pares de torrent';

  @override
  String get dashShareRatio => 'Devolvido';

  @override
  String get dashSentPerReceived => 'Por 1 baixado';

  @override
  String get dashBusiestHour => 'Horário de pico';

  @override
  String get dashIn24Hours => 'Em 24 horas';

  @override
  String get dashAddedToday => 'Adicionados hoje';

  @override
  String dashInTheList(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count na lista',
      one: '$count na lista',
    );
    return '$_temp0';
  }

  @override
  String get dashOverTime => 'Baixado ao longo do tempo';

  @override
  String dashLastHours(String size) {
    return '$size nas últimas 24 horas';
  }

  @override
  String dashLastDays(String size) {
    return '$size nos últimos 7 dias';
  }

  @override
  String get dashRange24Hours => '24 horas';

  @override
  String get dashRange7Days => '7 dias';

  @override
  String get dashResults => 'Resultados';

  @override
  String get dashFinished => 'Concluídos';

  @override
  String get dashFailedOrStuck => 'Falharam ou travaram';

  @override
  String get dashNothingFinished => 'Nada concluído ainda';

  @override
  String get dashNothingStuck => 'Nada travado';

  @override
  String get dashSomeStuck => 'Alguns precisam de atenção';

  @override
  String get dashDownloadedAndLeft => 'Baixado e restante';

  @override
  String get dashDownloaded => 'Baixado';

  @override
  String get dashLeftToGo => 'Falta baixar';

  @override
  String get dashNothingLeft => 'Nada mais para baixar';

  @override
  String get dashWaitingForData => 'Aguardando dados';

  @override
  String dashAboutLeft(String time) {
    return 'Cerca de $time nessa velocidade';
  }

  @override
  String get dashAddedEachDay => 'Adicionados por dia';

  @override
  String get dashNothingAdded => 'Nada adicionado nos últimos 7 dias';

  @override
  String get dashKindVideo => 'Vídeos';

  @override
  String get dashKindMusic => 'Música';

  @override
  String get dashKindDocument => 'Documentos';

  @override
  String get dashKindArchive => 'Compactados';

  @override
  String get dashKindProgram => 'Programas';

  @override
  String get dashKindImage => 'Imagens';

  @override
  String get dashKindTorrent => 'Torrents';

  @override
  String get dashKindOther => 'Outros';

  @override
  String get dashWhenYouDownload => 'Quando você baixa';

  @override
  String get dashBrighterHours => 'Quanto mais clara a hora, mais dados';

  @override
  String get dashRidgeTitle => 'Velocidade nos últimos 10 minutos';

  @override
  String get dashRidgeNote => 'Mais alto, mais tempo nessa velocidade';

  @override
  String get dashRidgeEmpty => 'As cristas aparecem enquanto algo é baixado';

  @override
  String get dashWhereFrom => 'De onde veio';

  @override
  String get dashSitesEmpty => 'Os sites aparecem aqui';

  @override
  String get dashByNetwork => 'Por rede';

  @override
  String get dashNoNetwork => 'Nenhuma rede encontrada';

  @override
  String get dashBiggest => 'Maiores downloads';

  @override
  String get jobPageGone => 'Este download não existe mais';

  @override
  String get jobPageMoreTip => 'Mais';

  @override
  String get jobPageFinished => 'Concluído';

  @override
  String get jobPageStopped => 'Interrompido';

  @override
  String jobPagePausedAt(String percent) {
    return 'Pausado em $percent';
  }

  @override
  String get jobPageWaitingSlot => 'Aguardando uma vaga';

  @override
  String get jobPageChecking => 'Verificando o que já foi salvo';

  @override
  String get jobPageLookingForPeers => 'Procurando pessoas com o arquivo';

  @override
  String get jobPageConnecting => 'Conectando';

  @override
  String get jobPageDownloading => 'Baixando';

  @override
  String jobPageDoneOfTotal(String done, String total) {
    return '$done de $total';
  }

  @override
  String get jobPageSmallerGraph => 'Gráfico menor';

  @override
  String get jobPageBiggerGraph => 'Gráfico maior';

  @override
  String get jobPageWholeDownload => 'Download inteiro';

  @override
  String get jobPageLastMinute => 'Último minuto';

  @override
  String get jobPageTapForGraph => 'Toque para ver o gráfico';

  @override
  String get jobPageTimeLeft => 'Tempo restante';

  @override
  String get jobPageWorkingItOut => 'Calculando';

  @override
  String get jobPageNotRunning => 'Parado';

  @override
  String get jobPageSize => 'Tamanho';

  @override
  String get jobPageConnections => 'Conexões';

  @override
  String jobPageConnectionsOpen(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count abertas',
      one: '$count aberta',
    );
    return '$_temp0';
  }

  @override
  String get jobPageNetworks => 'Redes';

  @override
  String get jobPageNoneYet => 'Nenhuma ainda';

  @override
  String get jobPageServer => 'Servidor';

  @override
  String get jobPagePauseResume => 'Pausar e retomar';

  @override
  String get jobPageSupported => 'Disponível';

  @override
  String get jobPageStartsAgain => 'Recomeça do zero';

  @override
  String get jobPageLimit => 'Limite';

  @override
  String jobPageLimitDown(String speed) {
    return 'Download $speed';
  }

  @override
  String jobPageLimitUp(String speed) {
    return 'Upload $speed';
  }

  @override
  String get jobPageAdded => 'Adicionado';

  @override
  String get jobPagePlay => 'Reproduzir';

  @override
  String get jobPageOnTv => 'Na TV';

  @override
  String get jobPageSendToTv => 'Enviar para TV ou computador';

  @override
  String get jobPageSendTip => 'Enviar o arquivo para um app ou uma pessoa';

  @override
  String get jobPageTryAgain => 'Tentar de novo';

  @override
  String get jobPageForceStart => 'Forçar início';

  @override
  String get jobPageFindPeers => 'Procurar pares';

  @override
  String get jobPageFindPeersTip => 'Procurar pares de novo';

  @override
  String get jobPageSpeedLimitTitle => 'Limite de velocidade deste download';

  @override
  String get jobPageDownloadLimit => 'Limite de download';

  @override
  String get jobPageDownloadLimitNote => 'A velocidade máxima deste download';

  @override
  String get jobPageUploadLimit => 'Limite de upload';

  @override
  String get jobPageUploadLimitNote =>
      'Enquanto baixa, o celular também envia partes deste torrent para outras pessoas. Isso limita a velocidade de envio.';

  @override
  String get jobPageConnectionsNote =>
      'Para este download, divididas entre suas redes. Automático usa o número das Configurações.';

  @override
  String get jobPageConnectionsWheel => 'Conexões para este download';

  @override
  String get jobPagePeopleSharing => 'Pessoas com o arquivo';

  @override
  String get jobPageConnected => 'Conectadas';

  @override
  String get jobPageHaveItAll => 'Têm tudo';

  @override
  String get jobPageKnown => 'Conhecidas';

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
  String get jobPageNoOneYet => 'Ninguém conectado ainda';

  @override
  String get jobPageGeoNote =>
      'Países segundo a DB-IP, consultados neste celular';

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
  String get jobMenuSpeedLimit => 'Limite de velocidade';

  @override
  String get jobMenuPlayOrOpen => 'Reproduzir ou abrir';

  @override
  String get jobMenuCopyLink => 'Copiar link';

  @override
  String get jobMenuLinkCopied => 'Link copiado';

  @override
  String get jobMenuDetails => 'Detalhes';

  @override
  String get jobMenuRemoveTitle => 'Remover este download?';

  @override
  String get jobMenuRemoveKeepOrDelete =>
      'Você pode manter o arquivo no celular ou excluí-lo também.';

  @override
  String get jobMenuRemovePartDeleted => 'A parte já baixada será excluída.';

  @override
  String get jobMenuKeepFile => 'Manter arquivo';

  @override
  String get jobMenuDeleteFile => 'Excluir arquivo';

  @override
  String get jobRowPaused => 'Pausado';

  @override
  String get jobRowWaiting => 'Na fila';

  @override
  String get jobRowTorrent => 'Torrent';

  @override
  String get jobRowVideoSite => 'Site de vídeo';

  @override
  String get jobRowGettingDetails => 'Obtendo os detalhes do torrent';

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
  String get jobPartsPhone => 'Celular';

  @override
  String jobPartsFiles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Arquivos  $count',
      one: 'Arquivos  $count',
    );
    return '$_temp0';
  }

  @override
  String get historyStart => 'Início';

  @override
  String get historyFastest => 'Máxima';

  @override
  String historyRan(String time) {
    return 'Durou $time';
  }

  @override
  String get historyTitle => 'Histórico de velocidade';

  @override
  String get historyTapOne => 'Toque em um para ver o gráfico';

  @override
  String historyAtBest(String speed) {
    return 'Até $speed';
  }

  @override
  String get flowCardReady => 'Pronto quando você quiser';

  @override
  String flowCardWaiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count na fila',
      one: '$count na fila',
    );
    return '$_temp0';
  }

  @override
  String get flowCardIdle => 'Nenhum download ativo';

  @override
  String flowCardDownloading(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count baixando',
      one: '$count baixando',
    );
    return '$_temp0';
  }

  @override
  String flowCardTimeLeft(String time) {
    return '$time para terminar';
  }

  @override
  String flowCardUp(String speed) {
    return 'upload $speed';
  }

  @override
  String get flowCardSpeed => 'Velocidade';

  @override
  String get flowCardLeftToGet => 'Falta baixar';

  @override
  String flowCardNetworks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Redes',
      one: 'Rede',
    );
    return '$_temp0';
  }

  @override
  String get downloadsFilterAll => 'Todos';

  @override
  String get downloadsFilterActive => 'Ativos';

  @override
  String get downloadsFilterDone => 'Concluídos';

  @override
  String get downloadsFilterVideos => 'Vídeos';

  @override
  String get downloadsFilterMusic => 'Música';

  @override
  String get downloadsFilterOther => 'Outros';

  @override
  String get downloadsPasteHint => 'Cole um link para baixar';

  @override
  String get downloadsPasteLinkTip => 'Colar link';

  @override
  String get downloadsAddTip => 'Adicionar download';

  @override
  String downloadsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count downloads',
      one: '$count download',
    );
    return '$_temp0';
  }

  @override
  String get downloadsPauseAll => 'Pausar tudo';

  @override
  String get downloadsResumeAll => 'Retomar tudo';

  @override
  String get downloadsEmptyTitle => 'Nada aqui ainda';

  @override
  String get downloadsEmptyFilteredTitle => 'Nada nesta lista';

  @override
  String get downloadsEmptyBody =>
      'Cole um link ou compartilhe um de qualquer app. Segure um download para ver todas as opções.';

  @override
  String get downloadsEmptyFilteredBody =>
      'Os downloads deste tipo aparecem aqui.';

  @override
  String get dashboardNothingRunning => 'Nada em andamento';

  @override
  String get dashboardRunningNow => 'Em andamento';

  @override
  String get dashboardNotFinished => 'Ainda não concluídos';

  @override
  String get dashboardAllDownloads => 'Todos os downloads';

  @override
  String get dashboardEmptyNoDownloads =>
      'Adicione um link, compartilhe um de qualquer app ou abra um link Magnet.';

  @override
  String get dashboardAllFinished => 'Todos os downloads foram concluídos.';

  @override
  String get dashboardAddTitle => 'Adicionar download';

  @override
  String get dashboardAddSubtitle =>
      'Um link, um link Magnet ou um arquivo .torrent';

  @override
  String get dashboardPasteLinkTip => 'Colar link';

  @override
  String get dashboardDownloadedToday => 'Baixado hoje';

  @override
  String dashboardFilesFinished(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Arquivos concluídos',
      one: 'Arquivo concluído',
    );
    return '$_temp0';
  }

  @override
  String get dashboardFastestLastMinute => 'Máxima no último minuto';

  @override
  String get shellTorrentAdded => 'Torrent adicionado';

  @override
  String get shellTabDashboard => 'Painel';

  @override
  String get shellTabDownloads => 'Downloads';

  @override
  String get shellTabSpeedTest => 'Teste de velocidade';

  @override
  String get widgetsFileTag => 'ARQ';

  @override
  String get chartNow => 'Agora';

  @override
  String get gaugeOneGigabit => '1G';

  @override
  String get storeUnnamedDownload => 'Download';

  @override
  String get nativePhoneName => 'Celular';

  @override
  String notificationDownloadingName(String name) {
    return 'Baixando $name';
  }

  @override
  String notificationDownloadingFiles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Baixando $count arquivos',
      one: 'Baixando $count arquivo',
    );
    return '$_temp0';
  }

  @override
  String notificationWaiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count na fila',
      one: '$count na fila',
    );
    return '$_temp0';
  }

  @override
  String notificationPaused(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pausados',
      one: '$count pausado',
    );
    return '$_temp0';
  }

  @override
  String get notificationFinished => 'Downloads concluídos';

  @override
  String get notificationTapToOpen => 'Toque para abrir';

  @override
  String notificationTimeLeft(String time) {
    return '$time para terminar';
  }

  @override
  String get notificationPauseAll => 'Pausar tudo';

  @override
  String get notificationResumeAll => 'Retomar tudo';

  @override
  String get notificationChannelProgress => 'Downloads';

  @override
  String get notificationChannelProgressAbout => 'Progresso dos downloads';

  @override
  String get notificationChannelDone => 'Concluídos';

  @override
  String get notificationChannelDoneAbout => 'Quando os downloads terminam';

  @override
  String get settingsGroupDownloads => 'Downloads';

  @override
  String get settingsDownloadFolder => 'Pasta de downloads';

  @override
  String get settingsSpeedLimit => 'Limite de velocidade';

  @override
  String settingsLimitEach(String speed) {
    return '$speed em cada download';
  }

  @override
  String settingsLimitAll(String speed) {
    return '$speed para todos os downloads';
  }

  @override
  String get settingsConnections => 'Conexões';

  @override
  String settingsConnsValue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count em cada rede',
      one: '$count em cada rede',
    );
    return '$_temp0';
  }

  @override
  String get settingsDownloadsAtOnce => 'Downloads ao mesmo tempo';

  @override
  String settingsAtOnceValue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ao mesmo tempo',
      one: '$count por vez',
    );
    return '$_temp0';
  }

  @override
  String get settingsNetworks => 'Redes';

  @override
  String get settingsNetworksBoth => 'Wi-Fi e dados móveis juntos';

  @override
  String get settingsGroupApp => 'App';

  @override
  String get settingsNotifications => 'Notificações';

  @override
  String get settingsNotifyAll => 'Progresso e downloads concluídos';

  @override
  String get settingsNotifyProgressOnly => 'Só o progresso';

  @override
  String get settingsTheme => 'Tema';

  @override
  String get settingsThemeLight => 'Claro';

  @override
  String get settingsThemeBlack => 'Preto';

  @override
  String get settingsSpeedHistory => 'Histórico de velocidade';

  @override
  String get settingsSpeedHistoryValue =>
      'O gráfico de cada download, salvo só neste celular';

  @override
  String get settingsCopiedLinks => 'Links copiados';

  @override
  String get settingsCopiedLinksValue => 'Ir para Adicionar com o link copiado';

  @override
  String get settingsGroupTools => 'Ferramentas';

  @override
  String get settingsSpeedTest => 'Teste de velocidade';

  @override
  String get settingsSpeedTestValue => 'Todas as redes juntas ou uma só';

  @override
  String get settingsYourComputer => 'Seu computador';

  @override
  String get settingsYourComputerValue =>
      'Envie links para o Rustium no seu computador';

  @override
  String get settingsGroupVideoSites => 'Sites de vídeo';

  @override
  String get settingsAbout => 'Sobre';

  @override
  String get settingsAboutValue => 'Versão, rustium.app, o que vem por aí';

  @override
  String get settingsClearHistoryTitle => 'Limpar o histórico de velocidade?';

  @override
  String get settingsClearHistoryBody =>
      'O gráfico de cada download será excluído deste celular. Seus downloads continuam.';

  @override
  String get settingsThisPhone => 'Este celular';

  @override
  String get settingsVideoUpdating => 'Atualizando o suporte a vídeo';

  @override
  String get settingsVideoUpdate => 'Atualizar o suporte a vídeo';

  @override
  String get settingsVideoUpdateValue =>
      'Os sites mudam com frequência. Atualize quando um parar de funcionar.';

  @override
  String get settingsVideoUpToDate => 'Atualizado';

  @override
  String settingsVideoUpdateFailed(String error) {
    return 'Não foi possível atualizar: $error';
  }

  @override
  String get settingsFolderSavedIn => 'Os arquivos são salvos em';

  @override
  String get settingsFolderPublicNote =>
      'Você os encontra no app Arquivos, em Downloads > Rustium. Fotos e vídeos também aparecem na sua galeria.';

  @override
  String get settingsFolderPrivateNote =>
      'Este celular guarda os arquivos na pasta do próprio app. Use Enviar em um download concluído para levá-lo a outro lugar.';

  @override
  String get settingsNotifyProgress => 'Progresso';

  @override
  String get settingsNotifyProgressValue =>
      'Sempre visível durante o download, para o celular continuar baixando com o app fechado';

  @override
  String get settingsNotifyDone => 'Quando os downloads terminam';

  @override
  String get settingsNotifyPhoneSettings =>
      'Configurações de notificação do celular';

  @override
  String get tuningLimitSubtitle =>
      'Deixe espaço para ligações e o resto do celular';

  @override
  String get tuningNoLimitNote =>
      'Os downloads vão tão rápido quanto suas redes permitirem';

  @override
  String get tuningEachTitle => 'Cada download';

  @override
  String get tuningEachNote =>
      'Todos os downloads têm o mesmo limite. Para mudar um, abra a tela dele.';

  @override
  String get tuningAllTitle => 'Todos os downloads juntos';

  @override
  String get tuningAllNote => 'Um limite dividido entre todos os downloads';

  @override
  String get tuningLimitEach => 'Limite para cada download';

  @override
  String get tuningLimitAll => 'Limite para todos os downloads';

  @override
  String tuningLimitUnits(String kb, String mb) {
    return '$kb ou $mb, as mesmas unidades das velocidades que você vê';
  }

  @override
  String get tuningUploadTitle => 'Limite de upload para torrents';

  @override
  String get tuningUploadNote =>
      'Enquanto um torrent é baixado, o celular também envia partes dele para outras pessoas. Isso limita a velocidade de envio.';

  @override
  String get tuningConnsSubtitle => 'Partes baixadas ao mesmo tempo';

  @override
  String get tuningConnsBody =>
      'Um download da web é dividido em partes baixadas por várias conexões ao mesmo tempo, em todas as redes que você usa. Mais pode ser mais rápido, mas alguns servidores aceitam poucas.';

  @override
  String get tuningConnsCardTitle => 'Em cada rede';

  @override
  String tuningConnsNote(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'No máximo $count no total. Os downloads em andamento aplicam isso na próxima reconexão.',
      one:
          'No máximo $count no total. Os downloads em andamento aplicam isso na próxima reconexão.',
    );
    return '$_temp0';
  }

  @override
  String get tuningConnsTypeTitle => 'Conexões em cada rede';

  @override
  String tuningConnsStart(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count é o valor inicial.',
      one: '$count é o valor inicial.',
    );
    return '$_temp0';
  }

  @override
  String get tuningAtOnceSubtitle => 'Os outros esperam a vez';

  @override
  String get tuningAtOnceBody =>
      'Os downloads além desse número esperam na fila e começam quando outros terminam. Segure um download e escolha Forçar início para pular a fila.';

  @override
  String get tuningAtOnceCardTitle => 'Baixar ao mesmo tempo';

  @override
  String get tuningAtOnceNote =>
      'Vale na hora. Toque no número para digitar um.';

  @override
  String get aboutVisit => 'Visitar rustium.app';

  @override
  String get aboutVisitTip => 'Abre rustium.app no seu navegador';

  @override
  String get aboutVersion => 'Versão';

  @override
  String get aboutEdition => 'Edição';

  @override
  String get aboutEditionFull => 'Completa: web, torrents e sites de vídeo';

  @override
  String get aboutEditionPlay => 'Google Play: web e torrents';

  @override
  String get aboutEditionIphone =>
      'iPhone: downloads da web, seu computador, AirPlay';

  @override
  String get aboutOpenSource => 'Gratuito e de código aberto';

  @override
  String get aboutOpenSourceValue => 'Apache-2.0. Feito em Rust.';

  @override
  String get aboutPrivate => 'Privado';

  @override
  String get aboutPrivateValue =>
      'Nada sobre você é coletado ou enviado para lugar nenhum.';

  @override
  String get aboutPeerCountries => 'Países dos pares';

  @override
  String get aboutPeerCountriesValue =>
      'IP to Country Lite da DB-IP (db-ip.com), CC BY 4.0';

  @override
  String get aboutLicences => 'Licenças de código aberto';

  @override
  String get aboutComingNext => 'Em breve';

  @override
  String get aboutNextBody =>
      'O próximo app da família. Acompanhe em rustium.app.';

  @override
  String get networksSubtitle =>
      'Cada download usa todas as redes que você deixar ativadas';

  @override
  String get networksTotalCaption => 'Todas as redes juntas agora';

  @override
  String get networksNotConnected => 'Não conectado';

  @override
  String get networksStarting => 'Ativando';

  @override
  String get networksMobileOff => 'Desativados, ative abaixo';

  @override
  String get networksEthernetHint => 'Conecte um adaptador Ethernet USB-C';

  @override
  String get networksMobileWithWifi => 'Dados móveis com Wi-Fi';

  @override
  String get networksMobileWithWifiBody =>
      'Mantém os dados móveis ativos junto com o Wi-Fi para que os dois baixem seus arquivos. Consome seu plano de dados.';

  @override
  String get networksNoMobileData => 'Este celular não tem dados móveis.';

  @override
  String get networksStopMobile => 'Parar de usar dados móveis';

  @override
  String get networksUseMobileToo => 'Usar dados móveis também';

  @override
  String get networksFootnote =>
      'Um celular se conecta a uma rede Wi-Fi por vez, então duas redes Wi-Fi não podem dividir um download. Wi-Fi, dados móveis e Ethernet podem.';

  @override
  String networksStopUsing(String network) {
    return 'Parar de usar $network';
  }

  @override
  String networksUse(String network) {
    return 'Usar $network';
  }

  @override
  String get speedPickerTypeSpeed => 'Digite uma velocidade';

  @override
  String get speedPickerLimitOn => 'Limite ativado';

  @override
  String get speedPickerHintOn =>
      'Gire as rodas ou toque no número para digitar um valor.';

  @override
  String get speedPickerHintOff =>
      'Ative o limite para definir uma velocidade.';

  @override
  String wheelNumberRange(String min, String max) {
    return 'Um número de $min a $max';
  }

  @override
  String get wheelTypeNumber => 'Digite um número';

  @override
  String get shareTitle => 'Compartilhe sua velocidade';

  @override
  String get shareSubtitle => 'Uma imagem para seu story ou feed';

  @override
  String get shareShape => 'Formato';

  @override
  String get shareStory => 'Story';

  @override
  String get shareSquare => 'Quadrado';

  @override
  String get shareResults => 'Resultados na imagem';

  @override
  String get shareEvery => 'Todos os resultados';

  @override
  String get shareAllTogether => 'Todas juntas';

  @override
  String get shareAllNetworks => 'Todas as redes juntas';

  @override
  String get shareSpeedTest => 'Teste de velocidade';

  @override
  String get shareMaking => 'Criando a imagem';

  @override
  String get shareButtonTip => 'Compartilhar em redes sociais ou em um chat';

  @override
  String shareFailed(String error) {
    return 'Não foi possível criar a imagem: $error';
  }

  @override
  String get speedTestTitle => 'Teste de velocidade';

  @override
  String get speedTestSubtitle => 'A velocidade real das suas redes';

  @override
  String get speedTestAllTogether => 'Todas juntas';

  @override
  String get speedTestChooseHow => 'Escolha como testar e comece';

  @override
  String get speedTestTapStart => 'Toque em Iniciar para medir';

  @override
  String speedTestResult(String network) {
    return 'Resultado: $network';
  }

  @override
  String speedTestSpeedForDownloads(String speed) {
    return '$speed para downloads';
  }

  @override
  String speedTestMobileDataUse(int megabytes) {
    String _temp0 = intl.Intl.pluralLogic(
      megabytes,
      locale: localeName,
      other: 'O teste com dados móveis usa até $megabytes MB do seu plano.',
    );
    return '$_temp0';
  }

  @override
  String get speedTestStop => 'Parar';

  @override
  String get speedTestStopTip => 'Parar o teste';

  @override
  String get speedTestStart => 'Iniciar';

  @override
  String get speedTestAgain => 'Testar de novo';

  @override
  String get speedTestStartTip => 'Iniciar o teste';

  @override
  String get speedTestShare => 'Compartilhar resultado';

  @override
  String get speedTestShareTip => 'Compartilhar como imagem';

  @override
  String get speedTestFootnote =>
      'Medido nos servidores de teste de velocidade da Cloudflare. Os resultados dependem do celular, do armazenamento dele e da hora do dia.';

  @override
  String get speedTestEveryNetwork => 'Todas as redes';

  @override
  String get speedTestEveryNetworkSub =>
      'Cada uma sozinha, depois todas juntas';

  @override
  String get speedTestOneNetwork => 'Uma rede';

  @override
  String get speedTestOneNetworkSub => 'Escolha qual';

  @override
  String speedTestJump(int percent) {
    return '+$percent% sobre a melhor rede sozinha';
  }

  @override
  String get speedTestForDownloads => 'Para downloads';

  @override
  String get speedTestNoInternet =>
      'Não foi possível acessar a internet nesta rede.';

  @override
  String addCouldNotReadVideo(String error) {
    return 'Não foi possível ler este vídeo: $error';
  }

  @override
  String get addVideoTitle => 'Vídeo';

  @override
  String get addTitle => 'Adicionar download';

  @override
  String get addWayLink => 'Link';

  @override
  String get addWayLinkFilesVideos => 'Arquivos e vídeos';

  @override
  String get addWayLinkAnyFile => 'Qualquer arquivo';

  @override
  String get addWayMagnet => 'Magnet';

  @override
  String get addWayTorrentFile => 'Arquivo torrent';

  @override
  String get addHintTorrent => 'Um torrent. É baixado de quem tem o arquivo.';

  @override
  String get addHintMagnet => 'Cole um link que começa com magnet:';

  @override
  String get addHintWebFile =>
      'Um arquivo na web. É baixado por várias conexões ao mesmo tempo.';

  @override
  String get addReadingVideo => 'Lendo o vídeo';

  @override
  String get addHintVideoPage =>
      'Uma página de vídeo. Escolha uma qualidade abaixo.';

  @override
  String get addHintPageNotFile =>
      'Isto é uma página, não um arquivo. A própria página será salva.';

  @override
  String get addHintMovedToMagnet =>
      'Isso é um link Magnet: ele foi para Magnet.';

  @override
  String get addHintLinks => 'Os links começam com https://';

  @override
  String get addPasteLink => 'Colar link';

  @override
  String get addWorking => 'Processando';

  @override
  String get addChooseTorrent => 'Escolha um arquivo .torrent';

  @override
  String get addChooseTorrentSub =>
      'De Downloads, Arquivos ou qualquer app que guarde arquivos';

  @override
  String get addOpenFromOtherApp =>
      'Você também pode abrir um arquivo .torrent em outro app: o Rustium aparece lá.';

  @override
  String get addFormatBest => 'Melhor';

  @override
  String get addFormatBestSub => 'Qualidade máxima';

  @override
  String get addFormatAudio => 'Só áudio';

  @override
  String get addFormatAudioSub => 'Som, sem imagem';

  @override
  String computerSentTo(String name) {
    return 'Enviado para $name';
  }

  @override
  String get computerTitle => 'Seu computador';

  @override
  String get computerSubtitle => 'Envie links para o Rustium no seu computador';

  @override
  String get computerForget => 'Esquecer este computador';

  @override
  String get computerNeedsUpdate =>
      'Isso requer a próxima atualização do Rustium Downloader no seu computador. Quando ela sair, o pareamento leva poucos segundos.';

  @override
  String get computerStep1 =>
      'No computador, abra o Rustium Downloader, clique em Seu celular e depois em Parear um celular.';

  @override
  String get computerStep1Sub =>
      'Mac ou Windows, no mesmo Wi-Fi que este celular.';

  @override
  String get computerStep2 => 'Um código aparece.';

  @override
  String get computerStep2Sub => 'O código vale uma vez, por 10 minutos.';

  @override
  String get computerStep3 =>
      'Aponte a câmera do celular para ele e toque no link que aparecer.';

  @override
  String get computerStep3Sub =>
      'O Rustium abre aqui e os dois ficam pareados. Nada passa pela internet.';

  @override
  String get computerPastePairingLink => 'Ou cole o link de pareamento';

  @override
  String get computerPair => 'Parear';

  @override
  String get computerConnecting => 'Conectando';

  @override
  String computerDownloadingCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count baixando',
      one: '$count baixando',
    );
    return '$_temp0';
  }

  @override
  String get computerSendLinkHint => 'Envie um link para o computador';

  @override
  String get computerPasteLink => 'Colar link';

  @override
  String get computerSending => 'Enviando';

  @override
  String get computerSendTip => 'Enviar para o computador';

  @override
  String get computerOnTheComputer => 'No computador';

  @override
  String computerSizeOf(String done, String total) {
    return '$done de $total';
  }

  @override
  String computerTimeLeft(String time) {
    return '$time para terminar';
  }

  @override
  String get computerPauseTip => 'Pausar no computador';

  @override
  String get computerResumeTip => 'Retomar no computador';

  @override
  String tvDidNotStart(String error) {
    return 'Essa TV não iniciou a reprodução: $error';
  }

  @override
  String get tvTitle => 'Enviar para uma tela';

  @override
  String get tvLooking => 'Procurando TVs no seu Wi-Fi';

  @override
  String get tvFound => 'TVs no seu Wi-Fi';

  @override
  String get tvExplainer =>
      'Smart TVs, Fire TV e outras telas que reproduzem pela rede aparecem aqui.';

  @override
  String get tvStopTip => 'Parar nesta TV';

  @override
  String get tvStop => 'Parar';

  @override
  String tvPlayOn(String name) {
    return 'Reproduzir em $name';
  }

  @override
  String get tvPlay => 'Reproduzir';

  @override
  String get tvOtherDevice => 'Um notebook, tablet ou outro celular';

  @override
  String get tvScanOrType =>
      'Escaneie o código com a câmera do outro dispositivo ou digite o link no navegador dele. Os dois precisam estar neste Wi-Fi.';

  @override
  String get tvTypeExactly => 'Digite exatamente assim, começando com http://';

  @override
  String get tvCopyLink => 'Copiar link';

  @override
  String get tvLinkCopied => 'Link copiado';

  @override
  String get tvSendLink => 'Enviar link';

  @override
  String get tvSendLinkTip => 'Enviar o link para outro dispositivo';

  @override
  String get addLookForVideo => 'Procurar um vídeo nesta página';

  @override
  String get addLookForVideoTip =>
      'Perguntar ao yt-dlp se esta página tem um vídeo que ele consegue baixar';

  @override
  String get addSubtitles => 'Legendas';

  @override
  String get addSubtitlesOff => 'Desativadas';

  @override
  String get addSubtitlesOffTip => 'Sem legendas';

  @override
  String get addSubtitlesAutoTip =>
      'Criadas pelo reconhecimento de fala do site';

  @override
  String get addSubtitlesFileTip => 'Incluídas no arquivo de vídeo';

  @override
  String get addFormatMp3Tip => 'Só áudio, em arquivo mp3';

  @override
  String get addFormatM4aTip =>
      'Só áudio, em arquivo m4a (sem perda de qualidade)';

  @override
  String get settingsJustAsk => 'É só perguntar';

  @override
  String get settingsJustAskValue => 'Só são aceitos comandos em inglês';

  @override
  String get computerNoAnswer =>
      'O computador não respondeu. Ele está no mesmo Wi-Fi, com o Rustium Downloader aberto?';

  @override
  String get computerForgotten =>
      'O computador não reconhece mais este celular. Pareie de novo.';

  @override
  String get computerNeedsNewer =>
      'Atualize o Rustium Downloader no computador para usar isto.';

  @override
  String get computerNotACode =>
      'Este não é um código de pareamento do Rustium.';

  @override
  String get computerPhoneTooOld =>
      'Atualize o Rustium Downloader neste celular para pareá-lo com este computador.';

  @override
  String get computerRememberHint =>
      'Para manter o pareamento depois de fechar o Rustium Downloader no computador, marque Lembrar este celular lá antes de escanear.';

  @override
  String get streamPickTitle => 'Escolha o que transmitir';

  @override
  String get streamPickNone => 'Nada escolhido ainda';

  @override
  String streamPicked(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count arquivos escolhidos, reproduzidos nesta ordem',
      one: '$count arquivo escolhido, reproduzido nesta ordem',
    );
    return '$_temp0';
  }

  @override
  String get streamSelectedVideo => '1 vídeo selecionado';

  @override
  String get streamSelectedSong => '1 música selecionada';

  @override
  String get streamSelectedFile => '1 arquivo selecionado';

  @override
  String streamSelectedPhotos(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fotos selecionadas',
      one: '$count foto selecionada',
    );
    return '$_temp0';
  }

  @override
  String get streamStartVideo => 'Transmitir vídeo';

  @override
  String get streamStartSong => 'Transmitir música';

  @override
  String get streamStartFile => 'Transmitir arquivo';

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
      other: 'Transmitir $count arquivos',
      one: 'Transmitir $count arquivo',
    );
    return '$_temp0';
  }

  @override
  String get streamStartTip => 'Começar a transmitir';

  @override
  String get streamCancel => 'Cancelar';

  @override
  String get streamCancelTip => 'Sair do modo de transmissão';

  @override
  String streamShareFileFailed(String name) {
    return 'Não foi possível transmitir $name';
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
      other: '$count arquivos',
      one: '$count arquivo',
    );
    return '$_temp0';
  }

  @override
  String get streamStart => 'Transmitir';

  @override
  String get streamPickHint =>
      'Toque no que quer tocar numa TV ou outra tela, na ordem que preferir. Toque de novo para tirar.';
}
