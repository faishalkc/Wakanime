# Wakanime Agent Instructions

Instructions for AI coding agents working on **Wakanime**.

> **Technical Reference**: Consult [INTERNALS.md](INTERNALS.md) first for detailed architecture diagrams, database schemas and migrations, localization and timezone mechanics, execution flows, and the full function/class/widget reference. Treat the repository source code as the ultimate authoritative source of truth.

## 1. Project Overview & Philosophy

Wakanime is an offline-first, personal open-source Android anime watchlist manager built with Flutter, Dart, Material 3 UI, SQLite (`sqflite`), and local image storage.

Preserve these core principles on every task:

- **Offline-first**: Keep all runtime screens, localization, timezone conversion, and image rendering functional without network connectivity or location permissions.
- **Simple, maintainable design**: Preserve the existing `StatefulWidget` + `ValueNotifier` + `Navigator` architecture. Do not introduce enterprise layers (repositories, controllers, use-cases, factories, or unnecessary interfaces) or external state-management/routing packages.
- **Minimal, scoped changes**: Inspect only the relevant files before editing, treat repository source code as the source of truth, and avoid unrelated refactoring, formatting sweeps, or unrequested UI redesigns.
- **Dependency discipline**: Do not add new packages to `pubspec.yaml` unless there is an unavoidable technical need.

## 2. Technology Stack

- **Framework & Language**: Flutter with Dart (SDK constraint `^3.13.1`), Material 3 UI via standalone `material_ui` (`package:material_ui/material_ui.dart`; do not import deprecated `package:flutter/material.dart`).
- **Database**: SQLite via `sqflite` (`wakanime.db`, schema version 4).
- **Localization**: `flutter_localizations` (retained for `GlobalWidgetsLocalizations` and `intl` pinning), `material_ui` (`GlobalMaterialLocalizations.delegates`), `intl`, and ARB code generation (`l10n.yaml` with `flutter: generate: true`).
- **Timezone**: `timezone` (offline IANA database) paired with native Android device timezone lookup via `MethodChannel`.
- **Files & Media**: `path_provider`, `path`, and `image_picker`.
- **Android Build Toolchain**: AGP `9.3.1`, Kotlin Gradle Plugin `2.4.20`, Gradle Wrapper `9.5.0`, Java/Kotlin JVM `17`.
- **Android Platform Channels (`android/app/src/main/kotlin/com/faishalkc/wakanime/MainActivity.kt`)**:
  - `com.faishalkc.wakanime/url_launcher` (`openUrl`) for opening `http`/`https` streaming links via Android `Intent.ACTION_VIEW` (`AndroidManifest.xml` `<queries>`).
  - `com.faishalkc.wakanime/timezone` (`getLocalTimezone`) returning `java.util.TimeZone.getDefault().id`.
  - `com.faishalkc.wakanime/app_info` (`getAppVersion`) returning Android `PackageInfo.versionName` dynamically for the Settings About card.

## 3. Architecture & Screen Boundaries

See [INTERNALS.md](INTERNALS.md) for the complete directory tree, component signatures, and flow diagrams. Preserve the four-tab `NavigationBar` (`Home`, `Seasons`, `Schedule`, `Settings`) in `MainNavigationShell` and keep screen responsibilities strictly separated:

- **Global Notifiers (`lib/main.dart`, `lib/app/app.dart`)**: `themeModeNotifier`, `languageModeNotifier`, and `timezoneModeNotifier` drive `WakanimeApp` and pass `activeTimezoneId` to tabs and detail/edit flows.
- **`HomeScreen`**: Displays watchlisted anime sorted alphabetically (`title COLLATE NOCASE`), filter chips (`All`, `Planned`, `Watching`, `Completed`, `Dropped`), and live case-insensitive title search.
- **`SeasonsScreen`**: Browses local anime for the selected season and year (`SeasonSelector`, defaulting to `Anime.currentSeasonYear()`), provides live title search, links to `AddAnimeScreen`, and triggers explicit manual Tenrai API import (`Import from API`).
- **`ScheduleScreen`**: Displays weekly releases (`Monday`–`Sunday`) for watchlisted anime matching the current season and year across all statuses.
- **`SettingsScreen`**: Manages Appearance (`theme_mode`), Language (`language_mode`), Timezone (`timezone_mode`), Database Statistics (`countAnime`, `countWatchlist`), Data Management (`Clear All Data`), and About info (displaying `v<versionName>` dynamically via `com.faishalkc.wakanime/app_info` on Android with host `pubspec.yaml` fallback in tests; never hardcode duplicate version strings in Dart).
- **`AddAnimeScreen` & `EditAnimeScreen`**: Manage core anime fields and broadcast schedule only (**Poster image**, **Title**, **Season**, **Season Year**, **Release Day**, **Release Time**), following the same form layout and field order (`EditAnimeScreen` also includes **Delete Anime**). Neither screen displays or mutates streaming platforms or watchlist status.
- **`AnimeDetailScreen`**: Displays read-only metadata and converted schedule, manages **Watchlist** membership/status via bottom sheet, and manages **Streaming Platforms** (`PlatformUrlsEditor` in `_EditPlatformsBottomSheet`) via the compact icon button beside the Platforms heading, plus external URL launching.

