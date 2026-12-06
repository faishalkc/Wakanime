<div align="center">
  <img src="https://blogger.googleusercontent.com/img/b/R29vZ2xl/AVvXsEhbaBm-O5hk3eZqPA_J9oVosFHloaQVhFSVPY4BdMcPSAT9V3eH35SiKr365BnCxqVco7QWpO7ZTNYmbKW3IOus5aW2WvO1UJq68kO_Ger68pzweuIyef712d4EMxSt5PvsGrHhJqmtgxefCCZ9BPf_yP4hwet5Xdq8Y9HL3QbUfGXcyv7-CuCRW5PegYc/s512/155465.png" alt="Wakanime App Icon" width="160" height="160">
</div>

<h1 align="center">Wakanime</h1>

<p align="center">
  An offline-first anime watchlist manager for Android, built with Flutter &amp; SQLite.
</p>

<p align="center">
  <img src="https://img.shields.io/badge/Platform-Android-3DDC84?logo=android&logoColor=white" alt="Android">
  <img src="https://img.shields.io/badge/Flutter-02569B?logo=flutter&logoColor=white" alt="Flutter">
  <img src="https://img.shields.io/badge/Dart-0175C2?logo=dart&logoColor=white" alt="Dart">
  <img src="https://img.shields.io/badge/SQLite-003B57?logo=sqlite&logoColor=white" alt="SQLite">
  <img src="https://img.shields.io/badge/License-MIT-green.svg" alt="MIT License">
</p>

---

## 📱 Overview

Wakanime is a personal, open-source Android application for organizing your anime watchlist without relying on an internet connection or external user accounts.

All anime entries, watchlist statuses, streaming platform links, preferences, and poster images live locally on your device using SQLite (`wakanime.db`) and local file storage (`anime_images/`). When you want to populate a seasonal TV catalog quickly, Wakanime provides an explicit manual **Import from API** workflow via Tenrai—and once imported, everything continues working completely offline.

## ✨ Features

- 📋 **Personal Watchlist (Home)** — Manage watchlisted anime across four statuses (`Planned`, `Watching`, `Completed`, `Dropped`), with horizontal status filter chips, alphabetical sorting, and real-time title search.
- 🌸 **Seasonal Browsing (Seasons)** — Browse anime by season (`Winter`, `Spring`, `Summer`, `Fall`) and year using previous/next navigation, real-time title search, manual **Add Anime**, and manual Tenrai TV import.
- 📅 **Timezone-Aware Weekly Schedule (Schedule)** — View a chronological `Monday`–`Sunday` release schedule for watchlisted anime in the current season and year, converted to your selected Settings timezone before grouping and sorting.
- 🎬 **Multi-Platform Streaming Links (Anime Details)** — Attach multiple streaming platforms (`PlatformLink`) with optional Direct Watch URLs to any anime directly from **Anime Details** and launch URLs cleanly on Android.
- 🌍 **Offline Localization** — Supports **English** (`en`) and **Bahasa Indonesia** (`id`) with `System Default` detection and automatic English fallback, bundled offline via ARB resources.
- 🕒 **Offline IANA Timezone Conversion** — Supports **System Default** (device timezone without location permissions) or **Manual** IANA timezone selection, storing canonical schedules in `Asia/Tokyo` and converting across midnight, weekday, and DST boundaries offline.
- 📥 **Manual TV Series API Import** — Import a full season of TV series from Tenrai with sequential pagination, `HTTP 429` retry handling, broadcast timezone normalization, and atomic SQLite transactions.
- 💾 **Offline-First Local Storage** — Persistent SQLite database (`wakanime.db`, schema v4) and local image storage (`anime_images/`), with graceful placeholders if an image file is missing.
- 🎨 **Material 3 Settings & Data Controls** — Configure **Appearance**, **Language**, and **Timezone**, inspect database counts, or reset all local records and images.

### Main Navigation

