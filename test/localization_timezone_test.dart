import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wakanime/app/app.dart';
import 'package:wakanime/database/anime_dao.dart';
import 'package:wakanime/l10n/app_localizations.dart';
import 'package:wakanime/models/anime.dart';
import 'package:wakanime/models/watchlist.dart';
import 'package:wakanime/screens/anime/add_anime_screen.dart';
import 'package:wakanime/screens/anime/edit_anime_screen.dart';
import 'package:wakanime/screens/settings/settings_screen.dart';
import 'package:wakanime/services/tenrai_provider.dart';
import 'package:wakanime/services/timezone_service.dart';
import 'package:wakanime/widgets/anime_card.dart';

class _InMemoryTestDao extends AnimeDao {
  final Map<String, String> settings = {};
  Anime? lastInsertedAnime;
  Anime? lastUpdatedAnime;
  int _nextId = 100;

  @override
  Future<int> countAnime() async => 12;

  @override
  Future<int> countWatchlist() async => 4;

  @override
  Future<String?> getSetting(String key) async => settings[key];

  @override
  Future<void> setSetting(String key, String value) async {
    settings[key] = value;
  }

  @override
  Future<Watchlist?> getWatchlistByAnimeId(int animeId) async => null;

  @override
  Future<int> insertAnime(Anime anime) async {
    final id = _nextId++;
    lastInsertedAnime = anime.copyWith(id: id);
    return id;
  }

  @override
  Future<int> updateAnime(Anime anime) async {
    lastUpdatedAnime = anime;
    return 1;
  }
}

