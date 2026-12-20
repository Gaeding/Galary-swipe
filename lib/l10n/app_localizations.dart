import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_de.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale) : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate = _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates = <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[Locale('de'), Locale('en')];

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @tryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get tryAgain;

  /// No description provided for @keep.
  ///
  /// In en, this message translates to:
  /// **'Keep'**
  String get keep;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @undo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get undo;

  /// No description provided for @pause.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get pause;

  /// No description provided for @play.
  ///
  /// In en, this message translates to:
  /// **'Play'**
  String get play;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @change.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get change;

  /// No description provided for @reset.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get reset;

  /// No description provided for @view.
  ///
  /// In en, this message translates to:
  /// **'View'**
  String get view;

  /// No description provided for @allow.
  ///
  /// In en, this message translates to:
  /// **'Allow'**
  String get allow;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @photo.
  ///
  /// In en, this message translates to:
  /// **'Photo'**
  String get photo;

  /// No description provided for @video.
  ///
  /// In en, this message translates to:
  /// **'Video'**
  String get video;

  /// No description provided for @today.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get today;

  /// No description provided for @yesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get yesterday;

  /// No description provided for @daysAgo.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day ago} other{{count} days ago}}'**
  String daysAgo(int count);

  /// No description provided for @itemCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 item} other{{count} items}}'**
  String itemCount(int count);

  /// No description provided for @photoCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 photo} other{{count} photos}}'**
  String photoCount(int count);

  /// No description provided for @videoCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 video} other{{count} videos}}'**
  String videoCount(int count);

  /// No description provided for @newPhotoCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 new photo} other{{count} new photos}}'**
  String newPhotoCount(int count);

  /// No description provided for @modeAll.
  ///
  /// In en, this message translates to:
  /// **'All media'**
  String get modeAll;

  /// No description provided for @modePhotos.
  ///
  /// In en, this message translates to:
  /// **'Photos'**
  String get modePhotos;

  /// No description provided for @modeVideos.
  ///
  /// In en, this message translates to:
  /// **'Videos'**
  String get modeVideos;

  /// No description provided for @modeScreenshots.
  ///
  /// In en, this message translates to:
  /// **'Screenshots'**
  String get modeScreenshots;

  /// No description provided for @modeLargeFiles.
  ///
  /// In en, this message translates to:
  /// **'Large files'**
  String get modeLargeFiles;

  /// No description provided for @modeLargeFilesCaption.
  ///
  /// In en, this message translates to:
  /// **'Over 25 MB'**
  String get modeLargeFilesCaption;

  /// No description provided for @modeNewPhotos.
  ///
  /// In en, this message translates to:
  /// **'New photos'**
  String get modeNewPhotos;

  /// No description provided for @appearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get appearance;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// No description provided for @themeSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get themeSystem;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @languageSystem.
  ///
  /// In en, this message translates to:
  /// **'System language'**
  String get languageSystem;

  /// No description provided for @reminders.
  ///
  /// In en, this message translates to:
  /// **'Reminders'**
  String get reminders;

  /// No description provided for @homeLoadFailedTitle.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t read your library'**
  String get homeLoadFailedTitle;

  /// No description provided for @homeLoadFailedMessage.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong while looking through your photos and videos.'**
  String get homeLoadFailedMessage;

  /// No description provided for @homeEmptyLimitedTitle.
  ///
  /// In en, this message translates to:
  /// **'No media shared yet'**
  String get homeEmptyLimitedTitle;

  /// No description provided for @homeEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No photos or videos yet'**
  String get homeEmptyTitle;

  /// No description provided for @homeEmptyLimitedMessage.
  ///
  /// In en, this message translates to:
  /// **'You\'ve given Galary-Swipe access to selected items only, and none are selected.'**
  String get homeEmptyLimitedMessage;

  /// No description provided for @homeEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'Photos and videos you take or save will show up here, ready to review.'**
  String get homeEmptyMessage;

  /// No description provided for @chooseItems.
  ///
  /// In en, this message translates to:
  /// **'Choose items'**
  String get chooseItems;

  /// No description provided for @refresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get refresh;

  /// No description provided for @modeAllReviewed.
  ///
  /// In en, this message translates to:
  /// **'Everything in {mode} has been reviewed'**
  String modeAllReviewed(String mode);

  /// No description provided for @pausedSessionTitle.
  ///
  /// In en, this message translates to:
  /// **'You have a paused session'**
  String get pausedSessionTitle;

  /// No description provided for @pausedSessionMessage.
  ///
  /// In en, this message translates to:
  /// **'You were cleaning {paused}. Starting {mode} will close it (everything you kept stays kept).'**
  String pausedSessionMessage(String paused, String mode);

  /// No description provided for @pausedSessionMessageSelected.
  ///
  /// In en, this message translates to:
  /// **'You were cleaning {paused} and selected {items} to delete. Starting {mode} will clear that selection. Nothing gets deleted.'**
  String pausedSessionMessageSelected(String paused, String items, String mode);

  /// No description provided for @continueMode.
  ///
  /// In en, this message translates to:
  /// **'Continue {mode}'**
  String continueMode(String mode);

  /// No description provided for @startModeInstead.
  ///
  /// In en, this message translates to:
  /// **'Start {mode} instead'**
  String startModeInstead(String mode);

  /// No description provided for @closeSessionTitle.
  ///
  /// In en, this message translates to:
  /// **'Close this session?'**
  String get closeSessionTitle;

  /// No description provided for @closeSessionMessage.
  ///
  /// In en, this message translates to:
  /// **'Everything you kept stays kept. Unreviewed items will show up in future sessions.'**
  String get closeSessionMessage;

  /// No description provided for @closeSessionMessageSelected.
  ///
  /// In en, this message translates to:
  /// **'Your selection of {items} will be cleared. Nothing gets deleted.'**
  String closeSessionMessageSelected(String items);

  /// No description provided for @closeSession.
  ///
  /// In en, this message translates to:
  /// **'Close session'**
  String get closeSession;

  /// No description provided for @keepIt.
  ///
  /// In en, this message translates to:
  /// **'Keep it'**
  String get keepIt;

  /// No description provided for @loadingLibrary.
  ///
  /// In en, this message translates to:
  /// **'Gathering your photos...'**
  String get loadingLibrary;

  /// No description provided for @greetingLate.
  ///
  /// In en, this message translates to:
  /// **'Up late?'**
  String get greetingLate;

  /// No description provided for @greetingMorning.
  ///
  /// In en, this message translates to:
  /// **'Good morning'**
  String get greetingMorning;

  /// No description provided for @greetingAfternoon.
  ///
  /// In en, this message translates to:
  /// **'Good afternoon'**
  String get greetingAfternoon;

  /// No description provided for @greetingEvening.
  ///
  /// In en, this message translates to:
  /// **'Good evening'**
  String get greetingEvening;

  /// No description provided for @homeHeadline.
  ///
  /// In en, this message translates to:
  /// **'Let\'s tidy up\nyour gallery.'**
  String get homeHeadline;

  /// No description provided for @quickFilters.
  ///
  /// In en, this message translates to:
  /// **'Quick filters'**
  String get quickFilters;

  /// No description provided for @albums.
  ///
  /// In en, this message translates to:
  /// **'Albums'**
  String get albums;

  /// No description provided for @resetTitle.
  ///
  /// In en, this message translates to:
  /// **'Start fresh?'**
  String get resetTitle;

  /// No description provided for @resetMessage.
  ///
  /// In en, this message translates to:
  /// **'Items you\'ve already kept will show up again in future sessions. Nothing is deleted.'**
  String get resetMessage;

  /// No description provided for @resetHistory.
  ///
  /// In en, this message translates to:
  /// **'Reset review history'**
  String get resetHistory;

  /// No description provided for @limitedAccessNote.
  ///
  /// In en, this message translates to:
  /// **'Galary-Swipe can only see the items you selected.'**
  String get limitedAccessNote;

  /// No description provided for @keptSkipped.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 item you already kept is skipped.} other{{count} items you already kept are skipped.}}'**
  String keptSkipped(int count);

  /// No description provided for @lastSession.
  ///
  /// In en, this message translates to:
  /// **'Last session · {day}'**
  String lastSession(String day);

  /// No description provided for @lastSessionFreed.
  ///
  /// In en, this message translates to:
  /// **'{size} freed from {items}'**
  String lastSessionFreed(String size, String items);

  /// No description provided for @lastSessionReviewed.
  ///
  /// In en, this message translates to:
  /// **'{items} reviewed'**
  String lastSessionReviewed(String items);

  /// No description provided for @reviewedOfTotal.
  ///
  /// In en, this message translates to:
  /// **'{reviewed} of {total} reviewed'**
  String reviewedOfTotal(String reviewed, String total);

  /// No description provided for @itemsSelected.
  ///
  /// In en, this message translates to:
  /// **'{items} selected'**
  String itemsSelected(String items);

  /// No description provided for @continueCleaningSemantics.
  ///
  /// In en, this message translates to:
  /// **'Continue cleaning {mode}. {detail}'**
  String continueCleaningSemantics(String mode, String detail);

  /// No description provided for @continueWhereLeftOff.
  ///
  /// In en, this message translates to:
  /// **'Continue where you left off'**
  String get continueWhereLeftOff;

  /// No description provided for @discardPausedSession.
  ///
  /// In en, this message translates to:
  /// **'Discard paused session'**
  String get discardPausedSession;

  /// No description provided for @allMediaReviewed.
  ///
  /// In en, this message translates to:
  /// **'All media reviewed'**
  String get allMediaReviewed;

  /// No description provided for @startSwipingSemantics.
  ///
  /// In en, this message translates to:
  /// **'Start swiping. {items} to review, {size}'**
  String startSwipingSemantics(String items, String size);

  /// No description provided for @wholeGallery.
  ///
  /// In en, this message translates to:
  /// **'Your whole gallery'**
  String get wholeGallery;

  /// No description provided for @allReviewedLower.
  ///
  /// In en, this message translates to:
  /// **'all reviewed'**
  String get allReviewedLower;

  /// No description provided for @leftToReview.
  ///
  /// In en, this message translates to:
  /// **'left to review'**
  String get leftToReview;

  /// No description provided for @allCaughtUp.
  ///
  /// In en, this message translates to:
  /// **'All caught up'**
  String get allCaughtUp;

  /// No description provided for @startSwiping.
  ///
  /// In en, this message translates to:
  /// **'Start swiping'**
  String get startSwiping;

  /// No description provided for @noneFound.
  ///
  /// In en, this message translates to:
  /// **'None found'**
  String get noneFound;

  /// No description provided for @allReviewed.
  ///
  /// In en, this message translates to:
  /// **'All reviewed'**
  String get allReviewed;

  /// No description provided for @albumLeft.
  ///
  /// In en, this message translates to:
  /// **'{count} left'**
  String albumLeft(String count);

  /// No description provided for @albumSemantics.
  ///
  /// In en, this message translates to:
  /// **'{name} album, {detail}'**
  String albumSemantics(String name, String detail);

  /// No description provided for @skippedUnavailable.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Skipped an item that\'s no longer on your device} other{Skipped {count} items that are no longer on your device}}'**
  String skippedUnavailable(int count);

  /// No description provided for @nothingDeleted.
  ///
  /// In en, this message translates to:
  /// **'Nothing was deleted. Please try again.'**
  String get nothingDeleted;

  /// No description provided for @deleteFailedSome.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 item couldn\'t be deleted and stayed in your selection.} other{{count} items couldn\'t be deleted and stayed in your selection.}}'**
  String deleteFailedSome(int count);

  /// No description provided for @freedMovedToTrash.
  ///
  /// In en, this message translates to:
  /// **'{size} freed · {items} moved to Trash'**
  String freedMovedToTrash(String size, String items);

  /// No description provided for @freedDeleted.
  ///
  /// In en, this message translates to:
  /// **'{size} freed · {items} deleted'**
  String freedDeleted(String size, String items);

  /// No description provided for @deleteFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t delete right now. Your selection is still here.'**
  String get deleteFailed;

  /// No description provided for @nothingLeftIn.
  ///
  /// In en, this message translates to:
  /// **'There\'s nothing left to review in {mode}.'**
  String nothingLeftIn(String mode);

  /// No description provided for @backHome.
  ///
  /// In en, this message translates to:
  /// **'Back home'**
  String get backHome;

  /// No description provided for @mediaLoadFailedTitle.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load your media'**
  String get mediaLoadFailedTitle;

  /// No description provided for @mediaLoadFailedMessage.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong while reading your gallery.'**
  String get mediaLoadFailedMessage;

  /// No description provided for @moveToTrashQuestion.
  ///
  /// In en, this message translates to:
  /// **'Move to Trash?'**
  String get moveToTrashQuestion;

  /// No description provided for @deletePermanentlyQuestion.
  ///
  /// In en, this message translates to:
  /// **'Delete permanently?'**
  String get deletePermanentlyQuestion;

  /// No description provided for @trashKeepsNote.
  ///
  /// In en, this message translates to:
  /// **'Android keeps trashed items for 30 days, so you can still restore them from your gallery app.'**
  String get trashKeepsNote;

  /// No description provided for @noTrashNote.
  ///
  /// In en, this message translates to:
  /// **'This version of Android has no trash. Deleted items can\'t be recovered.'**
  String get noTrashNote;

  /// No description provided for @moveToTrash.
  ///
  /// In en, this message translates to:
  /// **'Move to Trash'**
  String get moveToTrash;

  /// No description provided for @deletePermanently.
  ///
  /// In en, this message translates to:
  /// **'Delete permanently'**
  String get deletePermanently;

  /// No description provided for @queueEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing selected yet'**
  String get queueEmptyTitle;

  /// No description provided for @queueEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'Swipe left on anything you want to delete. It will wait here until you confirm.'**
  String get queueEmptyMessage;

  /// No description provided for @backToSwiping.
  ///
  /// In en, this message translates to:
  /// **'Back to swiping'**
  String get backToSwiping;

  /// No description provided for @deleteQueue.
  ///
  /// In en, this message translates to:
  /// **'Delete queue'**
  String get deleteQueue;

  /// No description provided for @nothingSelected.
  ///
  /// In en, this message translates to:
  /// **'Nothing selected'**
  String get nothingSelected;

  /// No description provided for @queueHint.
  ///
  /// In en, this message translates to:
  /// **'Tap an item to keep it. Hold to preview.'**
  String get queueHint;

  /// No description provided for @nothingToDelete.
  ///
  /// In en, this message translates to:
  /// **'Nothing to delete'**
  String get nothingToDelete;

  /// No description provided for @moveItemsToTrash.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Move 1 item to Trash} other{Move {count} items to Trash}}'**
  String moveItemsToTrash(int count);

  /// No description provided for @deleteItems.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Delete 1 item} other{Delete {count} items}}'**
  String deleteItems(int count);

  /// No description provided for @willBeDeleted.
  ///
  /// In en, this message translates to:
  /// **'will be deleted'**
  String get willBeDeleted;

  /// No description provided for @keptLower.
  ///
  /// In en, this message translates to:
  /// **'kept'**
  String get keptLower;

  /// No description provided for @doubleTapToKeep.
  ///
  /// In en, this message translates to:
  /// **'Double tap to keep'**
  String get doubleTapToKeep;

  /// No description provided for @doubleTapToDelete.
  ///
  /// In en, this message translates to:
  /// **'Double tap to delete'**
  String get doubleTapToDelete;

  /// No description provided for @reviewSelection.
  ///
  /// In en, this message translates to:
  /// **'Review selection'**
  String get reviewSelection;

  /// No description provided for @keepSwiping.
  ///
  /// In en, this message translates to:
  /// **'Keep swiping'**
  String get keepSwiping;

  /// No description provided for @saveForLater.
  ///
  /// In en, this message translates to:
  /// **'Save for later'**
  String get saveForLater;

  /// No description provided for @openRecentlyDeleted.
  ///
  /// In en, this message translates to:
  /// **'Open Recently deleted'**
  String get openRecentlyDeleted;

  /// No description provided for @yourSelection.
  ///
  /// In en, this message translates to:
  /// **'Your selection'**
  String get yourSelection;

  /// No description provided for @sessionComplete.
  ///
  /// In en, this message translates to:
  /// **'Session complete'**
  String get sessionComplete;

  /// No description provided for @selectionPendingMessage.
  ///
  /// In en, this message translates to:
  /// **'Nothing has been deleted yet. Review your selection, then free up the space.'**
  String get selectionPendingMessage;

  /// No description provided for @nothingReviewedMessage.
  ///
  /// In en, this message translates to:
  /// **'You haven\'t reviewed anything in this session.'**
  String get nothingReviewedMessage;

  /// No description provided for @keptEverythingMessage.
  ///
  /// In en, this message translates to:
  /// **'You kept everything you reviewed.'**
  String get keptEverythingMessage;

  /// No description provided for @freed.
  ///
  /// In en, this message translates to:
  /// **'freed'**
  String get freed;

  /// No description provided for @movedToTrashNote.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 item moved to Trash. It\'ll be removed for good after 30 days.} other{{count} items moved to Trash. They\'ll be removed for good after 30 days.}}'**
  String movedToTrashNote(int count);

  /// No description provided for @deletedNote.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 item deleted.} other{{count} items deleted.}}'**
  String deletedNote(int count);

  /// No description provided for @statReviewed.
  ///
  /// In en, this message translates to:
  /// **'reviewed'**
  String get statReviewed;

  /// No description provided for @statKept.
  ///
  /// In en, this message translates to:
  /// **'kept'**
  String get statKept;

  /// No description provided for @statDeleted.
  ///
  /// In en, this message translates to:
  /// **'deleted'**
  String get statDeleted;

  /// No description provided for @statSelected.
  ///
  /// In en, this message translates to:
  /// **'selected'**
  String get statSelected;

  /// No description provided for @readyToFreeUp.
  ///
  /// In en, this message translates to:
  /// **'Ready to free up'**
  String get readyToFreeUp;

  /// No description provided for @pauseTitle.
  ///
  /// In en, this message translates to:
  /// **'Take a break?'**
  String get pauseTitle;

  /// No description provided for @pauseMessage.
  ///
  /// In en, this message translates to:
  /// **'Your progress is saved. Pick up right where you left off from the home screen.'**
  String get pauseMessage;

  /// No description provided for @pauseMessageSelected.
  ///
  /// In en, this message translates to:
  /// **'Your progress is saved, including the {items} ({size}) you selected. Nothing is deleted until you confirm.'**
  String pauseMessageSelected(String items, String size);

  /// No description provided for @saveAndContinueLater.
  ///
  /// In en, this message translates to:
  /// **'Save and continue later'**
  String get saveAndContinueLater;

  /// No description provided for @reviewAndDeleteNow.
  ///
  /// In en, this message translates to:
  /// **'Review and delete now'**
  String get reviewAndDeleteNow;

  /// No description provided for @stampKeep.
  ///
  /// In en, this message translates to:
  /// **'KEEP'**
  String get stampKeep;

  /// No description provided for @stampDelete.
  ///
  /// In en, this message translates to:
  /// **'DELETE'**
  String get stampDelete;

  /// No description provided for @progressSemantics.
  ///
  /// In en, this message translates to:
  /// **'{mode}, item {current} of {total}'**
  String progressSemantics(String mode, String current, String total);

  /// No description provided for @deleteQueueEmptySemantics.
  ///
  /// In en, this message translates to:
  /// **'Delete queue, empty'**
  String get deleteQueueEmptySemantics;

  /// No description provided for @deleteQueueSemantics.
  ///
  /// In en, this message translates to:
  /// **'Delete queue, {items}, {size}'**
  String deleteQueueSemantics(String items, String size);

  /// No description provided for @undoLastDecision.
  ///
  /// In en, this message translates to:
  /// **'Undo last decision'**
  String get undoLastDecision;

  /// No description provided for @loading.
  ///
  /// In en, this message translates to:
  /// **'Loading'**
  String get loading;

  /// No description provided for @deckHint.
  ///
  /// In en, this message translates to:
  /// **'Swipe right to keep, left to delete'**
  String get deckHint;

  /// No description provided for @viewFullScreen.
  ///
  /// In en, this message translates to:
  /// **'View full screen'**
  String get viewFullScreen;

  /// No description provided for @nothingToUndo.
  ///
  /// In en, this message translates to:
  /// **'Nothing to undo'**
  String get nothingToUndo;

  /// No description provided for @releaseToUndo.
  ///
  /// In en, this message translates to:
  /// **'Release to undo'**
  String get releaseToUndo;

  /// No description provided for @pullToUndo.
  ///
  /// In en, this message translates to:
  /// **'Pull to undo'**
  String get pullToUndo;

  /// No description provided for @openVideoFullScreen.
  ///
  /// In en, this message translates to:
  /// **'Open video full screen'**
  String get openVideoFullScreen;

  /// No description provided for @cantPlayVideo.
  ///
  /// In en, this message translates to:
  /// **'Can\'t play this video'**
  String get cantPlayVideo;

  /// No description provided for @videoCantBePlayed.
  ///
  /// In en, this message translates to:
  /// **'This video can\'t be played'**
  String get videoCantBePlayed;

  /// No description provided for @formatUnsupported.
  ///
  /// In en, this message translates to:
  /// **'The format may not be supported on this device.'**
  String get formatUnsupported;

  /// No description provided for @positionOfDuration.
  ///
  /// In en, this message translates to:
  /// **'{position} of {total}'**
  String positionOfDuration(String position, String total);

  /// No description provided for @previewUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Preview unavailable'**
  String get previewUnavailable;

  /// No description provided for @openSettings.
  ///
  /// In en, this message translates to:
  /// **'Open settings'**
  String get openSettings;

  /// No description provided for @permissionDeniedForever.
  ///
  /// In en, this message translates to:
  /// **'Access is turned off. In Settings, open Permissions, then Photos and videos, and choose Allow.'**
  String get permissionDeniedForever;

  /// No description provided for @allowAccess.
  ///
  /// In en, this message translates to:
  /// **'Allow access'**
  String get allowAccess;

  /// No description provided for @permissionDenied.
  ///
  /// In en, this message translates to:
  /// **'Galary-Swipe can\'t show anything to review without access to your photos and videos.'**
  String get permissionDenied;

  /// No description provided for @permissionHeadline.
  ///
  /// In en, this message translates to:
  /// **'Swipe through\nyour gallery.'**
  String get permissionHeadline;

  /// No description provided for @permissionTagline.
  ///
  /// In en, this message translates to:
  /// **'Keep what matters. Clear out what doesn\'t.'**
  String get permissionTagline;

  /// No description provided for @hintSwipeRight.
  ///
  /// In en, this message translates to:
  /// **'Swipe right to keep'**
  String get hintSwipeRight;

  /// No description provided for @hintSwipeLeft.
  ///
  /// In en, this message translates to:
  /// **'Swipe left to delete'**
  String get hintSwipeLeft;

  /// No description provided for @hintPullDown.
  ///
  /// In en, this message translates to:
  /// **'Pull down to undo'**
  String get hintPullDown;

  /// No description provided for @privacyNote.
  ///
  /// In en, this message translates to:
  /// **'Your media stays on your device. Access is only used to show your photos and videos here, and nothing is deleted until you confirm.'**
  String get privacyNote;

  /// No description provided for @restoredToGallery.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 item restored to your gallery} other{{count} items restored to your gallery}}'**
  String restoredToGallery(int count);

  /// No description provided for @permanentlyDeleted.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 item permanently deleted} other{{count} items permanently deleted}}'**
  String permanentlyDeleted(int count);

  /// No description provided for @itemsUnchanged.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 item unchanged} other{{count} items unchanged}}'**
  String itemsUnchanged(int count);

  /// No description provided for @nothingChanged.
  ///
  /// In en, this message translates to:
  /// **'Nothing changed. Please try again.'**
  String get nothingChanged;

  /// No description provided for @trashActionFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t do that right now. Please try again.'**
  String get trashActionFailed;

  /// No description provided for @deleteForeverQuestion.
  ///
  /// In en, this message translates to:
  /// **'Delete forever?'**
  String get deleteForeverQuestion;

  /// No description provided for @deleteForeverMessage.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 item ({size}) will be permanently removed from your phone. This can\'t be undone.} other{{count} items ({size}) will be permanently removed from your phone. This can\'t be undone.}}'**
  String deleteForeverMessage(int count, String size);

  /// No description provided for @deleteForever.
  ///
  /// In en, this message translates to:
  /// **'Delete forever'**
  String get deleteForever;

  /// No description provided for @noTrashTitle.
  ///
  /// In en, this message translates to:
  /// **'No trash on this Android version'**
  String get noTrashTitle;

  /// No description provided for @noTrashMessage.
  ///
  /// In en, this message translates to:
  /// **'Android 10 and older delete items permanently, so there\'s nothing to restore here.'**
  String get noTrashMessage;

  /// No description provided for @trashLoadFailedTitle.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t open the trash'**
  String get trashLoadFailedTitle;

  /// No description provided for @trashLoadFailedMessage.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong while reading Android\'s trash.'**
  String get trashLoadFailedMessage;

  /// No description provided for @trashEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Trash is empty'**
  String get trashEmptyTitle;

  /// No description provided for @trashEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'Things you delete with Galary-Swipe wait here for 30 days, so you can always change your mind.'**
  String get trashEmptyMessage;

  /// No description provided for @clearSelection.
  ///
  /// In en, this message translates to:
  /// **'Clear selection'**
  String get clearSelection;

  /// No description provided for @recentlyDeleted.
  ///
  /// In en, this message translates to:
  /// **'Recently deleted'**
  String get recentlyDeleted;

  /// No description provided for @trashKeptFor30Days.
  ///
  /// In en, this message translates to:
  /// **'Kept for 30 days, then removed for good'**
  String get trashKeptFor30Days;

  /// No description provided for @trashSummary.
  ///
  /// In en, this message translates to:
  /// **'{items}  ·  {size}  ·  kept for 30 days'**
  String trashSummary(String items, String size);

  /// No description provided for @systemTrashNote.
  ///
  /// In en, this message translates to:
  /// **'This is Android\'s system trash. Your phone\'s Gallery app has its own \'Recently deleted\' for things deleted there, which is why these don\'t show up in it.'**
  String get systemTrashNote;

  /// No description provided for @daysShort.
  ///
  /// In en, this message translates to:
  /// **'{days}d'**
  String daysShort(String days);

  /// No description provided for @removedToday.
  ///
  /// In en, this message translates to:
  /// **'removed today'**
  String get removedToday;

  /// No description provided for @daysLeft.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day left} other{{count} days left}}'**
  String daysLeft(int count);

  /// No description provided for @deleteAll.
  ///
  /// In en, this message translates to:
  /// **'Delete all'**
  String get deleteAll;

  /// No description provided for @deleteSelected.
  ///
  /// In en, this message translates to:
  /// **'Delete {count}'**
  String deleteSelected(String count);

  /// No description provided for @restoreAll.
  ///
  /// In en, this message translates to:
  /// **'Restore all'**
  String get restoreAll;

  /// No description provided for @restoreSelected.
  ///
  /// In en, this message translates to:
  /// **'Restore {count}'**
  String restoreSelected(String count);

  /// No description provided for @reminderSince.
  ///
  /// In en, this message translates to:
  /// **'Since the last round · {day}'**
  String reminderSince(String day);

  /// No description provided for @reminderSettingsTooltip.
  ///
  /// In en, this message translates to:
  /// **'Reminder settings'**
  String get reminderSettingsTooltip;

  /// No description provided for @nextReminder.
  ///
  /// In en, this message translates to:
  /// **'Next reminder {time}'**
  String nextReminder(String time);

  /// No description provided for @reviewNow.
  ///
  /// In en, this message translates to:
  /// **'Review now'**
  String get reviewNow;

  /// No description provided for @setUpReminders.
  ///
  /// In en, this message translates to:
  /// **'Set up reminders'**
  String get setUpReminders;

  /// No description provided for @remindRegularly.
  ///
  /// In en, this message translates to:
  /// **'Remind me regularly'**
  String get remindRegularly;

  /// No description provided for @remindRegularlySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Review new photos every week or month'**
  String get remindRegularlySubtitle;

  /// No description provided for @notificationsOff.
  ///
  /// In en, this message translates to:
  /// **'Notifications are off'**
  String get notificationsOff;

  /// No description provided for @reminderTimeHelp.
  ///
  /// In en, this message translates to:
  /// **'Reminder time'**
  String get reminderTimeHelp;

  /// No description provided for @notificationsBlockedSave.
  ///
  /// In en, this message translates to:
  /// **'Notifications are blocked. Allow them so the reminder can reach you.'**
  String get notificationsBlockedSave;

  /// No description provided for @testReminderScheduled.
  ///
  /// In en, this message translates to:
  /// **'The test reminder arrives in about a minute. You can close the app.'**
  String get testReminderScheduled;

  /// No description provided for @notificationsBlocked.
  ///
  /// In en, this message translates to:
  /// **'Notifications are blocked.'**
  String get notificationsBlocked;

  /// No description provided for @reminderSheetIntro.
  ///
  /// In en, this message translates to:
  /// **'Galary-Swipe checks in regularly and shows you every photo added since the last round: camera, screenshots, WhatsApp, downloads.'**
  String get reminderSheetIntro;

  /// No description provided for @remindersOn.
  ///
  /// In en, this message translates to:
  /// **'Reminders on'**
  String get remindersOn;

  /// No description provided for @howOften.
  ///
  /// In en, this message translates to:
  /// **'How often?'**
  String get howOften;

  /// No description provided for @customInterval.
  ///
  /// In en, this message translates to:
  /// **'Custom'**
  String get customInterval;

  /// No description provided for @whatTime.
  ///
  /// In en, this message translates to:
  /// **'What time?'**
  String get whatTime;

  /// No description provided for @timeSemantics.
  ///
  /// In en, this message translates to:
  /// **'Time {time}, change'**
  String timeSemantics(String time);

  /// No description provided for @reminderSummary.
  ///
  /// In en, this message translates to:
  /// **'Reminder {interval} at {time}. If there are no new photos, it stays quiet.'**
  String reminderSummary(String interval, String time);

  /// No description provided for @testReminderButton.
  ///
  /// In en, this message translates to:
  /// **'Test reminder in 1 minute'**
  String get testReminderButton;

  /// No description provided for @oneDayLess.
  ///
  /// In en, this message translates to:
  /// **'One day less'**
  String get oneDayLess;

  /// No description provided for @oneDayMore.
  ///
  /// In en, this message translates to:
  /// **'One day more'**
  String get oneDayMore;

  /// No description provided for @reminderToday.
  ///
  /// In en, this message translates to:
  /// **'today'**
  String get reminderToday;

  /// No description provided for @reminderTomorrow.
  ///
  /// In en, this message translates to:
  /// **'tomorrow'**
  String get reminderTomorrow;

  /// No description provided for @everyDays.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{every day} other{every {count} days}}'**
  String everyDays(int count);

  /// No description provided for @everyMonths.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{every month} other{every {count} months}}'**
  String everyMonths(int count);

  /// No description provided for @oneWeek.
  ///
  /// In en, this message translates to:
  /// **'1 week'**
  String get oneWeek;

  /// No description provided for @dayCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day} other{{count} days}}'**
  String dayCount(int count);

  /// No description provided for @monthCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 month} other{{count} months}}'**
  String monthCount(int count);
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>['de', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'de':
      return AppLocalizationsDe();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
