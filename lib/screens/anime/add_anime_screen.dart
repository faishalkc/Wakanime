import 'dart:io';
import 'package:flutter/material.dart';
import '../../database/anime_dao.dart';
import '../../l10n/app_localizations.dart';
import '../../models/anime.dart';
import '../../services/image_service.dart';
import '../../services/timezone_service.dart';
import '../../widgets/platform_urls_editor.dart';
import '../../widgets/timezone_picker_sheet.dart';

class AddAnimeScreen extends StatefulWidget {
  final String? initialSeason;
  final int? initialYear;
  final String? defaultTimezoneId;

  const AddAnimeScreen({
    super.key,
    this.initialSeason,
    this.initialYear,
    this.defaultTimezoneId,
  });

  @override
  State<AddAnimeScreen> createState() => _AddAnimeScreenState();
}

class _AddAnimeScreenState extends State<AddAnimeScreen> {
  final _formKey = GlobalKey<FormState>();
  final _animeDao = AnimeDao();

  late final TextEditingController _titleController;
  late final TextEditingController _yearController;
  late final TextEditingController _timeController;
  final List<PlatformEntryControllers> _platformEntries = [];

  late String _selectedSeason;
  String? _selectedDay;
  String? _selectedTimezone;
  bool _timezoneTouched = false;
  String? _pickedImagePath;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController();
    _yearController = TextEditingController(
      text: (widget.initialYear ?? DateTime.now().year).toString(),
    );
    _timeController = TextEditingController();

    _selectedSeason = widget.initialSeason?.toLowerCase() ?? 'fall';
    if (!Anime.validSeasons.contains(_selectedSeason)) {
      _selectedSeason = 'fall';
    }

    final initialTz = widget.defaultTimezoneId?.trim();
    _selectedTimezone = (initialTz != null && initialTz.isNotEmpty)
        ? initialTz
        : TimezoneService.instance.effectiveTimezoneId(null);

    if (initialTz == null || initialTz.isEmpty) {
      _loadDefaultTimezoneSetting();
    }
  }

  Future<void> _loadDefaultTimezoneSetting() async {
    try {
      final mode = await _animeDao.getSetting('timezone_mode');
      final resolved = TimezoneService.instance.effectiveTimezoneId(mode);
      if (mounted && !_timezoneTouched) {
        setState(() {
          _selectedTimezone = resolved;
        });
      }
    } catch (_) {
      // Keep initialized default timezone if settings read fails in tests.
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
        _pickedImagePath = imagePath;
      });
    }
  }

  void _removePickedImage() {
    setState(() {
      _pickedImagePath = null;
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
      _timezoneTouched = true;
      _selectedTimezone = picked.isEmpty ? null : picked;
    });
  }

  Future<void> _saveAnime() async {
    if (!_formKey.currentState!.validate()) return;

    final l10n = AppLocalizations.of(context)!;
    final year = int.tryParse(_yearController.text.trim()) ?? DateTime.now().year;

    setState(() {
      _isLoading = true;
    });

    try {
      final now = DateTime.now().toIso8601String();
      final platformUrls = PlatformUrlsEditor.toPlatformLinks(_platformEntries);

      // 1. Insert anime record first to obtain its auto-increment ID
      final anime = Anime(
        title: _titleController.text.trim(),
        imagePath: null,
        season: _selectedSeason,
        seasonYear: year,
        releaseDay: _selectedDay,
        releaseTime: _timeController.text.trim().isEmpty
            ? null
            : _timeController.text.trim(),
        releaseTimezone: _selectedTimezone,
        platformUrls: platformUrls,
        createdAt: now,
        updatedAt: now,
      );

      final animeId = await _animeDao.insertAnime(anime);

      // 2. If user picked an image, copy it with stable anime_{id} file name
      if (_pickedImagePath != null && animeId > 0) {
        final savedImagePath = await ImageService.instance.saveImageForAnime(
          animeId,
          _pickedImagePath!,
        );
        final updatedAnime = anime.copyWith(
          id: animeId,
          imagePath: savedImagePath,
        );
        await _animeDao.updateAnime(updatedAnime);
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.animeAddedSuccess)),
        );
        Navigator.pop(context, true);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.failedToSaveAnime('$e'))),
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

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    final timezoneDisplay = _selectedTimezone == null
        ? ''
        : '$_selectedTimezone (${TimezoneService.instance.formatUtcOffset(_selectedTimezone!)})';

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.addAnimeTitle),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  // Image Picker Section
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
                          child: _pickedImagePath != null
                              ? Image.file(
                                  File(_pickedImagePath!),
                                  fit: BoxFit.cover,
                                )
                              : Column(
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
                                ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            FilledButton.tonalIcon(
                              onPressed: _pickImage,
                              icon: const Icon(Icons.photo_library, size: 18),
                              label: Text(_pickedImagePath == null
                                  ? l10n.selectImage
                                  : l10n.changeImage),
                            ),
                            if (_pickedImagePath != null) ...[
                              const SizedBox(width: 8),
                              IconButton(
                                onPressed: _removePickedImage,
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
                      // Season Dropdown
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
                            final label =
                                s[0].toUpperCase() + s.substring(1).toLowerCase();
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
                      // Season Year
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
                  const SizedBox(height: 16),

                  // Broadcast Timezone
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
                                    _timezoneTouched = true;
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
                  const SizedBox(height: 20),

                  // Streaming Platforms
                  Text(
                    l10n.streamingPlatformsSection,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  PlatformUrlsEditor(
                    entries: _platformEntries,
                    onAddEntry: _addPlatformEntry,
                    onRemoveEntry: _removePlatformEntry,
                  ),
                  const SizedBox(height: 24),

                  // Submit Button
                  FilledButton(
                    onPressed: _saveAnime,
                    style: FilledButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    child: Text(
                      l10n.saveAnimeAction,
                      style: const TextStyle(fontSize: 16),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}
