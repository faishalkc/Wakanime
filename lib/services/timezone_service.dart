import 'package:flutter/services.dart';
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;
import '../l10n/app_localizations.dart';
import '../models/anime.dart';

class ConvertedBroadcast {
  final String? day; // Canonical English weekday ('Monday'..'Sunday')
  final String? time; // 'HH:mm'
  final bool isConverted;

  const ConvertedBroadcast({
    this.day,
    this.time,
    required this.isConverted,
  });
}

class TimezoneService {
  static const String canonicalTimezoneId = 'Asia/Tokyo';
  static final TimezoneService instance = TimezoneService._init();
  static const MethodChannel _channel =
      MethodChannel('com.faishalkc.wakanime/timezone');

  bool _initialized = false;
  String _deviceTimezoneId = 'UTC';
  List<String>? _sortedTimezones;

  TimezoneService._init();

  void ensureInitialized() {
    if (_initialized) return;
    tz_data.initializeTimeZones();
    _initialized = true;
  }

  Future<void> init({
    Future<String?> Function()? deviceTimezoneReader,
  }) async {
    ensureInitialized();

    String? rawId;
    try {
      if (deviceTimezoneReader != null) {
        rawId = await deviceTimezoneReader();
      } else {
        rawId = await _channel.invokeMethod<String>('getLocalTimezone');
      }
    } catch (_) {
      rawId = null;
    }

    final normalized = normalizeIanaOrNull(rawId);
    if (normalized != null) {
      _deviceTimezoneId = normalized;
    } else {
      // Safe fallback matching device offset when platform channel isn't present (e.g. tests)
      _deviceTimezoneId = _findFallbackByOffset(DateTime.now().timeZoneOffset);
    }
  }

  String _findFallbackByOffset(Duration offset) {
    ensureInitialized();
    final now = DateTime.now().millisecondsSinceEpoch;
    for (final candidate in const [
      'UTC',
      'Asia/Jakarta',
      'Asia/Makassar',
      'Asia/Jayapura',
      'Asia/Tokyo',
      'America/New_York',
      'Europe/London',
    ]) {
      final loc = tryGetLocation(candidate);
      if (loc != null && loc.timeZone(now).offset == offset) {
        return loc.name;
      }
    }
    return 'UTC';
  }

  String get deviceTimezoneId {
    ensureInitialized();
    return _deviceTimezoneId;
  }

  tz.Location? tryGetLocation(String? ianaId) {
    ensureInitialized();
    if (ianaId == null) return null;
    final trimmed = ianaId.trim();
    if (trimmed.isEmpty) return null;
    try {
      return tz.getLocation(trimmed);
    } catch (_) {
      return null;
    }
  }

  String? normalizeIanaOrNull(String? ianaId) {
    return tryGetLocation(ianaId)?.name;
  }

  /// Resolves the active IANA timezone ID from the `timezone_mode` setting.
  String effectiveTimezoneId(String? settingValue) {
    ensureInitialized();
    if (settingValue == null ||
        settingValue.trim().isEmpty ||
        settingValue == 'system') {
      return _deviceTimezoneId;
    }
    return normalizeIanaOrNull(settingValue) ?? _deviceTimezoneId;
  }

  List<String> get availableTimezones {
    ensureInitialized();
    return _sortedTimezones ??=
        tz.timeZoneDatabase.locations.keys.toList()..sort();
  }

  /// Formats the current UTC offset of an IANA zone (e.g. "UTC+07:00").
  String formatUtcOffset(String ianaId, {DateTime? referenceNow}) {
    final loc = tryGetLocation(ianaId);
    if (loc == null) return '';

    final instant = referenceNow != null
        ? tz.TZDateTime.from(referenceNow.toUtc(), loc)
        : tz.TZDateTime.now(loc);
    final totalMinutes = instant.timeZoneOffset.inMinutes;
    final sign = totalMinutes >= 0 ? '+' : '-';
    final absMinutes = totalMinutes.abs();
    final hours = (absMinutes ~/ 60).toString().padLeft(2, '0');
    final mins = (absMinutes % 60).toString().padLeft(2, '0');
    return 'UTC$sign$hours:$mins';
  }

  /// Parses an HH:mm clock time into (hour, minute) or null if invalid/absent.
  static ({int hour, int minute})? parseHourMinute(String? time) {
    if (time == null) return null;
    final trimmed = time.trim();
    if (trimmed.isEmpty) return null;

    final parts = trimmed.split(':');
    if (parts.length < 2) return null;

    final hour = int.tryParse(parts[0].trim());
    final minutePart = parts[1].trim().split(RegExp(r'\s+')).first;
    final minute = int.tryParse(minutePart);
    if (hour == null || minute == null) return null;
    if (hour < 0 || hour > 23 || minute < 0 || minute > 59) return null;

    return (hour: hour, minute: minute);
  }

  /// Normalizes any valid weekday string to canonical English ('Monday'..'Sunday').
  static String? canonicalWeekday(String? rawDay) {
    if (rawDay == null) return null;
    final cleaned = rawDay.trim().toLowerCase();
    if (cleaned.isEmpty) return null;
    for (final day in Anime.validDays) {
      if (day.toLowerCase() == cleaned) return day;
    }
    return null;
  }

