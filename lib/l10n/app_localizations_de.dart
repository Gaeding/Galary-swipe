// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get cancel => 'Abbrechen';

  @override
  String get back => 'Zurück';

  @override
  String get tryAgain => 'Erneut versuchen';

  @override
  String get keep => 'Behalten';

  @override
  String get delete => 'Löschen';

  @override
  String get undo => 'Rückgängig';

  @override
  String get pause => 'Pause';

  @override
  String get play => 'Abspielen';

  @override
  String get close => 'Schließen';

  @override
  String get done => 'Fertig';

  @override
  String get save => 'Speichern';

  @override
  String get change => 'Ändern';

  @override
  String get reset => 'Zurücksetzen';

  @override
  String get view => 'Ansehen';

  @override
  String get allow => 'Erlauben';

  @override
  String get settings => 'Einstellungen';

  @override
  String get photo => 'Foto';

  @override
  String get video => 'Video';

  @override
  String get today => 'Heute';

  @override
  String get yesterday => 'Gestern';

  @override
  String daysAgo(int count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'vor $countString Tagen', one: 'vor 1 Tag');
    return '$_temp0';
  }

  @override
  String itemCount(int count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$countString Dateien', one: '1 Datei');
    return '$_temp0';
  }

  @override
  String photoCount(int count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$countString Fotos', one: '1 Foto');
    return '$_temp0';
  }

  @override
  String videoCount(int count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$countString Videos', one: '1 Video');
    return '$_temp0';
  }

  @override
  String newPhotoCount(int count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString neue Fotos',
      one: '1 neues Foto',
    );
    return '$_temp0';
  }

  @override
  String get modeAll => 'Alle Medien';

  @override
  String get modePhotos => 'Fotos';

  @override
  String get modeVideos => 'Videos';

  @override
  String get modeScreenshots => 'Screenshots';

  @override
  String get modeLargeFiles => 'Große Dateien';

  @override
  String get modeLargeFilesCaption => 'Über 25 MB';

  @override
  String get modeNewPhotos => 'Neue Fotos';

  @override
  String get appearance => 'Darstellung';

  @override
  String get themeLight => 'Hell';

  @override
  String get themeDark => 'Dunkel';

  @override
  String get themeSystem => 'System';

  @override
  String get language => 'Sprache';

  @override
  String get languageSystem => 'Systemsprache';

  @override
  String get reminders => 'Erinnerungen';

  @override
  String get homeLoadFailedTitle => 'Mediathek konnte nicht gelesen werden';

  @override
  String get homeLoadFailedMessage => 'Beim Durchsuchen deiner Fotos und Videos ist etwas schiefgelaufen.';

  @override
  String get homeEmptyLimitedTitle => 'Noch keine Medien freigegeben';

  @override
  String get homeEmptyTitle => 'Noch keine Fotos oder Videos';

  @override
  String get homeEmptyLimitedMessage =>
      'Du hast Galary-Swipe nur Zugriff auf ausgewählte Dateien gegeben, und keine ist ausgewählt.';

  @override
  String get homeEmptyMessage => 'Fotos und Videos, die du aufnimmst oder speicherst, erscheinen hier zum Durchsehen.';

  @override
  String get chooseItems => 'Dateien auswählen';

  @override
  String get refresh => 'Aktualisieren';

  @override
  String modeAllReviewed(String mode) {
    return 'In „$mode“ ist alles durchgesehen';
  }

  @override
  String get pausedSessionTitle => 'Du hast eine pausierte Runde';

  @override
  String pausedSessionMessage(String paused, String mode) {
    return 'Du warst bei „$paused“. Wenn du „$mode“ startest, wird diese Runde beendet (Behaltenes bleibt behalten).';
  }

  @override
  String pausedSessionMessageSelected(String paused, String items, String mode) {
    return 'Du warst bei „$paused“ und hast $items zum Löschen ausgewählt. Wenn du „$mode“ startest, wird diese Auswahl verworfen. Gelöscht wird nichts.';
  }

  @override
  String continueMode(String mode) {
    return '„$mode“ fortsetzen';
  }

  @override
  String startModeInstead(String mode) {
    return 'Stattdessen „$mode“ starten';
  }

  @override
  String get closeSessionTitle => 'Diese Runde beenden?';

  @override
  String get closeSessionMessage =>
      'Behaltenes bleibt behalten. Nicht durchgesehene Dateien erscheinen in späteren Runden.';

  @override
  String closeSessionMessageSelected(String items) {
    return 'Deine Auswahl von $items wird verworfen. Gelöscht wird nichts.';
  }

  @override
  String get closeSession => 'Runde beenden';

  @override
  String get keepIt => 'Behalten';

  @override
  String get loadingLibrary => 'Deine Fotos werden gesammelt …';

  @override
  String get greetingLate => 'Noch wach?';

  @override
  String get greetingMorning => 'Guten Morgen';

  @override
  String get greetingAfternoon => 'Guten Tag';

  @override
  String get greetingEvening => 'Guten Abend';

  @override
  String get homeHeadline => 'Zeit, deine Galerie\naufzuräumen.';

  @override
  String get quickFilters => 'Schnellfilter';

  @override
  String get albums => 'Alben';

  @override
  String get resetTitle => 'Neu anfangen?';

  @override
  String get resetMessage => 'Bereits behaltene Dateien erscheinen in späteren Runden wieder. Gelöscht wird nichts.';

  @override
  String get resetHistory => 'Verlauf zurücksetzen';

  @override
  String get limitedAccessNote => 'Galary-Swipe sieht nur die Dateien, die du ausgewählt hast.';

  @override
  String keptSkipped(int count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString bereits behaltene Dateien werden übersprungen.',
      one: '1 bereits behaltene Datei wird übersprungen.',
    );
    return '$_temp0';
  }

  @override
  String lastSession(String day) {
    return 'Letzte Runde · $day';
  }

  @override
  String lastSessionFreed(String size, String items) {
    return '$size frei geworden aus $items';
  }

  @override
  String lastSessionReviewed(String items) {
    return '$items durchgesehen';
  }

  @override
  String reviewedOfTotal(String reviewed, String total) {
    return '$reviewed von $total durchgesehen';
  }

  @override
  String itemsSelected(String items) {
    return '$items ausgewählt';
  }

  @override
  String continueCleaningSemantics(String mode, String detail) {
    return '„$mode“ fortsetzen. $detail';
  }

  @override
  String get continueWhereLeftOff => 'Weitermachen, wo du aufgehört hast';

  @override
  String get discardPausedSession => 'Pausierte Runde verwerfen';

  @override
  String get allMediaReviewed => 'Alle Medien durchgesehen';

  @override
  String startSwipingSemantics(String items, String size) {
    return 'Loslegen. $items zum Durchsehen, $size';
  }

  @override
  String get wholeGallery => 'Deine ganze Galerie';

  @override
  String get allReviewedLower => 'alles durchgesehen';

  @override
  String get leftToReview => 'noch durchzusehen';

  @override
  String get allCaughtUp => 'Alles erledigt';

  @override
  String get startSwiping => 'Loslegen';

  @override
  String get noneFound => 'Keine gefunden';

  @override
  String get allReviewed => 'Alles durchgesehen';

  @override
  String albumLeft(String count) {
    return '$count übrig';
  }

  @override
  String albumSemantics(String name, String detail) {
    return 'Album $name, $detail';
  }

  @override
  String skippedUnavailable(int count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString Dateien übersprungen, die nicht mehr auf deinem Gerät sind',
      one: 'Eine Datei übersprungen, die nicht mehr auf deinem Gerät ist',
    );
    return '$_temp0';
  }

  @override
  String get nothingDeleted => 'Es wurde nichts gelöscht. Bitte versuch es noch einmal.';

  @override
  String deleteFailedSome(int count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString Dateien konnten nicht gelöscht werden und bleiben ausgewählt.',
      one: '1 Datei konnte nicht gelöscht werden und bleibt ausgewählt.',
    );
    return '$_temp0';
  }

  @override
  String freedMovedToTrash(String size, String items) {
    return '$size frei · $items in den Papierkorb verschoben';
  }

  @override
  String freedDeleted(String size, String items) {
    return '$size frei · $items gelöscht';
  }

  @override
  String get deleteFailed => 'Löschen hat gerade nicht geklappt. Deine Auswahl ist noch da.';

  @override
  String nothingLeftIn(String mode) {
    return 'In „$mode“ gibt es nichts mehr durchzusehen.';
  }

  @override
  String get backHome => 'Zur Startseite';

  @override
  String get mediaLoadFailedTitle => 'Medien konnten nicht geladen werden';

  @override
  String get mediaLoadFailedMessage => 'Beim Lesen deiner Galerie ist etwas schiefgelaufen.';

  @override
  String get moveToTrashQuestion => 'In den Papierkorb verschieben?';

  @override
  String get deletePermanentlyQuestion => 'Endgültig löschen?';

  @override
  String get trashKeepsNote =>
      'Android bewahrt Dateien im Papierkorb 30 Tage auf. So kannst du sie in deiner Galerie-App noch wiederherstellen.';

  @override
  String get noTrashNote =>
      'Diese Android-Version hat keinen Papierkorb. Gelöschte Dateien lassen sich nicht wiederherstellen.';

  @override
  String get moveToTrash => 'In den Papierkorb';

  @override
  String get deletePermanently => 'Endgültig löschen';

  @override
  String get queueEmptyTitle => 'Noch nichts ausgewählt';

  @override
  String get queueEmptyMessage => 'Wische alles nach links, was du löschen willst. Es wartet hier, bis du bestätigst.';

  @override
  String get backToSwiping => 'Zurück zum Wischen';

  @override
  String get deleteQueue => 'Löschliste';

  @override
  String get nothingSelected => 'Nichts ausgewählt';

  @override
  String get queueHint => 'Tippe auf eine Datei, um sie zu behalten. Gedrückt halten für die Vorschau.';

  @override
  String get nothingToDelete => 'Nichts zu löschen';

  @override
  String moveItemsToTrash(int count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString Dateien in den Papierkorb',
      one: '1 Datei in den Papierkorb',
    );
    return '$_temp0';
  }

  @override
  String deleteItems(int count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString Dateien löschen',
      one: '1 Datei löschen',
    );
    return '$_temp0';
  }

  @override
  String get willBeDeleted => 'wird gelöscht';

  @override
  String get keptLower => 'wird behalten';

  @override
  String get doubleTapToKeep => 'Doppeltippen zum Behalten';

  @override
  String get doubleTapToDelete => 'Doppeltippen zum Löschen';

  @override
  String get reviewSelection => 'Auswahl prüfen';

  @override
  String get keepSwiping => 'Weiterwischen';

  @override
  String get saveForLater => 'Für später speichern';

  @override
  String get openRecentlyDeleted => '„Zuletzt gelöscht“ öffnen';

  @override
  String get yourSelection => 'Deine Auswahl';

  @override
  String get sessionComplete => 'Runde abgeschlossen';

  @override
  String get selectionPendingMessage => 'Noch ist nichts gelöscht. Prüfe deine Auswahl und schaffe dann Platz.';

  @override
  String get nothingReviewedMessage => 'Du hast in dieser Runde nichts durchgesehen.';

  @override
  String get keptEverythingMessage => 'Du hast alles behalten, was du durchgesehen hast.';

  @override
  String get freed => 'frei geworden';

  @override
  String movedToTrashNote(int count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString Dateien in den Papierkorb verschoben. Sie werden nach 30 Tagen endgültig entfernt.',
      one: '1 Datei in den Papierkorb verschoben. Sie wird nach 30 Tagen endgültig entfernt.',
    );
    return '$_temp0';
  }

  @override
  String deletedNote(int count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString Dateien gelöscht.',
      one: '1 Datei gelöscht.',
    );
    return '$_temp0';
  }

  @override
  String get statReviewed => 'durchgesehen';

  @override
  String get statKept => 'behalten';

  @override
  String get statDeleted => 'gelöscht';

  @override
  String get statSelected => 'ausgewählt';

  @override
  String get readyToFreeUp => 'Bereit zum Freigeben';

  @override
  String get pauseTitle => 'Pause machen?';

  @override
  String get pauseMessage =>
      'Dein Fortschritt ist gespeichert. Auf der Startseite machst du genau dort weiter, wo du aufgehört hast.';

  @override
  String pauseMessageSelected(String items, String size) {
    return 'Dein Fortschritt ist gespeichert, auch deine Auswahl von $items ($size). Gelöscht wird erst, wenn du bestätigst.';
  }

  @override
  String get saveAndContinueLater => 'Speichern und später weitermachen';

  @override
  String get reviewAndDeleteNow => 'Jetzt prüfen und löschen';

  @override
  String get stampKeep => 'BEHALTEN';

  @override
  String get stampDelete => 'LÖSCHEN';

  @override
  String progressSemantics(String mode, String current, String total) {
    return '$mode, Datei $current von $total';
  }

  @override
  String get deleteQueueEmptySemantics => 'Löschliste, leer';

  @override
  String deleteQueueSemantics(String items, String size) {
    return 'Löschliste, $items, $size';
  }

  @override
  String get undoLastDecision => 'Letzte Entscheidung rückgängig machen';

  @override
  String get loading => 'Wird geladen';

  @override
  String get deckHint => 'Nach rechts wischen zum Behalten, nach links zum Löschen';

  @override
  String get viewFullScreen => 'Im Vollbild ansehen';

  @override
  String get nothingToUndo => 'Nichts rückgängig zu machen';

  @override
  String get releaseToUndo => 'Loslassen zum Rückgängigmachen';

  @override
  String get pullToUndo => 'Ziehen zum Rückgängigmachen';

  @override
  String get openVideoFullScreen => 'Video im Vollbild öffnen';

  @override
  String get cantPlayVideo => 'Video kann nicht abgespielt werden';

  @override
  String get videoCantBePlayed => 'Dieses Video kann nicht abgespielt werden';

  @override
  String get formatUnsupported => 'Das Format wird auf diesem Gerät eventuell nicht unterstützt.';

  @override
  String positionOfDuration(String position, String total) {
    return '$position von $total';
  }

  @override
  String get previewUnavailable => 'Keine Vorschau verfügbar';

  @override
  String get openSettings => 'Einstellungen öffnen';

  @override
  String get permissionDeniedForever =>
      'Der Zugriff ist ausgeschaltet. Öffne in den Einstellungen „Berechtigungen“, dann „Fotos und Videos“, und wähle „Zulassen“.';

  @override
  String get allowAccess => 'Zugriff erlauben';

  @override
  String get permissionDenied =>
      'Ohne Zugriff auf deine Fotos und Videos kann Galary-Swipe nichts zum Durchsehen anzeigen.';

  @override
  String get permissionHeadline => 'Wisch dich durch\ndeine Galerie.';

  @override
  String get permissionTagline => 'Behalte, was zählt. Räum weg, was nicht.';

  @override
  String get hintSwipeRight => 'Nach rechts wischen: behalten';

  @override
  String get hintSwipeLeft => 'Nach links wischen: löschen';

  @override
  String get hintPullDown => 'Nach unten ziehen: rückgängig';

  @override
  String get privacyNote =>
      'Deine Medien bleiben auf deinem Gerät. Der Zugriff dient nur dazu, deine Fotos und Videos hier anzuzeigen, und gelöscht wird erst, wenn du bestätigst.';

  @override
  String restoredToGallery(int count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString Dateien in deiner Galerie wiederhergestellt',
      one: '1 Datei in deiner Galerie wiederhergestellt',
    );
    return '$_temp0';
  }

  @override
  String permanentlyDeleted(int count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString Dateien endgültig gelöscht',
      one: '1 Datei endgültig gelöscht',
    );
    return '$_temp0';
  }

  @override
  String itemsUnchanged(int count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString Dateien unverändert',
      one: '1 Datei unverändert',
    );
    return '$_temp0';
  }

  @override
  String get nothingChanged => 'Nichts geändert. Bitte versuch es noch einmal.';

  @override
  String get trashActionFailed => 'Das hat gerade nicht geklappt. Bitte versuch es noch einmal.';

  @override
  String get deleteForeverQuestion => 'Endgültig löschen?';

  @override
  String deleteForeverMessage(int count, String size) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$countString Dateien ($size) werden endgültig von deinem Handy entfernt. Das lässt sich nicht rückgängig machen.',
      one: '1 Datei ($size) wird endgültig von deinem Handy entfernt. Das lässt sich nicht rückgängig machen.',
    );
    return '$_temp0';
  }

  @override
  String get deleteForever => 'Endgültig löschen';

  @override
  String get noTrashTitle => 'Kein Papierkorb in dieser Android-Version';

  @override
  String get noTrashMessage =>
      'Android 10 und älter löschen Dateien endgültig, daher gibt es hier nichts wiederherzustellen.';

  @override
  String get trashLoadFailedTitle => 'Papierkorb konnte nicht geöffnet werden';

  @override
  String get trashLoadFailedMessage => 'Beim Lesen des Android-Papierkorbs ist etwas schiefgelaufen.';

  @override
  String get trashEmptyTitle => 'Der Papierkorb ist leer';

  @override
  String get trashEmptyMessage =>
      'Was du mit Galary-Swipe löschst, wartet hier 30 Tage. So kannst du es dir jederzeit anders überlegen.';

  @override
  String get clearSelection => 'Auswahl aufheben';

  @override
  String get recentlyDeleted => 'Zuletzt gelöscht';

  @override
  String get trashKeptFor30Days => '30 Tage aufbewahrt, dann endgültig entfernt';

  @override
  String trashSummary(String items, String size) {
    return '$items  ·  $size  ·  30 Tage aufbewahrt';
  }

  @override
  String get systemTrashNote =>
      'Das ist der System-Papierkorb von Android. Die Galerie-App deines Handys hat einen eigenen Bereich „Zuletzt gelöscht“ für Dateien, die dort gelöscht wurden. Deshalb erscheinen diese hier nicht darin.';

  @override
  String daysShort(String days) {
    return '$days T';
  }

  @override
  String get removedToday => 'wird heute entfernt';

  @override
  String daysLeft(int count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'noch $countString Tage',
      one: 'noch 1 Tag',
    );
    return '$_temp0';
  }

  @override
  String get deleteAll => 'Alle löschen';

  @override
  String deleteSelected(String count) {
    return '$count löschen';
  }

  @override
  String get restoreAll => 'Alle wiederherstellen';

  @override
  String restoreSelected(String count) {
    return '$count wiederherstellen';
  }

  @override
  String reminderSince(String day) {
    return 'Seit der letzten Runde · $day';
  }

  @override
  String get reminderSettingsTooltip => 'Erinnerungen einstellen';

  @override
  String nextReminder(String time) {
    return 'Nächste Erinnerung $time';
  }

  @override
  String get reviewNow => 'Jetzt durchsehen';

  @override
  String get setUpReminders => 'Erinnerungen einrichten';

  @override
  String get remindRegularly => 'Regelmäßig erinnern';

  @override
  String get remindRegularlySubtitle => 'Neue Fotos jede Woche oder jeden Monat durchsehen';

  @override
  String get notificationsOff => 'Benachrichtigungen sind aus';

  @override
  String get reminderTimeHelp => 'Uhrzeit der Erinnerung';

  @override
  String get notificationsBlockedSave =>
      'Benachrichtigungen sind blockiert. Erlaube sie, damit die Erinnerung ankommt.';

  @override
  String get testReminderScheduled => 'Test-Erinnerung kommt in etwa einer Minute. Du kannst die App schließen.';

  @override
  String get notificationsBlocked => 'Benachrichtigungen sind blockiert.';

  @override
  String get reminderSheetIntro =>
      'Galary-Swipe meldet sich regelmäßig und zeigt dir alle Fotos, die seit der letzten Runde dazugekommen sind: Kamera, Screenshots, WhatsApp, Downloads.';

  @override
  String get remindersOn => 'Erinnerungen an';

  @override
  String get howOften => 'Wie oft?';

  @override
  String get customInterval => 'Eigene';

  @override
  String get whatTime => 'Um wie viel Uhr?';

  @override
  String timeSemantics(String time) {
    return 'Uhrzeit $time, ändern';
  }

  @override
  String reminderSummary(String interval, String time) {
    return 'Erinnerung $interval um $time Uhr. Gibt es keine neuen Fotos, bleibt es still.';
  }

  @override
  String get testReminderButton => 'Test-Erinnerung in 1 Minute';

  @override
  String get oneDayLess => 'Ein Tag weniger';

  @override
  String get oneDayMore => 'Ein Tag mehr';

  @override
  String get reminderToday => 'heute';

  @override
  String get reminderTomorrow => 'morgen';

  @override
  String everyDays(int count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'alle $countString Tage', one: 'jeden Tag');
    return '$_temp0';
  }

  @override
  String everyMonths(int count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'alle $countString Monate',
      one: 'jeden Monat',
    );
    return '$_temp0';
  }

  @override
  String get oneWeek => '1 Woche';

  @override
  String dayCount(int count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$countString Tage', one: '1 Tag');
    return '$_temp0';
  }

  @override
  String monthCount(int count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$countString Monate', one: '1 Monat');
    return '$_temp0';
  }
}
