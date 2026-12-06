<div align="center">
  <img src="https://blogger.googleusercontent.com/img/b/R29vZ2xl/AVvXsEhbaBm-O5hk3eZqPA_J9oVosFHloaQVhFSVPY4BdMcPSAT9V3eH35SiKr365BnCxqVco7QWpO7ZTNYmbKW3IOus5aW2WvO1UJq68kO_Ger68pzweuIyef712d4EMxSt5PvsGrHhJqmtgxefCCZ9BPf_yP4hwet5Xdq8Y9HL3QbUfGXcyv7-CuCRW5PegYc/s512/155465.png" alt="Wakanime App Icon" width="160" height="160">
</div>

<h1 align="center">Wakanime</h1>

<p align="center">
  An offline-first anime watchlist manager for Android.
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

**Wakanime** is an open-source, offline-first Android anime watchlist manager built with Flutter and Material 3. Designed to keep your personal tracking private and self-contained, Wakanime stores your anime library, poster images, watchlist progress, streaming links, and preferences directly on your device—with no user accounts, cloud servers, ads, or background network activity.

---

## ✨ Key Features

- 💾 **Offline-First Design**: Browse your seasonal library, filter your watchlist, view your weekly airing schedule, switch languages, and convert broadcast times completely offline.
- 📋 **Seasonal Library & Watchlist Separation**: Keep every anime you want to keep track of in your local seasonal library, and promote the ones you care about into your personal watchlist (`Planned`, `Watching`, `Completed`, or `Dropped`).
- 📅 **Weekly Airing Schedule**: Automatically filters your watchlisted anime for the current season and year, converts broadcast days and times into your chosen timezone, and arranges them chronologically from **Monday** through **Sunday**.
- 🎬 **Multiple Streaming Links per Anime**: Attach one or more streaming platforms with optional URLs to any anime from its detail page, and launch valid `http` / `https` links directly in your browser or streaming app.
- 🌍 **Offline Bilingual Interface**: Supports **English** and **Bahasa Indonesia** completely offline, automatically matching your device language (falling back to English when unavailable) or following your manual choice in Settings.
- 🕒 **Offline Timezone Conversion & Rollover**: Converts broadcast schedules into your device timezone or any manually chosen IANA timezone without requiring GPS or location permissions—accurately handling midnight, weekday, and Daylight Saving Time (DST) rollovers.
- 📥 **Optional Seasonal API Import**: Explicitly import TV series catalogs and posters for any season and year on demand from the Tenrai API without overwriting your custom streaming links or watchlist statuses.
- 🎨 **Material 3 Theme Support**: Follow your device's light/dark appearance automatically or pick Light or Dark mode manually.

---

## 🧭 Navigation Overview

Wakanime uses a four-tab layout:

| Tab | Purpose |
| --- | --- |
| **Home** | View and search your personal watchlist, filtered by status (`All`, `Planned`, `Watching`, `Completed`, `Dropped`). |
| **Seasons** | Browse anime saved locally for any season and year, search by title, add entries manually, or run an optional API import. |
| **Schedule** | View a chronological Monday–Sunday release calendar for watchlisted anime airing in the current season and year. |
| **Settings** | Customize appearance, language, and display timezone, inspect local library totals, or clear all saved data. |

In addition to the four tabs:

- **Anime Details**: Displays poster art, season and year, converted release schedule, watchlist badge (tap to add, change status, or remove), and streaming platform links (tap the tune/filter button beside **Platforms** to edit links, or tap **Edit** in the top bar to modify core details).
- **Add / Edit Anime**: Focused forms for poster image, title, season, year, release day, and release time (with **Delete Anime** also available when editing). Streaming platforms and watchlist status are managed separately on the **Anime Details** screen.

---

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

---

## 🚀 Getting Started (Build & Test)

### Prerequisites

- **Flutter SDK** with Dart SDK constraint `^3.13.1`
- **Android SDK** with an Android emulator or physical Android device (debugging/USB)

### Setup & Verification Commands

1. **Install dependencies**:
   ```bash
   flutter pub get
   ```

2. **Generate localization files** (if translation resources were updated):
   ```bash
   flutter gen-l10n
   ```

3. **Run static analysis**:
   ```bash
   flutter analyze
   ```

4. **Run the automated test suite**:
   ```bash
   flutter test
   ```

5. **Run on Android**:
   ```bash
   flutter run
   ```

6. **Build a release APK**:
   ```bash
   flutter build apk
   ```

> For architecture diagrams, database schemas, service workflows, and a full symbol reference, see [INTERNALS.md](INTERNALS.md).

---

## 📖 User Guide

