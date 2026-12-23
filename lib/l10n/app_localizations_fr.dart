// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get languageName => 'Français';

  @override
  String get decimalPoint => ',';

  @override
  String get unitB => 'o';

  @override
  String get unitKB => 'Ko';

  @override
  String get unitMB => 'Mo';

  @override
  String get unitGB => 'Go';

  @override
  String get unitTB => 'To';

  @override
  String perSecond(String unit) {
    return '$unit/s';
  }

  @override
  String get unitMbps => 'Mbit/s';

  @override
  String get unitMs => 'ms';

  @override
  String get unknownSize => 'Taille inconnue';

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
  String get agoJustNow => 'À l\'instant';

  @override
  String agoMinutes(int m) {
    return 'Il y a $m min';
  }

  @override
  String agoHours(int h) {
    return 'Il y a $h h';
  }

  @override
  String get agoYesterday => 'Hier';

  @override
  String agoDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Il y a $count jours',
      one: 'Il y a $count jour',
    );
    return '$_temp0';
  }

  @override
  String get commonCancel => 'Annuler';

  @override
  String get commonBack => 'Retour';

  @override
  String get commonSet => 'Valider';

  @override
  String get commonClear => 'Effacer';

  @override
  String get commonDone => 'OK';

  @override
  String get commonSettings => 'Paramètres';

  @override
  String get commonNoLimit => 'Sans limite';

  @override
  String get commonAuto => 'Auto';

  @override
  String get commonOpen => 'Ouvrir';

  @override
  String get commonSend => 'Envoyer';

  @override
  String get commonShare => 'Partager';

  @override
  String get commonRemove => 'Retirer';

  @override
  String get commonPause => 'Suspendre';

  @override
  String get commonResume => 'Reprendre';

  @override
  String get commonAdd => 'Ajouter';

  @override
  String get commonPaste => 'Coller';

  @override
  String get commonWifi => 'Wi-Fi';

  @override
  String get commonMobileData => 'Données mobiles';

  @override
  String get commonEthernet => 'Ethernet';

  @override
  String get commonDownload => 'Téléchargement';

  @override
  String get addDownloadButton => 'Télécharger';

  @override
  String percentValue(int n) {
    return '$n %';
  }

  @override
  String get commonUpload => 'Upload';

  @override
  String get commonPing => 'Ping';

  @override
  String get settingsLanguage => 'Langue';

  @override
  String get settingsLanguageSystem => 'Langue du téléphone';

  @override
  String get dashToday => 'Aujourd\'hui';

  @override
  String dashIn(String time) {
    return 'En $time';
  }

  @override
  String get dashLast7Days => '7 derniers jours';

  @override
  String dashOnDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count jours actifs',
      one: '$count jour actif',
    );
    return '$_temp0';
  }

  @override
  String get dashAverageSpeed => 'Vitesse moyenne';

  @override
  String get dashWhileBusy => 'Aujourd\'hui, en activité';

  @override
  String get dashPeakSpeed => 'Vitesse de pointe';

  @override
  String get dashFastestToday => 'Record du jour';

  @override
  String get dashTimeLeft => 'Temps restant';

  @override
  String get dashNone => 'Aucun';

  @override
  String get dashNothingRunning => 'Rien en cours';

  @override
  String dashRunning(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count en cours',
      one: '$count en cours',
    );
    return '$_temp0';
  }

  @override
  String dashWaiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count en attente',
      one: '$count en attente',
    );
    return '$_temp0';
  }

  @override
  String get dashSavedAtMost => 'Temps gagné, au plus';

  @override
  String get dashBySplitting => 'En découpant les fichiers';

  @override
  String get dashConnections => 'Connexions';

  @override
  String dashEach(String speed) {
    return '$speed chacune';
  }

  @override
  String get dashNoneOpen => 'Aucune ouverte';

  @override
  String get dashTorrentPeers => 'Pairs des torrents';

  @override
  String get dashNoTorrent => 'Aucun torrent en cours';

  @override
  String dashInTorrents(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Dans $count torrents',
      one: 'Dans $count torrent',
    );
    return '$_temp0';
  }

  @override
  String get dashUploadedToday => 'Upload du jour';

  @override
  String get dashToPeers => 'Vers les pairs';

  @override
  String get dashShareRatio => 'Rendu';

  @override
  String get dashSentPerReceived => 'Pour 1 téléchargé';

  @override
  String get dashBusiestHour => 'Heure la plus active';

  @override
  String get dashIn24Hours => 'Sur 24 heures';

  @override
  String get dashAddedToday => 'Ajoutés aujourd\'hui';

  @override
  String dashInTheList(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dans la liste',
      one: '$count dans la liste',
    );
    return '$_temp0';
  }

  @override
  String get dashOverTime => 'Téléchargé au fil du temps';

  @override
  String dashLastHours(String size) {
    return '$size sur les 24 dernières heures';
  }

  @override
  String dashLastDays(String size) {
    return '$size sur les 7 derniers jours';
  }

  @override
  String get dashRange24Hours => '24 heures';

  @override
  String get dashRange7Days => '7 jours';

  @override
  String get dashResults => 'Résultats';

  @override
  String get dashFinished => 'Terminés';

  @override
  String get dashFailedOrStuck => 'En échec ou bloqués';

  @override
  String get dashNothingFinished => 'Rien de terminé pour l\'instant';

  @override
  String get dashNothingStuck => 'Rien n\'est bloqué';

  @override
  String get dashSomeStuck => 'Certains sont à vérifier';

  @override
  String get dashDownloadedAndLeft => 'Téléchargé et restant';

  @override
  String get dashDownloaded => 'Téléchargé';

  @override
  String get dashLeftToGo => 'Restant';

  @override
  String get dashNothingLeft => 'Plus rien à télécharger';

  @override
  String get dashWaitingForData => 'En attente de données';

  @override
  String dashAboutLeft(String time) {
    return 'Environ $time à cette vitesse';
  }

  @override
  String get dashAddedEachDay => 'Ajoutés par jour';

  @override
  String get dashNothingAdded => 'Rien d\'ajouté ces 7 derniers jours';

  @override
  String get dashKindVideo => 'Vidéos';

  @override
  String get dashKindMusic => 'Musique';

  @override
  String get dashKindDocument => 'Documents';

  @override
  String get dashKindArchive => 'Archives';

  @override
  String get dashKindProgram => 'Programmes';

  @override
  String get dashKindImage => 'Images';

  @override
  String get dashKindTorrent => 'Torrents';

  @override
  String get dashKindOther => 'Autres';

  @override
  String get dashWhenYouDownload => 'Quand vous téléchargez';

  @override
  String get dashBrighterHours => 'Heures plus claires : plus de données';

  @override
  String get dashRidgeTitle => 'Vitesse sur les 10 dernières minutes';

  @override
  String get dashRidgeNote => 'Hauteur : temps passé à cette vitesse';

  @override
  String get dashRidgeEmpty =>
      'Les crêtes apparaissent pendant un téléchargement';

  @override
  String get dashWhereFrom => 'Provenance';

  @override
  String get dashSitesEmpty => 'Les sites s\'affichent ici';

  @override
  String get dashByNetwork => 'Par réseau';

  @override
  String get dashNoNetwork => 'Aucun réseau trouvé';

  @override
  String get dashBiggest => 'Plus gros téléchargements';

  @override
  String get jobPageGone => 'Ce téléchargement n\'existe plus';

  @override
  String get jobPageMoreTip => 'Plus d\'options';

  @override
  String get jobPageFinished => 'Terminé';

  @override
  String get jobPageStopped => 'Arrêté';

  @override
  String jobPagePausedAt(String percent) {
    return 'Suspendu à $percent';
  }

  @override
  String get jobPageWaitingSlot => 'En attente d\'une place libre';

  @override
  String get jobPageChecking => 'Vérification des données';

  @override
  String get jobPageLookingForPeers => 'Recherche de pairs';

  @override
  String get jobPageConnecting => 'Connexion en cours';

  @override
  String get jobPageDownloading => 'Téléchargement en cours';

  @override
  String jobPageDoneOfTotal(String done, String total) {
    return '$done sur $total';
  }

  @override
  String get jobPageSmallerGraph => 'Réduire le graphique';

  @override
  String get jobPageBiggerGraph => 'Agrandir le graphique';

  @override
  String get jobPageWholeDownload => 'Tout le téléchargement';

  @override
  String get jobPageLastMinute => 'Dernière minute';

  @override
  String get jobPageTapForGraph => 'Voir le graphique';

  @override
  String get jobPageTimeLeft => 'Temps restant';

  @override
  String get jobPageWorkingItOut => 'Calcul en cours';

  @override
  String get jobPageNotRunning => 'À l\'arrêt';

  @override
  String get jobPageSize => 'Taille';

  @override
  String get jobPageConnections => 'Connexions';

  @override
  String jobPageConnectionsOpen(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ouvertes',
      one: '$count ouverte',
    );
    return '$_temp0';
  }

  @override
  String get jobPageNetworks => 'Réseaux';

  @override
  String get jobPageNoneYet => 'Aucun pour l\'instant';

  @override
  String get jobPageServer => 'Serveur';

  @override
  String get jobPagePauseResume => 'Suspendre et reprendre';

  @override
  String get jobPageSupported => 'Pris en charge';

  @override
  String get jobPageStartsAgain => 'Recommence à zéro';

  @override
  String get jobPageLimit => 'Limite';

  @override
  String jobPageLimitDown(String speed) {
    return 'Téléchargement $speed';
  }

  @override
  String jobPageLimitUp(String speed) {
    return 'Upload $speed';
  }

  @override
  String get jobPageAdded => 'Ajouté';

  @override
  String get jobPagePlay => 'Lire';

  @override
  String get jobPageOnTv => 'Sur la TV';

  @override
  String get jobPageSendToTv => 'Envoyer vers une TV ou un ordinateur';

  @override
  String get jobPageSendTip => 'Envoyer le fichier à une appli ou une personne';

  @override
  String get jobPageTryAgain => 'Réessayer';

  @override
  String get jobPageForceStart => 'Forcer le démarrage';

  @override
  String get jobPageFindPeers => 'Chercher des pairs';

  @override
  String get jobPageFindPeersTip => 'Relancer la recherche de pairs';

  @override
  String get jobPageSpeedLimitTitle => 'Limite de vitesse de ce téléchargement';

  @override
  String get jobPageDownloadLimit => 'Limite de téléchargement';

  @override
  String get jobPageDownloadLimitNote =>
      'Vitesse maximale de ce téléchargement';

  @override
  String get jobPageUploadLimit => 'Limite d\'upload';

  @override
  String get jobPageUploadLimitNote =>
      'Pendant le téléchargement, le téléphone envoie aussi des morceaux de ce torrent à d\'autres personnes. Ce réglage en limite la vitesse.';

  @override
  String get jobPageConnectionsNote =>
      'Pour ce téléchargement, réparties entre vos réseaux. Auto utilise le nombre défini dans les Paramètres.';

  @override
  String get jobPageConnectionsWheel => 'Connexions pour ce téléchargement';

  @override
  String get jobPagePeopleSharing => 'Pairs du torrent';

  @override
  String get jobPageConnected => 'Connectés';

  @override
  String get jobPageHaveItAll => 'Complets';

  @override
  String get jobPageKnown => 'Connus';

  @override
  String jobPageCountries(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Pays',
      one: 'Pays',
    );
    return '$_temp0';
  }

  @override
  String get jobPageNoOneYet => 'Personne n\'est encore connecté';

  @override
  String get jobPageGeoNote => 'Pays selon DB-IP, recherchés sur ce téléphone';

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
  String get jobMenuSpeedLimit => 'Limite de vitesse';

  @override
  String get jobMenuPlayOrOpen => 'Lire ou ouvrir';

  @override
  String get jobMenuCopyLink => 'Copier le lien';

  @override
  String get jobMenuLinkCopied => 'Lien copié';

  @override
  String get jobMenuDetails => 'Détails';

  @override
  String get jobMenuRemoveTitle => 'Retirer ce téléchargement ?';

  @override
  String get jobMenuRemoveKeepOrDelete =>
      'Vous pouvez garder le fichier sur le téléphone ou le supprimer aussi.';

  @override
  String get jobMenuRemovePartDeleted =>
      'La partie déjà téléchargée sera supprimée.';

  @override
  String get jobMenuKeepFile => 'Garder le fichier';

  @override
  String get jobMenuDeleteFile => 'Supprimer le fichier';

  @override
  String get jobRowPaused => 'Suspendu';

  @override
  String get jobRowWaiting => 'En attente';

  @override
  String get jobRowTorrent => 'Torrent';

  @override
  String get jobRowVideoSite => 'Site vidéo';

  @override
  String get jobRowGettingDetails => 'Récupération des infos du torrent';

  @override
  String jobRowPeers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pairs',
      one: '$count pair',
    );
    return '$_temp0';
  }

  @override
  String get jobPartsPhone => 'Téléphone';

  @override
  String jobPartsFiles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Fichiers  $count',
      one: 'Fichiers  $count',
    );
    return '$_temp0';
  }

  @override
  String get historyStart => 'Début';

  @override
  String get historyFastest => 'Plus rapide';

  @override
  String historyRan(String time) {
    return 'Durée : $time';
  }

  @override
  String get historyTitle => 'Historique de vitesse';

  @override
  String get historyTapOne => 'Appuyez pour voir le graphique';

  @override
  String historyAtBest(String speed) {
    return 'Jusqu\'à $speed';
  }

  @override
  String get flowCardReady => 'Prêt quand vous voulez';

  @override
  String flowCardWaiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count en attente',
      one: '$count en attente',
    );
    return '$_temp0';
  }

  @override
  String get flowCardIdle => 'Aucun téléchargement en cours';

  @override
  String flowCardDownloading(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count en cours',
      one: '$count en cours',
    );
    return '$_temp0';
  }

  @override
  String flowCardTimeLeft(String time) {
    return 'Il reste $time';
  }

  @override
  String flowCardUp(String speed) {
    return 'upload $speed';
  }

  @override
  String get flowCardSpeed => 'Vitesse';

  @override
  String get flowCardLeftToGet => 'Reste à télécharger';

  @override
  String flowCardNetworks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Réseaux',
      one: 'Réseau',
    );
    return '$_temp0';
  }

  @override
  String get downloadsFilterAll => 'Tous';

  @override
  String get downloadsFilterActive => 'En cours';

  @override
  String get downloadsFilterDone => 'Terminés';

  @override
  String get downloadsFilterVideos => 'Vidéos';

  @override
  String get downloadsFilterMusic => 'Musique';

  @override
  String get downloadsFilterOther => 'Autres';

  @override
  String get downloadsPasteHint => 'Collez un lien à télécharger';

  @override
  String get downloadsPasteLinkTip => 'Coller un lien';

  @override
  String get downloadsAddTip => 'Ajouter un téléchargement';

  @override
  String downloadsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count téléchargements',
      one: '$count téléchargement',
    );
    return '$_temp0';
  }

  @override
  String get downloadsPauseAll => 'Tout suspendre';

  @override
  String get downloadsResumeAll => 'Tout reprendre';

  @override
  String get downloadsEmptyTitle => 'Rien pour l\'instant';

  @override
  String get downloadsEmptyFilteredTitle => 'Rien dans cette liste';

  @override
  String get downloadsEmptyBody =>
      'Collez un lien ou partagez-en un depuis une appli. Appui long sur un téléchargement pour ses options.';

  @override
  String get downloadsEmptyFilteredBody =>
      'Les téléchargements de ce type s\'affichent ici.';

  @override
  String get dashboardNothingRunning => 'Rien en cours';

  @override
  String get dashboardRunningNow => 'En cours';

  @override
  String get dashboardNotFinished => 'Pas encore terminés';

  @override
  String get dashboardAllDownloads => 'Tous les téléchargements';

  @override
  String get dashboardEmptyNoDownloads =>
      'Ajoutez un lien, partagez-en un depuis une appli ou ouvrez un lien Magnet.';

  @override
  String get dashboardAllFinished => 'Tous les téléchargements sont terminés.';

  @override
  String get dashboardAddTitle => 'Ajouter un téléchargement';

  @override
  String get dashboardAddSubtitle =>
      'Un lien, un lien Magnet ou un fichier .torrent';

  @override
  String get dashboardPasteLinkTip => 'Coller un lien';

  @override
  String get dashboardDownloadedToday => 'Téléchargé aujourd\'hui';

  @override
  String dashboardFilesFinished(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Fichiers terminés',
      one: 'Fichier terminé',
    );
    return '$_temp0';
  }

  @override
  String get dashboardFastestLastMinute => 'Pointe, dernière minute';

  @override
  String get shellTorrentAdded => 'Torrent ajouté';

  @override
  String get shellTabDashboard => 'Tableau de bord';

  @override
  String get shellTabDownloads => 'Téléchargements';

  @override
  String get shellTabSpeedTest => 'Test de débit';

  @override
  String get widgetsFileTag => 'FICH';

  @override
  String get chartNow => 'Maintenant';

  @override
  String get gaugeOneGigabit => '1G';

  @override
  String get storeUnnamedDownload => 'Téléchargement';

  @override
  String get nativePhoneName => 'Téléphone';

  @override
  String notificationDownloadingName(String name) {
    return 'Téléchargement de $name';
  }

  @override
  String notificationDownloadingFiles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Téléchargement de $count fichiers',
      one: 'Téléchargement de $count fichier',
    );
    return '$_temp0';
  }

  @override
  String notificationWaiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count en attente',
      one: '$count en attente',
    );
    return '$_temp0';
  }

  @override
  String notificationPaused(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count suspendus',
      one: '$count suspendu',
    );
    return '$_temp0';
  }

  @override
  String get notificationFinished => 'Téléchargements terminés';

  @override
  String get notificationTapToOpen => 'Appuyez pour les ouvrir';

  @override
  String notificationTimeLeft(String time) {
    return 'Il reste $time';
  }

  @override
  String get notificationPauseAll => 'Tout suspendre';

  @override
  String get notificationResumeAll => 'Tout reprendre';

  @override
  String get notificationChannelProgress => 'Téléchargements';

  @override
  String get notificationChannelProgressAbout =>
      'Progression des téléchargements en cours';

  @override
  String get notificationChannelDone => 'Terminés';

  @override
  String get notificationChannelDoneAbout =>
      'Quand les téléchargements sont terminés';

  @override
  String get settingsGroupDownloads => 'Téléchargements';

  @override
  String get settingsDownloadFolder => 'Dossier de téléchargement';

  @override
  String get settingsSpeedLimit => 'Limite de vitesse';

  @override
  String settingsLimitEach(String speed) {
    return '$speed par téléchargement';
  }

  @override
  String settingsLimitAll(String speed) {
    return '$speed pour tous les téléchargements';
  }

  @override
  String get settingsConnections => 'Connexions';

  @override
  String settingsConnsValue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count par réseau',
      one: '$count par réseau',
    );
    return '$_temp0';
  }

  @override
  String get settingsDownloadsAtOnce => 'Téléchargements simultanés';

  @override
  String settingsAtOnceValue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count à la fois',
      one: '$count à la fois',
    );
    return '$_temp0';
  }

  @override
  String get settingsNetworks => 'Réseaux';

  @override
  String get settingsNetworksBoth => 'Wi-Fi et données mobiles ensemble';

  @override
  String get settingsGroupApp => 'Appli';

  @override
  String get settingsNotifications => 'Notifications';

  @override
  String get settingsNotifyAll => 'Progression et fin des téléchargements';

  @override
  String get settingsNotifyProgressOnly => 'Progression uniquement';

  @override
  String get settingsTheme => 'Thème';

  @override
  String get settingsThemeLight => 'Clair';

  @override
  String get settingsThemeBlack => 'Noir';

  @override
  String get settingsSpeedHistory => 'Historique de vitesse';

  @override
  String get settingsSpeedHistoryValue =>
      'Le graphique de chaque téléchargement, conservé uniquement sur ce téléphone';

  @override
  String get settingsCopiedLinks => 'Liens copiés';

  @override
  String get settingsCopiedLinksValue =>
      'Ouvrir l\'écran Ajouter avec un lien copié';

  @override
  String get settingsGroupTools => 'Outils';

  @override
  String get settingsSpeedTest => 'Test de débit';

  @override
  String get settingsSpeedTestValue => 'Tous les réseaux ensemble ou un seul';

  @override
  String get settingsYourComputer => 'Votre ordinateur';

  @override
  String get settingsYourComputerValue =>
      'Envoyer des liens à Rustium sur votre ordinateur';

  @override
  String get settingsGroupVideoSites => 'Sites vidéo';

  @override
  String get settingsAbout => 'À propos';

  @override
  String get settingsAboutValue => 'Version, rustium.app, la suite';

  @override
  String get settingsClearHistoryTitle => 'Effacer l\'historique de vitesse ?';

  @override
  String get settingsClearHistoryBody =>
      'Le graphique de chaque téléchargement sera supprimé de ce téléphone. Vos téléchargements restent.';

  @override
  String get settingsThisPhone => 'Ce téléphone';

  @override
  String get settingsVideoUpdating => 'Mise à jour de la compatibilité vidéo';

  @override
  String get settingsVideoUpdate => 'Mettre à jour la compatibilité vidéo';

  @override
  String get settingsVideoUpdateValue =>
      'Les sites changent souvent. Mettez à jour si l\'un d\'eux ne fonctionne plus.';

  @override
  String get settingsVideoUpToDate => 'À jour';

  @override
  String settingsVideoUpdateFailed(String error) {
    return 'Mise à jour impossible : $error';
  }

  @override
  String get settingsFolderSavedIn => 'Les fichiers sont enregistrés dans';

  @override
  String get settingsFolderPublicNote =>
      'Vous les trouverez dans l\'appli Fichiers, sous Téléchargements, Rustium. Les photos et vidéos apparaissent aussi dans votre galerie.';

  @override
  String get settingsFolderPrivateNote =>
      'Ce téléphone les garde dans le dossier propre à l\'appli. Utilisez Envoyer sur un téléchargement terminé pour en déplacer un ailleurs.';

  @override
  String get settingsNotifyProgress => 'Progression';

  @override
  String get settingsNotifyProgressValue =>
      'Toujours affichée pendant les téléchargements, pour qu\'ils continuent même quand l\'appli est fermée';

  @override
  String get settingsNotifyDone => 'Fin des téléchargements';

  @override
  String get settingsNotifyPhoneSettings =>
      'Paramètres de notification du téléphone';

  @override
  String get tuningLimitSubtitle =>
      'Gardez de la marge pour les appels et le reste du téléphone';

  @override
  String get tuningNoLimitNote =>
      'Les téléchargements vont aussi vite que vos réseaux le permettent';

  @override
  String get tuningEachTitle => 'Chaque téléchargement';

  @override
  String get tuningEachNote =>
      'Chaque téléchargement a la même limite. Pour en modifier un, ouvrez son écran.';

  @override
  String get tuningAllTitle => 'Tous les téléchargements ensemble';

  @override
  String get tuningAllNote =>
      'Une seule limite commune à tous les téléchargements';

  @override
  String get tuningLimitEach => 'Limite par téléchargement';

  @override
  String get tuningLimitAll => 'Limite pour tous les téléchargements';

  @override
  String tuningLimitUnits(String kb, String mb) {
    return '$kb ou $mb, les mêmes unités que les vitesses affichées';
  }

  @override
  String get tuningUploadTitle => 'Limite d\'upload des torrents';

  @override
  String get tuningUploadNote =>
      'Pendant le téléchargement d\'un torrent, le téléphone envoie aussi des morceaux à d\'autres personnes. Ce réglage en limite la vitesse.';

  @override
  String get tuningConnsSubtitle => 'Morceaux récupérés en même temps';

  @override
  String get tuningConnsBody =>
      'Un téléchargement web est découpé en morceaux, récupérés via plusieurs connexions à la fois sur chaque réseau utilisé. Plus de connexions peut accélérer, mais certains serveurs n\'en acceptent que quelques-unes.';

  @override
  String get tuningConnsCardTitle => 'Sur chaque réseau';

  @override
  String tuningConnsNote(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count au total, au maximum. Les téléchargements en cours l\'appliquent à leur prochaine reconnexion.',
      one:
          '$count au total, au maximum. Les téléchargements en cours l\'appliquent à leur prochaine reconnexion.',
    );
    return '$_temp0';
  }

  @override
  String get tuningConnsTypeTitle => 'Connexions sur chaque réseau';

  @override
  String tuningConnsStart(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Valeur de départ : $count.',
      one: 'Valeur de départ : $count.',
    );
    return '$_temp0';
  }

  @override
  String get tuningAtOnceSubtitle => 'Les autres attendent leur tour';

  @override
  String get tuningAtOnceBody =>
      'Au-delà de ce nombre, les téléchargements attendent leur tour et démarrent quand d\'autres se terminent. Appuyez longuement sur un téléchargement et choisissez Forcer le démarrage pour passer devant.';

  @override
  String get tuningAtOnceCardTitle => 'En même temps';

  @override
  String get tuningAtOnceNote =>
      'Appliqué tout de suite. Appuyez sur le nombre pour en saisir un.';

  @override
  String get aboutVisit => 'Visiter rustium.app';

  @override
  String get aboutVisitTip => 'Ouvre rustium.app dans votre navigateur';

  @override
  String get aboutVersion => 'Version';

  @override
  String get aboutEdition => 'Édition';

  @override
  String get aboutEditionFull => 'Complète : web, torrents et sites vidéo';

  @override
  String get aboutEditionPlay => 'Google Play : web et torrents';

  @override
  String get aboutEditionIphone =>
      'iPhone : téléchargements web, votre ordinateur, AirPlay';

  @override
  String get aboutOpenSource => 'Gratuit et open source';

  @override
  String get aboutOpenSourceValue => 'Apache-2.0. Développé en Rust.';

  @override
  String get aboutPrivate => 'Confidentialité';

  @override
  String get aboutPrivateValue =>
      'Aucune donnée vous concernant n\'est collectée ni envoyée.';

  @override
  String get aboutPeerCountries => 'Pays des pairs';

  @override
  String get aboutPeerCountriesValue =>
      'IP to Country Lite par DB-IP (db-ip.com), CC BY 4.0';

  @override
  String get aboutLicences => 'Licences open source';

  @override
  String get aboutComingNext => 'Prochainement';

  @override
  String get aboutNextBody =>
      'La prochaine appli de la famille. Suivez son avancée sur rustium.app.';

  @override
  String get networksSubtitle =>
      'Chaque téléchargement utilise tous les réseaux que vous laissez activés';

  @override
  String get networksTotalCaption => 'Tous les réseaux ensemble en ce moment';

  @override
  String get networksNotConnected => 'Non connecté';

  @override
  String get networksStarting => 'Activation en cours';

  @override
  String get networksMobileOff => 'Désactivées, activez-les ci-dessous';

  @override
  String get networksEthernetHint => 'Branchez un adaptateur Ethernet USB-C';

  @override
  String get networksMobileWithWifi => 'Données mobiles avec le Wi-Fi';

  @override
  String get networksMobileWithWifiBody =>
      'Garde les données mobiles actives avec le Wi-Fi pour que les deux servent à vos téléchargements. Utilise votre forfait.';

  @override
  String get networksNoMobileData =>
      'Ce téléphone n\'a pas de données mobiles.';

  @override
  String get networksStopMobile => 'Ne plus utiliser les données mobiles';

  @override
  String get networksUseMobileToo => 'Utiliser aussi les données mobiles';

  @override
  String get networksFootnote =>
      'Un téléphone ne se connecte qu\'à un seul réseau Wi-Fi à la fois : deux réseaux Wi-Fi ne peuvent donc pas se répartir un téléchargement. Wi-Fi, données mobiles et Ethernet le peuvent.';

  @override
  String networksStopUsing(String network) {
    return 'Ne plus utiliser le réseau $network';
  }

  @override
  String networksUse(String network) {
    return 'Utiliser le réseau $network';
  }

  @override
  String get speedPickerTypeSpeed => 'Saisir une vitesse';

  @override
  String get speedPickerLimitOn => 'Limite activée';

  @override
  String get speedPickerHintOn =>
      'Tournez les roues, ou appuyez sur le nombre pour saisir le vôtre.';

  @override
  String get speedPickerHintOff =>
      'Activez la limite pour définir une vitesse.';

  @override
  String wheelNumberRange(String min, String max) {
    return 'Un nombre de $min à $max';
  }

  @override
  String get wheelTypeNumber => 'Saisir un nombre';

  @override
  String get shareTitle => 'Partager votre débit';

  @override
  String get shareSubtitle => 'Une image pour votre story ou votre fil';

  @override
  String get shareShape => 'Format';

  @override
  String get shareStory => 'Story';

  @override
  String get shareSquare => 'Carré';

  @override
  String get shareResults => 'Résultats sur l\'image';

  @override
  String get shareEvery => 'Tous les résultats';

  @override
  String get shareAllTogether => 'Tous ensemble';

  @override
  String get shareAllNetworks => 'Tous les réseaux ensemble';

  @override
  String get shareSpeedTest => 'Test de débit';

  @override
  String get shareMaking => 'Création de l\'image';

  @override
  String get shareButtonTip =>
      'Partager sur les réseaux sociaux ou dans une conversation';

  @override
  String shareFailed(String error) {
    return 'Impossible de créer l\'image : $error';
  }

  @override
  String get speedTestTitle => 'Test de débit';

  @override
  String get speedTestSubtitle => 'La vitesse réelle de vos réseaux';

  @override
  String get speedTestAllTogether => 'Tous ensemble';

  @override
  String get speedTestChooseHow => 'Choisissez le mode de test, puis démarrez';

  @override
  String get speedTestTapStart => 'Appuyez sur Démarrer pour mesurer';

  @override
  String speedTestResult(String network) {
    return 'Résultat : $network';
  }

  @override
  String speedTestSpeedForDownloads(String speed) {
    return '$speed pour les téléchargements';
  }

  @override
  String speedTestMobileDataUse(int megabytes) {
    String _temp0 = intl.Intl.pluralLogic(
      megabytes,
      locale: localeName,
      other:
          'Le test sur données mobiles utilise jusqu\'à $megabytes Mo de votre forfait.',
      one:
          'Le test sur données mobiles utilise jusqu\'à $megabytes Mo de votre forfait.',
    );
    return '$_temp0';
  }

  @override
  String get speedTestStop => 'Arrêter';

  @override
  String get speedTestStopTip => 'Arrêter le test';

  @override
  String get speedTestStart => 'Démarrer';

  @override
  String get speedTestAgain => 'Relancer le test';

  @override
  String get speedTestStartTip => 'Démarrer le test';

  @override
  String get speedTestShare => 'Partager le résultat';

  @override
  String get speedTestShareTip => 'Partager sous forme d\'image';

  @override
  String get speedTestFootnote =>
      'Mesuré avec les serveurs de test de débit de Cloudflare. Les résultats dépendent du téléphone, de son stockage et de l\'heure.';

  @override
  String get speedTestEveryNetwork => 'Chaque réseau';

  @override
  String get speedTestEveryNetworkSub => 'Un par un, puis tous ensemble';

  @override
  String get speedTestOneNetwork => 'Un seul réseau';

  @override
  String get speedTestOneNetworkSub => 'Choisissez lequel';

  @override
  String speedTestJump(int percent) {
    return '+$percent % par rapport au plus rapide seul';
  }

  @override
  String get speedTestForDownloads => 'Pour les téléchargements';

  @override
  String get speedTestNoInternet =>
      'Impossible d\'accéder à Internet sur ce réseau.';

  @override
  String addCouldNotReadVideo(String error) {
    return 'Impossible de récupérer cette vidéo : $error';
  }

  @override
  String get addVideoTitle => 'Vidéo';

  @override
  String get addTitle => 'Ajouter un téléchargement';

  @override
  String get addWayLink => 'Lien';

  @override
  String get addWayLinkFilesVideos => 'Fichiers et vidéos';

  @override
  String get addWayLinkAnyFile => 'Tout type de fichier';

  @override
  String get addWayMagnet => 'Magnet';

  @override
  String get addWayTorrentFile => 'Fichier torrent';

  @override
  String get addHintTorrent =>
      'Un torrent. Il se télécharge auprès des personnes qui le proposent.';

  @override
  String get addHintMagnet => 'Collez un lien qui commence par magnet:';

  @override
  String get addHintWebFile =>
      'Un fichier sur le web. Il se télécharge via plusieurs connexions à la fois.';

  @override
  String get addReadingVideo => 'Analyse de la vidéo';

  @override
  String get addHintVideoPage =>
      'Une page vidéo. Choisissez une qualité ci-dessous.';

  @override
  String get addHintPageNotFile =>
      'C\'est une page, pas un fichier. C\'est la page elle-même qui sera enregistrée.';

  @override
  String get addHintMovedToMagnet =>
      'C\'est un lien Magnet : il a été déplacé vers Magnet.';

  @override
  String get addHintLinks => 'Les liens commencent par https://';

  @override
  String get addPasteLink => 'Coller un lien';

  @override
  String get addWorking => 'En cours';

  @override
  String get addChooseTorrent => 'Choisir un fichier .torrent';

  @override
  String get addChooseTorrentSub =>
      'Depuis Téléchargements, Fichiers ou toute appli qui stocke des fichiers';

  @override
  String get addOpenFromOtherApp =>
      'Vous pouvez aussi ouvrir un fichier .torrent depuis une autre appli : Rustium y est proposé.';

  @override
  String get addFormatBest => 'Meilleure';

  @override
  String get addFormatBestSub => 'Qualité maximale';

  @override
  String get addFormatAudio => 'Audio uniquement';

  @override
  String get addFormatAudioSub => 'Le son, sans l\'image';

  @override
  String computerSentTo(String name) {
    return 'Envoyé à $name';
  }

  @override
  String get computerTitle => 'Votre ordinateur';

  @override
  String get computerSubtitle =>
      'Envoyer des liens à Rustium sur votre ordinateur';

  @override
  String get computerForget => 'Oublier cet ordinateur';

  @override
  String get computerNeedsUpdate =>
      'Cette fonction nécessite la prochaine mise à jour de Rustium Downloader sur votre ordinateur. Une fois disponible, l\'association ne prend que quelques secondes.';

  @override
  String get computerStep1 =>
      'Sur votre ordinateur, ouvrez Rustium Downloader, cliquez sur Votre téléphone, puis sur Associer un téléphone.';

  @override
  String get computerStep1Sub =>
      'Mac ou Windows, sur le même Wi-Fi que ce téléphone.';

  @override
  String get computerStep2 => 'Un code s\'affiche.';

  @override
  String get computerStep2Sub =>
      'Le code ne sert qu\'une fois, pendant 10 minutes.';

  @override
  String get computerStep3 =>
      'Pointez l\'appareil photo de votre téléphone vers le code et appuyez sur le lien qui apparaît.';

  @override
  String get computerStep3Sub =>
      'Rustium s\'ouvre ici et les deux appareils sont associés. Rien ne passe par Internet.';

  @override
  String get computerPastePairingLink => 'Ou collez le lien d\'association';

  @override
  String get computerPair => 'Associer';

  @override
  String get computerConnecting => 'Connexion en cours';

  @override
  String computerDownloadingCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count téléchargements en cours',
      one: '$count téléchargement en cours',
    );
    return '$_temp0';
  }

  @override
  String get computerSendLinkHint => 'Envoyer un lien à l\'ordinateur';

  @override
  String get computerPasteLink => 'Coller un lien';

  @override
  String get computerSending => 'Envoi en cours';

  @override
  String get computerSendTip => 'Envoyer à l\'ordinateur';

  @override
  String get computerOnTheComputer => 'Sur l\'ordinateur';

  @override
  String computerSizeOf(String done, String total) {
    return '$done sur $total';
  }

  @override
  String computerTimeLeft(String time) {
    return 'Il reste $time';
  }

  @override
  String get computerPauseTip => 'Suspendre sur l\'ordinateur';

  @override
  String get computerResumeTip => 'Reprendre sur l\'ordinateur';

  @override
  String tvDidNotStart(String error) {
    return 'La TV n\'a pas lancé la lecture : $error';
  }

  @override
  String get tvTitle => 'Envoyer vers un écran';

  @override
  String get tvLooking => 'Recherche de TV sur votre Wi-Fi';

  @override
  String get tvFound => 'TV sur votre Wi-Fi';

  @override
  String get tvExplainer =>
      'Les Smart TV, Fire TV et autres écrans qui lisent depuis le réseau s\'affichent ici.';

  @override
  String get tvStopTip => 'Arrêter sur cette TV';

  @override
  String get tvStop => 'Arrêter';

  @override
  String tvPlayOn(String name) {
    return 'Lire sur $name';
  }

  @override
  String get tvPlay => 'Lire';

  @override
  String get tvOtherDevice =>
      'Un ordinateur portable, une tablette ou un autre téléphone';

  @override
  String get tvScanOrType =>
      'Avec l\'autre appareil, scannez le code ou saisissez le lien dans son navigateur. Les deux doivent être sur ce Wi-Fi.';

  @override
  String get tvTypeExactly =>
      'Saisissez-le exactement, en commençant par http://';

  @override
  String get tvCopyLink => 'Copier le lien';

  @override
  String get tvLinkCopied => 'Lien copié';

  @override
  String get tvSendLink => 'Envoyer le lien';

  @override
  String get tvSendLinkTip => 'Envoyer le lien à un autre appareil';

  @override
  String get addLookForVideo => 'Chercher une vidéo sur cette page';

  @override
  String get addLookForVideoTip =>
      'Demander à yt-dlp si cette page contient une vidéo qu\'il peut télécharger';

  @override
  String get addSubtitles => 'Sous-titres';

  @override
  String get addSubtitlesOff => 'Désactivés';

  @override
  String get addSubtitlesOffTip => 'Pas de sous-titres';

  @override
  String get addSubtitlesAutoTip =>
      'Générés par la reconnaissance vocale du site';

  @override
  String get addSubtitlesFileTip => 'Intégrés au fichier vidéo';

  @override
  String get addFormatMp3Tip => 'Son uniquement, en fichier mp3';

  @override
  String get addFormatM4aTip =>
      'Son uniquement, en fichier m4a (sans perte de qualité)';

  @override
  String get settingsJustAsk => 'Demandez';

  @override
  String get settingsJustAskValue =>
      'Seules les commandes en anglais sont prises en charge';

  @override
  String get computerNoAnswer =>
      'L\'ordinateur n\'a pas répondu. Est-il sur le même Wi-Fi, avec Rustium Downloader ouvert ?';

  @override
  String get computerForgotten =>
      'L\'ordinateur ne reconnaît plus ce téléphone. Associez-le à nouveau.';

  @override
  String get computerNeedsNewer =>
      'Mettez à jour Rustium Downloader sur l\'ordinateur pour utiliser cette fonction.';

  @override
  String get computerNotACode =>
      'Ce n\'est pas un code d\'association Rustium.';

  @override
  String get computerPhoneTooOld =>
      'Mettez à jour Rustium Downloader sur ce téléphone pour l\'associer à cet ordinateur.';

  @override
  String get computerRememberHint =>
      'Pour garder l\'association après la fermeture de Rustium Downloader sur l\'ordinateur, cochez Mémoriser ce téléphone avant de scanner.';

  @override
  String get streamPickTitle => 'Choisissez quoi diffuser';

  @override
  String get streamPickNone => 'Rien de choisi pour l\'instant';

  @override
  String streamPicked(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fichiers choisis, lus dans cet ordre',
      one: '$count fichier choisi, lu dans cet ordre',
    );
    return '$_temp0';
  }

  @override
  String get streamSelectedVideo => '1 vidéo sélectionnée';

  @override
  String get streamSelectedSong => '1 chanson sélectionnée';

  @override
  String get streamSelectedFile => '1 fichier sélectionné';

  @override
  String streamSelectedPhotos(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count photos sélectionnées',
      one: '$count photo sélectionnée',
    );
    return '$_temp0';
  }

  @override
  String get streamStartVideo => 'Diffuser la vidéo';

  @override
  String get streamStartSong => 'Diffuser la chanson';

  @override
  String get streamStartFile => 'Diffuser le fichier';

  @override
  String streamStartPhotos(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Diffuser $count photos',
      one: 'Diffuser $count photo',
    );
    return '$_temp0';
  }

  @override
  String streamStartAll(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Diffuser $count fichiers',
      one: 'Diffuser $count fichier',
    );
    return '$_temp0';
  }

  @override
  String get streamStartTip => 'Lancer la diffusion';

  @override
  String get streamCancel => 'Annuler';

  @override
  String get streamCancelTip => 'Quitter le mode diffusion';

  @override
  String streamShareFileFailed(String name) {
    return 'Impossible de diffuser $name';
  }

  @override
  String streamPhotosTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count photos',
      one: '$count photo',
    );
    return '$_temp0';
  }

  @override
  String streamFilesTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fichiers',
      one: '$count fichier',
    );
    return '$_temp0';
  }

  @override
  String get streamStart => 'Diffuser';

  @override
  String get streamPickHint =>
      'Touchez ce que vous voulez lire sur une télé ou un autre écran, dans l\'ordre voulu. Touchez de nouveau pour le retirer.';
}
