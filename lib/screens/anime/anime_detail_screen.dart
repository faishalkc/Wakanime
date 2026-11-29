import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../database/anime_dao.dart';
import '../../models/anime.dart';
import '../../models/watchlist.dart';
import '../../services/image_service.dart';
import 'edit_anime_screen.dart';

typedef OpenUrlFn = Future<bool> Function(String url);

class AnimeDetailScreen extends StatefulWidget {
  final int animeId;
  final OpenUrlFn? onOpenUrl;
  final AnimeDao? animeDao;

  const AnimeDetailScreen({
    super.key,
    required this.animeId,
    this.onOpenUrl,
    this.animeDao,
  });

  @override
  State<AnimeDetailScreen> createState() => _AnimeDetailScreenState();
}

class _AnimeDetailScreenState extends State<AnimeDetailScreen> {
  static const MethodChannel _urlChannel =
      MethodChannel('com.faishalkc.wakanime/url_launcher');

  late final AnimeDao _animeDao = widget.animeDao ?? AnimeDao();
  Anime? _anime;
  Watchlist? _watchlist;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() {
      _isLoading = true;
    });

    final anime = await _animeDao.getAnimeById(widget.animeId);
    final watchlist = await _animeDao.getWatchlistByAnimeId(widget.animeId);

    if (mounted) {
      setState(() {
        _anime = anime;
        _watchlist = watchlist;
        _isLoading = false;
      });
    }
  }

  Color _getStatusColor(String status, ColorScheme colorScheme) {
    switch (status.toLowerCase()) {
      case Watchlist.statusPlanned:
        return Colors.blue;
      case Watchlist.statusWatching:
        return Colors.orange;
      case Watchlist.statusCompleted:
        return Colors.green;
      case Watchlist.statusDropped:
        return Colors.red;
      default:
        return colorScheme.primary;
    }
  }

  Future<void> _changeWatchlistStatus(String newStatus) async {
    await _animeDao.setWatchlistStatus(widget.animeId, newStatus);
    await _loadData();
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Watchlist status updated to ${Watchlist.statusLabel(newStatus)}',
          ),
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }

  Future<void> _removeFromWatchlist() async {
    await _animeDao.removeFromWatchlist(widget.animeId);
    await _loadData();
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Removed from Watchlist'),
          duration: Duration(seconds: 2),
        ),
      );
    }
  }

  void _showWatchlistBottomSheet() {
    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  _watchlist == null
                      ? 'Add to Watchlist'
                      : 'Change Watchlist Status',
                  style: Theme.of(ctx).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                ...Watchlist.validStatuses.map((status) {
                  final isSelected = _watchlist?.status == status;
                  return ListTile(
                    leading: Icon(
                      isSelected ? Icons.check_circle : Icons.circle_outlined,
                      color: isSelected
                          ? Theme.of(ctx).colorScheme.primary
                          : null,
                    ),
                    title: Text(Watchlist.statusLabel(status)),
                    trailing:
                        isSelected ? const Chip(label: Text('Current')) : null,
                    onTap: () {
                      Navigator.pop(ctx);
                      _changeWatchlistStatus(status);
                    },
                  );
                }),
                if (_watchlist != null) ...[
                  const Divider(),
                  ListTile(
                    leading: const Icon(Icons.playlist_remove, color: Colors.red),
                    title: const Text(
                      'Remove from Watchlist',
                      style: TextStyle(color: Colors.red),
                    ),
                    onTap: () {
                      Navigator.pop(ctx);
                      _removeFromWatchlist();
                    },
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _editAnime() async {
    if (_anime == null) return;
    final result = await Navigator.push<Object?>(
      context,
      MaterialPageRoute(
        builder: (_) => EditAnimeScreen(anime: _anime!),
      ),
    );
    if (!mounted) return;
    if (result == 'deleted') {
      Navigator.pop(context, true);
    } else if (result != null) {
      _loadData();
    }
  }

  Future<void> _openPlatformUrl(String rawUrl) async {
    final trimmed = rawUrl.trim();
    if (trimmed.isEmpty) return;

    bool launched = false;
    try {
      if (widget.onOpenUrl != null) {
        launched = await widget.onOpenUrl!(trimmed);
      } else {
        final ok = await _urlChannel.invokeMethod<bool>(
          'openUrl',
          {'url': trimmed},
        );
        launched = ok == true;
      }
    } catch (_) {
      launched = false;
    }

    if (!launched && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Could not open watch URL'),
          duration: Duration(seconds: 2),
        ),
      );
    }
  }

  String _formatBroadcast(Anime anime) {
    final day = anime.releaseDay?.trim();
    final time = anime.releaseTime?.trim();
    final hasDay = day != null && day.isNotEmpty;
    final hasTime = time != null && time.isNotEmpty;

    if (hasDay && hasTime) return '$day · $time';
    if (hasDay) return day;
    if (hasTime) return time;
    return 'Not specified';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    if (_isLoading) {
      return Scaffold(
        appBar: AppBar(title: const Text('Anime Details')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    if (_anime == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Anime Details')),
        body: const Center(child: Text('Anime not found')),
      );
    }

    final anime = _anime!;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Anime Details'),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_outlined),
            tooltip: 'Edit Anime',
            onPressed: _editAnime,
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Header: Compact left cover + primary identity
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 108,
                height: 152,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.1),
                      blurRadius: 8,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                clipBehavior: Clip.antiAlias,
                child: ImageService.instance.buildImage(
                  imagePath: anime.imagePath,
                  width: 108,
                  height: 152,
                  fit: BoxFit.cover,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      anime.title,
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      anime.seasonDisplay,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    if (anime.source == 'tenrai') ...[
                      const SizedBox(height: 2),
                      Text(
                        'TV Series',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                    const SizedBox(height: 12),
                    InkWell(
                      onTap: _showWatchlistBottomSheet,
                      borderRadius: BorderRadius.circular(8),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: _watchlist != null
                              ? _getStatusColor(
                                  _watchlist!.status,
                                  theme.colorScheme,
                                ).withValues(alpha: 0.15)
                              : theme.colorScheme.surfaceContainerHighest
                                  .withValues(alpha: 0.6),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: _watchlist != null
                                ? _getStatusColor(
                                    _watchlist!.status,
                                    theme.colorScheme,
                                  ).withValues(alpha: 0.45)
                                : theme.colorScheme.outlineVariant,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              _watchlist != null
                                  ? Icons.playlist_add_check
                                  : Icons.playlist_add,
                              size: 16,
                              color: _watchlist != null
                                  ? _getStatusColor(
                                      _watchlist!.status,
                                      theme.colorScheme,
                                    )
                                  : theme.colorScheme.onSurfaceVariant,
                            ),
                            const SizedBox(width: 6),
                            Flexible(
                              child: Text(
                                _watchlist != null
                                    ? _watchlist!.label
                                    : 'Add to Watchlist',
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.labelMedium?.copyWith(
                                  color: _watchlist != null
                                      ? _getStatusColor(
                                          _watchlist!.status,
                                          theme.colorScheme,
                                        )
                                      : theme.colorScheme.onSurfaceVariant,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const Divider(height: 32),

          // Platforms (read-only)
          Text(
            'Platforms',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          if (anime.platformUrls.isEmpty)
            Text(
              'No platforms added',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            )
          else
            Card(
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
                side: BorderSide(
                  color: theme.colorScheme.outlineVariant.withValues(alpha: 0.45),
                ),
              ),
              clipBehavior: Clip.antiAlias,
              child: Column(
                children: [
                  for (int i = 0; i < anime.platformUrls.length; i++) ...[
                    if (i > 0) const Divider(height: 1),
                    _PlatformReadOnlyTile(
                      link: anime.platformUrls[i],
                      onOpenUrl: anime.platformUrls[i].hasUrl
                          ? () => _openPlatformUrl(anime.platformUrls[i].url)
                          : null,
                    ),
                  ],
                ],
              ),
            ),

          const SizedBox(height: 24),

          // Broadcast (read-only)
          Text(
            'Broadcast',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Icon(
                Icons.schedule,
                size: 18,
                color: theme.colorScheme.primary,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  _formatBroadcast(anime),
                  style: theme.textTheme.bodyLarge,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _PlatformReadOnlyTile extends StatelessWidget {
  final PlatformLink link;
  final VoidCallback? onOpenUrl;

  const _PlatformReadOnlyTile({
    required this.link,
    this.onOpenUrl,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return ListTile(
      leading: Icon(
        Icons.tv,
        color: theme.colorScheme.primary,
      ),
      title: Text(
        link.platform,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: theme.textTheme.bodyLarge?.copyWith(
          fontWeight: FontWeight.w500,
        ),
      ),
      trailing: onOpenUrl != null
          ? IconButton(
              icon: const Icon(Icons.open_in_new),
              tooltip: 'Open ${link.platform}',
              onPressed: onOpenUrl,
            )
          : null,
      onTap: onOpenUrl,
    );
  }
}
