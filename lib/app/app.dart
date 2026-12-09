import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import '../l10n/app_localizations.dart';
import '../screens/home/home_screen.dart';
import '../screens/schedule/schedule_screen.dart';
import '../screens/seasons/seasons_screen.dart';
import '../screens/settings/settings_screen.dart';
import '../services/timezone_service.dart';
import 'routes.dart';

/// Resolves device locales cleanly, falling back to English when unsupported.
Locale resolveAppLocale(
  Locale? deviceLocale,
  Iterable<Locale> supportedLocales,
) {
  if (deviceLocale != null) {
    for (final supported in supportedLocales) {
      if (supported.languageCode == deviceLocale.languageCode) {
        return supported;
      }
    }
  }
  return const Locale('en');
}

class WakanimeApp extends StatefulWidget {
  final ValueNotifier<ThemeMode> themeModeNotifier;
  final ValueNotifier<String>? languageModeNotifier;
  final ValueNotifier<String>? timezoneModeNotifier;

  const WakanimeApp({
    super.key,
    required this.themeModeNotifier,
    this.languageModeNotifier,
    this.timezoneModeNotifier,
  });

  @override
  State<WakanimeApp> createState() => _WakanimeAppState();
}

class _WakanimeAppState extends State<WakanimeApp> {
  ValueNotifier<String>? _ownedLanguageNotifier;
  ValueNotifier<String>? _ownedTimezoneNotifier;

  ValueNotifier<String> get _languageNotifier =>
      widget.languageModeNotifier ??
      (_ownedLanguageNotifier ??= ValueNotifier<String>('system'));

  ValueNotifier<String> get _timezoneNotifier =>
      widget.timezoneModeNotifier ??
      (_ownedTimezoneNotifier ??= ValueNotifier<String>('system'));

  @override
  void dispose() {
    _ownedLanguageNotifier?.dispose();
    _ownedTimezoneNotifier?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([
        widget.themeModeNotifier,
        _languageNotifier,
        _timezoneNotifier,
      ]),
      builder: (context, _) {
        final themeMode = widget.themeModeNotifier.value;
        final languageMode = _languageNotifier.value;
        final activeTimezoneId =
            TimezoneService.instance.effectiveTimezoneId(_timezoneNotifier.value);

        const seedColor = Color(0xFF5C6BC0); // Indigo tone

        final lightColorScheme = ColorScheme.fromSeed(
          seedColor: seedColor,
          brightness: Brightness.light,
        );

        final darkColorScheme = ColorScheme.fromSeed(
          seedColor: seedColor,
          brightness: Brightness.dark,
        );

        final lightTheme = ThemeData(
          useMaterial3: true,
          colorScheme: lightColorScheme,
          appBarTheme: AppBarTheme(
            centerTitle: false,
            elevation: 0,
            systemOverlayStyle: SystemUiOverlayStyle(
              statusBarColor: Colors.transparent,
              statusBarIconBrightness: Brightness.dark,
              statusBarBrightness: Brightness.light,
              systemNavigationBarColor: lightColorScheme.surfaceContainer,
              systemNavigationBarIconBrightness: Brightness.dark,
              systemNavigationBarDividerColor: Colors.transparent,
            ),
          ),
          navigationBarTheme: NavigationBarThemeData(
            backgroundColor: lightColorScheme.surfaceContainer,
            elevation: 0,
          ),
        );

        final darkTheme = ThemeData(
          useMaterial3: true,
          colorScheme: darkColorScheme,
          appBarTheme: AppBarTheme(
            centerTitle: false,
            elevation: 0,
            systemOverlayStyle: SystemUiOverlayStyle(
              statusBarColor: Colors.transparent,
              statusBarIconBrightness: Brightness.light,
              statusBarBrightness: Brightness.dark,
              systemNavigationBarColor: darkColorScheme.surfaceContainer,
              systemNavigationBarIconBrightness: Brightness.light,
              systemNavigationBarDividerColor: Colors.transparent,
            ),
          ),
          navigationBarTheme: NavigationBarThemeData(
            backgroundColor: darkColorScheme.surfaceContainer,
            elevation: 0,
          ),
        );

        return MaterialApp(
          title: 'Wakanime',
          debugShowCheckedModeBanner: false,
          themeMode: themeMode,
          theme: lightTheme,
          darkTheme: darkTheme,
          locale: languageMode == 'system' ? null : Locale(languageMode),
          supportedLocales: const [
            Locale('en'),
            Locale('id'),
          ],
          localizationsDelegates: const [
            AppLocalizations.delegate,
            ...GlobalMaterialLocalizations.delegates,
          ],
          localeResolutionCallback: resolveAppLocale,
          onGenerateRoute: AppRoutes.onGenerateRoute,
          builder: (context, child) {
            final platformBrightness = MediaQuery.platformBrightnessOf(context);
            final isDark = themeMode == ThemeMode.dark ||
                (themeMode == ThemeMode.system &&
                    platformBrightness == Brightness.dark);
            final currentTheme = isDark ? darkTheme : lightTheme;
            final navBarColor = currentTheme.colorScheme.surfaceContainer;

            return AnnotatedRegion<SystemUiOverlayStyle>(
              value: SystemUiOverlayStyle(
                statusBarColor: Colors.transparent,
                statusBarIconBrightness:
                    isDark ? Brightness.light : Brightness.dark,
                statusBarBrightness:
                    isDark ? Brightness.dark : Brightness.light,
                systemNavigationBarColor: navBarColor,
                systemNavigationBarIconBrightness:
                    isDark ? Brightness.light : Brightness.dark,
                systemNavigationBarDividerColor: Colors.transparent,
              ),
              child: child ?? const SizedBox.shrink(),
            );
          },
          home: MainNavigationShell(
            themeModeNotifier: widget.themeModeNotifier,
            languageModeNotifier: _languageNotifier,
            timezoneModeNotifier: _timezoneNotifier,
            activeTimezoneId: activeTimezoneId,
          ),
        );
      },
    );
  }
}