| Tab | Purpose |
|---|---|
| **Home** | Watchlist hub sorted alphabetically by title, with status filters and title search. |
| **Seasons** | Seasonal catalog browser (`Winter` / `Spring` / `Summer` / `Fall` + year), manual entry, and Tenrai API import. |
| **Schedule** | Weekly release schedule (`Monday`–`Sunday`) for current-season watchlisted anime, converted to your active timezone. |
| **Settings** | Appearance, Language, Timezone, database statistics, data reset, and app info. |

## 📸 Screenshots

<table align="center">
  <tr>
    <td align="center">
      <img src="https://blogger.googleusercontent.com/img/b/R29vZ2xl/AVvXsEiD93isCyngxkZtj2RnDu2jo6doWiDplAsBA3BMdaBnicXFeeqA2xVrB1n71nCrANmjWJknWxn_XtOSEtEaFE1C7UOaTSOshP7ZFzcndlrU9GzfdyL0vgKdr-zLZXzWRaZoHFLnnYjB9_hkLUWUdwOeMOMgCJhEQ7I6ouETWiEdiX4JhHEv-XrAfkxCi2s/s1024/158195.png" alt="Home Screen" width="200">
    </td>
    <td align="center">
      <img src="https://blogger.googleusercontent.com/img/b/R29vZ2xl/AVvXsEip9aZyiRXdqEebtafKrtrQcGWjfw4tLUBiz-qCIYk33d286cdgcj521UHou6_0mV3qa6pcCRlivzWGPPWp5QB3qu4ysBGHK6yvTTuVdYtRGdKzPreFga83RpNIUve_3QlhsoaVPpPDWBSOAQzn-OJh_A7BcYVdDQT1mdJIOF_2kJ2R-yGQAw0Bt4-6tn4/s1024/158196.png" alt="Seasons Screen" width="200">
    </td>
    <td align="center">
      <img src="https://blogger.googleusercontent.com/img/b/R29vZ2xl/AVvXsEhWE9QIKedZ1ap0RPbpAL1HY9uHA9w_tSvQsf6_rITrHS6_333ci5M3xdZEN3fWNHRZqEXKMvX_MvNR83Z17UAvHWoNfNeBSrP4DgzpcSd0n7F1FP-QTWiYgrV6qg8GDbIlxoa9p2LUrn-gpSNJTnOkdP-EXuWDH_YhORRz1vOMgMECIccgmUH1TIiHwnk/s1024/158197.jpg" alt="Schedule Screen" width="200">
    </td>
    <td align="center">
      <img src="https://blogger.googleusercontent.com/img/b/R29vZ2xl/AVvXsEgrbRRBC3IgdDmwaYnBJNavxCS7FJrmx7xYpH_HF44PbqZvmPq6YaihdU7NRtPtOOVVgEDjsXAfVIuRzxlC6Z1Q-hHZpDvjULMAgn25YVdV3Q1rSxP58yopUcl0adPOR_qnp6xncERlJwRv3HvZBCjndWwt3fHTDYn-7xsRMZbP2DKAIv0HeFDIDp1eQ9M/s1024/158198.png" alt="Settings Screen" width="200">
    </td>
  </tr>
  <tr>
    <td align="center"><b>Home</b></td>
    <td align="center"><b>Seasons</b></td>
    <td align="center"><b>Schedule</b></td>
    <td align="center"><b>Settings</b></td>
  </tr>
</table>

## ⚙️ Requirements & Installation

### Requirements

- Flutter SDK (tested with Dart SDK `^3.13.1`)
- Android SDK with a connected Android device or emulator

### Setup

1. Clone or download this repository and navigate to the project root.
2. Install dependencies and generate localization files (`flutter: generate: true` with `l10n.yaml`):

   ```bash
   flutter pub get
   flutter gen-l10n
   ```

3. Verify with static analysis and tests:

   ```bash
   flutter analyze
   flutter test
   ```

4. Run on your Android device or emulator:

   ```bash
   flutter run
   ```

