import 'package:flutter/material.dart';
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

class _InMemorySettingsAnimeDao extends AnimeDao {
  final Map<String, String> settings = {};
  Anime? lastUpdatedAnime;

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
    test('Loads English and Bahasa Indonesia localizations accurately', () async {
      final en = await AppLocalizations.delegate.load(const Locale('en'));
      final id = await AppLocalizations.delegate.load(const Locale('id'));

      expect(en.navHome, 'Home');
      expect(en.navSeasons, 'Seasons');
      expect(en.navSchedule, 'Schedule');
      expect(en.navSettings, 'Settings');
      expect(TimezoneService.localizedWeekday(en, 'Monday'), 'Monday');
      expect(TimezoneService.localizedWeekday(en, 'Sunday'), 'Sunday');

      expect(id.navHome, 'Beranda');
      expect(id.navSeasons, 'Musim');
      expect(id.navSchedule, 'Jadwal');
      expect(id.navSettings, 'Pengaturan');
      expect(TimezoneService.localizedWeekday(id, 'Monday'), 'Senin');
      expect(TimezoneService.localizedWeekday(id, 'Tuesday'), 'Selasa');
      expect(TimezoneService.localizedWeekday(id, 'Wednesday'), 'Rabu');
      expect(TimezoneService.localizedWeekday(id, 'Thursday'), 'Kamis');
      expect(TimezoneService.localizedWeekday(id, 'Friday'), 'Jumat');
      expect(TimezoneService.localizedWeekday(id, 'Saturday'), 'Sabtu');
      expect(TimezoneService.localizedWeekday(id, 'Sunday'), 'Minggu');
    });

    test('Seasons and Watchlist statuses remain canonical English domain values', () {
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
    });

