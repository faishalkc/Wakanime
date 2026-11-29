import 'dart:convert';

class PlatformLink {
  final String platform;
  final String url;

  const PlatformLink({
    required this.platform,
    this.url = '',
  });

  bool get hasUrl => url.trim().isNotEmpty;

  Map<String, dynamic> toJson() {
    return {
      'platform': platform,
      'url': url,
    };
  }

  static PlatformLink? fromJson(dynamic raw) {
    if (raw is! Map) return null;
    final rawPlatform = raw['platform'];
    if (rawPlatform is! String || rawPlatform.trim().isEmpty) return null;
    final rawUrl = raw['url'];
    final url = rawUrl is String ? rawUrl.trim() : '';
    return PlatformLink(
      platform: rawPlatform.trim(),
      url: url,
    );
  }

  PlatformLink copyWith({
    String? platform,
    String? url,
  }) {
    return PlatformLink(
      platform: platform ?? this.platform,
      url: url ?? this.url,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is PlatformLink &&
        other.platform == platform &&
        other.url == url;
  }

  @override
  int get hashCode => Object.hash(platform, url);
}

class Anime {
  final int? id;
  final String title;
  final String? imagePath;
  final String season; // 'winter', 'spring', 'summer', 'fall'
  final int seasonYear;
  final String? releaseDay;
  final String? releaseTime;
  final String? releaseTimezone;
  final List<PlatformLink> platformUrls;
  final String? source;
  final String? externalId;
  final String createdAt;
  final String updatedAt;

  const Anime({
    this.id,
    required this.title,
    this.imagePath,
    required this.season,
    required this.seasonYear,
    this.releaseDay,
    this.releaseTime,
    this.releaseTimezone,
    this.platformUrls = const [],
    this.source,
    this.externalId,
    required this.createdAt,
    required this.updatedAt,
  });

  static const List<String> validSeasons = [
    'winter',
    'spring',
    'summer',
    'fall',
  ];

  static const List<String> validDays = [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];

  static String seasonFromMonth(int month) {
    if (month >= 1 && month <= 3) return 'winter';
    if (month >= 4 && month <= 6) return 'spring';
    if (month >= 7 && month <= 9) return 'summer';
    return 'fall';
  }

  static ({String season, int year}) currentSeasonYear([DateTime? date]) {
    final target = date ?? DateTime.now();
    return (season: seasonFromMonth(target.month), year: target.year);
  }

  String get seasonNameCapitalized {
    if (season.isEmpty) return '';
    return season[0].toUpperCase() + season.substring(1).toLowerCase();
  }

  String get seasonDisplay => '$seasonNameCapitalized $seasonYear';

  /// Comma-separated platform names for compact card/list display, or null if empty.
  String? get platformSummary {
    if (platformUrls.isEmpty) return null;
    return platformUrls.map((e) => e.platform).join(', ');
  }

  /// Deduplicates platform entries case-insensitively by platform name and drops blanks.
  static List<PlatformLink> normalizePlatformUrls(List<PlatformLink> entries) {
    final seen = <String>{};
    final result = <PlatformLink>[];
    for (final entry in entries) {
      final name = entry.platform.trim();
      if (name.isEmpty) continue;
      final key = name.toLowerCase();
      if (seen.add(key)) {
        result.add(PlatformLink(platform: name, url: entry.url.trim()));
      }
    }
    return result;
  }

  /// Safely decodes stored JSON in `platform_urls` (falling back to legacy `platform` if needed).
  /// Never throws on malformed JSON.
  static List<PlatformLink> decodePlatformUrls(
    dynamic rawJson, {
    String? legacyPlatform,
  }) {
    if (rawJson is String && rawJson.trim().isNotEmpty) {
      try {
        final decoded = jsonDecode(rawJson);
        if (decoded is List) {
          final parsed = <PlatformLink>[];
          for (final item in decoded) {
            final link = PlatformLink.fromJson(item);
            if (link != null) {
              parsed.add(link);
            }
          }
          return normalizePlatformUrls(parsed);
        }
      } catch (_) {
        // Safely ignore malformed JSON rather than crashing screens
        return const [];
      }
    }

    if (legacyPlatform != null && legacyPlatform.trim().isNotEmpty) {
      return [PlatformLink(platform: legacyPlatform.trim())];
    }

    return const [];
  }

  /// Encodes platform entries to a JSON string, or returns null when empty.
  static String? encodePlatformUrls(List<PlatformLink> entries) {
    final normalized = normalizePlatformUrls(entries);
    if (normalized.isEmpty) return null;
    return jsonEncode(normalized.map((e) => e.toJson()).toList());
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'title': title,
      'image_path': imagePath,
      'season': season.toLowerCase(),
      'season_year': seasonYear,
      'release_day': releaseDay,
      'release_time': releaseTime,
      'release_timezone': releaseTimezone,
      'platform_urls': encodePlatformUrls(platformUrls),
      'source': source,
      'external_id': externalId,
      'created_at': createdAt,
      'updated_at': updatedAt,
    };
  }

  factory Anime.fromMap(Map<String, dynamic> map) {
    return Anime(
      id: map['id'] as int?,
      title: map['title'] as String? ?? '',
      imagePath: map['image_path'] as String?,
      season: (map['season'] as String? ?? 'winter').toLowerCase(),
      seasonYear: (map['season_year'] as num?)?.toInt() ?? DateTime.now().year,
      releaseDay: map['release_day'] as String?,
      releaseTime: map['release_time'] as String?,
      releaseTimezone: map['release_timezone'] as String?,
      platformUrls: decodePlatformUrls(
        map['platform_urls'],
        legacyPlatform: map['platform'] as String?,
      ),
      source: map['source'] as String?,
      externalId: map['external_id']?.toString(),
      createdAt: map['created_at'] as String? ?? DateTime.now().toIso8601String(),
      updatedAt: map['updated_at'] as String? ?? DateTime.now().toIso8601String(),
    );
  }

  Anime copyWith({
    int? id,
    String? title,
    String? imagePath,
    bool clearImagePath = false,
    String? season,
    int? seasonYear,
    String? releaseDay,
    bool clearReleaseDay = false,
    String? releaseTime,
    bool clearReleaseTime = false,
    String? releaseTimezone,
    bool clearReleaseTimezone = false,
    List<PlatformLink>? platformUrls,
    String? source,
    String? externalId,
    String? createdAt,
    String? updatedAt,
  }) {
    return Anime(
      id: id ?? this.id,
      title: title ?? this.title,
      imagePath: clearImagePath ? null : (imagePath ?? this.imagePath),
      season: season ?? this.season,
      seasonYear: seasonYear ?? this.seasonYear,
      releaseDay: clearReleaseDay ? null : (releaseDay ?? this.releaseDay),
      releaseTime: clearReleaseTime ? null : (releaseTime ?? this.releaseTime),
      releaseTimezone: clearReleaseTimezone
          ? null
          : (releaseTimezone ?? this.releaseTimezone),
      platformUrls: platformUrls ?? this.platformUrls,
      source: source ?? this.source,
      externalId: externalId ?? this.externalId,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
