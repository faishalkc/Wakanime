import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_id.dart';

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
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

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
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('id'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Wakanime'**
  String get appTitle;

  /// No description provided for @appSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Offline Anime Watchlist Manager'**
  String get appSubtitle;

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navSeasons.
  ///
  /// In en, this message translates to:
  /// **'Seasons'**
  String get navSeasons;

  /// No description provided for @navSchedule.
  ///
  /// In en, this message translates to:
  /// **'Schedule'**
  String get navSchedule;

  /// No description provided for @navSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get navSettings;

  /// No description provided for @searchWatchlistHint.
  ///
  /// In en, this message translates to:
  /// **'Search watchlist...'**
  String get searchWatchlistHint;

  /// No description provided for @searchSeasonalHint.
  ///
  /// In en, this message translates to:
  /// **'Search seasonal anime...'**
  String get searchSeasonalHint;

  /// No description provided for @clearSearchTooltip.
  ///
  /// In en, this message translates to:
  /// **'Clear Search'**
  String get clearSearchTooltip;

  /// No description provided for @clearSearchAction.
  ///
  /// In en, this message translates to:
  /// **'Clear Search'**
  String get clearSearchAction;

  /// No description provided for @filterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get filterAll;

  /// No description provided for @noAnimeInWatchlistTitle.
  ///
  /// In en, this message translates to:
  /// **'No Anime in Watchlist'**
  String get noAnimeInWatchlistTitle;

  /// No description provided for @noAnimeInWatchlistMessage.
  ///
  /// In en, this message translates to:
  /// **'Your watchlist is empty. Add anime from Seasons to track them here.'**
  String get noAnimeInWatchlistMessage;

  /// No description provided for @browseSeasonsAction.
  ///
  /// In en, this message translates to:
  /// **'Browse Seasons'**
  String get browseSeasonsAction;

  /// No description provided for @noAnimeFoundTitle.
  ///
  /// In en, this message translates to:
  /// **'No Anime Found'**
  String get noAnimeFoundTitle;

  /// No description provided for @noAnimeWithStatusMessage.
  ///
  /// In en, this message translates to:
  /// **'No anime with status \"{status}\".'**
  String noAnimeWithStatusMessage(String status);

  /// No description provided for @noWatchlistMatchMessage.
  ///
  /// In en, this message translates to:
  /// **'No watchlist anime matches \"{query}\".'**
  String noWatchlistMatchMessage(String query);

  /// No description provided for @previousSeasonTooltip.
  ///
  /// In en, this message translates to:
  /// **'Previous Season'**
  String get previousSeasonTooltip;

  /// No description provided for @nextSeasonTooltip.
  ///
  /// In en, this message translates to:
  /// **'Next Season'**
  String get nextSeasonTooltip;

  /// No description provided for @addAnimeLabel.
  ///
  /// In en, this message translates to:
  /// **'Add Anime'**
  String get addAnimeLabel;

  /// No description provided for @importFromApiLabel.
  ///
  /// In en, this message translates to:
  /// **'Import from API'**
  String get importFromApiLabel;

  /// No description provided for @importingLabel.
  ///
  /// In en, this message translates to:
  /// **'Importing...'**
  String get importingLabel;

  /// No description provided for @importingSeasonTitle.
  ///
  /// In en, this message translates to:
  /// **'Importing {season}...'**
  String importingSeasonTitle(String season);

  /// No description provided for @seasonalAnimeHeader.
  ///
  /// In en, this message translates to:
  /// **'Seasonal Anime'**
  String get seasonalAnimeHeader;

  /// No description provided for @titlesCount.
  ///
  /// In en, this message translates to:
  /// **'{count} Titles'**
  String titlesCount(int count);

  /// No description provided for @noAnimeForSeasonTitle.
  ///
  /// In en, this message translates to:
  /// **'No Anime for This Season'**
  String get noAnimeForSeasonTitle;

  /// No description provided for @noAnimeForSeasonMessage.
  ///
  /// In en, this message translates to:
  /// **'There is no anime recorded for {season} yet.'**
  String noAnimeForSeasonMessage(String season);

  /// No description provided for @noSeasonMatchMessage.
  ///
  /// In en, this message translates to:
  /// **'No anime in this season matches \"{query}\".'**
  String noSeasonMatchMessage(String query);

  /// No description provided for @noAnimeFoundForSeasonMessage.
  ///
  /// In en, this message translates to:
  /// **'No anime found for {season}.'**
  String noAnimeFoundForSeasonMessage(String season);

  /// No description provided for @importedWithMissingImages.
  ///
  /// In en, this message translates to:
  /// **'Imported {total} anime ({inserted} new, {updated} updated), but {failed} image(s) are unavailable.'**
  String importedWithMissingImages(
    int total,
    int inserted,
    int updated,
    int failed,
  );

  /// No description provided for @importedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Imported {total} anime for {season} ({inserted} new, {updated} updated).'**
  String importedSuccess(int total, String season, int inserted, int updated);

  /// No description provided for @importFetchingPage.
  ///
  /// In en, this message translates to:
  /// **'Fetching page {page}...'**
  String importFetchingPage(int page);

  /// No description provided for @importFetchingPageOf.
  ///
  /// In en, this message translates to:
  /// **'Fetching page {page} of {total}...'**
  String importFetchingPageOf(int page, int total);

  /// No description provided for @importPreparingImages.
  ///
  /// In en, this message translates to:
  /// **'Preparing images ({done}/{total})...'**
  String importPreparingImages(int done, int total);

  /// No description provided for @importSavingDatabase.
  ///
  /// In en, this message translates to:
  /// **'Saving to local database...'**
  String get importSavingDatabase;

  /// No description provided for @importErrorNoInternet.
  ///
  /// In en, this message translates to:
  /// **'No internet connection. Existing data was not changed.'**
  String get importErrorNoInternet;

  /// No description provided for @importErrorTimeout.
  ///
  /// In en, this message translates to:
  /// **'Connection timed out while fetching anime data. Existing data was not changed.'**
  String get importErrorTimeout;

  /// No description provided for @importErrorNetwork.
  ///
  /// In en, this message translates to:
  /// **'Network error while contacting Tenrai API. Existing data was not changed.'**
  String get importErrorNetwork;

  /// No description provided for @importErrorSsl.
  ///
  /// In en, this message translates to:
  /// **'Secure connection to Tenrai API failed. Existing data was not changed.'**
  String get importErrorSsl;

  /// No description provided for @importErrorRateLimit.
  ///
  /// In en, this message translates to:
  /// **'Rate limit reached on Tenrai API. Please try again shortly. Existing data was not changed.'**
  String get importErrorRateLimit;

  /// No description provided for @importErrorUnexpectedResponse.
  ///
  /// In en, this message translates to:
  /// **'Received an unexpected response from Tenrai API. Existing data was not changed.'**
  String get importErrorUnexpectedResponse;

  /// No description provided for @importErrorMalformedData.
  ///
  /// In en, this message translates to:
  /// **'Malformed season data from Tenrai API. Existing data was not changed.'**
  String get importErrorMalformedData;

  /// No description provided for @importErrorDatabase.
  ///
  /// In en, this message translates to:
  /// **'Failed to save imported anime to local database. Existing data was not changed.'**
  String get importErrorDatabase;

  /// No description provided for @importErrorHttp.
  ///
  /// In en, this message translates to:
  /// **'Import failed (HTTP {statusCode}). Existing data was not changed.'**
  String importErrorHttp(int statusCode);

  /// No description provided for @importErrorGeneric.
  ///
  /// In en, this message translates to:
  /// **'Import failed. Existing data was not changed.'**
  String get importErrorGeneric;

  /// No description provided for @noScheduledAnimeTitle.
  ///
  /// In en, this message translates to:
  /// **'No Scheduled Anime'**
  String get noScheduledAnimeTitle;

  /// No description provided for @noScheduledAnimeMessage.
  ///
  /// In en, this message translates to:
  /// **'None of your current season watchlist anime have a release day set yet.'**
  String get noScheduledAnimeMessage;

  /// No description provided for @noWatchlistThisSeasonTitle.
  ///
  /// In en, this message translates to:
  /// **'No Watchlist Anime This Season'**
  String get noWatchlistThisSeasonTitle;

  /// No description provided for @noWatchlistThisSeasonMessage.
  ///
  /// In en, this message translates to:
  /// **'Add current season anime to your watchlist from Seasons to see their weekly release schedule.'**
  String get noWatchlistThisSeasonMessage;

  /// No description provided for @appearanceSection.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get appearanceSection;

  /// No description provided for @systemDefault.
  ///
  /// In en, this message translates to:
  /// **'System Default'**
  String get systemDefault;

  /// No description provided for @followSystemThemeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Follow system dark/light mode'**
  String get followSystemThemeSubtitle;

  /// No description provided for @lightTheme.
  ///
  /// In en, this message translates to:
  /// **'Light Theme'**
  String get lightTheme;

  /// No description provided for @darkTheme.
  ///
  /// In en, this message translates to:
  /// **'Dark Theme'**
  String get darkTheme;

  /// No description provided for @languageSection.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get languageSection;

  /// No description provided for @followDeviceLanguageSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Follow Android device language'**
  String get followDeviceLanguageSubtitle;

  /// No description provided for @languageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @languageIndonesian.
  ///
  /// In en, this message translates to:
  /// **'Bahasa Indonesia'**
  String get languageIndonesian;

  /// No description provided for @timezoneSection.
  ///
  /// In en, this message translates to:
  /// **'Timezone'**
  String get timezoneSection;

  /// No description provided for @timezoneFollowDeviceSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Use Android device timezone'**
  String get timezoneFollowDeviceSubtitle;

  /// No description provided for @timezoneManual.
  ///
  /// In en, this message translates to:
  /// **'Manual'**
  String get timezoneManual;

  /// No description provided for @selectTimezoneTitle.
  ///
  /// In en, this message translates to:
  /// **'Select Timezone'**
  String get selectTimezoneTitle;

  /// No description provided for @searchTimezoneHint.
  ///
  /// In en, this message translates to:
  /// **'Search IANA timezone (e.g. Asia/Jakarta)...'**
  String get searchTimezoneHint;

  /// No description provided for @noTimezoneFound.
  ///
  /// In en, this message translates to:
  /// **'No matching timezone found.'**
  String get noTimezoneFound;

  /// No description provided for @databaseStatsSection.
  ///
  /// In en, this message translates to:
  /// **'Database Statistics'**
  String get databaseStatsSection;

  /// No description provided for @totalAnimeStored.
  ///
  /// In en, this message translates to:
  /// **'Total Anime Stored'**
  String get totalAnimeStored;

  /// No description provided for @watchlistEntries.
  ///
  /// In en, this message translates to:
  /// **'Watchlist Entries'**
  String get watchlistEntries;

  /// No description provided for @dataManagementSection.
  ///
  /// In en, this message translates to:
  /// **'Data Management'**
  String get dataManagementSection;

  /// No description provided for @clearAllData.
  ///
  /// In en, this message translates to:
  /// **'Clear All Data'**
  String get clearAllData;

  /// No description provided for @clearAllDataSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Delete all anime records and images'**
  String get clearAllDataSubtitle;

  /// No description provided for @clearAllDataConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Clear All Data'**
  String get clearAllDataConfirmTitle;

  /// No description provided for @clearAllDataConfirmMessage.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete all anime and watchlist records? This will also permanently delete all saved poster images. This action cannot be undone.'**
  String get clearAllDataConfirmMessage;

  /// No description provided for @cancelAction.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancelAction;

  /// No description provided for @clearAllAction.
  ///
  /// In en, this message translates to:
  /// **'Clear All'**
  String get clearAllAction;

  /// No description provided for @allDataCleared.
  ///
  /// In en, this message translates to:
  /// **'All data has been cleared'**
  String get allDataCleared;

  /// No description provided for @aboutSection.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get aboutSection;

  /// No description provided for @animeDetailsTitle.
  ///
  /// In en, this message translates to:
  /// **'Anime Details'**
  String get animeDetailsTitle;

  /// No description provided for @editAnimeTooltip.
  ///
  /// In en, this message translates to:
  /// **'Edit Anime'**
  String get editAnimeTooltip;

  /// No description provided for @animeNotFound.
  ///
  /// In en, this message translates to:
  /// **'Anime not found'**
  String get animeNotFound;

  /// No description provided for @addToWatchlist.
  ///
  /// In en, this message translates to:
  /// **'Add to Watchlist'**
  String get addToWatchlist;

  /// No description provided for @changeWatchlistStatus.
  ///
  /// In en, this message translates to:
  /// **'Change Watchlist Status'**
  String get changeWatchlistStatus;

  /// No description provided for @currentLabel.
  ///
  /// In en, this message translates to:
  /// **'Current'**
  String get currentLabel;

  /// No description provided for @removeFromWatchlist.
  ///
  /// In en, this message translates to:
  /// **'Remove from Watchlist'**
  String get removeFromWatchlist;

  /// No description provided for @watchlistStatusUpdated.
  ///
  /// In en, this message translates to:
  /// **'Watchlist status updated to {status}'**
  String watchlistStatusUpdated(String status);

  /// No description provided for @removedFromWatchlist.
  ///
  /// In en, this message translates to:
  /// **'Removed from Watchlist'**
  String get removedFromWatchlist;

  /// No description provided for @tvSeriesLabel.
  ///
  /// In en, this message translates to:
  /// **'TV Series'**
  String get tvSeriesLabel;

  /// No description provided for @platformsTitle.
  ///
  /// In en, this message translates to:
  /// **'Platforms'**
  String get platformsTitle;

  /// No description provided for @editPlatformsAction.
  ///
  /// In en, this message translates to:
  /// **'Edit Platforms'**
  String get editPlatformsAction;

  /// No description provided for @editPlatformsTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit Platforms'**
  String get editPlatformsTitle;

  /// No description provided for @savePlatformsAction.
  ///
  /// In en, this message translates to:
  /// **'Save Platforms'**
  String get savePlatformsAction;

  /// No description provided for @platformsUpdatedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Platforms updated!'**
  String get platformsUpdatedSuccess;

  /// No description provided for @failedToUpdatePlatforms.
  ///
  /// In en, this message translates to:
  /// **'Failed to update platforms: {error}'**
  String failedToUpdatePlatforms(String error);

  /// No description provided for @noPlatformsAdded.
  ///
  /// In en, this message translates to:
  /// **'No platforms added'**
  String get noPlatformsAdded;

  /// No description provided for @openPlatformTooltip.
  ///
  /// In en, this message translates to:
  /// **'Open {platform}'**
  String openPlatformTooltip(String platform);

  /// No description provided for @couldNotOpenUrl.
  ///
  /// In en, this message translates to:
  /// **'Could not open watch URL'**
  String get couldNotOpenUrl;

  /// No description provided for @broadcastTitle.
  ///
  /// In en, this message translates to:
  /// **'Broadcast'**
  String get broadcastTitle;

  /// No description provided for @notSpecified.
  ///
  /// In en, this message translates to:
  /// **'Not specified'**
  String get notSpecified;

  /// No description provided for @addAnimeTitle.
  ///
  /// In en, this message translates to:
  /// **'Add Anime'**
  String get addAnimeTitle;

  /// No description provided for @editAnimeTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit Anime'**
  String get editAnimeTitle;

  /// No description provided for @basicInformationSection.
  ///
  /// In en, this message translates to:
  /// **'Basic Information'**
  String get basicInformationSection;

  /// No description provided for @broadcastSection.
  ///
  /// In en, this message translates to:
  /// **'Broadcast'**
  String get broadcastSection;

  /// No description provided for @streamingPlatformsSection.
  ///
  /// In en, this message translates to:
  /// **'Streaming Platforms'**
  String get streamingPlatformsSection;

  /// No description provided for @watchlistSection.
  ///
  /// In en, this message translates to:
  /// **'Watchlist'**
  String get watchlistSection;

  /// No description provided for @coverSection.
  ///
  /// In en, this message translates to:
  /// **'Cover'**
  String get coverSection;

  /// No description provided for @noPoster.
  ///
  /// In en, this message translates to:
  /// **'No Poster'**
  String get noPoster;

  /// No description provided for @selectImage.
  ///
  /// In en, this message translates to:
  /// **'Select Image'**
  String get selectImage;

  /// No description provided for @changeImage.
  ///
  /// In en, this message translates to:
  /// **'Change Image'**
  String get changeImage;

  /// No description provided for @removeImageTooltip.
  ///
  /// In en, this message translates to:
  /// **'Remove Image'**
  String get removeImageTooltip;

  /// No description provided for @removeImageAction.
  ///
  /// In en, this message translates to:
  /// **'Remove Image'**
  String get removeImageAction;

  /// No description provided for @titleRequiredLabel.
  ///
  /// In en, this message translates to:
  /// **'Title *'**
  String get titleRequiredLabel;

  /// No description provided for @titleHint.
  ///
  /// In en, this message translates to:
  /// **'Enter anime title'**
  String get titleHint;

  /// No description provided for @titleRequiredError.
  ///
  /// In en, this message translates to:
  /// **'Title is required'**
  String get titleRequiredError;

  /// No description provided for @seasonRequiredLabel.
  ///
  /// In en, this message translates to:
  /// **'Season *'**
  String get seasonRequiredLabel;

  /// No description provided for @yearRequiredLabel.
  ///
  /// In en, this message translates to:
  /// **'Year *'**
  String get yearRequiredLabel;

  /// No description provided for @yearRequiredError.
  ///
  /// In en, this message translates to:
  /// **'Year required'**
  String get yearRequiredError;

  /// No description provided for @invalidYearError.
  ///
  /// In en, this message translates to:
  /// **'Invalid year'**
  String get invalidYearError;

  /// No description provided for @releaseDayLabel.
  ///
  /// In en, this message translates to:
  /// **'Release Day'**
  String get releaseDayLabel;

  /// No description provided for @releaseTimeLabel.
  ///
  /// In en, this message translates to:
  /// **'Release Time'**
  String get releaseTimeLabel;

  /// No description provided for @releaseTimeHint.
  ///
  /// In en, this message translates to:
  /// **'Select time (e.g. 23:30)'**
  String get releaseTimeHint;

  /// No description provided for @statusLabel.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get statusLabel;

  /// No description provided for @notInWatchlist.
  ///
  /// In en, this message translates to:
  /// **'Not in Watchlist'**
  String get notInWatchlist;

  /// No description provided for @saveAnimeAction.
  ///
  /// In en, this message translates to:
  /// **'Save Anime'**
  String get saveAnimeAction;

  /// No description provided for @saveChangesAction.
  ///
  /// In en, this message translates to:
  /// **'Save Changes'**
  String get saveChangesAction;

  /// No description provided for @deleteAnimeAction.
  ///
  /// In en, this message translates to:
  /// **'Delete Anime'**
  String get deleteAnimeAction;

  /// No description provided for @deleteAnimeConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete Anime'**
  String get deleteAnimeConfirmTitle;

  /// No description provided for @deleteAnimeConfirmMessage.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete \"{title}\"? This will also remove it from your watchlist and delete its image.'**
  String deleteAnimeConfirmMessage(String title);

  /// No description provided for @deleteAction.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get deleteAction;

  /// No description provided for @animeAddedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Anime successfully added!'**
  String get animeAddedSuccess;

  /// No description provided for @animeUpdatedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Anime updated successfully!'**
  String get animeUpdatedSuccess;

  /// No description provided for @animeDeletedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Anime deleted'**
  String get animeDeletedSuccess;

  /// No description provided for @failedToSaveAnime.
  ///
  /// In en, this message translates to:
  /// **'Failed to save anime: {error}'**
  String failedToSaveAnime(String error);

  /// No description provided for @failedToUpdateAnime.
  ///
  /// In en, this message translates to:
  /// **'Failed to update anime: {error}'**
  String failedToUpdateAnime(String error);

  /// No description provided for @noStreamingPlatformsAdded.
  ///
  /// In en, this message translates to:
  /// **'No streaming platforms added.'**
  String get noStreamingPlatformsAdded;

  /// No description provided for @platformItemLabel.
  ///
  /// In en, this message translates to:
  /// **'Platform {index}'**
  String platformItemLabel(int index);

  /// No description provided for @removePlatformTooltip.
  ///
  /// In en, this message translates to:
  /// **'Remove Platform'**
  String get removePlatformTooltip;

  /// No description provided for @platformNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Platform Name'**
  String get platformNameLabel;

  /// No description provided for @platformNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Crunchyroll, Netflix Indonesia'**
  String get platformNameHint;

  /// No description provided for @platformNameRequiredError.
  ///
  /// In en, this message translates to:
  /// **'Platform name is required when URL is set'**
  String get platformNameRequiredError;

  /// No description provided for @duplicatePlatformError.
  ///
  /// In en, this message translates to:
  /// **'Duplicate platform name'**
  String get duplicatePlatformError;

  /// No description provided for @directWatchUrlLabel.
  ///
  /// In en, this message translates to:
  /// **'Direct Watch URL'**
  String get directWatchUrlLabel;

  /// No description provided for @directWatchUrlHint.
  ///
  /// In en, this message translates to:
  /// **'https://...'**
  String get directWatchUrlHint;

  /// No description provided for @addPlatformAction.
  ///
  /// In en, this message translates to:
  /// **'Add Platform'**
  String get addPlatformAction;

  /// No description provided for @weekdayMonday.
  ///
  /// In en, this message translates to:
  /// **'Monday'**
  String get weekdayMonday;

  /// No description provided for @weekdayTuesday.
  ///
  /// In en, this message translates to:
  /// **'Tuesday'**
  String get weekdayTuesday;

  /// No description provided for @weekdayWednesday.
  ///
  /// In en, this message translates to:
  /// **'Wednesday'**
  String get weekdayWednesday;

  /// No description provided for @weekdayThursday.
  ///
  /// In en, this message translates to:
  /// **'Thursday'**
  String get weekdayThursday;

  /// No description provided for @weekdayFriday.
  ///
  /// In en, this message translates to:
  /// **'Friday'**
  String get weekdayFriday;

  /// No description provided for @weekdaySaturday.
  ///
  /// In en, this message translates to:
  /// **'Saturday'**
  String get weekdaySaturday;

  /// No description provided for @weekdaySunday.
  ///
  /// In en, this message translates to:
  /// **'Sunday'**
  String get weekdaySunday;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'id'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'id':
      return AppLocalizationsId();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
