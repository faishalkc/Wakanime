import 'package:material_ui/material_ui.dart';
import '../../database/anime_dao.dart';
import '../../l10n/app_localizations.dart';
import '../../models/anime.dart';
import '../../models/watchlist.dart';
import '../../services/image_service.dart';
import '../../services/timezone_service.dart';
import '../../widgets/empty_state.dart';
import '../anime/anime_detail_screen.dart';

/// A watchlist anime paired with its effective display time in the active timezone.
class ScheduledAnimeEntry {
  final WatchlistItem item;
  final String? displayTime;
  final bool isConverted;

  const ScheduledAnimeEntry({
    required this.item,
    required this.displayTime,
    this.isConverted = false,
  });
}

/// Represents a single day section in the weekly schedule.
class DaySchedule {
  final String day;
  final List<WatchlistItem> items;
  final List<ScheduledAnimeEntry> entries;

  const DaySchedule({
    required this.day,
    required this.items,
    this.entries = const [],
  });

  DaySchedule.fromEntries({
    required this.day,
    required this.entries,
  }) : items = entries.map((e) => e.item).toList(growable: false);
}

/// Parses an HH:mm time string into minutes since midnight for chronological sorting.
/// Returns a sentinel large value for null, empty, or malformed values so they sort last.
int parseReleaseTimeMinutes(String? time) {
  if (time == null) return 1 << 30;
  final trimmed = time.trim();
  if (trimmed.isEmpty) return 1 << 30;

  final parts = trimmed.split(':');
  if (parts.length < 2) return 1 << 30;

  final hour = int.tryParse(parts[0].trim());
  final minutePart = parts[1].trim().split(RegExp(r'\s+')).first;
  final minute = int.tryParse(minutePart);
  if (hour == null || minute == null) return 1 << 30;
  if (hour < 0 || hour > 23 || minute < 0 || minute > 59) return 1 << 30;

  return hour * 60 + minute;
}

/// Groups watchlist anime by release day (Monday -> Sunday) and sorts each day
/// chronologically by release time, using title as a deterministic tie-breaker.
/// When [season] and [seasonYear] are provided, only items matching that season
/// and year are included. When [targetTimezoneId] is provided, each item's
/// broadcast is converted from its stored `releaseTimezone` before grouping/sorting.
List<DaySchedule> buildWeeklySchedule(
  List<WatchlistItem> watchlistItems, {
  String? season,
  int? seasonYear,
  String? targetTimezoneId,
  DateTime? referenceNow,
}) {
  final grouped = <String, List<ScheduledAnimeEntry>>{};
  final targetSeason = season?.trim().toLowerCase();
  final effectiveTargetTz = targetTimezoneId?.trim();

  for (final item in watchlistItems) {
    if (targetSeason != null &&
        item.anime.season.toLowerCase() != targetSeason) {
      continue;
    }
    if (seasonYear != null && item.anime.seasonYear != seasonYear) {
      continue;
    }

    String? rawDay = item.anime.releaseDay?.trim();
    String? displayTime = item.anime.releaseTime?.trim();
    bool isConverted = false;

    if (effectiveTargetTz != null && effectiveTargetTz.isNotEmpty) {
      final converted = TimezoneService.instance.convertBroadcast(
        releaseDay: item.anime.releaseDay,
        releaseTime: item.anime.releaseTime,
        releaseTimezone: item.anime.releaseTimezone,
        targetTimezoneId: effectiveTargetTz,
        referenceNow: referenceNow,
      );
      if (converted != null) {
        rawDay = converted.day;
        displayTime = converted.time;
        isConverted = converted.isConverted;
      }
    }

    if (rawDay == null || rawDay.isEmpty) continue;

    final matchedDay = Anime.validDays.cast<String?>().firstWhere(
          (d) => d!.toLowerCase() == rawDay!.toLowerCase(),
          orElse: () => null,
        );
    if (matchedDay == null) continue;

    grouped.putIfAbsent(matchedDay, () => []).add(
          ScheduledAnimeEntry(
            item: item,
            displayTime: displayTime,
            isConverted: isConverted,
          ),
        );
  }

  final schedule = <DaySchedule>[];
  for (final day in Anime.validDays) {
    final dayEntries = grouped[day];
    if (dayEntries == null || dayEntries.isEmpty) continue;

    dayEntries.sort((a, b) {
      final timeCmp = parseReleaseTimeMinutes(a.displayTime)
          .compareTo(parseReleaseTimeMinutes(b.displayTime));
      if (timeCmp != 0) return timeCmp;
      return a.item.anime.title
          .toLowerCase()
          .compareTo(b.item.anime.title.toLowerCase());
    });

    schedule.add(DaySchedule.fromEntries(day: day, entries: dayEntries));
  }

  return schedule;
}

class ScheduleScreen extends StatefulWidget {
  final int refreshTick;
  final String? activeTimezoneId;

