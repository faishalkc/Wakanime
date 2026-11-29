import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import '../models/anime.dart';
import '../services/timezone_service.dart';

class AppDatabase {
  static final AppDatabase instance = AppDatabase._init();
  static Database? _database;

  AppDatabase._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('wakanime.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 4,
      onConfigure: (db) async {
        // Enable SQLite foreign keys cascade
        await db.execute('PRAGMA foreign_keys = ON;');
      },
      onCreate: _createDB,
      onUpgrade: migrateDatabase,
    );
  }

  Future<void> _createDB(Database db, int version) async {
    // Anime table
    await db.execute('''
      CREATE TABLE anime (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        image_path TEXT,
        season TEXT NOT NULL,
        season_year INTEGER NOT NULL,
        release_day TEXT,
        release_time TEXT,
        release_timezone TEXT,
        platform_urls TEXT,
        source TEXT,
        external_id TEXT,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL
      );
    ''');

    await db.execute('''
      CREATE UNIQUE INDEX idx_anime_source_external_id
      ON anime (source, external_id)
      WHERE source IS NOT NULL AND external_id IS NOT NULL;
    ''');

    // Watchlist table (anime_id is UNIQUE, single record per anime)
    await db.execute('''
      CREATE TABLE watchlist (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        anime_id INTEGER NOT NULL UNIQUE,
        status TEXT NOT NULL,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL,
        FOREIGN KEY (anime_id) REFERENCES anime (id) ON DELETE CASCADE
      );
    ''');

    // Generic key/value settings table
    await db.execute('''
      CREATE TABLE settings (
        key TEXT PRIMARY KEY,
        value TEXT
      );
    ''');
  }

  static Future<void> migrateDatabase(
    Database db,
    int oldVersion,
    int newVersion, {
    String? fallbackTimezone,
  }) async {
    if (oldVersion < 2) {
      await db.execute('ALTER TABLE anime ADD COLUMN source TEXT;');
      await db.execute('ALTER TABLE anime ADD COLUMN external_id TEXT;');
      await db.execute('''
        CREATE UNIQUE INDEX IF NOT EXISTS idx_anime_source_external_id
        ON anime (source, external_id)
        WHERE source IS NOT NULL AND external_id IS NOT NULL;
      ''');
    }

    if (oldVersion < 3) {
      final columnsInfo = await db.rawQuery('PRAGMA table_info(anime);');
      final columnNames = columnsInfo
          .map((row) => (row['name'] as String?)?.toLowerCase())
          .whereType<String>()
          .toSet();

      if (!columnNames.contains('platform_urls')) {
        await db.execute('ALTER TABLE anime ADD COLUMN platform_urls TEXT;');
      }

      // Safely migrate legacy single `platform` values into `platform_urls` JSON array
      if (columnNames.contains('platform')) {
        final legacyRows = await db.query(
          'anime',
          columns: ['id', 'platform', 'platform_urls'],
          where:
              "platform IS NOT NULL AND TRIM(platform) != '' AND (platform_urls IS NULL OR TRIM(platform_urls) = '')",
        );

        for (final row in legacyRows) {
          final id = row['id'] as int?;
          final legacyPlatform = (row['platform'] as String?)?.trim();
          if (id == null || legacyPlatform == null || legacyPlatform.isEmpty) {
            continue;
          }
          final encoded = Anime.encodePlatformUrls([
            PlatformLink(platform: legacyPlatform),
          ]);
          if (encoded != null) {
            await db.update(
              'anime',
              {'platform_urls': encoded},
              where: 'id = ?',
              whereArgs: [id],
            );
          }
        }
      }
    }

    if (oldVersion < 4) {
      final columnsInfo = await db.rawQuery('PRAGMA table_info(anime);');
      final columnNames = columnsInfo
          .map((row) => (row['name'] as String?)?.toLowerCase())
          .whereType<String>()
          .toSet();

      if (!columnNames.contains('release_timezone')) {
        await db.execute('ALTER TABLE anime ADD COLUMN release_timezone TEXT;');
      }

      String? appTimezone = fallbackTimezone;
      if (appTimezone == null) {
        final tzSettingRows = await db.query(
          'settings',
          columns: ['value'],
          where: 'key = ?',
          whereArgs: ['timezone_mode'],
          limit: 1,
        );
        final tzSetting = tzSettingRows.isNotEmpty
            ? tzSettingRows.first['value'] as String?
            : null;
        appTimezone = TimezoneService.instance.effectiveTimezoneId(tzSetting);
      }

      // Backfill historical scheduled anime whose source timezone was not stored
      await db.update(
        'anime',
        {'release_timezone': appTimezone},
        where:
            "(release_day IS NOT NULL AND TRIM(release_day) != '' OR release_time IS NOT NULL AND TRIM(release_time) != '') AND (release_timezone IS NULL OR TRIM(release_timezone) = '')",
      );
    }
  }

  Future<void> close() async {
    final db = _database;
    if (db != null) {
      await db.close();
      _database = null;
    }
  }
}