### 🏠 1. Home (Your Watchlist)

- Displays only anime added to your watchlist, sorted alphabetically (case-insensitive).
- Filter instantaneously using the status chips: `All`, `Planned`, `Watching`, `Completed`, and `Dropped`.
- Search live by title at any time—the empty state adapts depending on whether your watchlist is empty, a status filter has no matches, or a search query returns nothing.

### 🌸 2. Seasons (Browse, Add, and Import)

- Defaults to the current calendar quarter and year:
  - **January – March**: `Winter`
  - **April – June**: `Spring`
  - **July – September**: `Summer`
  - **October – December**: `Fall`
- Use the left/right arrows on the season selector to step smoothly across seasons and year boundaries (for example, advancing past `Fall 2026` moves directly to `Winter 2027`).
- Tap **Add Anime** (or the floating `+` button) to create a local entry manually, or tap **Import from API** to populate the currently selected season from Tenrai.

### 📅 3. Schedule (Weekly Broadcast View)

- Automatically shows only **watchlisted** anime matching the **current season and year**, across all watchlist statuses (`Planned`, `Watching`, `Completed`, `Dropped`).
- Converts every known release schedule into your active Settings timezone **before** grouping into weekdays (**Monday** – **Sunday**) and sorting chronologically from earliest to latest (`HH:mm`), breaking ties alphabetically by title.
- Entries missing a release day are omitted rather than guessed. If all current-season watchlist entries lack a release day, an informative empty state explains why.

### 🎬 4. Managing Anime, Watchlist Status, and Streaming Links

#### Adding & Editing Core Information

- **Add Anime** and **Edit Anime** share a clean, consistent layout for core metadata:
  1. **Poster Image**: Pick an image from the device gallery or clear it.
  2. **Title** *(required)*
  3. **Season** (`Winter`, `Spring`, `Summer`, `Fall`) & **Year** *(1900–2100)*
  4. **Release Day** (optional, displayed in your chosen language)
  5. **Release Time** (optional, entered in 24-hour clock format)
- **Deleting an anime** from **Edit Anime** (after confirmation) permanently removes the anime, its watchlist membership, and its saved poster image file from local storage.

#### Managing Watchlist Status & Streaming Platforms

- **Watchlist Status**: On **Anime Details**, tap the watchlist badge to set `Planned`, `Watching`, `Completed`, or `Dropped`, or choose **Remove from Watchlist**. Removing from your watchlist keeps the anime entry and poster intact in your seasonal library.
- **Streaming Platforms**: On **Anime Details**, tap the tune icon beside **Platforms** to open the platform editor sheet. Add as many streaming entries as you like (`platform` name required, `url` optional; blank names are ignored and duplicate platform names are combined case-insensitively).
- **Opening Links**: On **Anime Details**, tap any platform row with a URL to launch external `http` or `https` links in a browser or installed streaming app.

---

## 🌍 Localization & Language Rules

Wakanime includes built-in offline translations for **English** and **Bahasa Indonesia**:

- Choose **System Default**, **English**, or **Bahasa Indonesia** in **Settings → Language**.
- Under **System Default**, supported device locales are used automatically, and any unsupported device language safely falls back to English.
- All interface labels, tabs, buttons, dialogs, validation messages, search hints, import progress messages, error descriptions, and weekday names switch dynamically.
- To preserve data consistency across languages, core domain labels (`Winter`, `Spring`, `Summer`, `Fall`, `Planned`, `Watching`, `Completed`, `Dropped`), anime titles, streaming platform names, URLs, and timezone identifiers remain untranslated.

---

## 🕒 Offline Timezone Conversion

Wakanime handles international broadcast schedules without internet lookups or location permissions:

- **Choosing a Timezone**: In **Settings → Timezone**, select **System Default** (automatically reads your Android system timezone locally) or **Manual Selection** (browse and search every offline IANA timezone alongside its live UTC offset).
- **How Broadcasts Are Stored & Displayed**:
  - Schedules entered manually in **Add Anime** or **Edit Anime** are interpreted in your currently active Settings timezone and normalized to Japan Standard Time (`Asia/Tokyo`) when saved.
  - Imported Tenrai schedules with a valid source timezone are likewise normalized to `Asia/Tokyo`—or left unspecified if the API did not provide a valid schedule or timezone.
  - Whenever both release day and release time are cleared, no stored timezone is invented or retained.
  - Legacy or incomplete records that have no stored source timezone are shown exactly as saved without fabricating an offset.
  - **Settings changes never rewrite saved entries**: Changing your display timezone in Settings immediately updates converted views across **Home**, **Seasons**, **Anime Details**, **Edit Anime**, and **Schedule** without mutating existing records on disk.
