# Wakanime Agent Instructions

Instructions for AI coding agents working on **Wakanime**.

## 1. Project Overview & Philosophy

Wakanime is an offline-first, personal open-source Android anime watchlist manager built with Flutter, Dart, Material 3 UI, SQLite (`sqflite`), and local image storage.

Preserve these core principles on every task:

- **Offline-first**: Keep all runtime screens, localization, timezone conversion, and image rendering functional without network connectivity or location permissions.
- **Simple, maintainable design**: Preserve the existing `StatefulWidget` + `ValueNotifier` + `Navigator` architecture. Do not introduce enterprise layers (repositories, controllers, use-cases, factories, or unnecessary interfaces) or external state-management/routing packages.
- **Minimal, scoped changes**: Inspect only the relevant files before editing, treat repository source code as the source of truth, and avoid unrelated refactoring, formatting sweeps, or unrequested UI redesigns.
- **Dependency discipline**: Do not add new packages to `pubspec.yaml` unless there is an unavoidable technical need.

## 2. Technology Stack

- **Framework & Language**: Flutter with Dart (SDK constraint `^3.13.1`), Material 3 UI.
- **Database**: SQLite via `sqflite`.
- **Localization**: `flutter_localizations`, `intl`, and ARB code generation (`l10n.yaml` with `flutter: generate: true`).
- **Timezone**: `timezone` (offline IANA database) paired with native Android device timezone lookup via `MethodChannel`.
- **Files & Media**: `path_provider`, `path`, and `image_picker`.
- **Android Platform Channels (`android/app/src/main/kotlin/com/faishalkc/wakanime/MainActivity.kt`)**:
  - `com.faishalkc.wakanime/url_launcher` (`openUrl`) for opening `http`/`https` streaming links via Android `Intent.ACTION_VIEW` (`AndroidManifest.xml` `<queries>`).
  - `com.faishalkc.wakanime/timezone` (`getLocalTimezone`) returning `java.util.TimeZone.getDefault().id`.

## 3. Architecture & Directory Structure

```text
android/                       # Android host configuration and MainActivity MethodChannels
lib/
├── main.dart                  # Startup init (TimezoneService, SQLite, saved setting notifiers)
├── app/                       # app.dart (WakanimeApp, MainNavigationShell, resolveAppLocale) & routes.dart
├── database/                  # database.dart (AppDatabase schema & migrations) & anime_dao.dart
├── l10n/                      # app_en.arb, app_id.arb & generated AppLocalizations files
├── models/                    # anime.dart (Anime, PlatformLink), watchlist.dart, anime_import_data.dart
├── screens/                   # home/, seasons/, schedule/, settings/, anime/ (Add, Edit, Detail)
├── services/                  # image_service.dart, tenrai_provider.dart, season_import_service.dart, timezone_service.dart
└── widgets/                   # anime_card.dart, anime_search_field.dart, empty_state.dart,
                               # platform_urls_editor.dart, season_selector.dart, timezone_picker_sheet.dart
test/                          # Unit and widget tests
```

Global user preferences are driven by three `ValueNotifier`s initialized in `main.dart` and observed by `WakanimeApp` in `lib/app/app.dart`:

- `themeModeNotifier` (`ThemeMode`)
- `languageModeNotifier` (`'system'`, `'en'`, `'id'`)
- `timezoneModeNotifier` (`'system'` or a manual IANA timezone ID)

## 4. Application Structure & Screen Responsibilities

Preserve the four-tab `NavigationBar` (`Home`, `Seasons`, `Schedule`, `Settings`) in `MainNavigationShell` and keep screen responsibilities strictly separated:

- **`HomeScreen`**: Displays watchlisted anime sorted alphabetically (`title COLLATE NOCASE`), filter chips (`All`, `Planned`, `Watching`, `Completed`, `Dropped`), and live case-insensitive title search.
- **`SeasonsScreen`**: Browses local anime for the selected season and year (`SeasonSelector`, defaulting to `Anime.currentSeasonYear()`), provides live title search, links to `AddAnimeScreen`, and triggers explicit manual Tenrai API import (`Import from API`).
- **`ScheduleScreen`**: Displays weekly releases (`Monday`–`Sunday`) for watchlisted anime matching the current season and year across all statuses.
- **`SettingsScreen`**: Manages Appearance (`theme_mode`), Language (`language_mode`), Timezone (`timezone_mode`), Database Statistics (`countAnime`, `countWatchlist`), Data Management (`Clear All Data`), and About info.
- **`AddAnimeScreen` & `EditAnimeScreen`**: Manage core anime fields and broadcast schedule only (**Poster image**, **Title**, **Season**, **Season Year**, **Release Day**, **Release Time**), following the same form layout and field order (`EditAnimeScreen` also includes **Delete Anime**). Neither screen displays or mutates streaming platforms or watchlist status.
- **`AnimeDetailScreen`**: Displays read-only metadata and converted schedule, manages **Watchlist** membership/status via bottom sheet, and manages **Streaming Platforms** (`PlatformUrlsEditor` in `_EditPlatformsBottomSheet`) via the compact icon button beside the Platforms heading, plus external URL launching.

