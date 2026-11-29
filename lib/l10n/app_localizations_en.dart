// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Wakanime';

  @override
  String get appSubtitle => 'Offline Anime Watchlist Manager';

  @override
  String get navHome => 'Home';

  @override
  String get navSeasons => 'Seasons';

  @override
  String get navSchedule => 'Schedule';

  @override
  String get navSettings => 'Settings';

  @override
  String get searchWatchlistHint => 'Search watchlist...';

  @override
  String get searchSeasonalHint => 'Search seasonal anime...';

  @override
  String get clearSearchTooltip => 'Clear Search';

  @override
  String get clearSearchAction => 'Clear Search';

  @override
  String get filterAll => 'All';

  @override
  String get noAnimeInWatchlistTitle => 'No Anime in Watchlist';

  @override
  String get noAnimeInWatchlistMessage =>
      'Your watchlist is empty. Add anime from Seasons to track them here.';

  @override
  String get browseSeasonsAction => 'Browse Seasons';

  @override
  String get noAnimeFoundTitle => 'No Anime Found';

  @override
  String noAnimeWithStatusMessage(String status) {
    return 'No anime with status \"$status\".';
  }

  @override
  String noWatchlistMatchMessage(String query) {
    return 'No watchlist anime matches \"$query\".';
  }

  @override
  String get previousSeasonTooltip => 'Previous Season';

  @override
  String get nextSeasonTooltip => 'Next Season';

  @override
  String get addAnimeLabel => 'Add Anime';

  @override
  String get importFromApiLabel => 'Import from API';

  @override
  String get importingLabel => 'Importing...';

  @override
  String importingSeasonTitle(String season) {
    return 'Importing $season...';
  }

  @override
  String get seasonalAnimeHeader => 'Seasonal Anime';

  @override
  String titlesCount(int count) {
    return '$count Titles';
  }

  @override
  String get noAnimeForSeasonTitle => 'No Anime for This Season';

  @override
  String noAnimeForSeasonMessage(String season) {
    return 'There is no anime recorded for $season yet.';
  }

  @override
  String noSeasonMatchMessage(String query) {
    return 'No anime in this season matches \"$query\".';
  }

  @override
  String noAnimeFoundForSeasonMessage(String season) {
    return 'No anime found for $season.';
  }

  @override
  String importedWithMissingImages(
    int total,
    int inserted,
    int updated,
    int failed,
  ) {
    return 'Imported $total anime ($inserted new, $updated updated), but $failed image(s) are unavailable.';
  }

  @override
  String importedSuccess(int total, String season, int inserted, int updated) {
    return 'Imported $total anime for $season ($inserted new, $updated updated).';
  }

  @override
  String importFetchingPage(int page) {
    return 'Fetching page $page...';
  }

  @override
  String importFetchingPageOf(int page, int total) {
    return 'Fetching page $page of $total...';
  }

  @override
  String importPreparingImages(int done, int total) {
    return 'Preparing images ($done/$total)...';
  }

  @override
  String get importSavingDatabase => 'Saving to local database...';

  @override
  String get importErrorNoInternet =>
      'No internet connection. Existing data was not changed.';

  @override
  String get importErrorTimeout =>
      'Connection timed out while fetching anime data. Existing data was not changed.';

  @override
  String get importErrorNetwork =>
      'Network error while contacting Tenrai API. Existing data was not changed.';

  @override
  String get importErrorSsl =>
      'Secure connection to Tenrai API failed. Existing data was not changed.';

  @override
  String get importErrorRateLimit =>
      'Rate limit reached on Tenrai API. Please try again shortly. Existing data was not changed.';

  @override
  String get importErrorUnexpectedResponse =>
      'Received an unexpected response from Tenrai API. Existing data was not changed.';

  @override
  String get importErrorMalformedData =>
      'Malformed season data from Tenrai API. Existing data was not changed.';

  @override
  String get importErrorDatabase =>
      'Failed to save imported anime to local database. Existing data was not changed.';

  @override
  String importErrorHttp(int statusCode) {
    return 'Import failed (HTTP $statusCode). Existing data was not changed.';
  }

  @override
  String get importErrorGeneric =>
      'Import failed. Existing data was not changed.';

  @override
  String get noScheduledAnimeTitle => 'No Scheduled Anime';

  @override
  String get noScheduledAnimeMessage =>
      'None of your current season watchlist anime have a release day set yet.';

  @override
  String get noWatchlistThisSeasonTitle => 'No Watchlist Anime This Season';

  @override
  String get noWatchlistThisSeasonMessage =>
      'Add current season anime to your watchlist from Seasons to see their weekly release schedule.';

  @override
  String get appearanceSection => 'Appearance';

  @override
  String get systemDefault => 'System Default';

  @override
  String get followSystemThemeSubtitle => 'Follow system dark/light mode';

  @override
  String get lightTheme => 'Light Theme';

  @override
  String get darkTheme => 'Dark Theme';

  @override
  String get languageSection => 'Language';

  @override
  String get followDeviceLanguageSubtitle => 'Follow Android device language';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageIndonesian => 'Bahasa Indonesia';

  @override
  String get timezoneSection => 'Timezone';

  @override
  String timezoneFollowDeviceSubtitle(String timezone) {
    return 'Use Android device timezone ($timezone)';
  }

  @override
  String get timezoneManual => 'Manual Timezone';

  @override
  String get selectTimezoneTitle => 'Select Timezone';

  @override
  String get searchTimezoneHint =>
      'Search IANA timezone (e.g. Asia/Jakarta)...';

  @override
  String get noTimezoneFound => 'No matching timezone found.';

  @override
  String get databaseStatsSection => 'Database Statistics';

  @override
  String get totalAnimeStored => 'Total Anime Stored';

  @override
  String get watchlistEntries => 'Watchlist Entries';

  @override
  String get dataManagementSection => 'Data Management';

  @override
  String get clearAllData => 'Clear All Data';

  @override
  String get clearAllDataSubtitle => 'Delete all anime records and images';

  @override
  String get clearAllDataConfirmTitle => 'Clear All Data';

  @override
  String get clearAllDataConfirmMessage =>
      'Are you sure you want to delete all anime and watchlist records? This will also permanently delete all saved poster images. This action cannot be undone.';

  @override
  String get cancelAction => 'Cancel';

  @override
  String get clearAllAction => 'Clear All';

  @override
  String get allDataCleared => 'All data has been cleared';

  @override
  String get aboutSection => 'About';

  @override
  String get animeDetailsTitle => 'Anime Details';

  @override
  String get editAnimeTooltip => 'Edit Anime';

  @override
  String get animeNotFound => 'Anime not found';

  @override
  String get addToWatchlist => 'Add to Watchlist';

  @override
  String get changeWatchlistStatus => 'Change Watchlist Status';

  @override
  String get currentLabel => 'Current';

  @override
  String get removeFromWatchlist => 'Remove from Watchlist';

  @override
  String watchlistStatusUpdated(String status) {
    return 'Watchlist status updated to $status';
  }

  @override
  String get removedFromWatchlist => 'Removed from Watchlist';

  @override
  String get tvSeriesLabel => 'TV Series';

  @override
  String get platformsTitle => 'Platforms';

  @override
  String get noPlatformsAdded => 'No platforms added';

  @override
  String openPlatformTooltip(String platform) {
    return 'Open $platform';
  }

  @override
  String get couldNotOpenUrl => 'Could not open watch URL';

  @override
  String get broadcastTitle => 'Broadcast';

  @override
  String get notSpecified => 'Not specified';

  @override
  String get addAnimeTitle => 'Add Anime';

  @override
  String get editAnimeTitle => 'Edit Anime';

  @override
  String get basicInformationSection => 'Basic Information';

  @override
  String get broadcastSection => 'Broadcast';

  @override
  String get streamingPlatformsSection => 'Streaming Platforms';

  @override
  String get watchlistSection => 'Watchlist';

  @override
  String get coverSection => 'Cover';

  @override
  String get noPoster => 'No Poster';

  @override
  String get selectImage => 'Select Image';

  @override
  String get changeImage => 'Change Image';

  @override
  String get removeImageTooltip => 'Remove Image';

  @override
  String get removeImageAction => 'Remove Image';

  @override
  String get titleRequiredLabel => 'Title *';

  @override
  String get titleHint => 'Enter anime title';

  @override
  String get titleRequiredError => 'Title is required';

  @override
  String get seasonRequiredLabel => 'Season *';

  @override
  String get yearRequiredLabel => 'Year *';

  @override
  String get yearRequiredError => 'Year required';

  @override
  String get invalidYearError => 'Invalid year';

  @override
  String get releaseDayLabel => 'Release Day';

  @override
  String get releaseTimeLabel => 'Release Time';

  @override
  String get releaseTimeHint => 'Select time (e.g. 23:30)';

  @override
  String get releaseTimezoneLabel => 'Broadcast Timezone';

  @override
  String get releaseTimezoneHint => 'Select source broadcast timezone';

  @override
  String get sourceBroadcastLabel => 'Source broadcast';

  @override
  String yourTimezonePreviewLabel(String timezone, String schedule) {
    return 'Your timezone ($timezone): $schedule';
  }

  @override
  String get statusLabel => 'Status';

  @override
  String get notInWatchlist => 'Not in Watchlist';

  @override
  String get saveAnimeAction => 'Save Anime';

  @override
  String get saveChangesAction => 'Save Changes';

  @override
  String get deleteAnimeAction => 'Delete Anime';

  @override
  String get deleteAnimeConfirmTitle => 'Delete Anime';

  @override
  String deleteAnimeConfirmMessage(String title) {
    return 'Are you sure you want to delete \"$title\"? This will also remove it from your watchlist and delete its image.';
  }

  @override
  String get deleteAction => 'Delete';

  @override
  String get animeAddedSuccess => 'Anime successfully added!';

  @override
  String get animeUpdatedSuccess => 'Anime updated successfully!';

  @override
  String get animeDeletedSuccess => 'Anime deleted';

  @override
  String failedToSaveAnime(String error) {
    return 'Failed to save anime: $error';
  }

  @override
  String failedToUpdateAnime(String error) {
    return 'Failed to update anime: $error';
  }

  @override
  String get noStreamingPlatformsAdded => 'No streaming platforms added.';

  @override
  String platformItemLabel(int index) {
    return 'Platform $index';
  }

  @override
  String get removePlatformTooltip => 'Remove Platform';

  @override
  String get platformNameLabel => 'Platform Name';

  @override
  String get platformNameHint => 'e.g. Crunchyroll, Netflix Indonesia';

  @override
  String get platformNameRequiredError =>
      'Platform name is required when URL is set';

  @override
  String get duplicatePlatformError => 'Duplicate platform name';

  @override
  String get directWatchUrlLabel => 'Direct Watch URL';

  @override
  String get directWatchUrlHint => 'https://...';

  @override
  String get addPlatformAction => 'Add Platform';

  @override
  String get weekdayMonday => 'Monday';

  @override
  String get weekdayTuesday => 'Tuesday';

  @override
  String get weekdayWednesday => 'Wednesday';

  @override
  String get weekdayThursday => 'Thursday';

  @override
  String get weekdayFriday => 'Friday';

  @override
  String get weekdaySaturday => 'Saturday';

  @override
  String get weekdaySunday => 'Sunday';
}
