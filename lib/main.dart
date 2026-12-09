import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import 'app/app.dart';
import 'database/anime_dao.dart';
import 'database/database.dart';
import 'services/timezone_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Set system UI overlay defaults
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      systemNavigationBarColor: Colors.transparent,
      systemNavigationBarDividerColor: Colors.transparent,
    ),
  );

  // Initialize offline timezone database and read Android device timezone
  // before opening SQLite so schema migrations can backfill historical rows.
  await TimezoneService.instance.init();

  // Initialize SQLite database
  await AppDatabase.instance.database;

  // Retrieve saved preferences
  final animeDao = AnimeDao();
  final savedTheme = await animeDao.getSetting('theme_mode');
  final savedLanguage = await animeDao.getSetting('language_mode');
  final savedTimezone = await animeDao.getSetting('timezone_mode');

  ThemeMode initialThemeMode = ThemeMode.system;
  if (savedTheme == 'light') {
    initialThemeMode = ThemeMode.light;
  } else if (savedTheme == 'dark') {
    initialThemeMode = ThemeMode.dark;
  }

  final initialLanguageMode =
      (savedLanguage == 'en' || savedLanguage == 'id') ? savedLanguage! : 'system';
  final initialTimezoneMode =
      (savedTimezone != null && savedTimezone.trim().isNotEmpty)
          ? savedTimezone.trim()
          : 'system';

  final themeModeNotifier = ValueNotifier<ThemeMode>(initialThemeMode);
  final languageModeNotifier = ValueNotifier<String>(initialLanguageMode);
  final timezoneModeNotifier = ValueNotifier<String>(initialTimezoneMode);

  runApp(
    WakanimeApp(
      themeModeNotifier: themeModeNotifier,
      languageModeNotifier: languageModeNotifier,
      timezoneModeNotifier: timezoneModeNotifier,
    ),
  );
}