## 5. Database Schema & Data Access (`AppDatabase` & `AnimeDao`)

SQLite (`wakanime.db`, schema version 4, with `PRAGMA foreign_keys = ON`) defines three tables:

- **`anime`**: `id` (`INTEGER PRIMARY KEY AUTOINCREMENT`), `title` (`TEXT NOT NULL`), `image_path` (`TEXT`), `season` (`TEXT NOT NULL`), `season_year` (`INTEGER NOT NULL`), `release_day` (`TEXT`), `release_time` (`TEXT`), `release_timezone` (`TEXT`), `platform_urls` (`TEXT`, JSON array of `{platform, url}`), `source` (`TEXT`), `external_id` (`TEXT`), `created_at` (`TEXT NOT NULL`), `updated_at` (`TEXT NOT NULL`).
  - Partial unique index: `idx_anime_source_external_id` on `(source, external_id) WHERE source IS NOT NULL AND external_id IS NOT NULL`.
- **`watchlist`**: `id` (`INTEGER PRIMARY KEY AUTOINCREMENT`), `anime_id` (`INTEGER NOT NULL UNIQUE` with `FOREIGN KEY (anime_id) REFERENCES anime (id) ON DELETE CASCADE`), `status` (`TEXT NOT NULL`), `created_at` (`TEXT NOT NULL`), `updated_at` (`TEXT NOT NULL`).
- **`settings`**: `key` (`TEXT PRIMARY KEY`), `value` (`TEXT`). Keys: `'theme_mode'`, `'language_mode'`, `'timezone_mode'`.

Persistence & migration rules:

- Do not change schema without a clear requirement; when required, implement safe, non-destructive `onUpgrade` migrations (`migrateDatabase`) preserving existing rows, timestamps, and `image_path` references (do not guess or fabricate timezones for legacy records lacking `release_timezone`).
- Use parameterized SQLite queries exclusively through `AnimeDao`; do not duplicate SQL queries inside screens.
- Keep manual anime entries (`source = null`, `external_id = null`) independent from API-imported entries (`(source, external_id)` unique when non-null).
- `clearAllData()` deletes saved poster image files first and clears `watchlist`, `anime`, and `settings` (and `SettingsScreen` resets `themeModeNotifier`, `languageModeNotifier`, and `timezoneModeNotifier` to system defaults).

## 6. API Integration & Seasonal Import (`TenraiProvider` & `SeasonImportService`)

Tenrai integration (`https://api.tenrai.org/v1/seasons/{year}/{season}`) exists **solely** as the manual **Import from API** workflow on `SeasonsScreen`:

- **TV Series Only**: Sends `?type=tv&filter=tv&page={page}` and skips non-TV entries in `TenraiProvider._mapItem`.
- **Sequential Pagination & Retries**: Iterates pages (`has_next_page`, `current_page`, `last_visible_page`, capped at 100 pages with a 300ms delay between requests), retries `HTTP 429` up to 3 times respecting `Retry-After` (clamped 2–30s) and `5xx` once, and maps network/SSL/timeout/HTTP/malformed JSON/DB errors to typed `ImportErrorCode` values.
- **Broadcast Normalization**: Normalizes `broadcast.day`, `broadcast.time`, and valid `broadcast.timezone` values to canonical `Asia/Tokyo` via `TimezoneService.instance.normalizeToCanonical`; never invents a schedule or timezone when broadcast data is missing or `unknown`.
- **Staging & Atomic Transaction**: Downloads poster images in batches of 4 to a temporary staging directory and commits records in one `AnimeDao.upsertImportedSeason` transaction. Individual image download/save failures never abort a season import; DB failure triggers deletion of newly created local files; temporary staging is always cleaned up in `finally`.
- **Preservation on Re-Import**: Matches existing records by `(source, external_id)` and preserves existing `platform_urls`, `watchlist` status, and prior `image_path` when a new image download/save fails.

## 7. Watchlist & Streaming Platform Rules

- **Watchlist (`Watchlist` & `WatchlistItem`)**: Valid statuses are `'planned'`, `'watching'`, `'completed'`, `'dropped'`. One record per `anime_id`. Managed solely via `AnimeDao.getWatchlistByAnimeId`, `setWatchlistStatus`, and `removeFromWatchlist` from `AnimeDetailScreen`. Removing from watchlist keeps the anime and image intact; deleting an anime cleans up its watchlist record and image file (`AnimeDao.deleteAnime`). API imports never create or modify watchlist entries.
- **Platforms (`PlatformLink` & `platform_urls`)**: Streaming platforms are modeled as `List<PlatformLink>` (`platform`, `url`) on `Anime.platformUrls` and persisted as normalized JSON in `anime.platform_urls` (never reintroduce a single `platform` column). Use `Anime.normalizePlatformUrls` (drops blank names and deduplicates case-insensitively by platform name), `encodePlatformUrls`, and `decodePlatformUrls` (returns `const []` safely on malformed JSON).
- Editing platforms from `AnimeDetailScreen` uses `PlatformUrlsEditor` and calls `copyWith(platformUrls: ..., updatedAt: ...)` → `AnimeDao.updateAnime`, leaving title, season, year, schedule, image, and watchlist unchanged. Saving in `EditAnimeScreen` must leave `platformUrls` and `watchlist` untouched.