## 📖 User Guide

### 🏠 Home

- Displays every anime currently in your watchlist, sorted alphabetically by title (`COLLATE NOCASE`).
- Filter entries with status chips (`All`, `Planned`, `Watching`, `Completed`, `Dropped`).
- Search watchlisted titles in real time alongside the active status filter (case-insensitive substring match).
- Each card shows poster cover, title, converted broadcast day/time (with localized weekday name), platform summary, and watchlist status badge.
- Tap any card to open **Anime Details**.

### 🌸 Seasons

- Opens to the current season and year by default (`Anime.currentSeasonYear()`).
- Use `←` and `→` on `SeasonSelector` to move across seasons and years (for example, `Fall 2026` → `Winter 2027`).
- Search titles within the currently selected season in real time.
- Tap **Add Anime** (or `+`) to open **Add Anime**, or tap **Import from API** to import TV series for the active season and year.

### 📅 Schedule

- Automatically displays watchlisted anime matching the **current season and year** (based on device date).
- Includes all watchlist statuses (`Planned`, `Watching`, `Completed`, `Dropped`).
- Converts each anime's stored schedule into your selected Settings timezone **before** grouping and sorting:
  - Groups by the resulting local weekday (`Monday` through `Sunday`, displayed in the active UI language).
  - Sorts each day chronologically by converted release time (`HH:mm`, with title tie-breaker; entries without a time sort after timed entries).
  - Entries without a valid release day are omitted safely without errors.
- Timezone conversion handles midnight and weekday shifts automatically. For example, from canonical Japan time (`Asia/Tokyo`) to Western Indonesia Time (`Asia/Jakarta`):
  - `Saturday 23:30 JST` displays as `Saturday 21:30`
  - `Sunday 01:30 JST` shifts across midnight and groups under `Saturday 23:30`

### 🎬 Anime Management (Add, Edit & Details)

Anime creation/editing and watchlist/platform management are separated across screens:

- **Add Anime**: Focused on creating core anime metadata:
  - Optional poster image (picked from gallery)
  - Title (`*`)
  - Season (`*`) and Year (`*`)
  - Optional Release Day and Release Time (`HH:mm`)
  - Does **not** include streaming platform or watchlist controls.
- **Edit Anime**: Follows the same form layout and field order as **Add Anime**:
  - Change or remove the existing poster image, edit Title, Season, Year, Release Day, or Release Time, tap **Save Changes**, or tap **Delete Anime**.
  - Displays the release schedule converted to your active Settings timezone and converts modified/completed inputs back to canonical storage on save without double-converting unchanged values.
  - Preserves existing streaming platform links and watchlist status untouched.
  - Deleting an anime removes the anime record, its watchlist record, and its local poster image file.
- **Anime Details**: Read-only metadata header (poster, title, season/year, `TV Series` label when sourced from Tenrai, converted broadcast schedule) plus interactive management for:
  - **Watchlist Status**: Tap the watchlist badge/button to add the anime, change its status (`Planned`, `Watching`, `Completed`, `Dropped`), or remove it from the watchlist while keeping the anime record.
  - **Streaming Platforms**: Tap the compact icon button beside the **Platforms** heading to open the platform editor (`PlatformUrlsEditor`), add/edit/remove multiple paired entries (`Platform Name` + optional `Direct Watch URL`) with duplicate-name and missing-name validation, and save changes without altering unrelated anime fields. Tap any platform row that has a URL (indicated by an external-link icon) to open it in your Android browser/app.

### ⚙️ Settings

