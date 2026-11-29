import 'dart:io';
import 'package:flutter/material.dart';
import '../../database/anime_dao.dart';
import '../../models/anime.dart';
import '../../models/watchlist.dart';
import '../../services/image_service.dart';
import '../../widgets/platform_urls_editor.dart';

class EditAnimeScreen extends StatefulWidget {
  final Anime anime;

  const EditAnimeScreen({
    super.key,
    required this.anime,
  });

  @override
  State<EditAnimeScreen> createState() => _EditAnimeScreenState();
}

class _EditAnimeScreenState extends State<EditAnimeScreen> {
  final _formKey = GlobalKey<FormState>();
  final _animeDao = AnimeDao();

  late final TextEditingController _titleController;
  late final TextEditingController _yearController;
  late final TextEditingController _timeController;
  late final List<PlatformEntryControllers> _platformEntries;

  late String _selectedSeason;
  String? _selectedDay;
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
    _currentImagePath = anime.imagePath;
    _loadWatchlistStatus();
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

  Future<void> _updateAnime() async {
    if (!_formKey.currentState!.validate()) return;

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

      final updatedAnime = widget.anime.copyWith(
        title: _titleController.text.trim(),
        imagePath: finalImagePath,
        clearImagePath: finalImagePath == null,
        season: _selectedSeason,
        seasonYear: year,
        releaseDay: _selectedDay,
        releaseTime: _timeController.text.trim().isEmpty
            ? null
            : _timeController.text.trim(),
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
          const SnackBar(content: Text('Anime updated successfully!')),
        );
        Navigator.pop(context, updatedAnime);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to update anime: $e')),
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

    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Anime'),
        content: Text(
          'Are you sure you want to delete "${widget.anime.title}"? '
          'This will also remove it from your watchlist and delete its image.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await _animeDao.deleteAnime(animeId);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Anime deleted')),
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

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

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
            'No Poster',
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit Anime'),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  // Basic Information
                  _buildSectionHeader(context, 'Basic Information'),
                  TextFormField(
                    controller: _titleController,
                    decoration: const InputDecoration(
                      labelText: 'Title *',
                      hintText: 'Enter anime title',
                      prefixIcon: Icon(Icons.title),
                      border: OutlineInputBorder(),
                    ),
                    validator: (val) {
                      if (val == null || val.trim().isEmpty) {
                        return 'Title is required';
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
                          decoration: const InputDecoration(
                            labelText: 'Season *',
                            prefixIcon: Icon(Icons.eco_outlined),
                            border: OutlineInputBorder(),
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
                          decoration: const InputDecoration(
                            labelText: 'Year *',
                            prefixIcon: Icon(Icons.calendar_today),
                            border: OutlineInputBorder(),
                          ),
                          validator: (val) {
                            if (val == null || val.trim().isEmpty) {
                              return 'Year required';
                            }
                            final num = int.tryParse(val.trim());
                            if (num == null || num < 1900 || num > 2100) {
                              return 'Invalid year';
                            }
                            return null;
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // Broadcast
                  _buildSectionHeader(context, 'Broadcast'),
                  DropdownButtonFormField<String?>(
                    initialValue: _selectedDay,
                    decoration: const InputDecoration(
                      labelText: 'Release Day',
                      prefixIcon: Icon(Icons.date_range),
                      border: OutlineInputBorder(),
                    ),
                    items: [
                      const DropdownMenuItem<String?>(
                        value: null,
                        child: Text('Not specified'),
                      ),
                      ...Anime.validDays.map((day) {
                        return DropdownMenuItem<String?>(
                          value: day,
                          child: Text(day),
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
                      labelText: 'Release Time',
                      hintText: 'Select time (e.g. 23:30)',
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

                  // Streaming Platforms
                  _buildSectionHeader(context, 'Streaming Platforms'),
                  PlatformUrlsEditor(
                    entries: _platformEntries,
                    onAddEntry: _addPlatformEntry,
                    onRemoveEntry: _removePlatformEntry,
                  ),
                  const SizedBox(height: 24),

                  // Watchlist
                  _buildSectionHeader(context, 'Watchlist'),
                  if (!_watchlistLoaded)
                    const LinearProgressIndicator()
                  else
                    DropdownButtonFormField<String?>(
                      initialValue: _selectedWatchlistStatus,
                      decoration: const InputDecoration(
                        labelText: 'Status',
                        prefixIcon: Icon(Icons.playlist_add_check),
                        border: OutlineInputBorder(),
                      ),
                      items: [
                        const DropdownMenuItem<String?>(
                          value: null,
                          child: Text('Not in Watchlist'),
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
                  _buildSectionHeader(context, 'Cover'),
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
                                hasImage ? 'Change Image' : 'Select Image',
                              ),
                            ),
                            if (hasImage) ...[
                              const SizedBox(height: 8),
                              OutlinedButton.icon(
                                onPressed: _removeImage,
                                icon: const Icon(Icons.delete_outline, size: 18),
                                label: const Text('Remove Image'),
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
                    child: const Text(
                      'Save Changes',
                      style: TextStyle(fontSize: 16),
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
                    label: const Text('Delete Anime'),
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            ),
    );
  }
}
