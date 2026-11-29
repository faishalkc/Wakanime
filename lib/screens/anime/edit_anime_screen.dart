import 'dart:io';
import 'package:flutter/material.dart';
import '../../database/anime_dao.dart';
import '../../l10n/app_localizations.dart';
import '../../models/anime.dart';
import '../../models/watchlist.dart';
import '../../services/image_service.dart';
import '../../services/timezone_service.dart';
import '../../widgets/platform_urls_editor.dart';
import '../../widgets/timezone_picker_sheet.dart';

class EditAnimeScreen extends StatefulWidget {
  final Anime anime;
  final String? activeTimezoneId;
  final AnimeDao? animeDao;

  const EditAnimeScreen({
    super.key,
    required this.anime,
    this.activeTimezoneId,
    this.animeDao,
  });

  @override
  State<EditAnimeScreen> createState() => _EditAnimeScreenState();
}

class _EditAnimeScreenState extends State<EditAnimeScreen> {
  final _formKey = GlobalKey<FormState>();
  late final AnimeDao _animeDao = widget.animeDao ?? AnimeDao();

  late final TextEditingController _titleController;
  late final TextEditingController _yearController;
  late final TextEditingController _timeController;
  late final List<PlatformEntryControllers> _platformEntries;

  late String _selectedSeason;
  String? _selectedDay;
  String? _selectedTimezone;
  String? _activeUserTimezoneId;
  String? _selectedWatchlistStatus;
  bool _watchlistLoaded = false;

  // Image management state
  String? _currentImagePath; // from DB
  String? _newPickedImagePath; // picked locally
  bool _imageRemoved = false;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    final anime = widget.anime;
    _titleController = TextEditingController(text: anime.title);
    _yearController = TextEditingController(text: anime.seasonYear.toString());
    _timeController = TextEditingController(text: anime.releaseTime ?? '');

    _platformEntries = anime.platformUrls
        .map(
          (link) => PlatformEntryControllers(
            platform: link.platform,
            url: link.url,
          ),
        )
        .toList();

    _selectedSeason = anime.season.toLowerCase();
    if (!Anime.validSeasons.contains(_selectedSeason)) {
      _selectedSeason = 'fall';
    }