  /// Converts a weekly source broadcast into [targetTimezoneId] using real
  /// IANA timezone rules (including DST and midnight/weekday rollovers).
  ConvertedBroadcast? convertBroadcast({
    required String? releaseDay,
    required String? releaseTime,
    required String? releaseTimezone,
    required String targetTimezoneId,
    DateTime? referenceNow,
  }) {
    ensureInitialized();

    final day = canonicalWeekday(releaseDay);
    final parsedTime = parseHourMinute(releaseTime);
    final rawTime = releaseTime?.trim();
    final safeTimeDisplay =
        (rawTime != null && rawTime.isNotEmpty) ? rawTime : null;

    if (day == null && safeTimeDisplay == null) {
      return null;
    }

    if (day == null) {
      if (parsedTime == null) {
        return ConvertedBroadcast(
          day: null,
          time: safeTimeDisplay,
          isConverted: false,
        );
      }

      final sourceLoc = tryGetLocation(releaseTimezone);
      final targetLoc = tryGetLocation(targetTimezoneId);
      final formattedSourceTime =
          '${parsedTime.hour.toString().padLeft(2, '0')}:${parsedTime.minute.toString().padLeft(2, '0')}';

      if (sourceLoc == null || targetLoc == null) {
        return ConvertedBroadcast(
          day: null,
          time: formattedSourceTime,
          isConverted: false,
        );
      }

      final nowInSource = referenceNow != null
          ? tz.TZDateTime.from(referenceNow.toUtc(), sourceLoc)
          : tz.TZDateTime.now(sourceLoc);
      final sourceDateTime = tz.TZDateTime(
        sourceLoc,
        nowInSource.year,
        nowInSource.month,
        nowInSource.day,
        parsedTime.hour,
        parsedTime.minute,
      );
      final targetDateTime = tz.TZDateTime.from(sourceDateTime, targetLoc);
      final convertedTime =
          '${targetDateTime.hour.toString().padLeft(2, '0')}:${targetDateTime.minute.toString().padLeft(2, '0')}';
      return ConvertedBroadcast(
        day: null,
        time: convertedTime,
        isConverted: sourceLoc.name != targetLoc.name,
      );
    }

    if (parsedTime == null) {
      return ConvertedBroadcast(
        day: day,
        time: null,
        isConverted: false,
      );
    }

    final formattedSourceTime =
        '${parsedTime.hour.toString().padLeft(2, '0')}:${parsedTime.minute.toString().padLeft(2, '0')}';

    final sourceLoc = tryGetLocation(releaseTimezone);
    final targetLoc = tryGetLocation(targetTimezoneId);

    if (sourceLoc == null || targetLoc == null) {
      return ConvertedBroadcast(
        day: day,
        time: formattedSourceTime,
        isConverted: false,
      );
    }

    final sourceWeekday = Anime.validDays.indexOf(day) + 1; // 1 = Mon .. 7 = Sun
    final nowInSource = referenceNow != null
        ? tz.TZDateTime.from(referenceNow.toUtc(), sourceLoc)
        : tz.TZDateTime.now(sourceLoc);
    final daysDiff = sourceWeekday - nowInSource.weekday;

    final sourceDateTime = tz.TZDateTime(
      sourceLoc,
      nowInSource.year,
      nowInSource.month,
      nowInSource.day + daysDiff,
      parsedTime.hour,
      parsedTime.minute,
    );

    final targetDateTime = tz.TZDateTime.from(sourceDateTime, targetLoc);
    final convertedDay = Anime.validDays[targetDateTime.weekday - 1];
    final convertedTime =
        '${targetDateTime.hour.toString().padLeft(2, '0')}:${targetDateTime.minute.toString().padLeft(2, '0')}';

    return ConvertedBroadcast(
      day: convertedDay,
      time: convertedTime,
      isConverted: sourceLoc.name != targetLoc.name,
    );
  }

  /// Normalizes a release schedule from [sourceTimezoneId] to Wakanime's
  /// canonical [canonicalTimezoneId] (`Asia/Tokyo`).
  ///
  /// When both [releaseDay] and [releaseTime] are absent, returns all-null fields
  /// so `release_timezone` never exists without an actual schedule.
  ({String? releaseDay, String? releaseTime, String? releaseTimezone})
      normalizeToCanonical({
    required String? releaseDay,
    required String? releaseTime,
    required String? sourceTimezoneId,
    DateTime? referenceNow,
  }) {
    ensureInitialized();

    final day = canonicalWeekday(releaseDay);
    final parsedTime = parseHourMinute(releaseTime);
    final rawTime = releaseTime?.trim();
    final safeTime = parsedTime != null
        ? '${parsedTime.hour.toString().padLeft(2, '0')}:${parsedTime.minute.toString().padLeft(2, '0')}'
        : (rawTime != null && rawTime.isNotEmpty ? rawTime : null);

    if (day == null && safeTime == null) {
      return (releaseDay: null, releaseTime: null, releaseTimezone: null);
    }

    final validSourceTz = normalizeIanaOrNull(sourceTimezoneId);
    if (validSourceTz == null) {
      return (releaseDay: day, releaseTime: safeTime, releaseTimezone: null);
    }

    final converted = convertBroadcast(
      releaseDay: day,
      releaseTime: safeTime,
      releaseTimezone: validSourceTz,
      targetTimezoneId: canonicalTimezoneId,
      referenceNow: referenceNow,
    );

    return (
      releaseDay: converted?.day ?? day,
      releaseTime: converted?.time ?? safeTime,
      releaseTimezone: canonicalTimezoneId,
    );
  }

  /// Formats a localized display string for a weekday while keeping canonical DB values untouched.
  static String localizedWeekday(AppLocalizations l10n, String canonicalDay) {
    switch (canonicalDay.toLowerCase()) {
      case 'monday':
        return l10n.weekdayMonday;
      case 'tuesday':
        return l10n.weekdayTuesday;
      case 'wednesday':
        return l10n.weekdayWednesday;
      case 'thursday':
        return l10n.weekdayThursday;
      case 'friday':
        return l10n.weekdayFriday;
      case 'saturday':
        return l10n.weekdaySaturday;
      case 'sunday':
        return l10n.weekdaySunday;
      default:
        return canonicalDay;
    }
  }
}