  const ScheduleScreen({
    super.key,
    this.refreshTick = 0,
    this.activeTimezoneId,
  });

  @override
  State<ScheduleScreen> createState() => _ScheduleScreenState();
}

class _ScheduleScreenState extends State<ScheduleScreen> {
  final _animeDao = AnimeDao();

  bool _isLoading = true;
  bool _hasWatchlistItems = false;
  List<DaySchedule> _daySchedules = [];

  @override
  void initState() {
    super.initState();
    _loadSchedule();
  }

  @override
  void didUpdateWidget(covariant ScheduleScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.refreshTick != oldWidget.refreshTick ||
        widget.activeTimezoneId != oldWidget.activeTimezoneId) {
      _loadSchedule();
    }
  }

  Future<void> _loadSchedule() async {
    setState(() {
      _isLoading = true;
    });

    final current = Anime.currentSeasonYear();
    final watchlistItems = await _animeDao.getWatchlistItems(
      season: current.season,
      seasonYear: current.year,
    );
    final targetTz = widget.activeTimezoneId ??
        TimezoneService.instance.effectiveTimezoneId(null);
    final schedules = buildWeeklySchedule(
      watchlistItems,
      season: current.season,
      seasonYear: current.year,
      targetTimezoneId: targetTz,
    );

    if (mounted) {
      setState(() {
        _hasWatchlistItems = watchlistItems.isNotEmpty;
        _daySchedules = schedules;
        _isLoading = false;
      });
    }
  }

  Future<void> _navigateToDetail(int animeId) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => AnimeDetailScreen(
          animeId: animeId,
          activeTimezoneId: widget.activeTimezoneId,
        ),
      ),
    );
    _loadSchedule();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          l10n.navSchedule,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _daySchedules.isEmpty
              ? RefreshIndicator(
                  onRefresh: _loadSchedule,
                  child: ListView(
                    children: [
                      SizedBox(
                        height: MediaQuery.of(context).size.height * 0.55,
                        child: _hasWatchlistItems
                            ? EmptyState(
                                icon: Icons.schedule_outlined,
                                title: l10n.noScheduledAnimeTitle,
                                message: l10n.noScheduledAnimeMessage,
                              )
                            : EmptyState(
                                icon: Icons.event_busy_outlined,
                                title: l10n.noWatchlistThisSeasonTitle,
                                message: l10n.noWatchlistThisSeasonMessage,
                              ),
                      ),
                    ],
                  ),
                )
              : RefreshIndicator(
                  onRefresh: _loadSchedule,
                  child: ListView.builder(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    itemCount: _daySchedules.length,
                    itemBuilder: (context, index) {
                      final dayGroup = _daySchedules[index];
                      final entries = dayGroup.entries.isNotEmpty
                          ? dayGroup.entries
                          : dayGroup.items
                              .map(
                                (item) => ScheduledAnimeEntry(
                                  item: item,
                                  displayTime: item.anime.releaseTime,
                                ),
                              )
                              .toList(growable: false);
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Day Header
                            Padding(
                              padding: const EdgeInsets.only(bottom: 8),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    TimezoneService.localizedWeekday(
                                      l10n,
                                      dayGroup.day,
                                    ),
                                    style:
                                        theme.textTheme.titleMedium?.copyWith(
                                      fontWeight: FontWeight.bold,
                                      color: theme.colorScheme.primary,
                                    ),
                                  ),
                                  Text(
                                    '${entries.length}',
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: theme.colorScheme.onSurfaceVariant,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            // Anime rows for this day
                            ...entries.map(
                              (entry) => _ScheduleAnimeTile(
                                item: entry.item,
                                displayTime: entry.displayTime,
                                onTap: () =>
                                    _navigateToDetail(entry.item.anime.id!),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
    );
  }
}

class _ScheduleAnimeTile extends StatelessWidget {
  final WatchlistItem item;
  final String? displayTime;
  final VoidCallback onTap;

  const _ScheduleAnimeTile({
    required this.item,
    required this.displayTime,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final anime = item.anime;
    final rawTime = displayTime?.trim();
    final timeDisplay =
        (rawTime != null && rawTime.isNotEmpty) ? rawTime : '--:--';

    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 8),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: theme.colorScheme.outlineVariant.withValues(alpha: 0.5),
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Row(
            children: [
              // Release Time
              SizedBox(
                width: 56,
                child: Text(
                  timeDisplay,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: (rawTime != null && rawTime.isNotEmpty)
                        ? theme.colorScheme.onSurface
                        : theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              // Small Poster
              ImageService.instance.buildImage(
                imagePath: anime.imagePath,
                width: 44,
                height: 60,
                fit: BoxFit.cover,
                borderRadius: BorderRadius.circular(8),
              ),
              const SizedBox(width: 12),
              // Title, Platform & Status
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      anime.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      [
                        item.watchlist.label,
                        if (anime.platformSummary != null)
                          anime.platformSummary!,
                      ].join(' • '),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.chevron_right,
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