- **Appearance**: Switch between `System Default`, `Light Theme`, and `Dark Theme` (`theme_mode`).
- **Language**: Switch between `System Default`, `English`, and `Bahasa Indonesia` (`language_mode`).
- **Timezone**: Choose `System Default` (follows Android device timezone cleanly without displaying technical identifiers or UTC offsets) or `Manual` (searchable offline IANA timezone selector, `timezone_mode`).
- **Database Statistics**: Live counts of **Total Anime Stored** and **Watchlist Entries**.
- **Data Management**: **Clear All Data** prompts for confirmation before deleting all `anime`, `watchlist`, and `settings` records, deleting stored poster image files in `anime_images/`, and resetting theme/language/timezone notifiers to system defaults.
- **About**: Shows app name, subtitle, and version info.

## 🌍 Localization

Wakanime bundles offline localization using Flutter's `flutter_localizations`, `intl`, and ARB files configured in [l10n.yaml](l10n.yaml):

- `lib/l10n/app_en.arb` — Base English (`en`) resources
- `lib/l10n/app_id.arb` — Bahasa Indonesia (`id`) resources

When **Language** is set to `System Default`, Android devices configured for English or Indonesian use the matching bundle, while unsupported device locales fall back to English (`en`) via `resolveAppLocale`. Additional languages can be added later by creating another ARB file and registering its `Locale` in `supportedLocales`.

**What is localized vs. kept canonical:**

- **Localized**: Navigation labels, screen titles, buttons, dialogs, confirmations, empty states, search hints, Settings labels, form labels/validation errors, Tenrai import progress/error messages, and displayed weekday names (`Monday`–`Sunday` ↔ `Senin`–`Minggu`).
- **Kept canonical (never translated)**: Anime titles, streaming platform names, watch URLs, external IDs, IANA timezone identifiers, season names (`Winter`, `Spring`, `Summer`, `Fall`), and watchlist status names (`Planned`, `Watching`, `Completed`, `Dropped`). Stored SQLite values remain canonical regardless of UI language.

## 🕒 Timezone Implementation

Timezone handling works strictly offline via `package:timezone` (`TimezoneService` in [timezone_service.dart](lib/services/timezone_service.dart)), [timezone_picker_sheet.dart](lib/widgets/timezone_picker_sheet.dart), and Android `MethodChannel("com.faishalkc.wakanime/timezone")` in [MainActivity.kt](android/app/src/main/kotlin/com/faishalkc/wakanime/MainActivity.kt) (reading `java.util.TimeZone.getDefault().id` without GPS, location permissions, or network requests).

- **Canonical Storage (`Asia/Tokyo`)**: Manual schedule entries and Tenrai imports with a valid broadcast timezone are normalized and persisted in canonical `Asia/Tokyo`.
- **Settings Context**: The Settings timezone (`System Default` resolved from the Android device or `Manual` IANA selection) acts purely as the user's current context for **display conversion** and **interpreting manual user inputs** in **Add Anime** and **Edit Anime**. Changing the Settings timezone immediately updates displayed schedules across cards, details, Schedule, and Edit Anime without rewriting SQLite records.
- **Weekday, Date & DST Rollover**: Conversions construct real `tz.TZDateTime` instances via `TimezoneService.convertBroadcast` and `TimezoneService.normalizeToCanonical` rather than fixed integer hour math, handling midnight/weekday/month/year rollovers and DST transitions accurately.
- **No Double Conversion**: **Edit Anime** converts canonical DB values into the active Settings timezone for editing, preserves the original canonical DB fields unchanged when day and time are not modified, and only re-normalizes edited/newly entered schedules to `Asia/Tokyo`.
- **Null Schedule Invariant**: When an anime has neither a release day nor a release time, `release_timezone` is persisted as `null` (clearing both fields in **Edit Anime** clears `release_timezone` to `null`; legacy records without `release_timezone` display safely as-is without inventing a timezone).

## 🌐 API Import (Tenrai)

Wakanime integrates **Tenrai** (`https://api.tenrai.org/v1/seasons/{year}/{season}`) strictly as an explicit manual import action on **Seasons**—never as a runtime backend dependency.