    _selectedDay = anime.releaseDay;
    _selectedTimezone = anime.releaseTimezone;
    _activeUserTimezoneId = widget.activeTimezoneId;
    _currentImagePath = anime.imagePath;
    _loadWatchlistStatus();
    if (_activeUserTimezoneId == null) {
      _loadUserTimezoneSetting();
    }
  }

  Future<void> _loadUserTimezoneSetting() async {
    try {
      final mode = await _animeDao.getSetting('timezone_mode');
      final resolved = TimezoneService.instance.effectiveTimezoneId(mode);
      if (mounted) {
        setState(() {
          _activeUserTimezoneId = resolved;
        });
      }
    } catch (_) {
      // Optional preview falls back cleanly when settings read is unavailable.
    }
  }

  Future<void> _loadWatchlistStatus() async {
    final animeId = widget.anime.id;
    if (animeId == null) {
      if (mounted) {
        setState(() => _watchlistLoaded = true);
      }
      return;
    }

    final watchlist = await _animeDao.getWatchlistByAnimeId(animeId);
    if (mounted) {
      setState(() {
        _selectedWatchlistStatus = watchlist?.status;
        _watchlistLoaded = true;
      });
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _yearController.dispose();
    _timeController.dispose();
    for (final entry in _platformEntries) {
      entry.dispose();
    }
    super.dispose();
  }

  Future<void> _pickImage() async {
    final imagePath = await ImageService.instance.pickImage();
    if (imagePath != null) {
      setState(() {
        _newPickedImagePath = imagePath;
        _imageRemoved = false;
      });
    }
  }

  void _removeImage() {
    setState(() {
      _newPickedImagePath = null;
      _imageRemoved = true;
    });
  }

  void _addPlatformEntry() {
    setState(() {
      _platformEntries.add(PlatformEntryControllers());
    });
  }

  void _removePlatformEntry(int index) {
    setState(() {
      final removed = _platformEntries.removeAt(index);
      removed.dispose();
    });
  }

  Future<void> _selectTime() async {
    final now = TimeOfDay.now();
    final pickedTime = await showTimePicker(
      context: context,
      initialTime: now,
    );
    if (pickedTime != null) {
      final hour = pickedTime.hour.toString().padLeft(2, '0');
      final minute = pickedTime.minute.toString().padLeft(2, '0');
      setState(() {
        _timeController.text = '$hour:$minute';
      });
    }
  }

  Future<void> _selectTimezone() async {
    final picked = await showTimezonePickerSheet(
      context,
      currentTimezone: _selectedTimezone,
      allowClear: true,
    );
    if (picked == null || !mounted) return;
    setState(() {
      _selectedTimezone = picked.isEmpty ? null : picked;
    });
  }

  Future<void> _updateAnime() async {
    if (!_formKey.currentState!.validate()) return;

    final l10n = AppLocalizations.of(context)!;
    final year = int.tryParse(_yearController.text.trim()) ?? DateTime.now().year;

    setState(() {
      _isLoading = true;
    });

    try {
      final animeId = widget.anime.id!;
      String? finalImagePath = _currentImagePath;

      if (_imageRemoved) {
        await ImageService.instance.deleteImage(_currentImagePath);
        finalImagePath = null;
      } else if (_newPickedImagePath != null) {
        finalImagePath = await ImageService.instance.replaceImage(
          animeId: animeId,
          oldImagePath: _currentImagePath,
          newSourcePath: _newPickedImagePath!,
        );
      }

      final platformUrls = PlatformUrlsEditor.toPlatformLinks(_platformEntries);
      final normalizedTime = _timeController.text.trim().isEmpty
          ? null
          : _timeController.text.trim();

      final updatedAnime = widget.anime.copyWith(
        title: _titleController.text.trim(),
        imagePath: finalImagePath,
        clearImagePath: finalImagePath == null,
        season: _selectedSeason,
        seasonYear: year,
        releaseDay: _selectedDay,
        clearReleaseDay: _selectedDay == null,
        releaseTime: normalizedTime,
        clearReleaseTime: normalizedTime == null,
        releaseTimezone: _selectedTimezone,
        clearReleaseTimezone: _selectedTimezone == null,
        platformUrls: platformUrls,
        updatedAt: DateTime.now().toIso8601String(),
      );

      await _animeDao.updateAnime(updatedAnime);

      if (_watchlistLoaded) {
        if (_selectedWatchlistStatus == null) {
          await _animeDao.removeFromWatchlist(animeId);
        } else {
          await _animeDao.setWatchlistStatus(
            animeId,
            _selectedWatchlistStatus!,
          );
        }
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.animeUpdatedSuccess)),
        );
        Navigator.pop(context, updatedAnime);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.failedToUpdateAnime('$e'))),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _confirmDelete() async {
    final animeId = widget.anime.id;
    if (animeId == null) return;

    final l10n = AppLocalizations.of(context)!;
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.deleteAnimeConfirmTitle),
        content: Text(l10n.deleteAnimeConfirmMessage(widget.anime.title)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l10n.cancelAction),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l10n.deleteAction),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await _animeDao.deleteAnime(animeId);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.animeDeletedSuccess)),
        );
        Navigator.pop(context, 'deleted');
      }
    }
  }

  Widget _buildSectionHeader(BuildContext context, String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Text(
        title,
        style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
      ),
    );
  }

  String? _buildTimezonePreview(AppLocalizations l10n) {
    final targetTz = _activeUserTimezoneId;
    final sourceTz = _selectedTimezone;
    if (targetTz == null || sourceTz == null || sourceTz == targetTz) {
      return null;
    }

    final converted = TimezoneService.instance.convertBroadcast(
      releaseDay: _selectedDay,
      releaseTime: _timeController.text.trim().isEmpty
          ? null
          : _timeController.text.trim(),
      releaseTimezone: sourceTz,
      targetTimezoneId: targetTz,
    );
    if (converted == null || !converted.isConverted) return null;

    final dayText = converted.day != null
        ? TimezoneService.localizedWeekday(l10n, converted.day!)
        : null;
    final timeText = converted.time;
    final schedule = [
      ?dayText,
      ?timeText,
    ].join(' • ');
    if (schedule.isEmpty) return null;

    return l10n.yourTimezonePreviewLabel(targetTz, schedule);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    final timezoneDisplay = _selectedTimezone == null
        ? ''
        : '$_selectedTimezone (${TimezoneService.instance.formatUtcOffset(_selectedTimezone!)})';
    final previewText = _buildTimezonePreview(l10n);

    Widget imagePreviewWidget;
    final bool hasImage = !_imageRemoved &&
        (_newPickedImagePath != null ||
            (_currentImagePath != null &&
                _currentImagePath!.isNotEmpty &&
                File(_currentImagePath!).existsSync()));

    if (_newPickedImagePath != null) {
      imagePreviewWidget = Image.file(
        File(_newPickedImagePath!),
        fit: BoxFit.cover,
      );
    } else if (!_imageRemoved && _currentImagePath != null) {
      imagePreviewWidget = ImageService.instance.buildImage(
        imagePath: _currentImagePath,
        fit: BoxFit.cover,
      );
    } else {
      imagePreviewWidget = Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.image_outlined,
            size: 40,
            color: theme.colorScheme.onSurfaceVariant,
          ),
          const SizedBox(height: 6),
          Text(
            l10n.noPoster,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.editAnimeTitle),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  // Basic Information
                  _buildSectionHeader(context, l10n.basicInformationSection),
                  TextFormField(
                    controller: _titleController,
                    decoration: InputDecoration(
                      labelText: l10n.titleRequiredLabel,
                      hintText: l10n.titleHint,
                      prefixIcon: const Icon(Icons.title),
                      border: const OutlineInputBorder(),
                    ),
                    validator: (val) {
                      if (val == null || val.trim().isEmpty) {
                        return l10n.titleRequiredError;
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        flex: 3,
                        child: DropdownButtonFormField<String>(
                          initialValue: _selectedSeason,
                          decoration: InputDecoration(
                            labelText: l10n.seasonRequiredLabel,
                            prefixIcon: const Icon(Icons.eco_outlined),
                            border: const OutlineInputBorder(),
                          ),
                          items: Anime.validSeasons.map((s) {
                            final label = s[0].toUpperCase() +
                                s.substring(1).toLowerCase();
                            return DropdownMenuItem(
                              value: s,
                              child: Text(label),
                            );
                          }).toList(),
                          onChanged: (val) {
                            if (val != null) {
                              setState(() {
                                _selectedSeason = val;
                              });
                            }
                          },
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        flex: 2,
                        child: TextFormField(
                          controller: _yearController,
                          keyboardType: TextInputType.number,
                          decoration: InputDecoration(
                            labelText: l10n.yearRequiredLabel,
                            prefixIcon: const Icon(Icons.calendar_today),
                            border: const OutlineInputBorder(),
                          ),
                          validator: (val) {
                            if (val == null || val.trim().isEmpty) {
                              return l10n.yearRequiredError;
                            }
                            final num = int.tryParse(val.trim());
                            if (num == null || num < 1900 || num > 2100) {
                              return l10n.invalidYearError;
                            }
                            return null;
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // Broadcast
                  _buildSectionHeader(context, l10n.broadcastSection),
                  DropdownButtonFormField<String?>(
                    initialValue: _selectedDay,
                    decoration: InputDecoration(
                      labelText: l10n.releaseDayLabel,
                      prefixIcon: const Icon(Icons.date_range),
                      border: const OutlineInputBorder(),
                    ),
                    items: [
                      DropdownMenuItem<String?>(
                        value: null,
                        child: Text(l10n.notSpecified),
                      ),
                      ...Anime.validDays.map((day) {
                        return DropdownMenuItem<String?>(
                          value: day,
                          child: Text(TimezoneService.localizedWeekday(l10n, day)),
                        );
                      }),
                    ],
                    onChanged: (val) {
                      setState(() {
                        _selectedDay = val;
                      });
                    },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _timeController,
                    readOnly: true,
                    onTap: _selectTime,
                    decoration: InputDecoration(
                      labelText: l10n.releaseTimeLabel,
                      hintText: l10n.releaseTimeHint,
                      prefixIcon: const Icon(Icons.access_time),
                      suffixIcon: _timeController.text.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear),
                              onPressed: () {
                                setState(() {
                                  _timeController.clear();
                                });
                              },
                            )
                          : null,
                      border: const OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  InkWell(
                    onTap: _selectTimezone,
                    child: InputDecorator(
                      decoration: InputDecoration(
                        labelText: l10n.releaseTimezoneLabel,
                        hintText: l10n.releaseTimezoneHint,
                        prefixIcon: const Icon(Icons.public),
                        suffixIcon: _selectedTimezone != null
                            ? IconButton(
                                icon: const Icon(Icons.clear),
                                onPressed: () {
                                  setState(() {
                                    _selectedTimezone = null;
                                  });
                                },
                              )
                            : const Icon(Icons.arrow_drop_down),
                        border: const OutlineInputBorder(),
                      ),
                      child: Text(
                        timezoneDisplay.isNotEmpty
                            ? timezoneDisplay
                            : l10n.notSpecified,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodyLarge?.copyWith(
                          color: timezoneDisplay.isNotEmpty
                              ? theme.colorScheme.onSurface
                              : theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ),
                  if (previewText != null) ...[
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Icon(
                          Icons.info_outline,
                          size: 15,
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            previewText,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                  const SizedBox(height: 24),

                  // Streaming Platforms
                  _buildSectionHeader(context, l10n.streamingPlatformsSection),
                  PlatformUrlsEditor(
                    entries: _platformEntries,
                    onAddEntry: _addPlatformEntry,
                    onRemoveEntry: _removePlatformEntry,
                  ),
                  const SizedBox(height: 24),

                  // Watchlist
                  _buildSectionHeader(context, l10n.watchlistSection),
                  if (!_watchlistLoaded)
                    const LinearProgressIndicator()
                  else
                    DropdownButtonFormField<String?>(
                      initialValue: _selectedWatchlistStatus,
                      decoration: InputDecoration(
                        labelText: l10n.statusLabel,
                        prefixIcon: const Icon(Icons.playlist_add_check),
                        border: const OutlineInputBorder(),
                      ),
                      items: [
                        DropdownMenuItem<String?>(
                          value: null,
                          child: Text(l10n.notInWatchlist),
                        ),
                        ...Watchlist.validStatuses.map((status) {
                          return DropdownMenuItem<String?>(
                            value: status,
                            child: Text(Watchlist.statusLabel(status)),
                          );
                        }),
                      ],
                      onChanged: (val) {
                        setState(() {
                          _selectedWatchlistStatus = val;
                        });
                      },
                    ),
                  const SizedBox(height: 24),

                  // Cover
                  _buildSectionHeader(context, l10n.coverSection),
                  Row(
                    children: [
                      Container(
                        width: 96,
                        height: 136,
                        decoration: BoxDecoration(
                          color: theme.colorScheme.surfaceContainerHighest,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: theme.colorScheme.outlineVariant,
                          ),
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: imagePreviewWidget,
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            FilledButton.tonalIcon(
                              onPressed: _pickImage,
                              icon: const Icon(Icons.photo_library, size: 18),
                              label: Text(
                                hasImage ? l10n.changeImage : l10n.selectImage,
                              ),
                            ),
                            if (hasImage) ...[
                              const SizedBox(height: 8),
                              OutlinedButton.icon(
                                onPressed: _removeImage,
                                icon: const Icon(Icons.delete_outline, size: 18),
                                label: Text(l10n.removeImageAction),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 28),

                  // Actions
                  FilledButton(
                    onPressed: _updateAnime,
                    style: FilledButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    child: Text(
                      l10n.saveChangesAction,
                      style: const TextStyle(fontSize: 16),
                    ),
                  ),
                  const SizedBox(height: 10),
                  OutlinedButton.icon(
                    onPressed: _confirmDelete,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.red,
                      side: const BorderSide(color: Colors.red),
                      padding: const EdgeInsets.symmetric(vertical: 13),
                    ),
                    icon: const Icon(Icons.delete_outline),
                    label: Text(l10n.deleteAnimeAction),
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            ),
    );
  }
}
