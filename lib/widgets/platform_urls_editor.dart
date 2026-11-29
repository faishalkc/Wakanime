import 'package:flutter/material.dart';
import '../models/anime.dart';

/// Holds text controllers for a single Platform + Direct Watch URL pair.
class PlatformEntryControllers {
  final TextEditingController platformController;
  final TextEditingController urlController;

  PlatformEntryControllers({
    String platform = '',
    String url = '',
  })  : platformController = TextEditingController(text: platform),
        urlController = TextEditingController(text: url);

  void dispose() {
    platformController.dispose();
    urlController.dispose();
  }
}

/// Form editor for managing zero or more paired Platform + Watch URL entries.
class PlatformUrlsEditor extends StatelessWidget {
  final List<PlatformEntryControllers> entries;
  final VoidCallback onAddEntry;
  final ValueChanged<int> onRemoveEntry;

  const PlatformUrlsEditor({
    super.key,
    required this.entries,
    required this.onAddEntry,
    required this.onRemoveEntry,
  });

  bool _isDuplicatePlatform(int currentIndex, String value) {
    final normalized = value.trim().toLowerCase();
    if (normalized.isEmpty) return false;
    for (int i = 0; i < entries.length; i++) {
      if (i == currentIndex) continue;
      if (entries[i].platformController.text.trim().toLowerCase() ==
          normalized) {
        return true;
      }
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (entries.isEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Text(
              'No streaming platforms added.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          )
        else
          ...List.generate(entries.length, (index) {
            final entry = entries[index];
            return Card(
              key: ObjectKey(entry),
              elevation: 0,
              margin: const EdgeInsets.only(bottom: 12),
              color: theme.colorScheme.surfaceContainerHighest
                  .withValues(alpha: 0.35),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: BorderSide(
                  color: theme.colorScheme.outlineVariant.withValues(alpha: 0.6),
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 8, 8, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Platform ${index + 1}',
                          style: theme.textTheme.labelMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: theme.colorScheme.primary,
                          ),
                        ),
                        IconButton(
                          onPressed: () => onRemoveEntry(index),
                          icon: const Icon(Icons.close, size: 18),
                          tooltip: 'Remove Platform',
                          visualDensity: VisualDensity.compact,
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    TextFormField(
                      controller: entry.platformController,
                      decoration: const InputDecoration(
                        labelText: 'Platform Name',
                        hintText: 'e.g. Crunchyroll, Netflix Indonesia',
                        prefixIcon: Icon(Icons.tv),
                        border: OutlineInputBorder(),
                        isDense: true,
                      ),
                      validator: (val) {
                        final name = val?.trim() ?? '';
                        final url = entry.urlController.text.trim();
                        if (name.isEmpty && url.isNotEmpty) {
                          return 'Platform name is required when URL is set';
                        }
                        if (_isDuplicatePlatform(index, name)) {
                          return 'Duplicate platform name';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 10),
                    TextFormField(
                      controller: entry.urlController,
                      keyboardType: TextInputType.url,
                      decoration: const InputDecoration(
                        labelText: 'Direct Watch URL',
                        hintText: 'https://...',
                        prefixIcon: Icon(Icons.link),
                        border: OutlineInputBorder(),
                        isDense: true,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
        OutlinedButton.icon(
          onPressed: onAddEntry,
          icon: const Icon(Icons.add),
          label: const Text('Add Platform'),
        ),
      ],
    );
  }

  /// Extracts normalized [PlatformLink] pairs from controller entries.
  static List<PlatformLink> toPlatformLinks(
    List<PlatformEntryControllers> entries,
  ) {
    final links = <PlatformLink>[];
    for (final entry in entries) {
      final platform = entry.platformController.text.trim();
      final url = entry.urlController.text.trim();
      if (platform.isEmpty) continue;
      links.add(PlatformLink(platform: platform, url: url));
    }
    return Anime.normalizePlatformUrls(links);
  }
}
