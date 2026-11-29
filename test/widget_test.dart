import 'package:flutter_test/flutter_test.dart';
import 'package:wakanime/models/anime.dart';
import 'package:wakanime/models/watchlist.dart';

void main() {
  group('Anime Model Tests', () {
    test('Anime model serialization and deserialization with platformUrls', () {
      final now = DateTime.now().toIso8601String();
      final anime = Anime(
        id: 1,
        title: 'Sousou no Frieren',
        imagePath: '/path/to/anime_1.jpg',
        season: 'fall',
        seasonYear: 2023,
        releaseDay: 'Friday',
        releaseTime: '23:00',
        platformUrls: const [
          PlatformLink(
            platform: 'Crunchyroll',
            url: 'https://www.crunchyroll.com/frieren',
          ),
          PlatformLink(
            platform: 'Netflix Indonesia',
            url: 'https://www.netflix.com/title/81726714',
          ),
        ],
        source: 'tenrai',
        externalId: '52991',
        createdAt: now,
        updatedAt: now,
      );

      final map = anime.toMap();
      expect(map['id'], 1);
      expect(map['title'], 'Sousou no Frieren');
      expect(map['image_path'], '/path/to/anime_1.jpg');
      expect(map['season'], 'fall');
      expect(map['season_year'], 2023);
      expect(map['release_day'], 'Friday');
      expect(map['release_time'], '23:00');
      expect(map['platform_urls'], isA<String>());
      expect(map['source'], 'tenrai');
      expect(map['external_id'], '52991');

      final fromMap = Anime.fromMap(map);
      expect(fromMap.id, anime.id);
      expect(fromMap.title, anime.title);
      expect(fromMap.imagePath, anime.imagePath);
      expect(fromMap.season, anime.season);
      expect(fromMap.seasonYear, anime.seasonYear);
      expect(fromMap.platformUrls.length, 2);
      expect(fromMap.platformUrls[0].platform, 'Crunchyroll');
      expect(fromMap.platformUrls[0].url, 'https://www.crunchyroll.com/frieren');
      expect(fromMap.platformUrls[1].platform, 'Netflix Indonesia');
      expect(fromMap.platformUrls[1].url, 'https://www.netflix.com/title/81726714');
      expect(fromMap.platformSummary, 'Crunchyroll, Netflix Indonesia');
      expect(fromMap.source, 'tenrai');
      expect(fromMap.externalId, '52991');
      expect(fromMap.seasonDisplay, 'Fall 2023');
    });

    test('Anime handles empty, malformed, and legacy platform values safely', () {
      expect(Anime.encodePlatformUrls(const []), isNull);
      expect(Anime.decodePlatformUrls(null), isEmpty);
      expect(Anime.decodePlatformUrls(''), isEmpty);
      expect(Anime.decodePlatformUrls('{not valid json'), isEmpty);
      expect(Anime.decodePlatformUrls('{"platform":"NotAList"}'), isEmpty);

      // Legacy fallback when platform_urls is absent
      final legacy = Anime.fromMap({
        'id': 2,
        'title': 'Legacy Anime',
        'season': 'spring',
        'season_year': 2025,
        'platform': 'Bstation',
        'created_at': '2025-04-01',
        'updated_at': '2025-04-01',
      });
      expect(legacy.platformUrls.length, 1);
      expect(legacy.platformUrls.first.platform, 'Bstation');
      expect(legacy.platformUrls.first.url, '');
      expect(legacy.platformUrls.first.hasUrl, isFalse);

      // Case-insensitive deduplication
      final deduped = Anime.normalizePlatformUrls(const [
        PlatformLink(platform: 'Crunchyroll', url: 'https://a.test'),
        PlatformLink(platform: 'crunchyroll', url: 'https://b.test'),
        PlatformLink(platform: 'Netflix', url: 'https://c.test'),
      ]);
      expect(deduped.length, 2);
      expect(deduped[0].url, 'https://a.test');
      expect(deduped[1].platform, 'Netflix');
    });

    test('Anime copyWith works correctly', () {
      const anime = Anime(
        id: 1,
        title: 'Original Title',
        imagePath: '/path/1.jpg',
        season: 'winter',
        seasonYear: 2024,
        createdAt: '2024-01-01',
        updatedAt: '2024-01-01',
      );

      final updated = anime.copyWith(
        title: 'Updated Title',
        clearImagePath: true,
      );

      expect(updated.id, 1);
      expect(updated.title, 'Updated Title');
      expect(updated.imagePath, isNull);
      expect(updated.season, 'winter');
    });
  });

  group('Watchlist Model Tests', () {
    test('Watchlist model serialization and deserialization', () {
      const watchlist = Watchlist(
        id: 1,
        animeId: 10,
        status: 'watching',
        createdAt: '2024-01-01',
        updatedAt: '2024-01-02',
      );

      final map = watchlist.toMap();
      expect(map['id'], 1);
      expect(map['anime_id'], 10);
      expect(map['status'], 'watching');

      final fromMap = Watchlist.fromMap(map);
      expect(fromMap.id, 1);
      expect(fromMap.animeId, 10);
      expect(fromMap.status, 'watching');
      expect(fromMap.label, 'Watching');
    });

    test('Watchlist status labels are formatted properly', () {
      expect(Watchlist.statusLabel('planned'), 'Planned');
      expect(Watchlist.statusLabel('watching'), 'Watching');
      expect(Watchlist.statusLabel('completed'), 'Completed');
      expect(Watchlist.statusLabel('dropped'), 'Dropped');
    });
  });
}