## 8. Schedule Generation & Timezone Rules

- **Canonical Timezone**: `Asia/Tokyo` (`TimezoneService.canonicalTimezoneId`) is the canonical database storage timezone for `anime.release_timezone`.
- **Settings Context**: `timezone_mode` (`'system'` via `MethodChannel("com.faishalkc.wakanime/timezone")` or a Manual IANA ID via `showTimezonePickerSheet`) controls display conversion and manual input interpretation only. Changing Settings must **never** rewrite existing SQLite rows.
- **Single Conversion Mechanism**: Perform all IANA and DST-aware conversions (including midnight, weekday, month, and year rollovers) through `TimezoneService.instance` (`effectiveTimezoneId`, `convertBroadcast`, `normalizeToCanonical`). Never duplicate integer hour arithmetic in screens or widgets.
- **Add & Edit Forms**:
  - `AddAnimeScreen` interprets entered `release_day`/`release_time` using the active Settings timezone at save time and normalizes to canonical `Asia/Tokyo`.
  - `EditAnimeScreen` converts stored canonical schedule values into the active Settings timezone for display, avoids double conversion when `release_day` and `release_time` remain unchanged on save, and converts edited or newly completed schedules back to `Asia/Tokyo`.
- **Null Schedule Invariant**: Whenever both `release_day` and `release_time` are `null`, `release_timezone` must be `null`. Never invent a timezone for empty schedules or missing legacy/API timezones; legacy rows with `release_timezone = null` display unconverted (`isConverted = false`).
- **Schedule Screen (`buildWeeklySchedule`)**: Filters watchlist items to the current season and year (`Anime.currentSeasonYear()`), converts each entry's schedule to the active Settings timezone **before** grouping into `Monday`–`Sunday` (`DaySchedule`) and sorting chronologically by converted `HH:mm` (`parseReleaseTimeMinutes`, title tie-breaker), without mutating source `Anime` objects.
- **UI Presentation Constraint**: Never expose internal/technical timezone IDs, UTC offsets, or conversion details on `AddAnimeScreen`, `EditAnimeScreen`, `AnimeCard`, `AnimeDetailScreen`, `ScheduleScreen`, or Settings `System Default`.

## 9. Localization Guidelines

- Bundle all UI text offline via `flutter_localizations`, `intl`, and ARB files in `lib/l10n/` (`app_en.arb` base English, `app_id.arb` Bahasa Indonesia, configured in `l10n.yaml`).
- Support `language_mode` values `'system'`, `'en'`, and `'id'` in `settings`; `resolveAppLocale` falls back to English (`en`) for unsupported device locales.
- Localize UI labels, navigation items, buttons, dialogs, validation errors, empty states, search hints, Settings text, import progress/errors, and displayed weekdays (`TimezoneService.localizedWeekday`).
- Keep canonical domain and user data **untranslated** in both SQLite and UI: season names (`Winter`, `Spring`, `Summer`, `Fall`), watchlist statuses (`Planned`, `Watching`, `Completed`, `Dropped`), anime titles, streaming platform names, URLs, external IDs, and IANA timezone IDs.

## 10. Image Management, Error Handling & Reuse

- Route all image operations through `ImageService.instance` (gallery pick, save under `{appDocumentsDir}/anime_images/anime_{id}_{timestamp}{ext}`, replace, delete, import staging download, and `buildImage` with safe missing-file placeholder).
- Reuse existing models, DAOs, services, shared widgets (`AnimeCard`, `AnimeSearchField`, `EmptyState`, `PlatformUrlsEditor`, `SeasonSelector`, `showTimezonePickerSheet`), and helpers (`Anime.currentSeasonYear()`, `Anime.seasonFromMonth()`, `Anime.normalizePlatformUrls()`, `TimezoneService.localizedWeekday()`) instead of duplicating logic.
- Handle loading, empty, missing-file, malformed JSON, network/API failure, and nullable schedule states gracefully without crashing.

## 11. Coding & Testing Validation

- Preserve existing comments and docstrings unrelated to your changes.
- Write null-safe Dart and Material 3 widgets matching existing codebase conventions.
- When making changes:
  1. Run `flutter gen-l10n` if `.arb` files changed.
  2. Review modified files for minimal diff and strict adherence to these invariants.
  3. Run `flutter analyze` and ensure zero issues.
  4. Run `flutter test` and add/update targeted unit or widget tests in `test/`.
  5. Report only file paths, symbols, behavior, and command outputs directly observed.

## 12. Explicitly Excluded Features

Do **not** introduce:

- Backend servers, user accounts, authentication, or cloud synchronization.
- Runtime API dependencies, online translation APIs, online timezone APIs, or GPS/location permissions (`ACCESS_FINE_LOCATION` / `ACCESS_COARSE_LOCATION`).
- Single-platform legacy fields, exposed timezone pickers on anime forms, or automated database rewrites when Settings change.
