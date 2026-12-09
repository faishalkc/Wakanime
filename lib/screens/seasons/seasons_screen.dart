import 'package:material_ui/material_ui.dart';
import '../../database/anime_dao.dart';
import '../../l10n/app_localizations.dart';
import '../../models/anime.dart';
import '../../models/watchlist.dart';
import '../../services/season_import_service.dart';
import '../../services/tenrai_provider.dart';
import '../../services/timezone_service.dart';
import '../../widgets/anime_card.dart';
import '../../widgets/anime_search_field.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/season_selector.dart';
import '../anime/add_anime_screen.dart';
import '../anime/anime_detail_screen.dart';

class SeasonsScreen extends StatefulWidget {
  final int refreshTick;
  final String? activeTimezoneId;

  const SeasonsScreen({
    super.key,
    this.refreshTick = 0,
    this.activeTimezoneId,
  });

  @override
  State<SeasonsScreen> createState() => _SeasonsScreenState();
}

class _SeasonsScreenState extends State<SeasonsScreen> {
  final _animeDao = AnimeDao();
  final _importService = SeasonImportService();
  final _searchController = TextEditingController();

  late String _currentSeason;
  late int _currentYear;

  String _searchQuery = '';
  List<Anime> _seasonalAnime = [];
  Map<int, Watchlist> _watchlistMap = {};
  bool _isLoading = true;
  bool _isImporting = false;
  ImportProgressInfo? _importProgress;

  @override
  void initState() {
    super.initState();
    final current = Anime.currentSeasonYear();
    _currentYear = current.year;
    _currentSeason = current.season;
    _loadData();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(covariant SeasonsScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.refreshTick != oldWidget.refreshTick) {
      _loadData();
    }
  }

  Future<void> _loadData() async {
    setState(() {
      _isLoading = true;
    });

    final seasonalList = await _animeDao.getAnimeBySeason(
      _currentSeason,
      _currentYear,
    );
    final watchlistItems = await _animeDao.getWatchlistItems();

    final map = <int, Watchlist>{};
    for (final item in watchlistItems) {
      if (item.anime.id != null) {
        map[item.anime.id!] = item.watchlist;
      }
    }

    if (mounted) {
      setState(() {
        _seasonalAnime = seasonalList;
        _watchlistMap = map;
        _isLoading = false;
      });
    }
  }

  void _onSeasonChanged(String newSeason, int newYear) {
    if (_isImporting) return;
    setState(() {
      _currentSeason = newSeason;
      _currentYear = newYear;
    });
    _loadData();
  }

  String _formatSeasonLabel(String season, int year) {
    final cap = season[0].toUpperCase() + season.substring(1).toLowerCase();
    return '$cap $year';
  }

  String _localizeProgress(AppLocalizations l10n, ImportProgressInfo? info) {
    if (info == null) return '';
    switch (info.stage) {
      case ImportProgressStage.fetchingPage:
        final current = info.current ?? 1;
        final total = info.total;
        if (total != null && total > 0) {
          return l10n.importFetchingPageOf(current, total);
        }
        return l10n.importFetchingPage(current);
      case ImportProgressStage.preparingImages:
        return l10n.importPreparingImages(info.current ?? 0, info.total ?? 0);
      case ImportProgressStage.savingDatabase:
        return l10n.importSavingDatabase;
    }
  }

  String _localizeImportError(AppLocalizations l10n, ImportException e) {
    switch (e.code) {
      case ImportErrorCode.noInternet:
        return l10n.importErrorNoInternet;
      case ImportErrorCode.timeout:
        return l10n.importErrorTimeout;
      case ImportErrorCode.network:
        return l10n.importErrorNetwork;
      case ImportErrorCode.ssl:
        return l10n.importErrorSsl;
      case ImportErrorCode.rateLimit:
        return l10n.importErrorRateLimit;
      case ImportErrorCode.unexpectedResponse:
        return l10n.importErrorUnexpectedResponse;
      case ImportErrorCode.malformedData:
        return l10n.importErrorMalformedData;
      case ImportErrorCode.databaseError:
        return l10n.importErrorDatabase;
      case ImportErrorCode.httpError:
        return e.httpStatusCode != null
            ? l10n.importErrorHttp(e.httpStatusCode!)
            : l10n.importErrorGeneric;
      case ImportErrorCode.generic:
        return l10n.importErrorGeneric;
    }
  }