- **DST & Rollover Examples**:
  - `Saturday 23:30` (`Asia/Tokyo`) displays as `Saturday 21:30` in `Asia/Jakarta` (WIB).
  - `Sunday 01:30` (`Asia/Tokyo`) wraps backward across midnight to `Saturday 23:30` in `Asia/Jakarta` (WIB).
  - Real regional timezone rules (including seasonal Daylight Saving Time transitions in zones such as `America/New_York` or `Europe/London`) are applied accurately.

---

## 📥 Optional Seasonal API Import

When you explicitly tap **Import from API** on the **Seasons** screen:

- **TV Series Only**: Requests and keeps TV series for the chosen season and year while skipping movies, OVAs, specials, music, or unknown formats.
- **Reliable Paging & Retries**: Reads pages sequentially with polite pacing between requests, automatically retries rate-limited responses (respecting server retry headers) and single temporary server errors, and shows localized stage progress (**Fetching page…**, **Preparing posters…**, **Saving to local database…**).
- **Safe Re-Imports & Rollback**:
  - Matching imported titles update existing imported records rather than creating duplicates.
  - Your existing **watchlist status**, custom **streaming platform links**, and **previously saved posters** (if a new poster fails to download) are preserved.
  - Manual entries you created yourself remain independent of API-imported entries.
  - Individual poster download failures are counted and reported cleanly without aborting the season import, whereas critical API/database failures abort safely and clean up temporary files without leaving partial updates behind.

---

## 🔒 Privacy & Permissions

- **Zero Telemetry or Cloud Sync**: No analytics, crash reporting beacons, user accounts, or external servers run by Wakanime.
- **No Location Permission**: System timezone detection uses Android's built-in timezone configuration directly—no GPS or network location permissions are requested.
- **Offline Storage**: All anime metadata, watchlist records, preferences, and poster images reside strictly in the app's private Android storage. Removing all data via **Settings → Clear All Data** deletes stored database rows and cached poster image files and resets preferences to system defaults.

---

## 📁 Repository Structure

```text
android/                # Android project configuration, manifest, and native platform bridges
assets/                 # Launcher icon assets
lib/
├── main.dart           # App startup initialization
├── app/                # Theme, localization resolution, tab shell, and route setup
├── database/           # Local SQLite database management and queries
├── l10n/               # Offline English and Bahasa Indonesia localization resources
├── models/             # Anime, Watchlist, Streaming Link, and Import data structures
├── screens/            # Home, Seasons, Schedule, Settings, and Anime Add/Edit/Detail UI
├── services/           # Local images, offline timezone logic, Tenrai client, and import pipeline
└── widgets/            # Reusable cards, selectors, search bars, platform editors, and sheets
test/                   # Automated unit and widget tests
```

---

## ❓ Frequently Asked Questions

**Does Wakanime require an internet connection to run?**
No. Every core screen—Home, Seasons browsing, Schedule, Settings, Add/Edit/Detail, localization, and timezone conversion—runs offline. Internet access is used only when you manually choose **Import from API** or open an external streaming link.

**Why doesn't an anime I added or imported appear on Home or Schedule immediately?**
Keeping your seasonal catalog separate from your personal watchlist prevents clutter after a large seasonal import. Open any anime and tap **Add to Watchlist** to include it in **Home** and (if it belongs to the current season and year with a release day) in **Schedule**.

**What happens if I remove an anime from my watchlist vs. deleting it?**
Removing it from your watchlist only clears its watchlist status—the anime, streaming links, and poster stay in your **Seasons** library. Deleting the anime from **Edit Anime** removes everything (anime record, watchlist entry, and poster file).

**Can I have both a manual anime entry and an API-imported anime with a similar title?**
Yes. Manually created anime are stored separately from API-imported entries, so importing a season will never overwrite your custom manual entries.

---

## 🤝 Documentation & Community

- **[INTERNALS.md](INTERNALS.md)**: Deep-dive technical documentation (architecture diagrams, SQLite schema and migrations, timezone & localization pipelines, full class/function reference, error handling, and test coverage).
- **[CONTRIBUTING.md](CONTRIBUTING.md)**: Guidelines for setting up, coding, testing, and submitting changes.
- **[CODE_OF_CONDUCT.md](CODE_OF_CONDUCT.md)**: Expected community standards.
- **[SECURITY.md](SECURITY.md)**: Security scope and responsible vulnerability disclosure.

## 📄 License

Wakanime is open-source software licensed under the **MIT License**.<br>
See [LICENSE.md](LICENSE.md) for the full text.

---

Made with Flutter and a love for anime. 🌸

---
