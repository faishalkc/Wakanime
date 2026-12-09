import 'dart:io';
import 'package:material_ui/material_ui.dart';
import '../../database/anime_dao.dart';
import '../../l10n/app_localizations.dart';
import '../../models/anime.dart';
import '../../services/image_service.dart';
import '../../services/timezone_service.dart';

class EditAnimeScreen extends StatefulWidget {
  final Anime anime;
  final String? activeTimezoneId;
  final AnimeDao? animeDao;
  final DateTime? referenceNow;

  const EditAnimeScreen({
    super.key,
    required this.anime,
    this.activeTimezoneId,
    this.animeDao,
    this.referenceNow,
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

  late String _selectedSeason;
  String? _selectedDay;
  String? _initialDisplayedDay;
  String? _initialDisplayedTime;
  String? _activeUserTimezoneId;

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
    _timeController = TextEditingController();

    _selectedSeason = anime.season.toLowerCase();
    if (!Anime.validSeasons.contains(_selectedSeason)) {
      _selectedSeason = 'fall';
    }

    _currentImagePath = anime.imagePath;

    final providedTz = widget.activeTimezoneId?.trim();
    if (providedTz != null && providedTz.isNotEmpty) {
      _activeUserTimezoneId =
          TimezoneService.instance.effectiveTimezoneId(providedTz);
      _applyConvertedSchedule(_activeUserTimezoneId!);
    } else {
      _isLoading = true;
      _loadInitialState();
    }
  }

  void _applyConvertedSchedule(String userTimezoneId) {
    final anime = widget.anime;
    final converted = TimezoneService.instance.convertBroadcast(
      releaseDay: anime.releaseDay,
      releaseTime: anime.releaseTime,
      releaseTimezone: anime.releaseTimezone,
      targetTimezoneId: userTimezoneId,
      referenceNow: widget.referenceNow,
    );
    _selectedDay = converted?.day ?? anime.releaseDay;
    final displayTime = converted?.time ?? anime.releaseTime ?? '';
    _timeController.text = displayTime;
    _initialDisplayedDay = _selectedDay;
    _initialDisplayedTime =
        displayTime.trim().isEmpty ? null : displayTime.trim();
  }

  Future<void> _loadInitialState() async {
    String? mode;
    try {
      mode = await _animeDao.getSetting('timezone_mode');
    } catch (_) {
      mode = null;
    }
    final resolvedTz = TimezoneService.instance.effectiveTimezoneId(mode);

    if (mounted) {
      setState(() {
        _activeUserTimezoneId = resolvedTz;
        _applyConvertedSchedule(resolvedTz);
        _isLoading = false;
      });
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _yearController.dispose();
    _timeController.dispose();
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

      final normalizedInputTime = _timeController.text.trim().isEmpty
          ? null
          : _timeController.text.trim();

      String? canonicalDay;
      String? canonicalTime;
      String? canonicalTimezone;

      if (_selectedDay == null && normalizedInputTime == null) {
        canonicalDay = null;
        canonicalTime = null;
        canonicalTimezone = null;
      } else if (_selectedDay == _initialDisplayedDay &&
          normalizedInputTime == _initialDisplayedTime) {
        // Schedule fields were not edited: preserve canonical DB values without double conversion.
        canonicalDay = widget.anime.releaseDay;
        canonicalTime = widget.anime.releaseTime;
        canonicalTimezone = widget.anime.releaseTimezone;
      } else {
        String? tzSetting = _activeUserTimezoneId ?? widget.activeTimezoneId;
        if (tzSetting == null || tzSetting.trim().isEmpty) {
          tzSetting = await _animeDao.getSetting('timezone_mode');
        }
        final inputTimezone =
            TimezoneService.instance.effectiveTimezoneId(tzSetting);
        final normalized = TimezoneService.instance.normalizeToCanonical(
          releaseDay: _selectedDay,
          releaseTime: normalizedInputTime,
          sourceTimezoneId: inputTimezone,
          referenceNow: widget.referenceNow,
        );
        canonicalDay = normalized.releaseDay;
        canonicalTime = normalized.releaseTime;
        canonicalTimezone = normalized.releaseTimezone;
      }

      // Preserve existing platformUrls untouched; platforms and watchlist are managed in AnimeDetailScreen.
      final updatedAnime = widget.anime.copyWith(
        title: _titleController.text.trim(),
        imagePath: finalImagePath,
        clearImagePath: finalImagePath == null,
        season: _selectedSeason,
        seasonYear: year,
        releaseDay: canonicalDay,
        clearReleaseDay: canonicalDay == null,
        releaseTime: canonicalTime,
        clearReleaseTime: canonicalTime == null,
        releaseTimezone: canonicalTimezone,
        clearReleaseTimezone: canonicalTimezone == null,
        updatedAt: DateTime.now().toIso8601String(),
      );

      await _animeDao.updateAnime(updatedAnime);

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

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;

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
            size: 44,
            color: theme.colorScheme.onSurfaceVariant,
          ),
          const SizedBox(height: 8),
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
                  // Image Picker Section (aligned with Add Anime)
                  Center(
                    child: Column(
                      children: [
                        Container(
                          width: 130,
                          height: 180,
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
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            FilledButton.tonalIcon(
                              onPressed: _pickImage,
                              icon: const Icon(Icons.photo_library, size: 18),
                              label: Text(
                                hasImage ? l10n.changeImage : l10n.selectImage,
                              ),
                            ),
                            if (hasImage) ...[
                              const SizedBox(width: 8),
                              IconButton(
                                onPressed: _removeImage,
                                icon: const Icon(Icons.delete_outline),
                                tooltip: l10n.removeImageTooltip,
                              ),
                            ],
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Title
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
                  const SizedBox(height: 16),

                  // Season and Year in a row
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
                  const SizedBox(height: 16),

                  // Release Day Dropdown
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
                  const SizedBox(height: 16),

                  // Release Time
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
                  const SizedBox(height: 24),

                  // Save Changes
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

                  // Delete Anime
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