## 4. Database & Data Access Invariants (`AppDatabase` & `AnimeDao`)

Refer to [INTERNALS.md](INTERNALS.md) for full SQLite DDL and migration details:

- Do not change schema (`wakanime.db`, version 4, `PRAGMA foreign_keys = ON`) without a clear requirement; when required, implement safe, non-destructive `onUpgrade` migrations (`migrateDatabase`) preserving existing rows, timestamps, and `image_path` references (do not guess or fabricate timezones for legacy records lacking `release_timezone`).
- Use parameterized SQLite queries exclusively through `AnimeDao`; do not duplicate SQL queries inside screens.
- Keep manual anime entries (`source = null`, `external_id = null`) independent from API-imported entries (`idx_anime_source_external_id` unique when non-null).
- `clearAllData()` deletes saved poster image files first and clears `watchlist`, `anime`, and `settings` (and `SettingsScreen` resets `themeModeNotifier`, `languageModeNotifier`, and `timezoneModeNotifier` to system defaults).

## 5. API Integration & Seasonal Import (`TenraiProvider` & `SeasonImportService`)

Tenrai integration (`https://api.tenrai.org/v1/seasons/{year}/{season}`) exists **solely** as the manual **Import from API** workflow on `SeasonsScreen`:

- **TV Series Only**: Sends `?type=tv&filter=tv&page={page}` and skips non-TV entries in `TenraiProvider._mapItem`.
- **Sequential Pagination & Retries**: Iterates pages (`has_next_page`, `current_page`, `last_visible_page`, capped at 100 pages with a 300ms delay between requests), retries `HTTP 429` up to 3 times respecting `Retry-After` (clamped 2–30s) and `5xx` once, and maps network/SSL/timeout/HTTP/malformed JSON/DB errors to typed `ImportErrorCode` values.
- **Broadcast Normalization**: Normalizes `broadcast.day`, `broadcast.time`, and valid `broadcast.timezone` values to canonical `Asia/Tokyo` via `TimezoneService.instance.normalizeToCanonical`; never invents a schedule or timezone when broadcast data is missing or `unknown`.
- **Staging & Atomic Transaction**: Downloads poster images in batches of 4 to a temporary staging directory and commits records in one `AnimeDao.upsertImportedSeason` transaction. Individual image download/save failures never abort a season import; DB failure triggers deletion of newly created local files; temporary staging is always cleaned up in `finally`.
- **Preservation on Re-Import**: Matches existing records by `(source, external_id)` and preserves existing `platform_urls`, `watchlist` status, and prior `image_path` when a new image download/save fails.

## 6. Watchlist & Streaming Platform Rules

- **Watchlist (`Watchlist` & `WatchlistItem`)**: Valid statuses are `'planned'`, `'watching'`, `'completed'`, `'dropped'`. One record per `anime_id`. Managed solely via `AnimeDao.getWatchlistByAnimeId`, `setWatchlistStatus`, and `removeFromWatchlist` from `AnimeDetailScreen`. Removing from watchlist keeps the anime and image intact; deleting an anime cleans up its watchlist record and image file (`AnimeDao.deleteAnime`). API imports never create or modify watchlist entries.
- **Platforms (`PlatformLink` & `platform_urls`)**: Streaming platforms are modeled as `List<PlatformLink>` (`platform`, `url`) on `Anime.platformUrls` and persisted as normalized JSON in `anime.platform_urls` (never reintroduce a single `platform` column). Use `Anime.normalizePlatformUrls` (drops blank names and deduplicates case-insensitively by platform name), `encodePlatformUrls`, and `decodePlatformUrls` (returns `const []` safely on malformed JSON).
- Editing platforms from `AnimeDetailScreen` uses `PlatformUrlsEditor` and calls `copyWith(platformUrls: ..., updatedAt: ...)` → `AnimeDao.updateAnime`, leaving title, season, year, schedule, image, and watchlist unchanged. Saving in `EditAnimeScreen` must leave `platformUrls` and `watchlist` untouched.

## 7. Schedule Generation & Timezone Rules