```text
Select season/year in Seasons
        ↓
Tap "Import from API"
        ↓
TenraiProvider fetches TV series pages (?type=tv&filter=tv)
        ↓
Normalize broadcast schedules to canonical Asia/Tokyo
        ↓
SeasonImportService stages poster images in batches (4 at a time)
        ↓
AnimeDao.upsertImportedSeason commits atomic SQLite transaction
        ↓
Use Wakanime completely offline
```

Key guarantees:

- **TV Series Only**: Queries Tenrai with `type=tv` and `filter=tv` and filters out any non-TV items in `_mapItem`.
- **Pagination, Retries & Error Mapping**: Fetches pages sequentially (`has_next_page`, `current_page`, `last_visible_page`, safety cap 100 pages with a polite 300ms delay between pages), retries `HTTP 429` up to 3 times honoring `Retry-After` (clamped 2–30s) and `5xx` once, and maps network/SSL/timeout/HTTP/JSON/database errors into typed `ImportErrorCode` values localized in the UI.
- **Broadcast Timezone Handling**: Reads `broadcast.day`, `broadcast.time`, and `broadcast.timezone`. When a valid IANA `broadcast.timezone` is present with schedule info, normalizes into canonical `Asia/Tokyo` (including weekday rollovers). When both day and time are `null`, or `broadcast.timezone` is missing/`unknown`, no schedule or timezone is invented.
- **Atomic Upsert & Staging Cleanup**: Fetches all pages and downloads images to a temporary staging directory before opening a single SQLite transaction. Critical API/pagination failures leave existing data untouched; if SQLite commit fails, newly saved image files are rolled back cleanly.
- **Preserves Local Data**: Matches imported records by `(source, external_id)` (`"tenrai"` + `mal_id`), preserving existing `platform_urls`, `watchlist` records/statuses, and prior `image_path` if a new image download fails, while keeping manual entries (`source = null`, `external_id = null`) independent.

## 💾 Database & Local Storage

Wakanime uses local SQLite (`wakanime.db`, currently **schema version 4**) managed in [database.dart](lib/database/database.dart) and [anime_dao.dart](lib/database/anime_dao.dart):

- **`anime`**: `id` (`PRIMARY KEY AUTOINCREMENT`), `title`, `image_path`, `season` (`winter`/`spring`/`summer`/`fall`), `season_year`, `release_day`, `release_time`, `release_timezone`, `platform_urls` (JSON-encoded list of `PlatformLink` objects `{platform, url}`), `source`, `external_id`, `created_at`, `updated_at`, plus partial unique index `idx_anime_source_external_id` on `(source, external_id)` where both are non-null.
- **`watchlist`**: `id` (`PRIMARY KEY AUTOINCREMENT`), `anime_id` (`INTEGER NOT NULL UNIQUE`, `FOREIGN KEY` → `anime(id) ON DELETE CASCADE`), `status` (`planned`, `watching`, `completed`, `dropped`), `created_at`, `updated_at`.
- **`settings`**: Key/value table storing `theme_mode`, `language_mode`, and `timezone_mode`.
- **Non-Destructive Migrations**:
  - `v1 → v2`: Adds `source`, `external_id`, and `idx_anime_source_external_id`.
  - `v2 → v3`: Adds `platform_urls` and migrates any legacy single `platform` values into JSON `platform_urls` arrays.
  - `v3 → v4`: Adds nullable `release_timezone` without destroying or guessing historical schedule timezones.
- **Local Images**: Saved in `{appDocumentsDir}/anime_images/` as `anime_{id}_{timestamp}{ext}` (resized/compressed gallery picks or downloaded import posters), deleting replaced files only after SQLite commits.

## 🔒 Privacy & Offline Architecture

- 💾 **Local Persistence**: All structured data (`anime`, `watchlist`, `settings`) lives in SQLite (`wakanime.db`), and posters live locally in `anime_images/`.
- 🚫 **No Accounts, Analytics, or Location Permissions**: No login, no backend server, no cloud sync, no runtime translation APIs, and no GPS/location permission for timezone detection.
- 📡 **Offline by Default**: Network access occurs solely when you explicitly tap **Import from API** on **Seasons** (or tap an external watch URL to open it in your browser).

