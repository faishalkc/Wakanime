import 'package:material_ui/material_ui.dart';
import '../l10n/app_localizations.dart';
import '../services/timezone_service.dart';

/// Opens a searchable mobile bottom sheet for picking an IANA timezone.
/// Returns `''` if the user explicitly clears the timezone (when [allowClear] is true),
/// returns the selected IANA timezone string, or returns `null` if dismissed.
Future<String?> showTimezonePickerSheet(
  BuildContext context, {
  String? currentTimezone,
  bool allowClear = false,
}) {
  return showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (ctx) => _TimezonePickerContent(
      currentTimezone: currentTimezone,
      allowClear: allowClear,
    ),
  );
}

class _TimezonePickerContent extends StatefulWidget {
  final String? currentTimezone;
  final bool allowClear;

  const _TimezonePickerContent({
    this.currentTimezone,
    required this.allowClear,
  });

  @override
  State<_TimezonePickerContent> createState() => _TimezonePickerContentState();
}

class _TimezonePickerContentState extends State<_TimezonePickerContent> {
  final _searchController = TextEditingController();
  String _query = '';
  late final List<String> _allZones;

  @override
  void initState() {
    super.initState();
    _allZones = TimezoneService.instance.availableTimezones;
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final trimmed = _query.trim().toLowerCase();
    final filtered = trimmed.isEmpty
        ? _allZones
        : _allZones
            .where((z) => z.toLowerCase().contains(trimmed))
            .toList();

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.75,
      minChildSize: 0.45,
      maxChildSize: 0.92,
      builder: (context, scrollController) {
        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    l10n.selectTimezoneTitle,
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _searchController,
                    onChanged: (val) => setState(() => _query = val),
                    decoration: InputDecoration(
                      hintText: l10n.searchTimezoneHint,
                      prefixIcon: const Icon(Icons.search),
                      suffixIcon: _query.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear),
                              tooltip: l10n.clearSearchTooltip,
                              onPressed: () {
                                _searchController.clear();
                                setState(() => _query = '');
                              },
                            )
                          : null,
                      filled: true,
                      fillColor: theme.colorScheme.surfaceContainerHighest
                          .withValues(alpha: 0.45),
                      isDense: true,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            if (widget.allowClear && trimmed.isEmpty) ...[
              ListTile(
                leading: const Icon(Icons.clear_all),
                title: Text(l10n.notSpecified),
                selected: widget.currentTimezone == null,
                onTap: () => Navigator.pop(context, ''),
              ),
              const Divider(height: 1),
            ],
            Expanded(
              child: filtered.isEmpty
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Text(
                          l10n.noTimezoneFound,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                    )
                  : ListView.builder(
                      controller: scrollController,
                      itemCount: filtered.length,
                      itemBuilder: (context, index) {
                        final zone = filtered[index];
                        final offset =
                            TimezoneService.instance.formatUtcOffset(zone);
                        final isSelected = zone == widget.currentTimezone;
                        return ListTile(
                          title: Text(zone),
                          subtitle: Text(offset),
                          trailing: isSelected
                              ? Icon(
                                  Icons.check,
                                  color: theme.colorScheme.primary,
                                )
                              : null,
                          selected: isSelected,
                          onTap: () => Navigator.pop(context, zone),
                        );
                      },
                    ),
            ),
          ],
        );
      },
    );
  }
}
