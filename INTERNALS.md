# Wakanime Internals

This document is the authoritative developer technical reference for **Wakanime** (alongside the repository source code). While [README.md](README.md) and [CONTRIBUTING.md](CONTRIBUTING.md) present user-facing behavior and contributor workflows in accessible terms, **INTERNALS.md** documents the full internal architecture, SQLite database schema and migrations, offline timezone and localization engines, Tenrai seasonal import pipeline, UI boundaries, native Android bridges, tests, and a complete symbol reference.

---

## Table of Contents

- [A. Architecture Overview](#a-architecture-overview)
- [B. Project Directory Structure](#b-project-directory-structure)
- [C. Data Architecture & Persistence](#c-data-architecture--persistence)
- [D. Core Execution Flows](#d-core-execution-flows)
- [E. Localization System](#e-localization-system)
- [F. Timezone & Schedule Conversion Pipeline](#f-timezone--schedule-conversion-pipeline)
- [G. Screen-by-Screen Technical Specification](#g-screen-by-screen-technical-specification)
- [H. Reusable Widgets Specification](#h-reusable-widgets-specification)
- [I. Native Android Integration](#i-native-android-integration)
- [J. Complete Functions, Methods, Classes, and Components Reference](#j-complete-functions-methods-classes-and-components-reference)
  - [J.1 Entry Point, App Shell & Routing](#j1-entry-point-app-shell--routing)
  - [J.2 Database Layer & DAO](#j2-database-layer--dao)
  - [J.3 Domain Models](#j3-domain-models)
  - [J.4 Services](#j4-services)
  - [J.5 Screens & Screen Helpers](#j5-screens--screen-helpers)
  - [J.6 Shared Widgets](#j6-shared-widgets)
  - [J.7 Native Android Host](#j7-native-android-host)
- [K. Error Handling & Edge Cases](#k-error-handling--edge-cases)
- [L. Dependencies, Tooling & External Services](#l-dependencies-tooling--external-services)
- [M. Testing & Verification](#m-testing--verification)

---

## A. Architecture Overview

Wakanime uses a lightweight, zero-framework **StatefulWidget + ValueNotifier + Navigator** architecture built on the standalone **`material_ui`** package (`package:material_ui/material_ui.dart`) and backed by local **SQLite** (`sqflite`), local filesystem image storage (`path_provider` + `image_picker`), an offline IANA timezone database (`timezone`), and ARB-generated localization (`flutter_localizations` + `intl`).

Key architectural characteristics:

1. **No enterprise boilerplate**: Screens communicate directly with `AnimeDao`, `ImageService.instance`, `TimezoneService.instance`, and `SeasonImportService` without repositories, use-cases, BLoC, Provider, Riverpod, GetX, or GoRouter.
2. **Global reactive preferences**: Three `ValueNotifier` instances initialized in `main.dart` (`themeModeNotifier`, `languageModeNotifier`, `timezoneModeNotifier`) drive `WakanimeApp` via `AnimatedBuilder` and persist changes asynchronously into the SQLite `settings` table.
3. **Offline-first runtime**: All primary UI screens, schedule conversions, translations, and image displays operate offline without location permissions. Network calls exist only on explicit user action (**Import from API** on `SeasonsScreen` or tapping a streaming URL on `AnimeDetailScreen`).
4. **Canonical storage vs. dynamic display**: Broadcast schedules are normalized to `Asia/Tokyo` when stored (when source timezone is known) and converted dynamically in memory for display using the active Settings timezone.

```mermaid
flowchart TD
    Startup["main() Startup"] --> TZInit["TimezoneService.instance.init()\n(MethodChannel / Offset Fallback)"]
    TZInit --> DBInit["AppDatabase.instance.database\n(SQLite wakanime.db, v4, FK ON)"]
    DBInit --> LoadPrefs["AnimeDao().getSetting()\ntheme_mode, language_mode, timezone_mode"]
    LoadPrefs --> Notifiers["Global ValueNotifiers\nthemeModeNotifier, languageModeNotifier, timezoneModeNotifier"]
    Notifiers --> App["WakanimeApp\n(AnimatedBuilder + Material 3 + resolveAppLocale)"]
    App --> Shell["MainNavigationShell\n(IndexedStack + Refresh Ticks + NavigationBar)"]

    Shell --> Home["HomeScreen\n(Watchlist + Filter + Search)"]
    Shell --> Seasons["SeasonsScreen\n(Seasonal Grid + SeasonSelector + Tenrai Import)"]
    Shell --> Schedule["ScheduleScreen\n(buildWeeklySchedule + Current Season Mon-Sun)"]
    Shell --> Settings["SettingsScreen\n(Prefs + DB Counts + Clear All Data)"]

    Seasons --> Add["AddAnimeScreen\n(Manual Create + Normalize -> Asia/Tokyo)"]
    Home --> Detail["AnimeDetailScreen\n(Watchlist Sheet + _EditPlatformsBottomSheet + URL Launch)"]
    Seasons --> Detail
    Schedule --> Detail
    Detail --> Edit["EditAnimeScreen\n(Display in User TZ -> Edit/Preserve -> Save)"]

    Seasons --> ImportSvc["SeasonImportService"]
    ImportSvc --> Tenrai["TenraiProvider\n(api.tenrai.org TV-only Pagination)"]
    ImportSvc --> ImgSvc["ImageService.instance\n(Staging + AppDocumentsDir/anime_images)"]
    ImportSvc --> DAO["AnimeDao\n(Parameterized Queries + Atomic Transactions)"]
    Home --> DAO
    Seasons --> DAO
    Schedule --> DAO
    Settings --> DAO
    Add --> DAO
    Detail --> DAO
    Edit --> DAO
```

---

## B. Project Directory Structure

```text
android/
├── gradle.properties                                  # AGP 9 compatibility flags (newDsl=false, builtInKotlin=false)
├── settings.gradle.kts                                # AGP 9.3.1, Kotlin Gradle Plugin 2.4.20, flutter-plugin-loader 1.0.0
├── gradle/wrapper/gradle-wrapper.properties           # Gradle Wrapper 9.5.0
└── app/
    ├── build.gradle.kts                               # Namespace/AppId com.faishalkc.wakanime, JVM 17
    └── src/main/
        ├── AndroidManifest.xml                        # INTERNET permission + ACTION_VIEW <queries>
        └── kotlin/com/faishalkc/wakanime/MainActivity.kt  # MethodChannels: url_launcher, timezone, app_info
assets/                                                # Launcher icon assets
lib/
├── main.dart                                          # Startup initialization & notifier hydration
├── app/
│   ├── app.dart                                       # WakanimeApp, MainNavigationShell, resolveAppLocale
│   └── routes.dart                                    # AppRoutes static route constants & generator
├── database/
│   ├── anime_dao.dart                                 # Parameterized SQLite queries, transactions, clearAllData
│   └── database.dart                                  # AppDatabase singleton, schema v4 DDL & migrations
├── l10n/
│   ├── app_en.arb                                     # Base English ARB (149 keys)
│   ├── app_id.arb                                     # Bahasa Indonesia ARB (149 keys)
│   ├── app_localizations.dart                         # Generated localization base & delegate
│   ├── app_localizations_en.dart                      # Generated English strings
│   └── app_localizations_id.dart                      # Generated Indonesian strings
├── models/
│   ├── anime.dart                                     # Anime, PlatformLink, platform JSON helpers, season helpers
│   ├── anime_import_data.dart                         # AnimeImportData DTO for external provider mapping
│   └── watchlist.dart                                 # Watchlist, WatchlistItem, status constants/labels
├── screens/
│   ├── anime/
│   │   ├── add_anime_screen.dart                      # Manual anime creation form
│   │   ├── anime_detail_screen.dart                   # Read-only details, watchlist sheet, platform sheet, delete cascade target
│   │   └── edit_anime_screen.dart                     # Core anime editing & Delete Anime action
│   ├── home/
│   │   └── home_screen.dart                           # Watchlist display, filter chips, title search
│   ├── schedule/
│   │   └── schedule_screen.dart                       # ScheduledAnimeEntry, DaySchedule, buildWeeklySchedule, ScheduleScreen
│   ├── seasons/
│   │   └── seasons_screen.dart                        # Seasonal browse, Add trigger, Tenrai API import UI
│   └── settings/
│       └── settings_screen.dart                       # Appearance, Language, Timezone, Stats, Clear Data, About
├── services/
│   ├── image_service.dart                             # Gallery pick, stable anime_{id} storage, staging download, Widget builder
│   ├── season_import_service.dart                     # Batched staging image download + transactional upsert + rollback
│   ├── tenrai_provider.dart                           # SeasonAnimeProvider interface & TenraiProvider HTTP client
│   └── timezone_service.dart                          # Offline IANA database, Android channel lookup, conversion & normalization
└── widgets/
    ├── anime_card.dart                                # Shared list card with poster, converted schedule, platform summary, status badge
    ├── anime_search_field.dart                        # Reusable live title search input with conditional clear icon
    ├── empty_state.dart                               # Reusable centered icon/title/message/CTA placeholder
    ├── platform_urls_editor.dart                      # Dynamic multi-row streaming platform + URL editor widgets
    ├── season_selector.dart                           # Previous/Next seasonal quarter stepper across year boundaries
    └── timezone_picker_sheet.dart                     # Offline searchable IANA timezone modal bottom sheet
test/
├── localization_timezone_test.dart                    # Locale fallback, IANA/DST conversion, rollover, Settings/Add/Edit widget tests
├── platform_urls_test.dart                            # PlatformUrlsEditor & AnimeDetailScreen platform UI/save tests
├── schedule_test.dart                                 # parseReleaseTimeMinutes, buildWeeklySchedule sorting/filtering/DST/rollover tests
├── search_test.dart                                   # AnimeSearchField typing & clear interaction tests
├── season_import_test.dart                            # TenraiProvider pagination/retry/mapping & SeasonImportService atomic rollback tests
├── season_selector_test.dart                          # SeasonSelector display & cross-year stepping tests
└── widget_test.dart                                   # Anime & Watchlist model serialization, malformed JSON & copyWith tests
```

---

## C. Data Architecture & Persistence

### SQLite Database (`wakanime.db`, Schema Version `4`)

Managed by `AppDatabase` (`lib/database/database.dart`) with `PRAGMA foreign_keys = ON` executed in `onConfigure`.

#### Table: `anime`

| Column | Type | Constraints | Notes |
| --- | --- | --- | --- |
| `id` | `INTEGER` | `PRIMARY KEY AUTOINCREMENT` | Auto-increment row ID |
| `title` | `TEXT` | `NOT NULL` | Display title |
| `image_path` | `TEXT` | Nullable | Absolute local file path under `{appDocumentsDir}/anime_images/` |
| `season` | `TEXT` | `NOT NULL` | Lowercase canonical season: `'winter'`, `'spring'`, `'summer'`, `'fall'` |
| `season_year` | `INTEGER` | `NOT NULL` | Four-digit year |
| `release_day` | `TEXT` | Nullable | Canonical English weekday (`'Monday'`–`'Sunday'`) or `null` |
| `release_time` | `TEXT` | Nullable | 24-hour `'HH:mm'` string or `null` |
| `release_timezone` | `TEXT` | Nullable | Canonical IANA ID (`'Asia/Tokyo'`) when normalized; `null` for empty schedules or legacy/API rows lacking known source TZ |
| `platform_urls` | `TEXT` | Nullable | JSON array string `[{"platform":"...","url":"..."}]` (`PlatformLink`); `null` when empty |
| `source` | `TEXT` | Nullable | `null` for manual anime; `'tenrai'` for API-imported entries |
| `external_id` | `TEXT` | Nullable | Upstream identifier (stringified `mal_id` for Tenrai); `null` for manual anime |
| `created_at` | `TEXT` | `NOT NULL` | ISO-8601 creation timestamp |
| `updated_at` | `TEXT` | `NOT NULL` | ISO-8601 update timestamp |

Partial Unique Index on `anime`:

```sql
CREATE UNIQUE INDEX idx_anime_source_external_id
ON anime (source, external_id)
WHERE source IS NOT NULL AND external_id IS NOT NULL
```

This guarantees duplicate prevention for API imports per `(source, external_id)` while allowing arbitrary manual entries where `source` and `external_id` are `NULL`.

#### Table: `watchlist`

| Column | Type | Constraints | Notes |
| --- | --- | --- | --- |
| `id` | `INTEGER` | `PRIMARY KEY AUTOINCREMENT` | Auto-increment row ID |
| `anime_id` | `INTEGER` | `NOT NULL UNIQUE`, `FOREIGN KEY (anime_id) REFERENCES anime (id) ON DELETE CASCADE` | Strictly 0 or 1 watchlist record per anime |
| `status` | `TEXT` | `NOT NULL` | Canonical lowercase `'planned'`, `'watching'`, `'completed'`, `'dropped'` |
| `created_at` | `TEXT` | `NOT NULL` | ISO-8601 creation timestamp |
| `updated_at` | `TEXT` | `NOT NULL` | ISO-8601 update timestamp |

#### Table: `settings`

| Column | Type | Constraints | Notes |
| --- | --- | --- | --- |
| `key` | `TEXT` | `PRIMARY KEY` | Preference key |
| `value` | `TEXT` | Nullable | Stored preference string |

Supported `settings` keys:

- `'theme_mode'`: `'system'` *(default)*, `'light'`, or `'dark'`
- `'language_mode'`: `'system'` *(default)*, `'en'`, or `'id'`
- `'timezone_mode'`: `'system'` *(default)* or any valid IANA location string from `TimezoneService.availableTimezones`

### Safe Database Migrations (`AppDatabase.migrateDatabase`)

`onUpgrade` delegates to `AppDatabase.migrateDatabase(db, oldVersion, newVersion)`:

- **v1 → v2**: Adds nullable `source TEXT` and `external_id TEXT` columns to `anime`, and creates `idx_anime_source_external_id`.
- **v2 → v3**:
  - Adds `platform_urls TEXT` column to `anime` (if absent).
  - Non-destructively migrates any legacy single `platform TEXT` column values into normalized single-element `platform_urls` JSON (`[{"platform":"<name>","url":""}]`) while leaving existing timestamps intact.
  - Creates the `settings` table (`CREATE TABLE IF NOT EXISTS settings`) if missing.
- **v3 → v4**: Adds nullable `release_timezone TEXT` column to `anime` (if absent). Intentionally leaves existing legacy rows as `release_timezone = NULL` rather than fabricating a timezone.

### Local Image Storage (`ImageService`)

- Saved images reside at `{appDocumentsDir}/anime_images/anime_{animeId}_{millisecondsSinceEpoch}{ext}` (default extension `.jpg` if missing).
- Temporary staging files during import reside in `{tempDir}/wakanime_import_staging_{timestamp}/` before moving/copying into `anime_images/` and are always removed in `finally`.

---

## D. Core Execution Flows

### 1. Application Startup & Settings Hydration

1. `main()` initializes Flutter bindings and edge-to-edge `SystemUiOverlayStyle`.
2. `await TimezoneService.instance.init()` loads the offline IANA database (`tz_data.initializeTimeZones()`) and reads the Android timezone ID over `MethodChannel('com.faishalkc.wakanime/timezone')`, falling back to matching local `DateTime.now().timeZoneOffset` across common zones or `'UTC'` if unavailable.
3. `await AppDatabase.instance.database` opens `wakanime.db`, enables foreign keys, and runs `_createDB` or `migrateDatabase`.
4. `AnimeDao()` reads `'theme_mode'`, `'language_mode'`, and `'timezone_mode'`.
5. Global `ValueNotifier`s are instantiated (`themeModeNotifier`, `languageModeNotifier`, `timezoneModeNotifier`) and passed to `WakanimeApp`.

### 2. Manual Anime Add, Edit & Delete Flows

- **Add (`AddAnimeScreen`)**:
  1. Initializes `_selectedSeason` / `_yearController` from `initialSeason`/`initialYear` (or `'fall'` / current year fallback).
  2. On save, resolves the active Settings timezone (`widget.defaultTimezoneId` or `_animeDao.getSetting('timezone_mode')` -> `TimezoneService.instance.effectiveTimezoneId(...)`).
  3. Calls `TimezoneService.instance.normalizeToCanonical(...)` to convert `(releaseDay, releaseTime)` to canonical `Asia/Tokyo` (or `null` fields if empty).
  4. Inserts the `Anime` row first to obtain auto-increment `animeId`.
  5. If `_pickedImagePath != null`, saves the image via `ImageService.instance.saveImageForAnime(animeId, ...)` and updates `anime.imagePath`.
- **Edit (`EditAnimeScreen`)**:
  1. Converts stored `anime.releaseDay` / `anime.releaseTime` from `anime.releaseTimezone` into `_activeUserTimezoneId` via `TimezoneService.instance.convertBroadcast`, recording `_initialDisplayedDay` and `_initialDisplayedTime`.
  2. On save, handles image removal (`deleteImage`) or replacement (`replaceImage`).
  3. **Schedule preservation check**:
     - If both `_selectedDay == null` and `_timeController` text is empty -> forces `releaseDay = null`, `releaseTime = null`, `releaseTimezone = null`.
     - Else if `_selectedDay == _initialDisplayedDay` and normalized input time equals `_initialDisplayedTime` -> preserves `widget.anime.releaseDay`, `releaseTime`, and `releaseTimezone` verbatim without reconverting (preventing double conversion or inventing timezones on untouched legacy rows).
     - Else -> normalizes edited inputs from `_activeUserTimezoneId` into canonical `Asia/Tokyo` via `normalizeToCanonical`.
  4. Calls `widget.anime.copyWith(...)` so `platformUrls`, `source`, `externalId`, and watchlist rows remain completely untouched.
- **Delete**: Prompted via `AlertDialog` in `EditAnimeScreen._confirmDelete()`. Calls `AnimeDao.deleteAnime(id)`, which deletes the local image file (if non-empty) and removes the row from `anime` (cascading to `watchlist`). Pops `'deleted'`, prompting `AnimeDetailScreen` to pop back to the calling tab.

### 3. Watchlist & Streaming Platforms (`AnimeDetailScreen`)

- **Watchlist**: Tapping the watchlist chip/badge opens a modal bottom sheet listing `Watchlist.validStatuses` (`planned`, `watching`, `completed`, `dropped`) plus **Remove from Watchlist** when present. Selecting a status calls `AnimeDao.setWatchlistStatus(animeId, status)` (`ConflictAlgorithm.replace` / update preserving `created_at`); removing calls `AnimeDao.removeFromWatchlist(animeId)` without deleting the anime or image.
- **Streaming Platforms**: Tapping the tune `IconButton` beside the Platforms header opens `_EditPlatformsBottomSheet` wrapping `PlatformUrlsEditor`. On save, it refetches the latest anime row (if available), calls `copyWith(platformUrls: updatedLinks, updatedAt: ...)`, and calls `AnimeDao.updateAnime`.
- **Opening URLs**: Tapping a platform tile or its `open_in_new` button triggers `widget.onOpenUrl` (for testability) or `_urlChannel.invokeMethod<bool>('openUrl', {'url': trimmed})`.

### 4. Weekly Schedule Generation (`buildWeeklySchedule`)

1. `ScheduleScreen._loadSchedule()` computes `current = Anime.currentSeasonYear()`.
2. Queries `AnimeDao.getWatchlistItems(season: current.season, seasonYear: current.year)`.
3. Resolves `targetTz = widget.activeTimezoneId ?? TimezoneService.instance.effectiveTimezoneId(null)`.
4. `buildWeeklySchedule(...)`:
   - Filters defensively by `season` and `seasonYear` if provided.
   - Calls `TimezoneService.instance.convertBroadcast` without mutating source `Anime` instances.
   - Ignores entries whose effective `day` is null, empty, or not in `Anime.validDays`.
   - Groups into `Monday`–`Sunday` buckets in fixed `Anime.validDays` order.
   - Sorts each day ascending by `parseReleaseTimeMinutes(a.displayTime)` (`hour * 60 + minute`, with sentinel `1 << 30` sorting invalid/null times last), breaking ties case-insensitively by `anime.title`.

### 5. Tenrai Seasonal Import Pipeline

```mermaid
flowchart LR
    Btn["SeasonsScreen._importFromApi()"] --> Fetch["TenraiProvider.fetchSeason()\n?type=tv&filter=tv&page={p}\nSequential 300ms Delay"]
    Fetch -->|"429 (<=3 retries) / 5xx (1 retry)"| Fetch
    Fetch -->|All TV Pages Mapped| Stage["SeasonImportService\nBatched Image Download (4/batch)\n-> Temp Staging Dir"]
    Stage --> Tx["AnimeDao.upsertImportedSeason()\nSingle SQLite Transaction"]
    Tx -->|"(source, external_id) Match"| Preserve["Update Metadata/Schedule\nPreserve platform_urls & Watchlist\nKeep Prior Image if New Failed"]
    Tx -->|New Record| Insert["Insert New Row"]
    Tx -->|DB Error| Rollback["Rollback TX &\nDelete Newly Copied Files"]
    Tx -->|Commit OK| Cleanup["Finally: Clean Up Temp Staging Dir"]
    Rollback --> Cleanup
```

1. **Fetching (`TenraiProvider.fetchSeason`)**: Requests `https://api.tenrai.org/v1/seasons/{year}/{season}?type=tv&filter=tv&page={page}` sequentially (max `100` pages, `300ms` delay between pages, `20s` timeout per request). Skips entries where `type` is non-empty and not `'tv'`. Retries `HTTP 429` up to 3 times honoring integer `Retry-After` (clamped 2–30s, default 2s), and retries `5xx` once (`600ms` delay). Normalizes broadcast via `TimezoneService.instance.normalizeToCanonical`.
2. **Image Staging (`SeasonImportService`)**: Downloads unique non-empty `imageUrl` assets in batches of `4` into `{tempDir}/wakanime_import_staging_{ms}/` via `ImageService.instance.downloadToStaging`. Individual image failures increment `failedImageCount` without aborting the season.
3. **Atomic Commit (`AnimeDao.upsertImportedSeason`)**: Within one `db.transaction`:
   - Matches existing rows by `WHERE source = ? AND external_id = ?`.
   - On update: writes staged poster to `anime_images/anime_{id}_{ts}{ext}` if staged download succeeded; preserves existing `image_path` if download/save failed; **never** overwrites `platform_urls` or touches `watchlist`; updates `title`, `season`, `season_year`, `release_day`, `release_time`, `release_timezone`, `updated_at`.
   - On insert: inserts anime first to get `id`, then saves staged image (if downloaded) and updates `image_path`.
   - On commit success: deletes replaced old image files.
   - On DB exception: deletes any new image files created during the failed attempt and rethrows `ImportException(ImportErrorCode.databaseError)`.
4. **Cleanup**: Deletes the temporary staging directory in `finally`.

---

## E. Localization System

- **Configuration (`l10n.yaml`)**:
  - `arb-dir: lib/l10n`
  - `template-arb-file: app_en.arb`
  - `output-localization-file: app_localizations.dart`
- **Resources**: Both `lib/l10n/app_en.arb` and `lib/l10n/app_id.arb` define **149** localization keys (`@` metadata excluded) across navigation titles, empty states, form labels/validators, watchlist/platform actions, Settings items, import stages/results/errors, and weekdays (`weekdayMonday`–`weekdaySunday`).
- **Material Localization Delegates**: `WakanimeApp` (`lib/app/app.dart`) explicitly composes `localizationsDelegates: const [AppLocalizations.delegate, ...GlobalMaterialLocalizations.delegates]` using `GlobalMaterialLocalizations` from `package:material_ui/material_ui.dart`. With `material_ui` declared in `pubspec.yaml`, `flutter gen-l10n` (Flutter `3.50.2`) automatically generates `import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;` in `lib/l10n/app_localizations.dart` without needing analyzer suppressions in `l10n.yaml`. `flutter_localizations` remains in `pubspec.yaml` because `GlobalMaterialLocalizations.delegates` includes `GlobalWidgetsLocalizations` and relies on `flutter_localizations` for `intl` pinning.
- **Locale Resolution (`resolveAppLocale` in `lib/app/app.dart`)**:
  - `WakanimeApp` passes `locale: languageMode == 'system' ? null : Locale(languageMode)` and `localeResolutionCallback: resolveAppLocale`.
  - `resolveAppLocale(Locale? deviceLocale, Iterable<Locale> supportedLocales)` matches `deviceLocale.languageCode` against `supportedLocales` (`en` or `id`) and falls back to `Locale('en')` when `deviceLocale` is `null` or unsupported.
- **Canonical Untranslated Domain Data**: Seasons (`Winter`, `Spring`, `Summer`, `Fall`), watchlist statuses (`Planned`, `Watching`, `Completed`, `Dropped`), anime titles, user-entered platform names/URLs, external IDs, and IANA timezone IDs are never translated. Weekdays remain canonical English in SQLite and are localized only at render time via `TimezoneService.localizedWeekday(l10n, canonicalDay)`.

---

## F. Timezone & Schedule Conversion Pipeline

- **Offline IANA Database**: Powered by `package:timezone/data/latest.dart` initialized once via `TimezoneService.instance.ensureInitialized()`.
- **Canonical Timezone**: `TimezoneService.canonicalTimezoneId = 'Asia/Tokyo'`.
- **Android System Timezone**: Retrieved via `MethodChannel('com.faishalkc.wakanime/timezone')` invoking `getLocalTimezone` (`java.util.TimeZone.getDefault().id` in `MainActivity.kt`), requiring zero GPS/location permissions. In non-Android/unit-test environments where the platform channel throws, `_findFallbackByOffset` matches `DateTime.now().timeZoneOffset` against `['UTC', 'Asia/Jakarta', 'Asia/Makassar', 'Asia/Jayapura', 'Asia/Tokyo', 'America/New_York', 'Europe/London']`, defaulting to `'UTC'`.
- **Effective Timezone Resolution (`effectiveTimezoneId`)**: Returns `_deviceTimezoneId` when `timezone_mode` is `null`, empty, `'system'`, or an unrecognized IANA ID; otherwise returns the validated IANA ID.
- **Conversion Semantics (`convertBroadcast`)**:
  - Resolves a `tz.TZDateTime` in `sourceLoc` anchored to the target weekday (`Anime.validDays.indexOf(day) + 1`) around `referenceNow` (defaulting to `DateTime.now()`, or a fixed date in tests for deterministic DST checks) and transforms via `tz.TZDateTime.from(sourceDateTime, targetLoc)`.
  - Automatically computes weekday forward/backward midnight wrapovers (`Sunday 01:30 Asia/Tokyo` → `Saturday 23:30 Asia/Jakarta`) and regional DST shifts (`America/New_York` EDT `-04:00` vs EST `-05:00`, `Europe/London` BST `+01:00` vs GMT `+00:00`).
  - Handles partial schedules cleanly: day-only preserves canonical day with `time: null`; time-only converts clock time without inventing a day.
  - When `releaseTimezone` is `null`/invalid (e.g. legacy pre-v4 rows or API rows missing `broadcast.timezone`), returns `isConverted: false` with source day/time intact.
- **Settings Safety & UI Rules**:
  - Changing `timezone_mode` updates `timezoneModeNotifier` and writes only to `settings`; SQLite `anime` rows are never bulk-rewritten.
  - UI surfaces (`AnimeCard`, `AnimeDetailScreen`, `ScheduleScreen`, `AddAnimeScreen`, `EditAnimeScreen`, and Settings `System Default`) do not display raw IANA timezone IDs or UTC offsets; UTC offsets and searchable IANA IDs appear inside `showTimezonePickerSheet` (and the chosen manual zone appears as the subtitle of Settings' **Manual Selection** tile).

---

## G. Screen-by-Screen Technical Specification

| Component | File | Responsibilities & Key Mechanics |
| --- | --- | --- |
| `MainNavigationShell` | `lib/app/app.dart` | Hosts `IndexedStack` across `[HomeScreen, SeasonsScreen, ScheduleScreen, SettingsScreen]`; maintains `_tabRefreshTicks` list `[0,0,0,0]` incremented on tab tap so revisited tabs reload fresh SQLite data; passes `activeTimezoneId` down from `timezoneModeNotifier`. |
| `HomeScreen` | `lib/screens/home/home_screen.dart` | Loads `AnimeDao.getWatchlistItems(status: ...)` ordered `COLLATE NOCASE`; filters (`All`, `Planned`, `Watching`, `Completed`, `Dropped`), live case-insensitive substring search, adaptive empty states, pull-to-refresh, navigates to `AnimeDetailScreen` and reloads on return. |
| `SeasonsScreen` | `lib/screens/seasons/seasons_screen.dart` | Defaults to `Anime.currentSeasonYear()`; hosts `SeasonSelector`, `Add Anime` button & FAB, `Import from API` button + inline progress card (`_isImporting` locks season switching/navigation), `AnimeSearchField`, `Seasonal Anime` list with localized `titlesCount`, and `AnimeCard` with optional watchlist badge. |
| `ScheduleScreen` | `lib/screens/schedule/schedule_screen.dart` | Queries current-season/year watchlist items across all statuses; invokes `buildWeeklySchedule`; renders Monday–Sunday `DaySchedule` headers with item count and `_ScheduleAnimeTile` rows (`displayTime` or `'--:--'`, thumbnail, title, status + platform summary). |
| `SettingsScreen` | `lib/screens/settings/settings_screen.dart` | Renders Material 3 `RadioGroup` cards for **Appearance**, **Language**, and **Timezone** (`system` vs `manual` triggering `showTimezonePickerSheet`); **Database Statistics** (`countAnime`, `countWatchlist`); **Clear All Data** (`_confirmClearData` resets all 3 notifiers to defaults); and **About** card (app title, subtitle, and dynamically retrieved `v<versionName>` label via `com.faishalkc.wakanime/app_info` with host `pubspec.yaml` fallback in tests). |
| `AddAnimeScreen` | `lib/screens/anime/add_anime_screen.dart` | Form fields strictly ordered: Poster picker, Title (required), Season dropdown + Year (`1900–2100`), Release Day dropdown (localized weekdays), Release Time (`showTimePicker` -> `'HH:mm'` with clear icon). Normalizes schedule from `defaultTimezoneId` / `timezone_mode` to `Asia/Tokyo` on save. |
| `EditAnimeScreen` | `lib/screens/anime/edit_anime_screen.dart` | Matches `AddAnimeScreen` layout plus **Delete Anime** button (`_confirmDelete`). Converts stored canonical schedule to `_activeUserTimezoneId` for editing, skips reconversion if untouched, re-normalizes if edited, clears `releaseTimezone` if schedule removed, and keeps `platformUrls` and `watchlist` untouched. |
| `AnimeDetailScreen` | `lib/screens/anime/anime_detail_screen.dart` | Read-only poster/header/season/(optional `'TV Series'` label when `source == 'tenrai'`); interactive watchlist pill (`_showWatchlistBottomSheet`); **Platforms** section with compact tune `IconButton` (`_showEditPlatformsSheet` → `_EditPlatformsBottomSheet`) and tappable `_PlatformReadOnlyTile` rows (`MethodChannel` `openUrl`); converted **Broadcast** row (`day · time` or `notSpecified`); top-bar Edit action pushing `EditAnimeScreen`. |

---

## H. Reusable Widgets Specification

- **`AnimeCard`** (`lib/widgets/anime_card.dart`): Renders `90x125` poster via `ImageService.instance.buildImage`, up-to-2-line title, converted broadcast string (`Day • HH:mm` or single part via `TimezoneService.instance.convertBroadcast` & `localizedWeekday`), `anime.platformSummary`, and status-colored `Watchlist` badge (`blue`/`orange`/`green`/`red`).
- **`AnimeSearchField`** (`lib/widgets/anime_search_field.dart`): Filled rounded `TextField` with search icon, localized `hintText`, live `onChanged`, and conditional clear `IconButton` when `query.isNotEmpty`.
- **`EmptyState`** (`lib/widgets/empty_state.dart`): Centered circular primary-tinted icon backdrop, headline, body message, and optional `FilledButton.tonal` CTA (`actionLabel` + `onAction`).
- **`PlatformEntryControllers` & `PlatformUrlsEditor`** (`lib/widgets/platform_urls_editor.dart`): Controller holder (`platformController`, `urlController`, `dispose()`) paired with dynamic list rows for platform name (required when row exists, using `l10n.platformNameRequiredError`) and streaming URL (optional, validated via `Uri.tryParse` requiring `http`/`https` scheme and non-empty `host`), plus delete-row icon button and **Add Platform** button. Static helper `toPlatformLinks` maps entries into normalized `List<PlatformLink>`.
- **`SeasonSelector`** (`lib/widgets/season_selector.dart`): Previous/Next `IconButton` stepper over `Anime.validSeasons` (`winter`, `spring`, `summer`, `fall`), wrapping `fall → winter (year + 1)` and `winter → fall (year - 1)`.
- **`showTimezonePickerSheet` & `_TimezonePickerSheet`** (`lib/widgets/timezone_picker_sheet.dart`): Modal bottom sheet displaying searchable list of `TimezoneService.instance.availableTimezones` with `formatUtcOffset` trailing badges and checkmark highlight on `currentTimezone`.

---

## I. Native Android Integration

### `android/app/src/main/kotlin/com/faishalkc/wakanime/MainActivity.kt`

`MainActivity` extends `FlutterActivity` and overrides `configureFlutterEngine(flutterEngine: FlutterEngine)` to register three `MethodChannel` handlers:

1. **`com.faishalkc.wakanime/url_launcher`**:
   - Method `'openUrl'` expects `{"url": String}`.
   - Rejects null/blank strings, parses `Uri.parse(rawUrl)`, verifies `scheme` is `"http"` or `"https"` (case-insensitive), creates `Intent(Intent.ACTION_VIEW, uri)` with `Intent.FLAG_ACTIVITY_NEW_TASK`, starts the activity, and returns `true` (or `false` on missing activity / invalid URI / exception).
2. **`com.faishalkc.wakanime/timezone`**:
   - Method `'getLocalTimezone'` returns `java.util.TimeZone.getDefault().id` (an offline system IANA ID).
3. **`com.faishalkc.wakanime/app_info`**:
   - Method `'getAppVersion'` reads `packageManager.getPackageInfo(...)?.versionName` (using `PackageManager.PackageInfoFlags.of(0)` on Android 13 / API 33+ and `@Suppress("DEPRECATION")` fallback on older APIs) so `SettingsScreen` displays the compiled APK version dynamically without adding `package_info_plus`.

### `android/app/src/main/AndroidManifest.xml` & Gradle Configuration

- Permissions: `<uses-permission android:name="android.permission.INTERNET" />` only. Explicitly omits location permissions (`ACCESS_FINE_LOCATION`, `ACCESS_COARSE_LOCATION`).
- `<queries>`: Declares `ACTION_VIEW` for `https` and `http` schemes and `ACTION_PROCESS_TEXT` (`text/plain`).
- Gradle (`android/settings.gradle.kts`, `android/gradle/wrapper/gradle-wrapper.properties`, `android/app/build.gradle.kts`, `android/gradle.properties`):
  - AGP (`com.android.application`): `9.3.1`
  - Kotlin Gradle Plugin (`org.jetbrains.kotlin.android`): `2.4.20`
  - Gradle Wrapper: `9.5.0` (`gradle-9.5.0-all.zip`)
  - App module: `namespace` and `applicationId = "com.faishalkc.wakanime"`, `compileSdk`/`minSdk`/`targetSdk` inherited from Flutter Gradle plugin, Java & Kotlin JVM target `17`, optional `key.properties` release signing config, and AGP 9 Flutter compatibility flags (`android.newDsl=false`, `android.builtInKotlin=false`).

---

## J. Complete Functions, Methods, Classes, and Components Reference

### J.1 Entry Point, App Shell & Routing

#### `lib/main.dart`

- `void main() async`:
  - **Parameters**: None.
  - **Behavior**: Calls `WidgetsFlutterBinding.ensureInitialized()`, sets transparent status/nav bar `SystemChrome.setSystemUIOverlayStyle`, initializes `TimezoneService.instance.init()`, initializes `AppDatabase.instance.database`, loads `'theme_mode'`, `'language_mode'`, `'timezone_mode'` from `AnimeDao()`, normalizes them inline (`'light'`/`'dark'`/`'system'`, `'en'`/`'id'`/`'system'`, trimmed timezone string or `'system'`), creates three `ValueNotifier`s, and calls `runApp(WakanimeApp(...))`.
  - **Side Effects**: Opens SQLite database (`wakanime.db`), reads Android system timezone channel, renders root widget tree.

#### `lib/app/app.dart`

- `Locale resolveAppLocale(Locale? deviceLocale, Iterable<Locale> supportedLocales)`:
  - **Behavior**: Matches `deviceLocale.languageCode` against `supportedLocales`, falling back to `const Locale('en')` when `deviceLocale` is `null` or unsupported.
- `class WakanimeApp extends StatefulWidget`:
  - **Fields**: `themeModeNotifier`, `languageModeNotifier`, `timezoneModeNotifier`.
  - `_WakanimeAppState`: `Listenable.merge([themeModeNotifier, _languageNotifier, _timezoneNotifier])` drives `AnimatedBuilder` rebuilding `MaterialApp` with seed color `Color(0xFF5C6BC0)` light/dark Material 3 `ThemeData`, explicit `localizationsDelegates: const [AppLocalizations.delegate, ...GlobalMaterialLocalizations.delegates]` (via `package:material_ui/material_ui.dart`), `locale`, `localeResolutionCallback: resolveAppLocale`, `AppRoutes.onGenerateRoute`, and an inline `AnnotatedRegion<SystemUiOverlayStyle>` inside `MaterialApp.builder` matching light/dark contrast.
- `class MainNavigationShell extends StatefulWidget`:
  - **Fields**: `themeModeNotifier`, `languageModeNotifier`, `timezoneModeNotifier`, `activeTimezoneId`.
  - `_MainNavigationShellState`: Tracks `_currentIndex` (`0`..`3`) and `_tabRefreshTicks` (`[0, 0, 0, 0]`). `_onTabTapped(int index)` increments `_tabRefreshTicks[index]` and switches `_currentIndex` inside `IndexedStack`. `build` renders 4-destination Material 3 `NavigationBar` (`Home`, `Seasons`, `Schedule`, `Settings`).

#### `lib/app/routes.dart`

- `class AppRoutes`:
  - **Constants**: `root = '/'`, `addAnime = '/add-anime'`, `animeDetail = '/anime-detail'`, `editAnime = '/edit-anime'`.
  - `static Route<dynamic>? onGenerateRoute(RouteSettings settings)`: Handles `/add-anime` (accepts `Map<String, dynamic>` args `season`, `year`, `defaultTimezoneId`), `/anime-detail` (expects `int` `animeId` or `{'animeId': int, 'activeTimezoneId': String?}`), and `/edit-anime` (expects `Anime` or `{'anime': Anime, 'activeTimezoneId': String?}`); returns `null` for unmatched routes.

---

### J.2 Database Layer & DAO

#### `lib/database/database.dart`

- `class AppDatabase`:
  - **Singleton**: `static final AppDatabase instance = AppDatabase._init()`, internal `static Database? _database`.
  - `Future<Database> get database`: Lazily opens database via `_initDB('wakanime.db')`.
  - `Future<Database> _initDB(String filePath)`: Uses `getDatabasesPath()`, opens SQLite version `4` with `onConfigure` (`PRAGMA foreign_keys = ON`), `onCreate: _createDB`, `onUpgrade: migrateDatabase`.
  - `Future<void> _createDB(Database db, int version)`: Creates `anime`, `idx_anime_source_external_id`, `watchlist`, and `settings` tables.
  - `static Future<void> migrateDatabase(Database db, int oldVersion, int newVersion)`: Executes idempotent version-gated migrations (`oldVersion < 2`, `< 3`, `< 4`) inspecting `PRAGMA table_info(anime)` to avoid duplicate `ALTER TABLE` errors. Legacy single `platform` values migrate cleanly into `platform_urls` JSON; legacy `release_timezone` stays `NULL`.
  - `Future<void> close()`: Closes active DB handle and nulls `_database`.

#### `lib/database/anime_dao.dart`

- `class ImportBatchEntry`: Holds `AnimeImportData data` and `String? stagedImagePath`.
- `class UpsertSeasonResult`: Holds `insertedCount`, `updatedCount`, `failedImageCount`, and getter `int get totalProcessed`.
- `typedef DatabaseProvider = Future<Database> Function()`: Enables injecting in-memory test databases.
- `class AnimeDao`:
  - **Constructor**: `AnimeDao({DatabaseProvider? databaseProvider})` (defaults to `() => AppDatabase.instance.database`).
  - `Future<int> insertAnime(Anime anime)`: Inserts `anime.toMap()..remove('id')` into `anime`; returns inserted row ID.
  - `Future<int> updateAnime(Anime anime)`: Updates matching `id` row (throws `ArgumentError` if `anime.id == null`); returns affected count.
  - `Future<int> deleteAnime(int id)`: Looks up existing row first; deletes associated `image_path` file via `ImageService.instance.deleteImage`; deletes `anime` row (SQLite `ON DELETE CASCADE` removes linked `watchlist` row).
  - `Future<Anime?> getAnimeById(int id)`: Parameterized `WHERE id = ?`.
  - `Future<List<Anime>> getAnimeBySeason(String season, int year)`: Lowercase `season` match, ordered `title COLLATE NOCASE ASC`.
  - `Future<List<Anime>> getAllAnime()`: Ordered `title COLLATE NOCASE ASC`.
  - `Future<int> countAnime()`: `SELECT COUNT(*) FROM anime`.
  - `Future<Watchlist?> getWatchlistByAnimeId(int animeId)`: Parameterized `WHERE anime_id = ?`.
  - `Future<int> setWatchlistStatus(int animeId, String status)`: Validates non-empty normalized status; updates existing row (`status`, `updated_at`) preserving `created_at`, or inserts new row.
  - `Future<int> removeFromWatchlist(int animeId)`: Deletes from `watchlist` by `anime_id`, preserving `anime` and poster file.
  - `Future<List<WatchlistItem>> getWatchlistItems({String? status, String? season, int? seasonYear})`: `INNER JOIN watchlist` + `anime` with parameterized dynamic `WHERE` clauses (`w.status = ?`, `LOWER(a.season) = ?`, `a.season_year = ?`) and explicit column aliasing (`w_id`, `w_anime_id`, `w_status`, `w_created_at`, `w_updated_at`), ordered `a.title COLLATE NOCASE ASC`.
  - `Future<int> countWatchlist()`: `SELECT COUNT(*) FROM watchlist`.
  - `Future<UpsertSeasonResult> upsertImportedSeason(List<ImportBatchEntry> entries)`: Executes inside one `db.transaction`. Skips entries with empty `externalId`, deduplicates batch by `'${source}::${externalId}'`, queries existing by `(source, external_id)`, copies staged images into persistent `anime_{id}_{ts}{ext}`, preserves existing `platform_urls` and `watchlist` and prior image if new image failed, cleans up replaced old images after commit, and deletes newly written local files before throwing if DB commit fails.
  - `Future<String?> getSetting(String key)`: Reads `settings` row by primary key `key`.
  - `Future<void> setSetting(String key, String? value)`: Uses `ConflictAlgorithm.replace` to upsert `(key, value)` (or deletes if `value == null`).
  - `Future<void> clearAllData()`: Deletes all local image files referenced in `anime` first, then deletes `watchlist`, `anime`, and `settings` tables inside one transaction.

---

### J.3 Domain Models

#### `lib/models/anime.dart`

- `class PlatformLink`: Immutable (`final String platform`, `final String url`).
  - `bool get hasUrl`: Returns true when `url.trim().isNotEmpty`.
  - `Map<String, dynamic> toJson()`, `factory PlatformLink.fromJson(Map<String, dynamic>)` (parses `platform` & `url` via `toString().trim()`), `copyWith({String? platform, String? url})`, `==`, `hashCode`.
- `class Anime`: Immutable model with `id`, `title`, `imagePath`, `season`, `seasonYear`, `releaseDay`, `releaseTime`, `releaseTimezone`, `platformUrls` (`List<PlatformLink>`), `source`, `externalId`, `createdAt`, `updatedAt`.
  - **Constants**: `validSeasons = ['winter', 'spring', 'summer', 'fall']`, `validDays = ['Monday'..'Sunday']`.
  - `static String seasonFromMonth(int month)`: Months `1–3` → `'winter'`, `4–6` → `'spring'`, `7–9` → `'summer'`, `10–12` → `'fall'`.
  - `static ({String season, int year}) currentSeasonYear([DateTime? now])`: Uses `seasonFromMonth` on `(now ?? DateTime.now())`.
  - `String get seasonNameCapitalized`, `String get seasonDisplay`: Formats `'Season Year'`.
  - `String? get platformSummary`: Joins non-empty `platformUrls` names with `' • '`, or `null` when empty.
  - `static List<PlatformLink> normalizePlatformUrls(Iterable<PlatformLink> links)`: Drops blank platform names and deduplicates case-insensitively by platform name (preserving first occurrence).
  - `static List<PlatformLink> decodePlatformUrls(dynamic rawValue, {String? legacyPlatform})`: Safely parses JSON string or `List` into normalized `List<PlatformLink>`; returns `const []` on malformed JSON/non-list input, falling back to `legacyPlatform` if non-empty.
  - `static String? encodePlatformUrls(Iterable<PlatformLink> links)`: Returns JSON array string or `null` when normalized list is empty.
  - `Map<String, dynamic> toMap()`, `factory Anime.fromMap(Map<String, dynamic> map)`, `Anime copyWith(...)` (supports nullable clear flags `clearImagePath`, `clearReleaseDay`, `clearReleaseTime`, `clearReleaseTimezone`).

#### `lib/models/watchlist.dart`

- `class Watchlist`: Immutable (`id`, `animeId`, `status`, `createdAt`, `updatedAt`).
  - **Constants**: `statusPlanned = 'planned'`, `statusWatching = 'watching'`, `statusCompleted = 'completed'`, `statusDropped = 'dropped'`, `validStatuses`.
  - `static String statusLabel(String status)` & `String get label`: Returns capitalized canonical status label (`Planned`, `Watching`, `Completed`, `Dropped`).
  - `Map<String, dynamic> toMap()`, `factory Watchlist.fromMap(Map<String, dynamic> map)`, `Watchlist copyWith(...)`.
- `class WatchlistItem`: Immutable pair (`final Anime anime`, `final Watchlist watchlist`).

#### `lib/models/anime_import_data.dart`

- `class AnimeImportData`: Immutable transfer object (`source`, `externalId`, `title`, `imageUrl`, `season`, `seasonYear`, `releaseDay`, `releaseTime`, `releaseTimezone`).

---

### J.4 Services

#### `lib/services/image_service.dart`

- `class ImageService`: Singleton (`static final ImageService instance = ImageService._init()`).
  - `Future<String?> pickImage()`: Uses `ImagePicker().pickImage(source: ImageSource.gallery, maxWidth: 1000, imageQuality: 85)`.
  - `Future<String> saveImageForAnime(int animeId, String sourceFilePath)`: Ensures `{appDocumentsDir}/anime_images/` exists and copies file to `anime_{animeId}_{ts}{ext}`.
  - `Future<void> deleteImage(String? imagePath)`: Deletes file safely if non-empty and exists, ignoring IO errors.
  - `Future<String> replaceImage({required int animeId, String? oldImagePath, required String newSourcePath})`: Saves new file first, then deletes old file if path differs.
  - `Future<String?> downloadToStaging(String imageUrl, Directory stagingDir, String filePrefix, {Duration timeout = const Duration(seconds: 15)})`: Streams HTTP GET (`200`), checks non-empty bytes, saves `filePrefix{ext}` inside `stagingDir`; returns `null` safely on any error or non-200 status.
  - `Widget buildImage({String? imagePath, double? width, double? height, BoxFit fit = BoxFit.cover, BorderRadius? borderRadius})`: Checks file existence and renders `Image.file` with `errorBuilder` → `_buildPlaceholder(...)`, wrapped in `ClipRRect` when `borderRadius != null`.
  - `Widget _buildPlaceholder(BuildContext context, double? width, double? height, BorderRadius? borderRadius)`: Renders `Icons.movie_outlined` container on `surfaceContainerHighest`.

#### `lib/services/timezone_service.dart`

- `class ConvertedBroadcast`: Immutable (`final String? day`, `final String? time`, `final bool isConverted`).
- `class TimezoneService`:
  - `static const String canonicalTimezoneId = 'Asia/Tokyo'`.
  - `static final TimezoneService instance = TimezoneService._init()`.
  - `static const MethodChannel _channel = MethodChannel('com.faishalkc.wakanime/timezone')`.
  - `void ensureInitialized()`: Idempotently calls `tz_data.initializeTimeZones()`.
  - `Future<void> init({Future<String?> Function()? deviceTimezoneReader})`: Reads device timezone via test callback or Android channel; falls back to `_findFallbackByOffset` on exception/invalid ID.
  - `String _findFallbackByOffset(Duration offset)`: Matches offset across 7 representative zones, defaulting to `'UTC'`.
  - `String get deviceTimezoneId`: Current resolved device IANA ID.
  - `tz.Location? tryGetLocation(String? ianaId)`: Safe null/whitespace-guarded `tz.getLocation`.
  - `String? normalizeIanaOrNull(String? ianaId)`: Returns canonical casing from `tryGetLocation(ianaId)?.name`.
  - `String effectiveTimezoneId(String? settingValue)`: Resolves `'system'`/empty/invalid → `_deviceTimezoneId`.
  - `List<String> get availableTimezones`: Cached alphabetically sorted list of all offline IANA location keys.
  - `String formatUtcOffset(String ianaId, {DateTime? referenceNow})`: Formats `'UTC±HH:mm'` (empty string if unknown ID).
  - `static ({int hour, int minute})? parseHourMinute(String? time)`: Strict `0..23` / `0..59` parser (`null` on invalid).
  - `static String? canonicalWeekday(String? rawDay)`: Case-insensitive lookup in `Anime.validDays`.
  - `ConvertedBroadcast? convertBroadcast({required String? releaseDay, required String? releaseTime, required String? releaseTimezone, required String targetTimezoneId, DateTime? referenceNow})`: Performs full IANA/DST conversion preserving weekday rollovers and handling partial or non-TZ records cleanly.
  - `({String? releaseDay, String? releaseTime, String? releaseTimezone}) normalizeToCanonical({required String? releaseDay, required String? releaseTime, required String? sourceTimezoneId, DateTime? referenceNow})`: Converts source schedule into canonical `Asia/Tokyo` and enforces the null-schedule invariant.
  - `static String localizedWeekday(AppLocalizations l10n, String canonicalDay)`: Maps `'Monday'`–`'Sunday'` to localized ARB getters, falling back to `canonicalDay`.

#### `lib/services/tenrai_provider.dart`

- `enum ImportErrorCode`: `noInternet`, `timeout`, `network`, `ssl`, `rateLimit`, `unexpectedResponse`, `malformedData`, `databaseError`, `httpError`, `generic`.
- `enum ImportProgressStage`: `fetchingPage`, `preparingImages`, `savingDatabase`.
- `class ImportProgressInfo`: Holds `stage`, `current`, `total`.
- `class ImportException implements Exception`: Carries `ImportErrorCode code`, `int? httpStatusCode`, `String? detail`, and `toString()`.
- `class HttpResponseData`: Minimal HTTP test/client DTO (`statusCode`, `body`, `headers`).
- `typedef HttpGetFn = Future<HttpResponseData> Function(Uri uri, {Duration timeout})`.
- `abstract class SeasonAnimeProvider`: Interface with `String get sourceName` and `Future<List<AnimeImportData>> fetchSeason(...)`.
- `class TenraiProvider implements SeasonAnimeProvider`:
  - **Constructor**: Accepts optional injectable `HttpGetFn? httpGet`, `Duration requestTimeout`, `Duration pageDelay`, `Future<void> Function(Duration)? delayFn`.
  - `Future<List<AnimeImportData>> fetchSeason({required String season, required int year, void Function(ImportProgressInfo)? onProgressInfo})`: Validates season against `Anime.validSeasons`, paginates sequentially (`has_next_page`, `last_visible_page`, capped at `100` pages), reports `fetchingPage` progress, maps TV items, stops safely on empty data or cycle, propagates `ImportException`.
  - `_defaultHttpGet`, `_fetchPageWithRetry` (handles `SocketException`/`HandshakeException`/`TimeoutException`/`429` × 3/`5xx` × 1/JSON `FormatException`), `_parseRetryAfterSeconds` (clamped `2..30`), `_mapItem` (skips non-TV entries, extracts poster URL `webp.large_image_url` → `webp.image_url` → `jpg.large_image_url` → `jpg.image_url`, parses broadcast day/time/timezone and normalizes via `TimezoneService.instance.normalizeToCanonical`), `static normalizeBroadcastDay`, `_normalizeBroadcastTime`, `_normalizeBroadcastTimezone`.

#### `lib/services/season_import_service.dart`

- `class SeasonImportResult`: Holds `insertedCount`, `updatedCount`, `failedImageCount`, and getter `int get totalProcessed`.
- `typedef TempDirProvider = Future<Directory> Function()`.
- `class SeasonImportService`:
  - **Constructor**: Accepts `SeasonAnimeProvider? provider`, `AnimeDao? animeDao`, `TempDirProvider? tempDirProvider`, `DownloadToStagingFn? downloadToStagingFn`.
  - `Future<SeasonImportResult> importSeason({required String season, required int year, void Function(ImportProgressInfo)? onProgressInfo})`: Orchestrates provider fetch → staging folder creation → image download in batches of `4` with `preparingImages` progress → `savingDatabase` progress → `AnimeDao.upsertImportedSeason`, wrapping non-`ImportException` DB errors as `ImportErrorCode.databaseError` and recursively deleting temporary staging dir in `finally`.

---

### J.5 Screens & Screen Helpers

- **`HomeScreen` / `_HomeScreenState`** (`lib/screens/home/home_screen.dart`): `_loadWatchlist`, `_onFilterSelected`, `_onSearchChanged`, `_clearSearch`, `_navigateToDetail`, `build`.
- **`SeasonsScreen` / `_SeasonsScreenState`** (`lib/screens/seasons/seasons_screen.dart`): `_loadData`, `_onSeasonChanged`, `_formatSeasonLabel`, `_localizeProgress`, `_localizeImportError`, `_importFromApi`, `_onSearchChanged`, `_clearSearch`, `_navigateToAddAnime`, `_navigateToDetail`, `build`.
- **`lib/screens/schedule/schedule_screen.dart`**:
  - `class ScheduledAnimeEntry`: Holds `WatchlistItem item`, `String? displayTime`, `bool isConverted`.
  - `class DaySchedule`: Holds `String day`, `List<WatchlistItem> items`, `List<ScheduledAnimeEntry> entries` with `.fromEntries` constructor.
  - `int parseReleaseTimeMinutes(String? time)`: Returns `hour * 60 + minute` or `1 << 30` sentinel for missing/invalid times.
  - `List<DaySchedule> buildWeeklySchedule(List<WatchlistItem> watchlistItems, {String? season, int? seasonYear, String? targetTimezoneId, DateTime? referenceNow})`: Filters, converts without mutating source objects, groups Mon–Sun, sorts chronologically + title tie-break.
  - `ScheduleScreen` / `_ScheduleScreenState` (`_loadSchedule`, `_navigateToDetail`) and `_ScheduleAnimeTile`.
- **`SettingsScreen` / `_SettingsScreenState`** (`lib/screens/settings/settings_screen.dart`): Accepts optional `animeDao`, `refreshTick`, and `appVersionReader`; methods `_readPubspecVersionSync`, `_formatVersionLabel`, `_loadAppVersion`, `_loadStats`, `_updateTheme`, `_updateLanguage`, `_updateTimezone`, `_pickManualTimezone`, `_confirmClearData`, `build`.
- **`AddAnimeScreen` / `_AddAnimeScreenState`** (`lib/screens/anime/add_anime_screen.dart`): `_pickImage`, `_removePickedImage`, `_selectTime`, `_saveAnime`, `build`.
- **`EditAnimeScreen` / `_EditAnimeScreenState`** (`lib/screens/anime/edit_anime_screen.dart`): `_applyConvertedSchedule`, `_loadInitialState`, `_pickImage`, `_removeImage`, `_selectTime`, `_updateAnime`, `_confirmDelete`, `build`.
- **`lib/screens/anime/anime_detail_screen.dart`**:
  - `typedef OpenUrlFn = Future<bool> Function(String url)`.
  - `AnimeDetailScreen` / `_AnimeDetailScreenState`: `_loadData`, `_getStatusColor`, `_changeWatchlistStatus`, `_removeFromWatchlist`, `_showWatchlistBottomSheet`, `_editAnime`, `_showEditPlatformsSheet`, `_openPlatformUrl`, `_formatBroadcast`, `build`.
  - `_PlatformReadOnlyTile`: Displays TV icon, platform name (up to 2 lines), external-link trailing `IconButton`, and `onTap` when `hasUrl`.
  - `_EditPlatformsBottomSheet` / `_EditPlatformsBottomSheetState`: Modal bottom sheet managing `List<PlatformEntryControllers>` (`_addEntry`, `_removeEntry`, `_save`), keyboard inset padding, and form validation via `PlatformUrlsEditor`.

---

### J.6 Shared Widgets

- **`AnimeCard`** (`lib/widgets/anime_card.dart`): `_getStatusColor`, `_buildScheduleText`, `build`.
- **`AnimeSearchField`** (`lib/widgets/anime_search_field.dart`): Stateless search input wrapper.
- **`EmptyState`** (`lib/widgets/empty_state.dart`): Stateless empty placeholder with optional action CTA.
- **`PlatformEntryControllers` & `PlatformUrlsEditor`** (`lib/widgets/platform_urls_editor.dart`): Row controllers + validator + `PlatformUrlsEditor.toPlatformLinks`.
- **`SeasonSelector`** (`lib/widgets/season_selector.dart`): `_previousSeason`, `_nextSeason`, `_formatSeasonLabel`, `build`.
- **`showTimezonePickerSheet` & `_TimezonePickerSheet`** (`lib/widgets/timezone_picker_sheet.dart`): Sheet launcher returning `Future<String?>` + stateful filterable list.

---

### J.7 Native Android Host

- **`MainActivity`** (`android/app/src/main/kotlin/com/faishalkc/wakanime/MainActivity.kt`): Registers `com.faishalkc.wakanime/url_launcher` (`openUrl`), `com.faishalkc.wakanime/timezone` (`getLocalTimezone`), and `com.faishalkc.wakanime/app_info` (`getAppVersion`).

---

## K. Error Handling & Edge Cases

- **Malformed JSON in `platform_urls`**: `Anime.decodePlatformUrls` catches `FormatException` / non-list values and returns `const []` (or falls back to a valid legacy platform string if provided).
- **Missing or deleted poster files**: `ImageService.buildImage` checks `File.existsSync()` and also sets `Image.file.errorBuilder`, rendering a neutral placeholder container without throwing.
- **Invalid or missing broadcast schedules**:
  - `parseHourMinute` rejects negative, non-numeric, `hour > 23`, or `minute > 59` strings cleanly.
  - When both day and time are omitted, `normalizeToCanonical` outputs `(null, null, null)` so `release_timezone` is never populated for empty schedules.
  - Legacy records with `release_timezone == null` display raw day/time with `isConverted: false`.
- **Network & API failures (`TenraiProvider` & `SeasonImportService`)**:
  - Typed mapping from `SocketException` → `ImportErrorCode.noInternet`, `TimeoutException` → `timeout`, `HandshakeException`/`TlsException` → `ssl`, `HttpException`/`ClientException` → `network`, exhausted `429` → `rateLimit`, `FormatException` → `malformedData`, unexpected payload → `unexpectedResponse`, SQLite errors → `databaseError`, other HTTP errors → `httpError(statusCode)`.
  - Failed individual poster downloads are silently skipped and counted in `failedImageCount` so the rest of the season commits cleanly.
  - Transaction rollback cleans up any newly copied local image files, and `finally` deletes temporary staging directories.
- **URL Launching**: Invalid URLs (non-`http`/`https`, missing host) are blocked during editing by `PlatformUrlsEditor` and rejected natively by `MainActivity.openUrl`, surfacing a localized `couldNotOpenUrl` `SnackBar` if launching fails.

---

## L. Dependencies, Tooling & External Services

### `pubspec.yaml` Metadata & Dependencies

- **Package Version**: `1.2.0+3` (`versionName = 1.2.0`, `versionCode = 3`)
- **SDK Constraint**: `dart ^3.13.1`, `flutter: generate: true`, `uses-material-design: true`
- **Material UI Imports**: All project UI files import `package:material_ui/material_ui.dart` (`material_ui: ^1.13.0`) rather than deprecated `package:flutter/material.dart`.

**Runtime Dependencies**:

- `flutter` (SDK)
- `flutter_localizations` (SDK — required for `GlobalWidgetsLocalizations` and `intl` pinning)
- `intl: any` (`0.20.3` resolved)
- `material_ui: ^1.13.0` (`1.13.0` resolved; transitively brings `cupertino_ui 1.1.8`)
- `sqflite: ^2.4.6`
- `path_provider: ^2.1.6`
- `path: ^1.9.1`
- `image_picker: ^1.2.4`
- `timezone: ^0.11.2`

**Development & Tooling**:

- `flutter_test` (SDK)
- `flutter_lints: ^6.0.0` (configured in `analysis_options.yaml`)
- `flutter_launcher_icons: ^0.14.4` (configured in `pubspec.yaml` for `assets/icons/app_icon.png`)

### Transitive Dependency Constraints & Compatibility Notes

`pubspec.yaml` currently uses normal dependency resolution with **no active `dependency_overrides`**. Four transitive packages remain constrained below their latest published versions on pub.dev by upstream or Flutter SDK bounds:

- **`cross_file` (`0.3.5+5` resolved vs. `0.4.0` latest)**: Constrained to `^0.3.x` by `image_picker_platform_interface 2.11.2` and `file_selector_*` (under `image_picker 1.2.4`). `cross_file 0.4.0` removes `XFile.path`, `XFile(String path)`, `XFile.fromData`, `XFile.saveTo()`, and `XFile.mimeType`, which breaks both `image_picker_platform_interface` and `ImageService.pickImage()` (`pickedFile.path`). Must remain on `0.3.5+5` until upstream `image_picker` / `file_selector` releases adopt `cross_file ^0.4.0`.
- **`cli_util` (`0.4.2` resolved vs. `0.6.2` latest)**: Constrained to `^0.4.1` by `flutter_launcher_icons 0.14.4`.
- **`material_color_utilities` (`0.13.0` resolved vs. `0.13.1` latest)**: Exact pin in the installed Flutter `3.50.2` SDK (`flutter` package).
- **`test_api` (`0.7.14` resolved vs. `0.7.16` latest)**: Exact pin in the installed Flutter `3.50.2` SDK (`flutter_test` package).

*(Experimental overrides such as `cli_util: ^0.6.2`, `material_color_utilities: ^0.13.1`, and `test_api: ^0.7.16` were verified as compatible in isolation, but are **not** permanent architectural requirements and are intentionally omitted from `pubspec.yaml` to keep normal Flutter SDK resolution clean.)*

### External API Contract (Manual Import Only)

- **Endpoint**: `GET https://api.tenrai.org/v1/seasons/{year}/{season}?type=tv&filter=tv&page={page}`
- **Expected Response Fields**:
  - `data`: list of objects with `mal_id`, `title`, `type`, `images.{webp,jpg}.{large_image_url,image_url}`, `broadcast.{day,time,timezone}`.
  - `pagination`: `has_next_page`, `current_page`, `last_visible_page`.
- **Rate Limits & Safety**: Sequential polling with `300ms` page gap, max `100` pages, `Retry-After` clamped `2–30s` on `429` (up to `3` retries), `1` retry (`600ms`) on `5xx`.

---

## M. Testing & Verification

All automated unit and widget tests live in `test/`:

| File | Coverage & Key Doubles |
| --- | --- |
| `test/widget_test.dart` | `Anime` `toMap`/`fromMap`, `platformUrls` normalization/decoding/malformed JSON/legacy fallback, `copyWith`; `Watchlist` serialization & status labels. |
| `test/localization_timezone_test.dart` | `resolveAppLocale` fallback (`en`, `id`, unsupported locales), `TimezoneService.localizedWeekday`, `convertBroadcast` & `normalizeToCanonical` across `Asia/Jakarta`, `Asia/Makassar`, `Asia/Jayapura`, `Asia/Tokyo`, `America/New_York`, `Europe/London` (DST + rollovers), `TenraiProvider` broadcast normalization, and widget integration tests (`SettingsScreen` language/timezone/dynamic package version retrieval, `AnimeCard`, `AddAnimeScreen`, `EditAnimeScreen`) using `_InMemoryTestDao`. |
| `test/platform_urls_test.dart` | `PlatformUrlsEditor` add/remove/validation/submission and `AnimeDetailScreen` platform display, empty state, modal platform editing preserving title/schedule/watchlist, and external URL launch callback tests using `_FakeAnimeDao`. |
| `test/schedule_test.dart` | `parseReleaseTimeMinutes`, `buildWeeklySchedule` weekday ordering, chronological sorting, empty/missing day filtering, multi-status season filtering, `Anime.currentSeasonYear`, midnight rollover, DST shifts, and WIT/WITA/WIB conversion without mutating source models. |
| `test/search_test.dart` | `AnimeSearchField` typing and clear button state tests. |
| `test/season_import_test.dart` | `TenraiProvider` TV-only query params/filtering, sequential pagination, `Retry-After` handling, malformed JSON errors, and `SeasonImportService` transactional upsert, platform/watchlist preservation, manual entry coexistence, image failure resilience, and atomic rollback using `_InMemoryAnimeDao`. |
| `test/season_selector_test.dart` | `SeasonSelector` rendering and `Fall ↔ Winter` / `Winter ↔ Spring` cross-year transitions. |

### Verification Commands

```bash
flutter gen-l10n
flutter analyze
flutter test
```

> **Windows Build Note**: If the repository lives in a directory path containing commas (for example, `D:\Aplikasi, Program, atau Web\...`), Flutter's `KernelSnapshot` step can fail URI path parsing during `flutter build apk`. Map the workspace temporarily with `subst` (for example, `subst X: "<project_path>"`), run `flutter build apk` from `X:\`, and remove the mapping afterward (`subst X: /d`).
