// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get cancel => 'Cancel';

  @override
  String get back => 'Back';

  @override
  String get tryAgain => 'Try again';

  @override
  String get keep => 'Keep';

  @override
  String get delete => 'Delete';

  @override
  String get undo => 'Undo';

  @override
  String get pause => 'Pause';

  @override
  String get play => 'Play';

  @override
  String get close => 'Close';

  @override
  String get done => 'Done';

  @override
  String get save => 'Save';

  @override
  String get change => 'Change';

  @override
  String get reset => 'Reset';

  @override
  String get view => 'View';

  @override
  String get allow => 'Allow';

  @override
  String get settings => 'Settings';

  @override
  String get photo => 'Photo';

  @override
  String get video => 'Video';

  @override
  String get today => 'Today';

  @override
  String get yesterday => 'Yesterday';

  @override
  String daysAgo(int count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$countString days ago', one: '1 day ago');
    return '$_temp0';
  }

  @override
  String itemCount(int count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$countString items', one: '1 item');
    return '$_temp0';
  }

  @override
  String photoCount(int count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$countString photos', one: '1 photo');
    return '$_temp0';
  }

  @override
  String videoCount(int count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$countString videos', one: '1 video');
    return '$_temp0';
  }

  @override
  String newPhotoCount(int count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString new photos',
      one: '1 new photo',
    );
    return '$_temp0';
  }

  @override
  String get modeAll => 'All media';

  @override
  String get modePhotos => 'Photos';

  @override
  String get modeVideos => 'Videos';

  @override
  String get modeScreenshots => 'Screenshots';

  @override
  String get modeLargeFiles => 'Large files';

  @override
  String get modeLargeFilesCaption => 'Over 25 MB';

  @override
  String get modeNewPhotos => 'New photos';

  @override
  String get appearance => 'Appearance';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get themeSystem => 'System';

  @override
  String get language => 'Language';

  @override
  String get languageSystem => 'System language';

  @override
  String get reminders => 'Reminders';

  @override
  String get homeLoadFailedTitle => 'Couldn\'t read your library';

  @override
  String get homeLoadFailedMessage => 'Something went wrong while looking through your photos and videos.';

  @override
  String get homeEmptyLimitedTitle => 'No media shared yet';

  @override
  String get homeEmptyTitle => 'No photos or videos yet';

  @override
  String get homeEmptyLimitedMessage =>
      'You\'ve given Galary-Swipe access to selected items only, and none are selected.';

  @override
  String get homeEmptyMessage => 'Photos and videos you take or save will show up here, ready to review.';

  @override
  String get chooseItems => 'Choose items';

  @override
  String get refresh => 'Refresh';

  @override
  String modeAllReviewed(String mode) {
    return 'Everything in $mode has been reviewed';
  }

  @override
  String get pausedSessionTitle => 'You have a paused session';

  @override
  String pausedSessionMessage(String paused, String mode) {
    return 'You were cleaning $paused. Starting $mode will close it (everything you kept stays kept).';
  }

  @override
  String pausedSessionMessageSelected(String paused, String items, String mode) {
    return 'You were cleaning $paused and selected $items to delete. Starting $mode will clear that selection. Nothing gets deleted.';
  }

  @override
  String continueMode(String mode) {
    return 'Continue $mode';
  }

  @override
  String startModeInstead(String mode) {
    return 'Start $mode instead';
  }

  @override
  String get closeSessionTitle => 'Close this session?';

  @override
  String get closeSessionMessage => 'Everything you kept stays kept. Unreviewed items will show up in future sessions.';

  @override
  String closeSessionMessageSelected(String items) {
    return 'Your selection of $items will be cleared. Nothing gets deleted.';
  }

  @override
  String get closeSession => 'Close session';

  @override
  String get keepIt => 'Keep it';

  @override
  String get loadingLibrary => 'Gathering your photos...';

  @override
  String get greetingLate => 'Up late?';

  @override
  String get greetingMorning => 'Good morning';

  @override
  String get greetingAfternoon => 'Good afternoon';

  @override
  String get greetingEvening => 'Good evening';

  @override
  String get homeHeadline => 'Let\'s tidy up\nyour gallery.';

  @override
  String get quickFilters => 'Quick filters';

  @override
  String get albums => 'Albums';

  @override
  String get resetTitle => 'Start fresh?';

  @override
  String get resetMessage => 'Items you\'ve already kept will show up again in future sessions. Nothing is deleted.';

  @override
  String get resetHistory => 'Reset review history';

  @override
  String get limitedAccessNote => 'Galary-Swipe can only see the items you selected.';

  @override
  String keptSkipped(int count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString items you already kept are skipped.',
      one: '1 item you already kept is skipped.',
    );
    return '$_temp0';
  }

  @override
  String lastSession(String day) {
    return 'Last session · $day';
  }

  @override
  String lastSessionFreed(String size, String items) {
    return '$size freed from $items';
  }

  @override
  String lastSessionReviewed(String items) {
    return '$items reviewed';
  }

  @override
  String reviewedOfTotal(String reviewed, String total) {
    return '$reviewed of $total reviewed';
  }

  @override
  String itemsSelected(String items) {
    return '$items selected';
  }

  @override
  String continueCleaningSemantics(String mode, String detail) {
    return 'Continue cleaning $mode. $detail';
  }

  @override
  String get continueWhereLeftOff => 'Continue where you left off';

  @override
  String get discardPausedSession => 'Discard paused session';

  @override
  String get allMediaReviewed => 'All media reviewed';

  @override
  String startSwipingSemantics(String items, String size) {
    return 'Start swiping. $items to review, $size';
  }

  @override
  String get wholeGallery => 'Your whole gallery';

  @override
  String get allReviewedLower => 'all reviewed';

  @override
  String get leftToReview => 'left to review';

  @override
  String get allCaughtUp => 'All caught up';

  @override
  String get startSwiping => 'Start swiping';

  @override
  String get noneFound => 'None found';

  @override
  String get allReviewed => 'All reviewed';

  @override
  String albumLeft(String count) {
    return '$count left';
  }

  @override
  String albumSemantics(String name, String detail) {
    return '$name album, $detail';
  }

  @override
  String skippedUnavailable(int count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Skipped $countString items that are no longer on your device',
      one: 'Skipped an item that\'s no longer on your device',
    );
    return '$_temp0';
  }

  @override
  String get nothingDeleted => 'Nothing was deleted. Please try again.';

  @override
  String deleteFailedSome(int count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString items couldn\'t be deleted and stayed in your selection.',
      one: '1 item couldn\'t be deleted and stayed in your selection.',
    );
    return '$_temp0';
  }

  @override
  String freedMovedToTrash(String size, String items) {
    return '$size freed · $items moved to Trash';
  }

  @override
  String freedDeleted(String size, String items) {
    return '$size freed · $items deleted';
  }

  @override
  String get deleteFailed => 'Couldn\'t delete right now. Your selection is still here.';

  @override
  String nothingLeftIn(String mode) {
    return 'There\'s nothing left to review in $mode.';
  }

  @override
  String get backHome => 'Back home';

  @override
  String get mediaLoadFailedTitle => 'Couldn\'t load your media';

  @override
  String get mediaLoadFailedMessage => 'Something went wrong while reading your gallery.';

  @override
  String get moveToTrashQuestion => 'Move to Trash?';

  @override
  String get deletePermanentlyQuestion => 'Delete permanently?';

  @override
  String get trashKeepsNote =>
      'Android keeps trashed items for 30 days, so you can still restore them from your gallery app.';

  @override
  String get noTrashNote => 'This version of Android has no trash. Deleted items can\'t be recovered.';

  @override
  String get moveToTrash => 'Move to Trash';

  @override
  String get deletePermanently => 'Delete permanently';

  @override
  String get queueEmptyTitle => 'Nothing selected yet';

  @override
  String get queueEmptyMessage => 'Swipe left on anything you want to delete. It will wait here until you confirm.';

  @override
  String get backToSwiping => 'Back to swiping';

  @override
  String get deleteQueue => 'Delete queue';

  @override
  String get nothingSelected => 'Nothing selected';

  @override
  String get queueHint => 'Tap an item to keep it. Hold to preview.';

  @override
  String get nothingToDelete => 'Nothing to delete';

  @override
  String moveItemsToTrash(int count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Move $countString items to Trash',
      one: 'Move 1 item to Trash',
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
      other: 'Delete $countString items',
      one: 'Delete 1 item',
    );
    return '$_temp0';
  }

  @override
  String get willBeDeleted => 'will be deleted';

  @override
  String get keptLower => 'kept';

  @override
  String get doubleTapToKeep => 'Double tap to keep';

  @override
  String get doubleTapToDelete => 'Double tap to delete';

  @override
  String get reviewSelection => 'Review selection';

  @override
  String get keepSwiping => 'Keep swiping';

  @override
  String get saveForLater => 'Save for later';

  @override
  String get openRecentlyDeleted => 'Open Recently deleted';

  @override
  String get yourSelection => 'Your selection';

  @override
  String get sessionComplete => 'Session complete';

  @override
  String get selectionPendingMessage => 'Nothing has been deleted yet. Review your selection, then free up the space.';

  @override
  String get nothingReviewedMessage => 'You haven\'t reviewed anything in this session.';

  @override
  String get keptEverythingMessage => 'You kept everything you reviewed.';

  @override
  String get freed => 'freed';

  @override
  String movedToTrashNote(int count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString items moved to Trash. They\'ll be removed for good after 30 days.',
      one: '1 item moved to Trash. It\'ll be removed for good after 30 days.',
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
      other: '$countString items deleted.',
      one: '1 item deleted.',
    );
    return '$_temp0';
  }

  @override
  String get statReviewed => 'reviewed';

  @override
  String get statKept => 'kept';

  @override
  String get statDeleted => 'deleted';

  @override
  String get statSelected => 'selected';

  @override
  String get readyToFreeUp => 'Ready to free up';

  @override
  String get pauseTitle => 'Take a break?';

  @override
  String get pauseMessage => 'Your progress is saved. Pick up right where you left off from the home screen.';

  @override
  String pauseMessageSelected(String items, String size) {
    return 'Your progress is saved, including the $items ($size) you selected. Nothing is deleted until you confirm.';
  }

  @override
  String get saveAndContinueLater => 'Save and continue later';

  @override
  String get reviewAndDeleteNow => 'Review and delete now';

  @override
  String get stampKeep => 'KEEP';

  @override
  String get stampDelete => 'DELETE';

  @override
  String progressSemantics(String mode, String current, String total) {
    return '$mode, item $current of $total';
  }

  @override
  String get deleteQueueEmptySemantics => 'Delete queue, empty';

  @override
  String deleteQueueSemantics(String items, String size) {
    return 'Delete queue, $items, $size';
  }

  @override
  String get undoLastDecision => 'Undo last decision';

  @override
  String get loading => 'Loading';

  @override
  String get deckHint => 'Swipe right to keep, left to delete';

  @override
  String get viewFullScreen => 'View full screen';

  @override
  String get nothingToUndo => 'Nothing to undo';

  @override
  String get releaseToUndo => 'Release to undo';

  @override
  String get pullToUndo => 'Pull to undo';

  @override
  String get openVideoFullScreen => 'Open video full screen';

  @override
  String get cantPlayVideo => 'Can\'t play this video';

  @override
  String get videoCantBePlayed => 'This video can\'t be played';

  @override
  String get formatUnsupported => 'The format may not be supported on this device.';

  @override
  String positionOfDuration(String position, String total) {
    return '$position of $total';
  }

  @override
  String get previewUnavailable => 'Preview unavailable';

  @override
  String get openSettings => 'Open settings';

  @override
  String get permissionDeniedForever =>
      'Access is turned off. In Settings, open Permissions, then Photos and videos, and choose Allow.';

  @override
  String get allowAccess => 'Allow access';

  @override
  String get permissionDenied =>
      'Galary-Swipe can\'t show anything to review without access to your photos and videos.';

  @override
  String get permissionHeadline => 'Swipe through\nyour gallery.';

  @override
  String get permissionTagline => 'Keep what matters. Clear out what doesn\'t.';

  @override
  String get hintSwipeRight => 'Swipe right to keep';

  @override
  String get hintSwipeLeft => 'Swipe left to delete';

  @override
  String get hintPullDown => 'Pull down to undo';

  @override
  String get privacyNote =>
      'Your media stays on your device. Access is only used to show your photos and videos here, and nothing is deleted until you confirm.';

  @override
  String restoredToGallery(int count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString items restored to your gallery',
      one: '1 item restored to your gallery',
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
      other: '$countString items permanently deleted',
      one: '1 item permanently deleted',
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
      other: '$countString items unchanged',
      one: '1 item unchanged',
    );
    return '$_temp0';
  }

  @override
  String get nothingChanged => 'Nothing changed. Please try again.';

  @override
  String get trashActionFailed => 'Couldn\'t do that right now. Please try again.';

  @override
  String get deleteForeverQuestion => 'Delete forever?';

  @override
  String deleteForeverMessage(int count, String size) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString items ($size) will be permanently removed from your phone. This can\'t be undone.',
      one: '1 item ($size) will be permanently removed from your phone. This can\'t be undone.',
    );
    return '$_temp0';
  }

  @override
  String get deleteForever => 'Delete forever';

  @override
  String get noTrashTitle => 'No trash on this Android version';

  @override
  String get noTrashMessage => 'Android 10 and older delete items permanently, so there\'s nothing to restore here.';

  @override
  String get trashLoadFailedTitle => 'Couldn\'t open the trash';

  @override
  String get trashLoadFailedMessage => 'Something went wrong while reading Android\'s trash.';

  @override
  String get trashEmptyTitle => 'Trash is empty';

  @override
  String get trashEmptyMessage =>
      'Things you delete with Galary-Swipe wait here for 30 days, so you can always change your mind.';

  @override
  String get clearSelection => 'Clear selection';

  @override
  String get recentlyDeleted => 'Recently deleted';

  @override
  String get trashKeptFor30Days => 'Kept for 30 days, then removed for good';

  @override
  String trashSummary(String items, String size) {
    return '$items  ·  $size  ·  kept for 30 days';
  }

  @override
  String get systemTrashNote =>
      'This is Android\'s system trash. Your phone\'s Gallery app has its own \'Recently deleted\' for things deleted there, which is why these don\'t show up in it.';

  @override
  String daysShort(String days) {
    return '${days}d';
  }

  @override
  String get removedToday => 'removed today';

  @override
  String daysLeft(int count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString days left',
      one: '1 day left',
    );
    return '$_temp0';
  }

  @override
  String get deleteAll => 'Delete all';

  @override
  String deleteSelected(String count) {
    return 'Delete $count';
  }

  @override
  String get restoreAll => 'Restore all';

  @override
  String restoreSelected(String count) {
    return 'Restore $count';
  }

  @override
  String reminderSince(String day) {
    return 'Since the last round · $day';
  }

  @override
  String get reminderSettingsTooltip => 'Reminder settings';

  @override
  String nextReminder(String time) {
    return 'Next reminder $time';
  }

  @override
  String get reviewNow => 'Review now';

  @override
  String get setUpReminders => 'Set up reminders';

  @override
  String get remindRegularly => 'Remind me regularly';

  @override
  String get remindRegularlySubtitle => 'Review new photos every week or month';

  @override
  String get notificationsOff => 'Notifications are off';

  @override
  String get reminderTimeHelp => 'Reminder time';

  @override
  String get notificationsBlockedSave => 'Notifications are blocked. Allow them so the reminder can reach you.';

  @override
  String get testReminderScheduled => 'The test reminder arrives in about a minute. You can close the app.';

  @override
  String get notificationsBlocked => 'Notifications are blocked.';

  @override
  String get reminderSheetIntro =>
      'Galary-Swipe checks in regularly and shows you every photo added since the last round: camera, screenshots, WhatsApp, downloads.';

  @override
  String get remindersOn => 'Reminders on';

  @override
  String get howOften => 'How often?';

  @override
  String get customInterval => 'Custom';

  @override
  String get whatTime => 'What time?';

  @override
  String timeSemantics(String time) {
    return 'Time $time, change';
  }

  @override
  String reminderSummary(String interval, String time) {
    return 'Reminder $interval at $time. If there are no new photos, it stays quiet.';
  }

  @override
  String get testReminderButton => 'Test reminder in 1 minute';

  @override
  String get oneDayLess => 'One day less';

  @override
  String get oneDayMore => 'One day more';

  @override
  String get reminderToday => 'today';

  @override
  String get reminderTomorrow => 'tomorrow';

  @override
  String everyDays(int count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'every $countString days',
      one: 'every day',
    );
    return '$_temp0';
  }

  @override
  String everyMonths(int count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'every $countString months',
      one: 'every month',
    );
    return '$_temp0';
  }

  @override
  String get oneWeek => '1 week';

  @override
  String dayCount(int count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$countString days', one: '1 day');
    return '$_temp0';
  }

  @override
  String monthCount(int count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$countString months', one: '1 month');
    return '$_temp0';
  }
}