  Future<void> _importFromApi() async {
    if (_isImporting) return;

    final l10n = AppLocalizations.of(context)!;
    final targetSeason = _currentSeason;
    final targetYear = _currentYear;
    final seasonLabel = _formatSeasonLabel(targetSeason, targetYear);

    setState(() {
      _isImporting = true;
      _importProgress = const ImportProgressInfo(
        stage: ImportProgressStage.fetchingPage,
        current: 1,
      );
    });

    try {
      final result = await _importService.importSeason(
        season: targetSeason,
        year: targetYear,
        onProgressInfo: (info) {
          if (mounted) {
            setState(() {
              _importProgress = info;
            });
          }
        },
      );

      if (!mounted) return;
      await _loadData();
      if (!mounted) return;

      final afterL10n = AppLocalizations.of(context)!;
      final String message;
      if (result.totalProcessed == 0) {
        message = afterL10n.noAnimeFoundForSeasonMessage(seasonLabel);
      } else if (result.failedImageCount > 0) {
        message = afterL10n.importedWithMissingImages(
          result.totalProcessed,
          result.insertedCount,
          result.updatedCount,
          result.failedImageCount,
        );
      } else {
        message = afterL10n.importedSuccess(
          result.totalProcessed,
          seasonLabel,
          result.insertedCount,
          result.updatedCount,
        );
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message)),
      );
    } on ImportException catch (e) {
      if (mounted) {
        final afterL10n = AppLocalizations.of(context) ?? l10n;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(_localizeImportError(afterL10n, e))),
        );
      }
    } catch (_) {
      if (mounted) {
        final afterL10n = AppLocalizations.of(context) ?? l10n;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(afterL10n.importErrorGeneric)),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isImporting = false;
          _importProgress = null;
        });
      }
    }
  }

  void _onSearchChanged(String query) {
    setState(() {
      _searchQuery = query;
    });
  }

  void _clearSearch() {
    _searchController.clear();
    setState(() {
      _searchQuery = '';
    });
  }

  Future<void> _navigateToAddAnime() async {
    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => AddAnimeScreen(
          initialSeason: _currentSeason,
          initialYear: _currentYear,
          defaultTimezoneId: widget.activeTimezoneId,
        ),
      ),
    );

    if (result == true) {
      _loadData();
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

    _loadData();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    final targetTimezoneId = widget.activeTimezoneId ??
        TimezoneService.instance.effectiveTimezoneId(null);
    final seasonLabel = _formatSeasonLabel(_currentSeason, _currentYear);
    final importStatusText = _localizeProgress(l10n, _importProgress);
    final trimmedQuery = _searchQuery.trim().toLowerCase();
    final filteredAnime = trimmedQuery.isEmpty
        ? _seasonalAnime
        : _seasonalAnime
            .where((anime) => anime.title.toLowerCase().contains(trimmedQuery))
            .toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(
          l10n.navSeasons,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: Column(
              children: [
                // Season Navigation Selector (← Season Year →)
                Opacity(
                  opacity: _isImporting ? 0.6 : 1.0,
                  child: AbsorbPointer(
                    absorbing: _isImporting,
                    child: SeasonSelector(
                      season: _currentSeason,
                      year: _currentYear,
                      onSeasonChanged: _onSeasonChanged,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                // Action Buttons: Add Anime & Import from API
                Row(
                  children: [
                    Expanded(
                      child: FilledButton.tonalIcon(
                        onPressed: _isImporting ? null : _navigateToAddAnime,
                        icon: const Icon(Icons.add, size: 18),
                        label: Text(l10n.addAnimeLabel),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _isImporting ? null : _importFromApi,
                        icon: const Icon(Icons.download, size: 18),
                        label: Text(
                          _isImporting
                              ? l10n.importingLabel
                              : l10n.importFromApiLabel,
                        ),
                      ),
                    ),
                  ],
                ),
                if (_isImporting) ...[
                  const SizedBox(height: 10),
                  Card(
                    elevation: 0,
                    color: theme.colorScheme.surfaceContainerHighest
                        .withValues(alpha: 0.5),
                    margin: EdgeInsets.zero,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.importingSeasonTitle(seasonLabel),
                            style: theme.textTheme.labelLarge?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          if (importStatusText.isNotEmpty) ...[
                            const SizedBox(height: 4),
                            Text(
                              importStatusText,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                          const SizedBox(height: 8),
                          const LinearProgressIndicator(),
                        ],
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 10),
                // Search Field
                AnimeSearchField(
                  controller: _searchController,
                  query: _searchQuery,
                  hintText: l10n.searchSeasonalHint,
                  onChanged: _onSearchChanged,
                  onClear: _clearSearch,
                ),
              ],
            ),
          ),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : RefreshIndicator(
                    onRefresh: _loadData,
                    child: ListView(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                      children: [
                        // Seasonal Anime Section Header
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              l10n.seasonalAnimeHeader,
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              l10n.titlesCount(filteredAnime.length),
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),

                        // Seasonal Anime List or Empty State
                        if (_seasonalAnime.isEmpty)
                          EmptyState(
                            icon: Icons.movie_filter_outlined,
                            title: l10n.noAnimeForSeasonTitle,
                            message: l10n.noAnimeForSeasonMessage(seasonLabel),
                            actionLabel: l10n.addAnimeLabel,
                            onAction: _navigateToAddAnime,
                          )
                        else if (filteredAnime.isEmpty)
                          EmptyState(
                            icon: Icons.search_off_outlined,
                            title: l10n.noAnimeFoundTitle,
                            message: l10n.noSeasonMatchMessage(
                              _searchQuery.trim(),
                            ),
                            actionLabel: l10n.clearSearchAction,
                            onAction: _clearSearch,
                          )
                        else
                          ...filteredAnime.map((anime) {
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 8),
                              child: AnimeCard(
                                anime: anime,
                                watchlist: anime.id != null
                                    ? _watchlistMap[anime.id!]
                                    : null,
                                targetTimezoneId: targetTimezoneId,
                                onTap: () => _navigateToDetail(anime.id!),
                              ),
                            );
                          }),

                        const SizedBox(height: 80), // spacing for FAB
                      ],
                    ),
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _isImporting ? null : _navigateToAddAnime,
        tooltip: l10n.addAnimeLabel,
        child: const Icon(Icons.add),
      ),
    );
  }
}