- **Canonical Timezone**: `Asia/Tokyo` (`TimezoneService.canonicalTimezoneId`) is the canonical database storage timezone for `anime.release_timezone`.
- **Settings Context**: `timezone_mode` (`'system'` via `MethodChannel("com.faishalkc.wakanime/timezone")` or a Manual IANA ID via `showTimezonePickerSheet`) controls display conversion and manual input interpretation only. Changing Settings must **never** rewrite existing SQLite rows.
- **Single Conversion Mechanism**: Perform all IANA and DST-aware conversions (including midnight, weekday, month, and year rollovers) through `TimezoneService.instance` (`effectiveTimezoneId`, `convertBroadcast`, `normalizeToCanonical`). Never duplicate integer hour arithmetic in screens or widgets.
- **Add & Edit Forms**:
  - `AddAnimeScreen` interprets entered `release_day`/`release_time` using the active Settings timezone at save time and normalizes to canonical `Asia/Tokyo`.
  - `EditAnimeScreen` converts stored canonical schedule values into the active Settings timezone for display, avoids double conversion when `release_day` and `release_time` remain unchanged on save, and converts edited or newly completed schedules back to `Asia/Tokyo`.
- **Null Schedule Invariant**: Whenever both `release_day` and `release_time` are `null`, `release_timezone` must be `null`. Never invent a timezone for empty schedules or missing legacy/API timezones; legacy rows with `release_timezone = null` display unconverted (`isConverted = false`).
- **Schedule Screen (`buildWeeklySchedule`)**: Filters watchlist items to the current season and year (`Anime.currentSeasonYear()`), converts each entry's schedule to the active Settings timezone **before** grouping into `Monday`–`Sunday` (`DaySchedule`) and sorting chronologically by converted `HH:mm` (`parseReleaseTimeMinutes`, title tie-breaker), without mutating source `Anime` objects.
- **UI Presentation Constraint**: Never expose internal/technical timezone IDs, UTC offsets, or conversion details on `AddAnimeScreen`, `EditAnimeScreen`, `AnimeCard`, `AnimeDetailScreen`, `ScheduleScreen`, or Settings `System Default`.

## 8. Localization Guidelines

- Bundle all UI text offline via `flutter_localizations`, `material_ui`, `intl`, and ARB files in `lib/l10n/` (`app_en.arb` base English, `app_id.arb` Bahasa Indonesia, configured in `l10n.yaml`). `WakanimeApp` explicitly composes `[AppLocalizations.delegate, ...GlobalMaterialLocalizations.delegates]` from `package:material_ui/material_ui.dart`, and `flutter gen-l10n` emits `material_ui` imports automatically without analyzer suppressions.
- Support `language_mode` values `'system'`, `'en'`, and `'id'` in `settings`; `resolveAppLocale` falls back to English (`en`) for unsupported device locales.
- Localize UI labels, navigation items, buttons, dialogs, validation errors, empty states, search hints, Settings text, import progress/errors, and displayed weekdays (`TimezoneService.localizedWeekday`).
- Keep canonical domain and user data **untranslated** in both SQLite and UI: season names (`Winter`, `Spring`, `Summer`, `Fall`), watchlist statuses (`Planned`, `Watching`, `Completed`, `Dropped`), anime titles, streaming platform names, URLs, external IDs, and IANA timezone IDs.

## 9. Image Management, Error Handling & Reuse

- Route all image operations through `ImageService.instance` (gallery pick, save under `{appDocumentsDir}/anime_images/anime_{id}_{timestamp}{ext}`, replace, delete, import staging download, and `buildImage` with safe missing-file placeholder).
- Reuse existing models, DAOs, services, shared widgets (`AnimeCard`, `AnimeSearchField`, `EmptyState`, `PlatformUrlsEditor`, `SeasonSelector`, `showTimezonePickerSheet`), and helpers (`Anime.currentSeasonYear()`, `Anime.seasonFromMonth()`, `Anime.normalizePlatformUrls()`, `TimezoneService.localizedWeekday()`) instead of duplicating logic.
- Handle loading, empty, missing-file, malformed JSON, network/API failure, and nullable schedule states gracefully without crashing.

## 10. Documentation Maintenance & Agent Files Synchronization

- Keep documentation synchronized whenever code, schemas, dependencies, or user behavior changes:
  - Update [README.md](README.md) and [CONTRIBUTING.md](CONTRIBUTING.md) in clear, accessible language without unnecessarily exposing internal symbols or explicit application version numbers.
  - Update [INTERNALS.md](INTERNALS.md) when architecture, tables, services, screens, widgets, or symbols change.
  - Keep `AGENTS.md`, `CLAUDE.md`, and `GEMINI.md` **byte-for-byte identical**.

## 11. Coding & Testing Validation

- Preserve existing comments and docstrings unrelated to your changes.
- Write null-safe Dart and Material 3 widgets using `package:material_ui/material_ui.dart` matching existing codebase conventions.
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