## 📁 Project Structure

```text
android/                       # Android host app + MainActivity MethodChannels (url_launcher, timezone)
lib/
├── main.dart                  # Startup init (TimezoneService, SQLite v4, saved settings notifiers)
├── app/                       # MaterialApp shell, l10n delegates, theme/locale/timezone listeners, routes
├── database/                  # AppDatabase (v4 schema & migrations) and AnimeDao
├── l10n/                      # ARB localization resources (app_en.arb, app_id.arb) & generated classes
├── models/                    # Anime (+ PlatformLink), Watchlist/WatchlistItem, AnimeImportData
├── screens/                   # Home, Seasons, Schedule, Settings, AddAnime, EditAnime, AnimeDetail
├── services/                  # ImageService, TenraiProvider, SeasonImportService, TimezoneService
└── widgets/                   # AnimeCard, AnimeSearchField, EmptyState, SeasonSelector,
                               # PlatformUrlsEditor, TimezonePickerSheet

test/                          # Unit and widget tests (import, schedule, timezone/l10n, UI, search)
```

## ❓ FAQ

### What is Wakanime?
Wakanime is an offline-first Android anime watchlist manager built with Flutter and SQLite for personal use.

### Does Wakanime require an internet connection?
No. Browsing your watchlist, seasons, schedule, switching language/timezone, and managing anime details and platform links all work completely offline. Internet is only required when you manually tap **Import from API** or open an external streaming link.

### What is the difference between Home and Seasons?
**Home** shows only anime in your watchlist (sorted alphabetically, with status filters and title search). **Seasons** shows the local seasonal anime catalog where you can switch seasons/years, search titles, add anime manually, or import TV series from Tenrai.

### Where do I manage Watchlist Status and Streaming Platforms?
Both are managed on **Anime Details**: tap the watchlist badge to add, change, or remove watchlist status, and tap the compact button beside **Platforms** to add, edit, or remove streaming platforms and Direct Watch URLs. **Add Anime** and **Edit Anime** handle core anime info and broadcast day/time only.

### How does Schedule work with timezones?
**Schedule** loads watchlisted anime matching the current season and year across all statuses, converts each anime's stored schedule into your active Settings timezone (`System Default` or `Manual`), groups entries by the converted weekday (`Monday`–`Sunday`), and sorts chronologically by converted local time.

### Does changing Language or Timezone rewrite my saved data?
No. Changing Language translates UI labels and displayed weekday names while keeping seasons (`Winter`, `Spring`, `Summer`, `Fall`), watchlist statuses (`Planned`, `Watching`, `Completed`, `Dropped`), anime titles, and platform names canonical. Changing Timezone updates how schedules are displayed and how new manual inputs are interpreted without modifying existing database records.

### Does re-importing from Tenrai overwrite my watchlist or platforms?
No. Re-importing updates seasonal catalog metadata (`(source, external_id)`) while preserving your existing `watchlist` entries/statuses, `platform_urls` links, and prior `image_path` if a new image download fails.

### Why is an anime not appearing in Schedule?
An anime will not appear in **Schedule** if it is not in your watchlist, belongs to a different season or year, or does not have a valid `release_day` (`Monday`–`Sunday`).

### Where is anime data stored?
Metadata, watchlist entries, and settings are stored locally in `wakanime.db` (SQLite), and poster images are stored locally in the app's `anime_images` directory.

## 🤝 Contributing

Contributions are welcome! Please review [CONTRIBUTING.md](CONTRIBUTING.md) and [CODE_OF_CONDUCT.md](CODE_OF_CONDUCT.md) before opening an issue or pull request.

## 📄 License

This project is licensed under the MIT License — see [LICENSE.md](LICENSE.md) for details.<br>
Made with Flutter and a love for anime. 🌸
