import 'package:material_ui/material_ui.dart';
import '../../database/anime_dao.dart';
import '../../l10n/app_localizations.dart';
import '../../models/watchlist.dart';
import '../../services/timezone_service.dart';
import '../../widgets/anime_card.dart';
import '../../widgets/anime_search_field.dart';
import '../../widgets/empty_state.dart';
import '../anime/anime_detail_screen.dart';

class HomeScreen extends StatefulWidget {
  final VoidCallback? onNavigateToSeasons;
  final int refreshTick;
  final String? activeTimezoneId;

  const HomeScreen({
    super.key,
    this.onNavigateToSeasons,
    this.refreshTick = 0,
    this.activeTimezoneId,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _animeDao = AnimeDao();
  final _searchController = TextEditingController();

  // Selected filter: 'all', 'planned', 'watching', 'completed', 'dropped'
  String _selectedFilter = 'all';
  String _searchQuery = '';
  List<WatchlistItem> _items = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadWatchlist();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(covariant HomeScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.refreshTick != oldWidget.refreshTick) {
      _loadWatchlist();
    }
  }

  Future<void> _loadWatchlist() async {
    setState(() {
      _isLoading = true;
    });

    final items = await _animeDao.getWatchlistItems(
      status: _selectedFilter == 'all' ? null : _selectedFilter,
    );

    if (mounted) {
      setState(() {
        _items = items;
        _isLoading = false;
      });
    }
  }

  void _onFilterSelected(String filter) {
    if (_selectedFilter == filter) return;
    setState(() {
      _selectedFilter = filter;
    });
    _loadWatchlist();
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
    _loadWatchlist();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final targetTimezoneId = widget.activeTimezoneId ??
        TimezoneService.instance.effectiveTimezoneId(null);

    final filterOptions = [
      {'key': 'all', 'label': l10n.filterAll},
      {'key': Watchlist.statusPlanned, 'label': 'Planned'},
      {'key': Watchlist.statusWatching, 'label': 'Watching'},
      {'key': Watchlist.statusCompleted, 'label': 'Completed'},
      {'key': Watchlist.statusDropped, 'label': 'Dropped'},
    ];

    final trimmedQuery = _searchQuery.trim().toLowerCase();
    final filteredItems = trimmedQuery.isEmpty
        ? _items
        : _items
            .where(
              (item) => item.anime.title.toLowerCase().contains(trimmedQuery),
            )
            .toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(
          l10n.appTitle,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: Column(
        children: [
          // Search Field
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
            child: AnimeSearchField(
              controller: _searchController,
              query: _searchQuery,
              hintText: l10n.searchWatchlistHint,
              onChanged: _onSearchChanged,
              onClear: _clearSearch,
            ),
          ),

          // Filter Chips Horizontal Bar
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: filterOptions.map((opt) {
                final isSelected = _selectedFilter == opt['key'];
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilterChip(
                    label: Text(opt['label']!),
                    selected: isSelected,
                    onSelected: (_) => _onFilterSelected(opt['key']!),
                  ),
                );
              }).toList(),
            ),
          ),
          const Divider(height: 1),

          // Content
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : filteredItems.isEmpty
                    ? RefreshIndicator(
                        onRefresh: _loadWatchlist,
                        child: ListView(
                          children: [
                            SizedBox(
                              height: MediaQuery.of(context).size.height * 0.45,
                              child: _items.isEmpty
                                  ? (_selectedFilter == 'all'
                                      ? EmptyState(
                                          icon:
                                              Icons.playlist_add_check_outlined,
                                          title: l10n.noAnimeInWatchlistTitle,
                                          message:
                                              l10n.noAnimeInWatchlistMessage,
                                          actionLabel:
                                              widget.onNavigateToSeasons != null
                                                  ? l10n.browseSeasonsAction
                                                  : null,
                                          onAction: widget.onNavigateToSeasons,
                                        )
                                      : EmptyState(
                                          icon: Icons.filter_list_off_outlined,
                                          title: l10n.noAnimeFoundTitle,
                                          message: l10n.noAnimeWithStatusMessage(
                                            Watchlist.statusLabel(_selectedFilter),
                                          ),
                                        ))
                                  : EmptyState(
                                      icon: Icons.search_off_outlined,
                                      title: l10n.noAnimeFoundTitle,
                                      message: l10n.noWatchlistMatchMessage(
                                        _searchQuery.trim(),
                                      ),
                                      actionLabel: l10n.clearSearchAction,
                                      onAction: _clearSearch,
                                    ),
                            ),
                          ],
                        ),
                      )
                    : RefreshIndicator(
                        onRefresh: _loadWatchlist,
                        child: ListView.builder(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 12,
                          ),
                          itemCount: filteredItems.length,
                          itemBuilder: (context, index) {
                            final item = filteredItems[index];
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 8),
                              child: AnimeCard(
                                anime: item.anime,
                                watchlist: item.watchlist,
                                targetTimezoneId: targetTimezoneId,
                                onTap: () => _navigateToDetail(item.anime.id!),
                              ),
                            );
                          },
                        ),
                      ),
          ),
        ],
      ),
    );
  }
}