class MainNavigationShell extends StatefulWidget {
  final ValueNotifier<ThemeMode> themeModeNotifier;
  final ValueNotifier<String> languageModeNotifier;
  final ValueNotifier<String> timezoneModeNotifier;
  final String activeTimezoneId;

  const MainNavigationShell({
    super.key,
    required this.themeModeNotifier,
    required this.languageModeNotifier,
    required this.timezoneModeNotifier,
    required this.activeTimezoneId,
  });

  @override
  State<MainNavigationShell> createState() => _MainNavigationShellState();
}

class _MainNavigationShellState extends State<MainNavigationShell> {
  int _currentIndex = 0;
  final List<int> _tabRefreshTicks = [0, 0, 0, 0];

  void _onTabTapped(int index) {
    setState(() {
      _currentIndex = index;
      _tabRefreshTicks[index]++;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    final screens = [
      HomeScreen(
        onNavigateToSeasons: () => _onTabTapped(1),
        refreshTick: _tabRefreshTicks[0],
        activeTimezoneId: widget.activeTimezoneId,
      ),
      SeasonsScreen(
        refreshTick: _tabRefreshTicks[1],
        activeTimezoneId: widget.activeTimezoneId,
      ),
      ScheduleScreen(
        refreshTick: _tabRefreshTicks[2],
        activeTimezoneId: widget.activeTimezoneId,
      ),
      SettingsScreen(
        themeModeNotifier: widget.themeModeNotifier,
        languageModeNotifier: widget.languageModeNotifier,
        timezoneModeNotifier: widget.timezoneModeNotifier,
        refreshTick: _tabRefreshTicks[3],
      ),
    ];

    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: screens,
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: _onTabTapped,
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.home_outlined),
            selectedIcon: const Icon(Icons.home),
            label: l10n.navHome,
          ),
          NavigationDestination(
            icon: const Icon(Icons.calendar_month_outlined),
            selectedIcon: const Icon(Icons.calendar_month),
            label: l10n.navSeasons,
          ),
          NavigationDestination(
            icon: const Icon(Icons.schedule_outlined),
            selectedIcon: const Icon(Icons.schedule),
            label: l10n.navSchedule,
          ),
          NavigationDestination(
            icon: const Icon(Icons.settings_outlined),
            selectedIcon: const Icon(Icons.settings),
            label: l10n.navSettings,
          ),
        ],
      ),
    );
  }
}
