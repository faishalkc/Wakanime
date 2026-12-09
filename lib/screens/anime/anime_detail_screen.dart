import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import '../../database/anime_dao.dart';
import '../../l10n/app_localizations.dart';
import '../../models/anime.dart';
import '../../models/watchlist.dart';
import '../../services/image_service.dart';
import '../../services/timezone_service.dart';
import '../../widgets/platform_urls_editor.dart';
import 'edit_anime_screen.dart';

typedef OpenUrlFn = Future<bool> Function(String url);

class AnimeDetailScreen extends StatefulWidget {
  final int animeId;
  final OpenUrlFn? onOpenUrl;
  final AnimeDao? animeDao;
  final String? activeTimezoneId;

  const AnimeDetailScreen({
    super.key,
    required this.animeId,
    this.onOpenUrl,
    this.animeDao,
    this.activeTimezoneId,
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
  String? _loadedTimezoneId;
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
    String? resolvedTz = widget.activeTimezoneId;
    if (resolvedTz == null) {
      try {
        final tzMode = await _animeDao.getSetting('timezone_mode');
        resolvedTz = TimezoneService.instance.effectiveTimezoneId(tzMode);
      } catch (_) {
        resolvedTz = TimezoneService.instance.effectiveTimezoneId(null);
      }
    }

    if (mounted) {
      setState(() {
        _anime = anime;
        _watchlist = watchlist;
        _loadedTimezoneId = resolvedTz;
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
      final l10n = AppLocalizations.of(context)!;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            l10n.watchlistStatusUpdated(Watchlist.statusLabel(newStatus)),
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
      final l10n = AppLocalizations.of(context)!;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.removedFromWatchlist),
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }

  void _showWatchlistBottomSheet() {
    final l10n = AppLocalizations.of(context)!;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  _watchlist == null
                      ? l10n.addToWatchlist
                      : l10n.changeWatchlistStatus,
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
                        isSelected ? Chip(label: Text(l10n.currentLabel)) : null,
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
                    title: Text(
                      l10n.removeFromWatchlist,
                      style: const TextStyle(color: Colors.red),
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
    final effectiveTz = _loadedTimezoneId ??
        widget.activeTimezoneId ??
        TimezoneService.instance.effectiveTimezoneId(null);
    final result = await Navigator.push<Object?>(
      context,
      MaterialPageRoute(
        builder: (_) => EditAnimeScreen(
          anime: _anime!,
          activeTimezoneId: effectiveTz,
          animeDao: widget.animeDao,
          referenceNow: widget.animeDao != null
              ? DateTime.utc(2026, 10, 15)
              : null,
        ),
      ),
    );
    if (!mounted) return;
    if (result == 'deleted') {
      Navigator.pop(context, true);
    } else if (result != null) {
      _loadData();
    }
  }

  Future<void> _showEditPlatformsSheet() async {
    final currentAnime = _anime;
    if (currentAnime == null) return;

    final updatedLinks = await showModalBottomSheet<List<PlatformLink>>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => _EditPlatformsBottomSheet(
        initialLinks: currentAnime.platformUrls,
      ),
    );

    if (updatedLinks == null || !mounted) return;

    final l10n = AppLocalizations.of(context)!;
    try {
      final latestAnime =
          (await _animeDao.getAnimeById(widget.animeId)) ?? currentAnime;
      final updatedAnime = latestAnime.copyWith(
        platformUrls: updatedLinks,
        updatedAt: DateTime.now().toIso8601String(),
      );
      await _animeDao.updateAnime(updatedAnime);
      await _loadData();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(l10n.platformsUpdatedSuccess),
            duration: const Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.failedToUpdatePlatforms('$e'))),
        );
      }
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
      final l10n = AppLocalizations.of(context)!;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.couldNotOpenUrl),
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }

  String _formatBroadcast(
    Anime anime,
    AppLocalizations l10n,
    String targetTimezoneId,
  ) {
    final converted = TimezoneService.instance.convertBroadcast(
      releaseDay: anime.releaseDay,
      releaseTime: anime.releaseTime,
      releaseTimezone: anime.releaseTimezone,
      targetTimezoneId: targetTimezoneId,
    );

    final day = (converted?.day ?? anime.releaseDay)?.trim();
    final time = (converted?.time ?? anime.releaseTime)?.trim();
    final hasDay = day != null && day.isNotEmpty;
    final hasTime = time != null && time.isNotEmpty;

    final localizedDay =
        hasDay ? TimezoneService.localizedWeekday(l10n, day) : null;
    final primary = [
      ?localizedDay,
      if (hasTime) time,
    ].join(' · ');

    if (primary.isEmpty) {
      return l10n.notSpecified;
    }

    return primary;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;

    if (_isLoading) {
      return Scaffold(
        appBar: AppBar(title: Text(l10n.animeDetailsTitle)),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    if (_anime == null) {
      return Scaffold(
        appBar: AppBar(title: Text(l10n.animeDetailsTitle)),
        body: Center(child: Text(l10n.animeNotFound)),
      );
    }

    final anime = _anime!;
    final targetTimezoneId = _loadedTimezoneId ??
        widget.activeTimezoneId ??
        TimezoneService.instance.effectiveTimezoneId(null);
    final broadcastInfo = _formatBroadcast(anime, l10n, targetTimezoneId);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.animeDetailsTitle),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_outlined),
            tooltip: l10n.editAnimeTooltip,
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
                        l10n.tvSeriesLabel,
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
                                    : l10n.addToWatchlist,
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

          const Divider(height: 28),

          // Platforms (read-only list + inline edit affordance beside section title)
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                l10n.platformsTitle,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              IconButton(
                onPressed: _showEditPlatformsSheet,
                icon: const Icon(Icons.tune, size: 20),
                tooltip: l10n.editPlatformsAction,
                visualDensity: VisualDensity.compact,
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (anime.platformUrls.isEmpty)
            Text(
              l10n.noPlatformsAdded,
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

          const SizedBox(height: 22),

          // Broadcast (read-only)
          Text(
            l10n.broadcastTitle,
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
                  broadcastInfo,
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
    final l10n = AppLocalizations.of(context)!;

    return ListTile(
      visualDensity: const VisualDensity(vertical: -1),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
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
              tooltip: l10n.openPlatformTooltip(link.platform),
              onPressed: onOpenUrl,
            )
          : null,
      onTap: onOpenUrl,
    );
  }
}

class _EditPlatformsBottomSheet extends StatefulWidget {
  final List<PlatformLink> initialLinks;

  const _EditPlatformsBottomSheet({
    required this.initialLinks,
  });

  @override
  State<_EditPlatformsBottomSheet> createState() =>
      _EditPlatformsBottomSheetState();
}

class _EditPlatformsBottomSheetState extends State<_EditPlatformsBottomSheet> {
  final _formKey = GlobalKey<FormState>();
  late final List<PlatformEntryControllers> _entries;

  @override
  void initState() {
    super.initState();
    _entries = widget.initialLinks
        .map(
          (link) => PlatformEntryControllers(
            platform: link.platform,
            url: link.url,
          ),
        )
        .toList();
  }

  @override
  void dispose() {
    for (final entry in _entries) {
      entry.dispose();
    }
    super.dispose();
  }

  void _addEntry() {
    setState(() {
      _entries.add(PlatformEntryControllers());
    });
  }

  void _removeEntry(int index) {
    setState(() {
      final removed = _entries.removeAt(index);
      removed.dispose();
    });
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final links = PlatformUrlsEditor.toPlatformLinks(_entries);
    Navigator.pop(context, links);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final media = MediaQuery.of(context);
    final viewInsets = media.viewInsets;

    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: media.size.height * 0.88,
        ),
        child: Padding(
          padding: EdgeInsets.fromLTRB(16, 4, 16, 16 + viewInsets.bottom),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  l10n.editPlatformsTitle,
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                Flexible(
                  child: SingleChildScrollView(
                    child: PlatformUrlsEditor(
                      entries: _entries,
                      onAddEntry: _addEntry,
                      onRemoveEntry: _removeEntry,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.pop(context),
                        child: Text(l10n.cancelAction),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: FilledButton(
                        onPressed: _save,
                        child: Text(l10n.savePlatformsAction),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
