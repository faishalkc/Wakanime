# Contributing to Wakanime

Thank you for helping improve **Wakanime**! Wakanime is built to stay lightweight, offline-first, and easy to maintain.

Before getting started, please review the [Code of Conduct](CODE_OF_CONDUCT.md) and read the technical reference in [INTERNALS.md](INTERNALS.md) to understand how data, screens, localization, and timezones fit together.

---

## Core Design Principles

Please keep these principles in mind for every contribution:

1. **Offline-First Always**: All everyday screens, UI text, timezone conversions, and saved poster images must work without network connectivity or location permissions.
2. **Keep the Architecture Simple**: Wakanime intentionally relies on standard Flutter stateful widgets, simple change notifiers, and built-in navigation—without extra state-management frameworks, dependency injection containers, or heavy abstraction layers.
3. **Minimal Dependencies**: Avoid adding third-party packages unless there is a clear, unavoidable technical need.
4. **Preserve Data Safety**: Never break existing stored anime, user-added streaming links, watchlist statuses, or poster files during updates or seasonal imports.
5. **Respect Screen Boundaries**: Keep core metadata and broadcast inputs in Add/Edit Anime, and keep watchlist status and streaming link editing in Anime Details.

---

## Getting Started

1. Ensure you have a working Flutter toolchain (Dart SDK `^3.13.1`) and an Android SDK / emulator or device configured.
2. Install packages and generate localization code:
   ```bash
   flutter pub get
   flutter gen-l10n
   ```
3. Run checks before making changes:
   ```bash
   flutter analyze
   flutter test
   ```

> For a full breakdown of modules, database schema, services, and helper functions, refer to [INTERNALS.md](INTERNALS.md).

---

## Contribution Workflow

1. **Fork and Branch**: Create a focused branch from `main` for a single feature, fix, or documentation improvement.
2. **Code Style & Documentation**:
   - Follow `flutter_lints` (`analysis_options.yaml`) cleanly with zero analyzer warnings.
   - Write clear, null-safe Dart and Material 3 UI consistent with surrounding screens.
   - Update both English and Bahasa Indonesia localization resources when adding or changing user-visible text, and regenerate localization files via `flutter gen-l10n`.
   - Preserve existing comments and docstrings unrelated to your change.
3. **Test Coverage**: Add or update targeted unit/widget tests in `test/` for any new logic or behavior changes.
4. **Verify Before Opening a Pull Request**:
   - Confirm `flutter analyze` passes with zero issues.
   - Confirm `flutter test` passes completely.
   - Keep pull requests focused and summarize what changed, why, and how it was tested.

---

## Reporting Bugs & Security Issues

- For regular bugs or feature ideas, open an issue describing what happened, expected behavior, and steps to reproduce.
- For sensitive security concerns (such as data exposure, unsafe URL handling, or parser issues), please follow [SECURITY.md](SECURITY.md) instead of filing a public issue.