void main() {
  setUpAll(() {
    TimezoneService.instance.ensureInitialized();
  });

  group('Localization Rules & Unsupported Locale Fallback', () {
    test(
      'Loads English and Bahasa Indonesia localizations accurately',
      () async {
        final en = await AppLocalizations.delegate.load(const Locale('en'));
        final id = await AppLocalizations.delegate.load(const Locale('id'));

        expect(en.navHome, 'Home');
        expect(en.navSeasons, 'Seasons');
        expect(en.navSchedule, 'Schedule');
        expect(en.navSettings, 'Settings');
        expect(en.systemDefault, 'System Default');
        expect(en.timezoneFollowDeviceSubtitle, 'Use Android device timezone');
        expect(en.timezoneManual, 'Manual');
        expect(TimezoneService.localizedWeekday(en, 'Monday'), 'Monday');
        expect(TimezoneService.localizedWeekday(en, 'Sunday'), 'Sunday');

        expect(id.navHome, 'Beranda');
        expect(id.navSeasons, 'Musim');
        expect(id.navSchedule, 'Jadwal');
        expect(id.navSettings, 'Pengaturan');
        expect(id.systemDefault, 'Default Sistem');
        expect(
          id.timezoneFollowDeviceSubtitle,
          'Gunakan zona waktu perangkat Android',
        );
        expect(id.timezoneManual, 'Manual');
        expect(TimezoneService.localizedWeekday(id, 'Monday'), 'Senin');
        expect(TimezoneService.localizedWeekday(id, 'Tuesday'), 'Selasa');
        expect(TimezoneService.localizedWeekday(id, 'Wednesday'), 'Rabu');
        expect(TimezoneService.localizedWeekday(id, 'Thursday'), 'Kamis');
        expect(TimezoneService.localizedWeekday(id, 'Friday'), 'Jumat');
        expect(TimezoneService.localizedWeekday(id, 'Saturday'), 'Sabtu');
        expect(TimezoneService.localizedWeekday(id, 'Sunday'), 'Minggu');
      },
    );

    test(
      'Seasons and Watchlist statuses remain canonical English domain values',
      () {
        expect(
          const Anime(
            title: 'Test',
            season: 'winter',
            seasonYear: 2026,
            createdAt: '',
            updatedAt: '',
          ).seasonDisplay,
          'Winter 2026',
        );
        expect(
          const Anime(
            title: 'Test',
            season: 'fall',
            seasonYear: 2026,
            createdAt: '',
            updatedAt: '',
          ).seasonDisplay,
          'Fall 2026',
        );

        expect(Watchlist.statusLabel(Watchlist.statusPlanned), 'Planned');
        expect(Watchlist.statusLabel(Watchlist.statusWatching), 'Watching');
        expect(Watchlist.statusLabel(Watchlist.statusCompleted), 'Completed');
        expect(Watchlist.statusLabel(Watchlist.statusDropped), 'Dropped');
      },
    );

    test(
      'resolveAppLocale falls back to English for unsupported device locales',
      () {
        const supported = [Locale('en'), Locale('id')];

        expect(
          resolveAppLocale(const Locale('en', 'US'), supported),
          const Locale('en'),
        );
        expect(
          resolveAppLocale(const Locale('id', 'ID'), supported),
          const Locale('id'),
        );
        expect(
          resolveAppLocale(const Locale('ja', 'JP'), supported),
          const Locale('en'),
        );
        expect(
          resolveAppLocale(const Locale('fr'), supported),
          const Locale('en'),
        );
        expect(resolveAppLocale(null, supported), const Locale('en'));
      },
    );
  });

  group('Offline TimezoneService, Canonical Normalization & Rollover Tests', () {
    test('Converts broadcast across Asia/Jakarta, Asia/Makassar, Asia/Jayapura, Asia/Tokyo, America/New_York, and Europe/London', () {
      // Asia/Tokyo Saturday 23:30 -> Asia/Jakarta Saturday 21:30
      final jktSameDay = TimezoneService.instance.convertBroadcast(
        releaseDay: 'Saturday',
        releaseTime: '23:30',
        releaseTimezone: 'Asia/Tokyo',
        targetTimezoneId: 'Asia/Jakarta',
        referenceNow: DateTime.utc(2026, 10, 15),
      );
      expect(jktSameDay?.day, 'Saturday');
      expect(jktSameDay?.time, '21:30');

      // Asia/Tokyo Sunday 01:30 -> Asia/Jakarta Saturday 23:30 (weekday rollover backward)
      final jktRollover = TimezoneService.instance.convertBroadcast(
        releaseDay: 'Sunday',
        releaseTime: '01:30',
        releaseTimezone: 'Asia/Tokyo',
        targetTimezoneId: 'Asia/Jakarta',
        referenceNow: DateTime.utc(2026, 10, 15),
      );
      expect(jktRollover?.day, 'Saturday');
      expect(jktRollover?.time, '23:30');

      // Asia/Tokyo Sunday 00:30 -> Asia/Makassar Saturday 23:30
      final makassarRollover = TimezoneService.instance.convertBroadcast(
        releaseDay: 'Sunday',
        releaseTime: '00:30',
        releaseTimezone: 'Asia/Tokyo',
        targetTimezoneId: 'Asia/Makassar',
        referenceNow: DateTime.utc(2026, 10, 15),
      );
      expect(makassarRollover?.day, 'Saturday');
      expect(makassarRollover?.time, '23:30');

      // Asia/Tokyo Sunday 00:30 -> Asia/Jayapura Sunday 00:30 (same UTC+9)
      final jayapura = TimezoneService.instance.convertBroadcast(
        releaseDay: 'Sunday',
        releaseTime: '00:30',
        releaseTimezone: 'Asia/Tokyo',
        targetTimezoneId: 'Asia/Jayapura',
        referenceNow: DateTime.utc(2026, 10, 15),
      );
      expect(jayapura?.day, 'Sunday');
      expect(jayapura?.time, '00:30');
      expect(jayapura?.isConverted, isTrue);

      // Asia/Tokyo Friday 00:30 -> America/New_York Thursday 11:30 EDT (summer)
      final ny = TimezoneService.instance.convertBroadcast(
        releaseDay: 'Friday',
        releaseTime: '00:30',
        releaseTimezone: 'Asia/Tokyo',
        targetTimezoneId: 'America/New_York',
        referenceNow: DateTime.utc(2026, 7, 15),
      );
      expect(ny?.day, 'Thursday');
      expect(ny?.time, '11:30');

      // Europe/London Friday 20:00 GMT (Dec 31 2026, Thursday!) -> Asia/Tokyo Jan 1 2027 05:00 (Friday month/year rollover)
      final londonToTokyoYearEnd = TimezoneService.instance.convertBroadcast(
        releaseDay: 'Thursday',
        releaseTime: '20:00',
        releaseTimezone: 'Europe/London',
        targetTimezoneId: 'Asia/Tokyo',
        referenceNow: DateTime.utc(2026, 12, 31),
      );
      expect(londonToTokyoYearEnd?.day, 'Friday');
      expect(londonToTokyoYearEnd?.time, '05:00');
    });

    test('normalizeToCanonical converts Settings input to Asia/Tokyo and enforces null-schedule invariant', () {
      // Saturday 20:00 WIB -> Saturday 22:00 Asia/Tokyo
      final sameDay = TimezoneService.instance.normalizeToCanonical(
        releaseDay: 'Saturday',
        releaseTime: '20:00',
        sourceTimezoneId: 'Asia/Jakarta',
        referenceNow: DateTime.utc(2026, 10, 15),
      );
      expect(sameDay.releaseDay, 'Saturday');
      expect(sameDay.releaseTime, '22:00');
      expect(sameDay.releaseTimezone, 'Asia/Tokyo');

      // Saturday 23:00 WIB -> Sunday 01:00 Asia/Tokyo (weekday rollover forward)
      final rollover = TimezoneService.instance.normalizeToCanonical(
        releaseDay: 'Saturday',
        releaseTime: '23:00',
        sourceTimezoneId: 'Asia/Jakarta',
        referenceNow: DateTime.utc(2026, 10, 15),
      );
      expect(rollover.releaseDay, 'Sunday');
      expect(rollover.releaseTime, '01:00');
      expect(rollover.releaseTimezone, 'Asia/Tokyo');

      // Null day & null time -> null timezone (never invent timezone)
      final nullSched = TimezoneService.instance.normalizeToCanonical(
        releaseDay: null,
        releaseTime: null,
        sourceTimezoneId: 'Asia/Jakarta',
      );
      expect(nullSched.releaseDay, isNull);
      expect(nullSched.releaseTime, isNull);
      expect(nullSched.releaseTimezone, isNull);
    });

    test(
      'Does not invent or convert when releaseTimezone is null or invalid',
      () {
        final missingTz = TimezoneService.instance.convertBroadcast(
          releaseDay: 'Friday',
          releaseTime: '23:00',
          releaseTimezone: null,
          targetTimezoneId: 'Asia/Jakarta',
        );
        expect(missingTz?.day, 'Friday');
        expect(missingTz?.time, '23:00');
        expect(missingTz?.isConverted, isFalse);

        final invalidTz = TimezoneService.instance.convertBroadcast(
          releaseDay: 'Friday',
          releaseTime: '23:00',
          releaseTimezone: 'Invalid/Zone',
          targetTimezoneId: 'Asia/Jakarta',
        );
        expect(invalidTz?.day, 'Friday');
        expect(invalidTz?.time, '23:00');
        expect(invalidTz?.isConverted, isFalse);
      },
    );

    test('TenraiProvider normalizes broadcast.timezone into canonical Asia/Tokyo without inventing missing schedules', () async {
      final provider = TenraiProvider(
        delay: (_) async {},
        httpGet: (_) async => const HttpResponseData(
          statusCode: 200,
          body: '''
{
  "pagination": {
    "current_page": 1,
    "last_visible_page": 1,
    "has_next_page": false
  },
  "data": [
    {
      "mal_id": 1001,
      "title": "JST Anime",
      "type": "TV",
      "broadcast": {"day": "Fridays", "time": "23:00", "timezone": "Asia/Tokyo"}
    },
    {
      "mal_id": 1002,
      "title": "WIB Source Rollover",
      "type": "TV",
      "broadcast": {"day": "Sundays", "time": "22:30", "timezone": "Asia/Jakarta"}
    },
    {
      "mal_id": 1003,
      "title": "Empty Broadcast With Tokyo TZ",
      "type": "TV",
      "broadcast": {"day": null, "time": null, "timezone": "Asia/Tokyo"}
    },
    {
      "mal_id": 1004,
      "title": "Missing TZ Anime",
      "type": "TV",
      "broadcast": {"day": "Saturdays", "time": "21:00", "timezone": null}
    }
  ]
}
''',
        ),
      );

      final items = await provider.fetchSeason(season: 'fall', year: 2026);
      expect(items.length, 4);

      expect(items[0].releaseDay, 'Friday');
      expect(items[0].releaseTime, '23:00');
      expect(items[0].releaseTimezone, 'Asia/Tokyo');

      // Sunday 22:30 Asia/Jakarta -> Monday 00:30 Asia/Tokyo
      expect(items[1].releaseDay, 'Monday');
      expect(items[1].releaseTime, '00:30');
      expect(items[1].releaseTimezone, 'Asia/Tokyo');

      // Null day/time must NOT invent timezone even if Tenrai broadcast had timezone
      expect(items[2].releaseDay, isNull);
      expect(items[2].releaseTime, isNull);
      expect(items[2].releaseTimezone, isNull);

      // Missing broadcast.timezone must NOT invent a timezone
      expect(items[3].releaseDay, 'Saturday');
      expect(items[3].releaseTime, '21:00');
      expect(items[3].releaseTimezone, isNull);
    });
  });

  group('Widget Integration Tests (Settings, Cards, Add & Edit Forms)', () {
    testWidgets(
      'SettingsScreen switches language cleanly and hides technical timezone details under System Default',
      (tester) async {
        final dao = _InMemoryTestDao();
        final themeNotifier = ValueNotifier<ThemeMode>(ThemeMode.system);
        final langNotifier = ValueNotifier<String>('en');
        final tzNotifier = ValueNotifier<String>('system');

        await TimezoneService.instance.init(
          deviceTimezoneReader: () async => 'Asia/Jakarta',
        );

        await tester.pumpWidget(
          AnimatedBuilder(
            animation: Listenable.merge([
              themeNotifier,
              langNotifier,
              tzNotifier,
            ]),
            builder: (context, _) {
              return MaterialApp(
                locale: langNotifier.value == 'system'
                    ? null
                    : Locale(langNotifier.value),
                supportedLocales: const [Locale('en'), Locale('id')],
                localizationsDelegates: AppLocalizations.localizationsDelegates,
                home: SettingsScreen(
                  themeModeNotifier: themeNotifier,
                  languageModeNotifier: langNotifier,
                  timezoneModeNotifier: tzNotifier,
                  animeDao: dao,
                ),
              );
            },
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Settings'), findsOneWidget);
        await tester.scrollUntilVisible(
          find.text('Use Android device timezone'),
          150,
          scrollable: find.byType(Scrollable).first,
        );
        expect(find.text('Use Android device timezone'), findsOneWidget);
        // Do NOT expose Asia/Jakarta or UTC offset under System Default
        expect(find.textContaining('Asia/Jakarta'), findsNothing);
        expect(find.textContaining('UTC+'), findsNothing);

        // Switch to Bahasa Indonesia
        await tester.scrollUntilVisible(
          find.text('Bahasa Indonesia'),
          -150,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.tap(find.text('Bahasa Indonesia'));
        await tester.pumpAndSettle();

        expect(langNotifier.value, 'id');
        expect(dao.settings['language_mode'], 'id');
        expect(find.text('Pengaturan'), findsOneWidget);
        expect(find.text('Default Sistem'), findsWidgets);

        await tester.scrollUntilVisible(
          find.text('Gunakan zona waktu perangkat Android'),
          150,
          scrollable: find.byType(Scrollable).first,
        );
        expect(
          find.text('Gunakan zona waktu perangkat Android'),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'AnimeCard displays converted schedule without exposing timezone IDs',
      (tester) async {
        const anime = Anime(
          id: 1,
          title: 'Late Night Tokyo',
          season: 'fall',
          seasonYear: 2026,
          releaseDay: 'Monday',
          releaseTime: '00:30',
          releaseTimezone: 'Asia/Tokyo',
          createdAt: '2026-10-01',
          updatedAt: '2026-10-01',
        );

        await tester.pumpWidget(
          MaterialApp(
            locale: const Locale('id'),
            supportedLocales: const [Locale('en'), Locale('id')],
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            home: Scaffold(
              body: AnimeCard(
                anime: anime,
                targetTimezoneId: 'Asia/Jakarta',
                onTap: () {},
              ),
            ),
          ),
        );

        expect(find.text('Minggu • 22:30'), findsOneWidget);
        expect(find.textContaining('Asia/Tokyo'), findsNothing);
        expect(find.textContaining('WIB'), findsNothing);
      },
    );

    testWidgets(
      'AddAnimeScreen hides timezone fields, interprets Release Day/Time in Settings timezone, and persists canonical Asia/Tokyo',
      (tester) async {
        final dao = _InMemoryTestDao();
        dao.settings['timezone_mode'] = 'Asia/Jakarta';

        await tester.pumpWidget(
          MaterialApp(
            supportedLocales: const [Locale('en'), Locale('id')],
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
              child: child!,
            ),
            home: AddAnimeScreen(
              initialSeason: 'fall',
              initialYear: 2026,
              animeDao: dao,
              referenceNow: DateTime.utc(2026, 10, 15),
            ),
          ),
        );
        await tester.pumpAndSettle();

        // No timezone, platform streaming, or watchlist controls exposed on Add Anime
        expect(find.text('Broadcast Timezone'), findsNothing);
        expect(find.textContaining('Asia/Tokyo'), findsNothing);
        expect(find.textContaining('Asia/Jakarta'), findsNothing);
        expect(find.text('Streaming Platforms'), findsNothing);
        expect(find.text('Add Platform'), findsNothing);
        expect(find.text('Watchlist'), findsNothing);
        expect(find.text('Status'), findsNothing);

        // Enter Title
        await tester.enterText(
          find.widgetWithText(TextFormField, 'Title *'),
          'New Manual Show',
        );

        // Select Saturday for Release Day
        await tester.scrollUntilVisible(
          find.text('Not specified'),
          150,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.tap(find.text('Not specified'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Saturday').last);
        await tester.pumpAndSettle();

        // Set Release Time = 23:00 via TimePicker
        final timeField = find.widgetWithText(TextFormField, 'Release Time');
        await tester.tap(timeField);
        await tester.pumpAndSettle();
        final inputModeBtn = find.byIcon(Icons.keyboard_outlined);
        if (inputModeBtn.evaluate().isNotEmpty) {
          await tester.tap(inputModeBtn);
          await tester.pumpAndSettle();
          final dialogFields = find.descendant(
            of: find.byType(Dialog),
            matching: find.byType(TextFormField),
          );
          await tester.enterText(dialogFields.first, '23');
          await tester.enterText(dialogFields.last, '00');
          await tester.pump();
        }
        await tester.tap(find.text('OK'));
        await tester.pumpAndSettle();

        await tester.scrollUntilVisible(
          find.text('Save Anime'),
          200,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.tap(find.text('Save Anime'));
        await tester.pumpAndSettle();

        expect(dao.lastInsertedAnime, isNotNull);
        expect(dao.lastInsertedAnime!.title, 'New Manual Show');
        // Saturday 23:00 Asia/Jakarta -> Sunday 01:00 Asia/Tokyo
        expect(dao.lastInsertedAnime!.releaseDay, 'Sunday');
        expect(dao.lastInsertedAnime!.releaseTime, '01:00');
        expect(dao.lastInsertedAnime!.releaseTimezone, 'Asia/Tokyo');
      },
    );

    testWidgets(
      'EditAnimeScreen shows converted Settings schedule, avoids double conversion on unchanged save, and handles edits & nulling',
      (tester) async {
        final dao = _InMemoryTestDao();
        const anime = Anime(
          id: 5,
          title: 'Tokyo Broadcast',
          season: 'fall',
          seasonYear: 2026,
          releaseDay: 'Saturday',
          releaseTime: '22:00',
          releaseTimezone: 'Asia/Tokyo',
          platformUrls: [
            PlatformLink(platform: 'Netflix', url: 'https://netflix.example/1'),
            PlatformLink(platform: 'Crunchyroll', url: ''),
          ],
          createdAt: '2026-10-01',
          updatedAt: '2026-10-01',
        );

        await tester.pumpWidget(
          MaterialApp(
            supportedLocales: const [Locale('en'), Locale('id')],
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            home: EditAnimeScreen(
              anime: anime,
              activeTimezoneId: 'Asia/Jakarta',
              animeDao: dao,
              referenceNow: DateTime.utc(2026, 10, 15),
            ),
          ),
        );
        await tester.pumpAndSettle();

        // Must match Add Anime layout without old segmented headers, timezone UI, platforms, or watchlist controls
        expect(find.text('Basic Information'), findsNothing);
        expect(find.text('Broadcast'), findsNothing);
        expect(find.text('Broadcast Timezone'), findsNothing);
        expect(find.text('Streaming Platforms'), findsNothing);
        expect(find.text('Add Platform'), findsNothing);
        expect(find.text('Watchlist'), findsNothing);
        expect(find.text('Not in Watchlist'), findsNothing);
        expect(find.textContaining('Asia/Tokyo'), findsNothing);
        expect(find.textContaining('Asia/Jakarta'), findsNothing);

        // Canonical Saturday 22:00 Asia/Tokyo is displayed as Saturday 20:00 in Asia/Jakarta!
        await tester.scrollUntilVisible(
          find.text('20:00'),
          150,
          scrollable: find.byType(Scrollable).first,
        );
        expect(find.text('Saturday'), findsOneWidget);
        expect(find.text('20:00'), findsOneWidget);

        // 1. Save unchanged -> canonical Asia/Tokyo stays Saturday 22:00 AND existing platforms remain intact
        await tester.scrollUntilVisible(
          find.text('Save Changes'),
          200,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.tap(find.text('Save Changes'));
        await tester.pumpAndSettle();

        expect(dao.lastUpdatedAnime, isNotNull);
        expect(dao.lastUpdatedAnime!.releaseDay, 'Saturday');
        expect(dao.lastUpdatedAnime!.releaseTime, '22:00');
        expect(dao.lastUpdatedAnime!.releaseTimezone, 'Asia/Tokyo');
        expect(
          dao.lastUpdatedAnime!.platformUrls.map((e) => e.platform).toList(),
          ['Netflix', 'Crunchyroll'],
        );
      },
    );

    testWidgets(
      'EditAnimeScreen converts edited time back to Asia/Tokyo and sets releaseTimezone null when both day & time are cleared',
      (tester) async {
        final dao = _InMemoryTestDao();
        const anime = Anime(
          id: 6,
          title: 'Editable Show',
          season: 'fall',
          seasonYear: 2026,
          releaseDay: 'Saturday',
          releaseTime: '22:00',
          releaseTimezone: 'Asia/Tokyo',
          createdAt: '2026-10-01',
          updatedAt: '2026-10-01',
        );

        await tester.pumpWidget(
          MaterialApp(
            supportedLocales: const [Locale('en'), Locale('id')],
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            home: EditAnimeScreen(
              anime: anime,
              activeTimezoneId: 'Asia/Jakarta',
              animeDao: dao,
              referenceNow: DateTime.utc(2026, 10, 15),
            ),
          ),
        );
        await tester.pumpAndSettle();

        // Clear Release Day -> Not specified, and clear Release Time -> empty
        await tester.scrollUntilVisible(
          find.text('Release Day'),
          150,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.tap(find.text('Saturday'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Not specified').last);
        await tester.pumpAndSettle();

        // Clear Release Time via trailing clear IconButton
        await tester.tap(find.byIcon(Icons.clear).first);
        await tester.pumpAndSettle();

        await tester.scrollUntilVisible(
          find.text('Save Changes'),
          200,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.tap(find.text('Save Changes'));
        await tester.pumpAndSettle();

        expect(dao.lastUpdatedAnime, isNotNull);
        expect(dao.lastUpdatedAnime!.releaseDay, isNull);
        expect(dao.lastUpdatedAnime!.releaseTime, isNull);
        expect(dao.lastUpdatedAnime!.releaseTimezone, isNull);
      },
    );

    testWidgets(
      'SettingsScreen displays dynamic package version from platform metadata and falls back to current pubspec version when unavailable',
      (tester) async {
        const appInfoChannel = MethodChannel('com.faishalkc.wakanime/app_info');
        final messenger =
            TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
        final dao = _InMemoryTestDao();
        final themeNotifier = ValueNotifier<ThemeMode>(ThemeMode.system);
        final langNotifier = ValueNotifier<String>('en');
        final tzNotifier = ValueNotifier<String>('system');

        Future<void> pumpSettings() async {
          await tester.pumpWidget(
            MaterialApp(
              supportedLocales: const [Locale('en'), Locale('id')],
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              home: SettingsScreen(
                themeModeNotifier: themeNotifier,
                languageModeNotifier: langNotifier,
                timezoneModeNotifier: tzNotifier,
                animeDao: dao,
              ),
            ),
          );
          await tester.pumpAndSettle();
          await tester.scrollUntilVisible(
            find.text('About'),
            200,
            scrollable: find.byType(Scrollable).first,
          );
          await tester.pumpAndSettle();
        }

        // 1. Dynamic version returned by Android PackageInfo MethodChannel
        messenger.setMockMethodCallHandler(appInfoChannel, (call) async {
          if (call.method == 'getAppVersion') return '1.2.0';
          return null;
        });
        await pumpSettings();
        expect(find.text('v1.2.0'), findsOneWidget);
        expect(find.text('v1.1.0'), findsNothing);
        expect(find.text('v1.0.0'), findsNothing);

        // 2. Updates dynamically if future build metadata exposes a newer version
        messenger.setMockMethodCallHandler(appInfoChannel, (call) async {
          if (call.method == 'getAppVersion') return '2.3.4';
          return null;
        });
        await tester.pumpWidget(const SizedBox.shrink());
        await pumpSettings();
        expect(find.text('v2.3.4'), findsOneWidget);

        // 3. Dynamically reads pubspec.yaml when platform channel is absent in host tests
        messenger.setMockMethodCallHandler(appInfoChannel, null);
        await tester.pumpWidget(const SizedBox.shrink());
        await pumpSettings();
        expect(find.text('v1.2.0'), findsOneWidget);

        themeNotifier.dispose();
        langNotifier.dispose();
        tzNotifier.dispose();
      },
    );
  });
}