    test('resolveAppLocale falls back to English for unsupported device locales', () {
      const supported = [Locale('en'), Locale('id')];

      expect(resolveAppLocale(const Locale('en', 'US'), supported), const Locale('en'));
      expect(resolveAppLocale(const Locale('id', 'ID'), supported), const Locale('id'));
      expect(resolveAppLocale(const Locale('ja', 'JP'), supported), const Locale('en'));
      expect(resolveAppLocale(const Locale('fr'), supported), const Locale('en'));
      expect(resolveAppLocale(null, supported), const Locale('en'));
    });
  });

  group('Offline TimezoneService & Conversion Tests', () {
    test('Converts broadcast time with backward and forward weekday rollovers', () {
      // Monday 00:30 JST -> Sunday 22:30 WIB
      final toJakarta = TimezoneService.instance.convertBroadcast(
        releaseDay: 'Monday',
        releaseTime: '00:30',
        releaseTimezone: 'Asia/Tokyo',
        targetTimezoneId: 'Asia/Jakarta',
        referenceNow: DateTime.utc(2026, 10, 15),
      );
      expect(toJakarta?.day, 'Sunday');
      expect(toJakarta?.time, '22:30');
      expect(toJakarta?.isConverted, isTrue);

      // Sunday 22:30 WIB -> Monday 00:30 JST
      final toTokyo = TimezoneService.instance.convertBroadcast(
        releaseDay: 'Sunday',
        releaseTime: '22:30',
        releaseTimezone: 'Asia/Jakarta',
        targetTimezoneId: 'Asia/Tokyo',
        referenceNow: DateTime.utc(2026, 10, 15),
      );
      expect(toTokyo?.day, 'Monday');
      expect(toTokyo?.time, '00:30');
      expect(toTokyo?.isConverted, isTrue);
    });

    test('Does not invent or convert when releaseTimezone is null or invalid', () {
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
    });

    test('TenraiProvider preserves broadcast.timezone when present and keeps null when missing', () async {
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
      "title": "No TZ Anime",
      "type": "TV",
      "broadcast": {"day": "Saturdays", "time": "21:00", "timezone": null}
    }
  ]
}
''',
        ),
      );

      final items = await provider.fetchSeason(season: 'fall', year: 2026);
      expect(items.length, 2);
      expect(items[0].releaseDay, 'Friday');
      expect(items[0].releaseTime, '23:00');
      expect(items[0].releaseTimezone, 'Asia/Tokyo');
      expect(items[1].releaseDay, 'Saturday');
      expect(items[1].releaseTime, '21:00');
      expect(items[1].releaseTimezone, isNull);
    });
  });

  group('Widget Integration Tests (Language, Timezone, Card & Forms)', () {
    testWidgets('SettingsScreen switches language between English and Bahasa Indonesia and persists preference', (tester) async {
      final dao = _InMemorySettingsAnimeDao();
      final themeNotifier = ValueNotifier<ThemeMode>(ThemeMode.system);
      final langNotifier = ValueNotifier<String>('en');
      final tzNotifier = ValueNotifier<String>('Asia/Jakarta');

      await tester.pumpWidget(
        AnimatedBuilder(
          animation: Listenable.merge([themeNotifier, langNotifier, tzNotifier]),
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
      expect(find.text('Language'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text('Bahasa Indonesia'),
        150,
      );
      await tester.tap(find.text('Bahasa Indonesia'));
      await tester.pumpAndSettle();

      expect(langNotifier.value, 'id');
      expect(dao.settings['language_mode'], 'id');
      expect(find.text('Pengaturan'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('Bahasa'),
        -100,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Bahasa'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('Zona Waktu'),
        150,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Zona Waktu'), findsOneWidget);

      // Select System Default language
      await tester.scrollUntilVisible(
        find.text('Ikuti bahasa perangkat Android'),
        -100,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.text('Ikuti bahasa perangkat Android'));
      await tester.pumpAndSettle();
      expect(langNotifier.value, 'system');
      expect(dao.settings['language_mode'], 'system');
    });

    testWidgets('AnimeCard displays converted schedule in target timezone with localized weekday', (tester) async {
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

      // Monday 00:30 Asia/Tokyo -> Sunday 22:30 Asia/Jakarta -> Minggu • 22:30
      expect(find.text('Minggu • 22:30'), findsOneWidget);
    });

    testWidgets('AddAnimeScreen defaults Broadcast Timezone to provided user timezone', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          supportedLocales: const [Locale('en'), Locale('id')],
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: const AddAnimeScreen(
            initialSeason: 'fall',
            initialYear: 2026,
            defaultTimezoneId: 'Asia/Jakarta',
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.scrollUntilVisible(
        find.textContaining('Asia/Jakarta'),
        150,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.textContaining('Asia/Jakarta'), findsOneWidget);
    });

    testWidgets('EditAnimeScreen preserves source timezone and shows active user timezone preview', (tester) async {
      final dao = _InMemorySettingsAnimeDao();
      const anime = Anime(
        id: 5,
        title: 'Tokyo Broadcast',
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
          supportedLocales: const [Locale('en'), Locale('id')],
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: EditAnimeScreen(
            anime: anime,
            activeTimezoneId: 'Asia/Jakarta',
            animeDao: dao,
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Preserves source Asia/Tokyo field
      await tester.scrollUntilVisible(
        find.textContaining('Asia/Tokyo'),
        150,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.textContaining('Asia/Tokyo'), findsOneWidget);
      // Shows read-only preview for active user timezone
      expect(
        find.text('Your timezone (Asia/Jakarta): Sunday • 22:30'),
        findsOneWidget,
      );

      // Saving unchanged does not overwrite source day/time/timezone
      await tester.scrollUntilVisible(
        find.text('Save Changes'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.text('Save Changes'));
      await tester.pumpAndSettle();

      expect(dao.lastUpdatedAnime, isNotNull);
      expect(dao.lastUpdatedAnime!.releaseDay, 'Monday');
      expect(dao.lastUpdatedAnime!.releaseTime, '00:30');
      expect(dao.lastUpdatedAnime!.releaseTimezone, 'Asia/Tokyo');
    });
  });
}
