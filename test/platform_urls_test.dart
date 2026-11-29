import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wakanime/database/anime_dao.dart';
import 'package:wakanime/l10n/app_localizations.dart';
import 'package:wakanime/models/anime.dart';
import 'package:wakanime/models/watchlist.dart';
import 'package:wakanime/screens/anime/anime_detail_screen.dart';
import 'package:wakanime/widgets/platform_urls_editor.dart';

class _FakeAnimeDao extends AnimeDao {
  final Anime? anime;

  _FakeAnimeDao({this.anime});

  @override
  Future<Anime?> getAnimeById(int id) async => anime;

  @override
  Future<Watchlist?> getWatchlistByAnimeId(int animeId) async => null;
}

void main() {
  group('PlatformUrlsEditor Widget Tests', () {
    testWidgets(
        'Supports multiple paired entries, isolating URL edits, removal, and duplicate rejection',
        (tester) async {
      final formKey = GlobalKey<FormState>();
      final entries = <PlatformEntryControllers>[
        PlatformEntryControllers(
          platform: 'Crunchyroll',
          url: 'https://crunchyroll.example/show',
        ),
        PlatformEntryControllers(
          platform: 'Netflix Indonesia',
          url: 'https://netflix.example/show',
        ),
      ];

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: StatefulBuilder(
              builder: (context, setState) {
                return Form(
                  key: formKey,
                  child: SingleChildScrollView(
                    child: PlatformUrlsEditor(
                      entries: entries,
                      onAddEntry: () => setState(
                        () => entries.add(PlatformEntryControllers()),
                      ),
                      onRemoveEntry: (index) => setState(() {
                        final removed = entries.removeAt(index);
                        removed.dispose();
                      }),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      );

      // Updating URL on the second entry must not affect the first entry
      final urlFields = find.widgetWithText(TextFormField, 'https://netflix.example/show');
      await tester.enterText(urlFields, 'https://netflix.example/updated');
      await tester.pump();

      final linksAfterEdit = PlatformUrlsEditor.toPlatformLinks(entries);
      expect(linksAfterEdit.length, 2);
      expect(linksAfterEdit[0].platform, 'Crunchyroll');
      expect(linksAfterEdit[0].url, 'https://crunchyroll.example/show');
      expect(linksAfterEdit[1].platform, 'Netflix Indonesia');
      expect(linksAfterEdit[1].url, 'https://netflix.example/updated');

      // Add a duplicate platform and verify form validation rejects it
      await tester.tap(find.text('Add Platform'));
      await tester.pump();
      expect(entries.length, 3);

      final nameFields = find.byWidgetPredicate(
        (w) =>
            w is TextFormField &&
            w.controller == entries[2].platformController,
      );
      await tester.enterText(nameFields, 'crunchyroll');
      await tester.pump();

      expect(formKey.currentState!.validate(), isFalse);
      await tester.pump();
      expect(find.text('Duplicate platform name'), findsNWidgets(2));

      // Remove the first entry and verify remaining entries stay intact
      await tester.tap(find.byTooltip('Remove Platform').first);
      await tester.pump();

      expect(entries.length, 2);
      expect(entries[0].platformController.text, 'Netflix Indonesia');
      expect(entries[0].urlController.text, 'https://netflix.example/updated');
      expect(formKey.currentState!.validate(), isTrue);

      for (final e in entries) {
        e.dispose();
      }
    });
  });

  group('AnimeDetailScreen Platform Display Tests', () {
    testWidgets(
        'Displays read-only platforms, hides URL action when missing, and opens exact URL',
        (tester) async {
      final openedUrls = <String>[];
      const anime = Anime(
        id: 7,
        title: 'Bocchi the Rock!',
        season: 'fall',
        seasonYear: 2022,
        releaseDay: 'Saturday',
        releaseTime: '24:00',
        platformUrls: [
          PlatformLink(
            platform: 'Crunchyroll',
            url: 'https://crunchyroll.example/bocchi',
          ),
          PlatformLink(
            platform: 'Local TV (No URL)',
            url: '',
          ),
          PlatformLink(
            platform: 'Netflix Indonesia',
            url: 'https://netflix.example/bocchi',
          ),
        ],
        source: 'tenrai',
        externalId: '47917',
        createdAt: '2026-01-01',
        updatedAt: '2026-01-01',
      );

      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: AnimeDetailScreen(
            animeId: 7,
            animeDao: _FakeAnimeDao(anime: anime),
            activeTimezoneId: 'UTC',
            onOpenUrl: (url) async {
              openedUrls.add(url);
              return true;
            },
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Strictly read-only: no text fields or checkboxes
      expect(find.byType(TextField), findsNothing);
      expect(find.byType(Checkbox), findsNothing);

      expect(find.text('Bocchi the Rock!'), findsOneWidget);
      expect(find.text('Fall 2022'), findsOneWidget);
      expect(find.text('TV Series'), findsOneWidget);
      expect(find.text('Saturday · 24:00'), findsOneWidget);
      expect(find.text('Crunchyroll'), findsOneWidget);
      expect(find.text('Local TV (No URL)'), findsOneWidget);
      expect(find.text('Netflix Indonesia'), findsOneWidget);

      // Only 2 platforms have URLs -> exactly 2 open_in_new icons (none for missing URL)
      expect(find.byIcon(Icons.open_in_new), findsNWidgets(2));
      expect(find.byTooltip('Open Local TV (No URL)'), findsNothing);

      // Tapping Netflix Indonesia opens Netflix URL specifically
      await tester.tap(find.byTooltip('Open Netflix Indonesia'));
      await tester.pump();
      expect(openedUrls, ['https://netflix.example/bocchi']);
    });

    testWidgets('Handles anime without any platform data cleanly',
        (tester) async {
      const anime = Anime(
        id: 8,
        title: 'No Platform Anime',
        season: 'winter',
        seasonYear: 2027,
        createdAt: '2027-01-01',
        updatedAt: '2027-01-01',
      );

      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: AnimeDetailScreen(
            animeId: 8,
            animeDao: _FakeAnimeDao(anime: anime),
            activeTimezoneId: 'UTC',
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('No Platform Anime'), findsOneWidget);
      expect(find.text('No platforms added'), findsOneWidget);
      expect(find.text('Not specified'), findsOneWidget);
      expect(find.byIcon(Icons.open_in_new), findsNothing);
    });

    testWidgets(
        'Converts broadcast schedule to active timezone and localizes Indonesian weekday while keeping domain labels',
        (tester) async {
      const anime = Anime(
        id: 9,
        title: 'Midnight Show',
        season: 'fall',
        seasonYear: 2022,
        releaseDay: 'Monday',
        releaseTime: '00:30',
        releaseTimezone: 'Asia/Tokyo',
        source: 'tenrai',
        externalId: '99999',
        createdAt: '2026-01-01',
        updatedAt: '2026-01-01',
      );

      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('id'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: AnimeDetailScreen(
            animeId: 9,
            animeDao: _FakeAnimeDao(anime: anime),
            activeTimezoneId: 'Asia/Jakarta',
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Monday 00:30 JST (UTC+9) -> Sunday 22:30 WIB (UTC+7) -> Minggu · 22:30
      expect(find.text('Midnight Show'), findsOneWidget);
      expect(find.text('Fall 2022'), findsOneWidget);
      expect(find.text('TV Series'), findsOneWidget);
      expect(find.text('Minggu · 22:30'), findsOneWidget);
      expect(find.textContaining('Asia/Tokyo'), findsNothing);
      expect(find.textContaining('Asia/Jakarta'), findsNothing);
    });
  });
}
