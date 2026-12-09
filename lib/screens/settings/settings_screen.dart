import 'dart:io';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import '../../database/anime_dao.dart';
import '../../l10n/app_localizations.dart';
import '../../services/timezone_service.dart';
import '../../widgets/timezone_picker_sheet.dart';

class SettingsScreen extends StatefulWidget {
  final ValueNotifier<ThemeMode> themeModeNotifier;
  final ValueNotifier<String> languageModeNotifier;
  final ValueNotifier<String> timezoneModeNotifier;
  final AnimeDao? animeDao;
  final int refreshTick;
  final Future<String?> Function()? appVersionReader;

  const SettingsScreen({
    super.key,
    required this.themeModeNotifier,
    required this.languageModeNotifier,
    required this.timezoneModeNotifier,
    this.animeDao,
    this.refreshTick = 0,
    this.appVersionReader,
  });

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  static const MethodChannel _appInfoChannel =
      MethodChannel('com.faishalkc.wakanime/app_info');

  late final AnimeDao _animeDao = widget.animeDao ?? AnimeDao();

  int _animeCount = 0;
  int _watchlistCount = 0;
  String _appVersion = '';
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    if (!Platform.isAndroid) {
      _appVersion = _formatVersionLabel(_readPubspecVersionSync());
    }
    _loadStats();
    _loadAppVersion();
  }

  @override
  void didUpdateWidget(covariant SettingsScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.refreshTick != oldWidget.refreshTick) {
      _loadStats();
    }
  }

  String? _readPubspecVersionSync() {
    try {
      final file = File('pubspec.yaml');
      if (!file.existsSync()) return null;
      for (final line in file.readAsLinesSync()) {
        final match = RegExp(r'^\s*version:\s*([^\s#+]+)').firstMatch(line);
        if (match != null) {
          return match.group(1);
        }
      }
    } catch (_) {}
    return null;
  }

  String _formatVersionLabel(String? versionName) {
    final trimmed = versionName?.trim();
    if (trimmed == null || trimmed.isEmpty) {
      return '';
    }
    return trimmed.startsWith('v') || trimmed.startsWith('V')
        ? trimmed
        : 'v$trimmed';
  }

  Future<void> _loadAppVersion() async {
    String? rawVersion;
    try {
      rawVersion = widget.appVersionReader != null
          ? await widget.appVersionReader!()
          : await _appInfoChannel.invokeMethod<String>('getAppVersion');
    } catch (_) {
      rawVersion = null;
    }

    if ((rawVersion == null || rawVersion.trim().isEmpty) &&
        !Platform.isAndroid) {
      rawVersion = _readPubspecVersionSync();
    }

    final resolved = _formatVersionLabel(rawVersion);
    if (mounted && resolved != _appVersion) {
      setState(() {
        _appVersion = resolved;
      });
    }
  }

  Future<void> _loadStats() async {
    setState(() {
      _isLoading = true;
    });

    final totalAnime = await _animeDao.countAnime();
    final totalWatchlist = await _animeDao.countWatchlist();

    if (mounted) {
      setState(() {
        _animeCount = totalAnime;
        _watchlistCount = totalWatchlist;
        _isLoading = false;
      });
    }
  }

  Future<void> _updateTheme(ThemeMode mode) async {
    widget.themeModeNotifier.value = mode;

    String modeString;
    switch (mode) {
      case ThemeMode.light:
        modeString = 'light';
        break;
      case ThemeMode.dark:
        modeString = 'dark';
        break;
      case ThemeMode.system:
        modeString = 'system';
        break;
    }

    await _animeDao.setSetting('theme_mode', modeString);
  }

  Future<void> _updateLanguage(String mode) async {
    widget.languageModeNotifier.value = mode;
    await _animeDao.setSetting('language_mode', mode);
  }

  Future<void> _updateTimezone(String mode) async {
    widget.timezoneModeNotifier.value = mode;
    await _animeDao.setSetting('timezone_mode', mode);
  }

  Future<void> _pickManualTimezone() async {
    final currentMode = widget.timezoneModeNotifier.value;
    final initialTz = currentMode == 'system'
        ? TimezoneService.instance.deviceTimezoneId
        : currentMode;

    final picked = await showTimezonePickerSheet(
      context,
      currentTimezone: initialTz,
    );

    if (picked != null && picked.isNotEmpty) {
      await _updateTimezone(picked);
    }
  }

  Future<void> _confirmClearData() async {
    final l10n = AppLocalizations.of(context)!;
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.clearAllDataConfirmTitle),
        content: Text(l10n.clearAllDataConfirmMessage),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l10n.cancelAction),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l10n.clearAllAction),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await _animeDao.clearAllData();
      widget.themeModeNotifier.value = ThemeMode.system;
      widget.languageModeNotifier.value = 'system';
      widget.timezoneModeNotifier.value = 'system';
      await _loadStats();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.allDataCleared)),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    final currentThemeMode = widget.themeModeNotifier.value;
    final currentLanguageMode = widget.languageModeNotifier.value;
    final currentTimezoneMode = widget.timezoneModeNotifier.value;
    final isSystemTimezone = currentTimezoneMode == 'system';
    final manualSubtitle =
        isSystemTimezone ? l10n.selectTimezoneTitle : currentTimezoneMode;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          l10n.navSettings,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                // Appearance Section
                Text(
                  l10n.appearanceSection,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Card(
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                    side: BorderSide(
                      color: theme.colorScheme.outlineVariant.withValues(alpha: 0.4),
                    ),
                  ),
                  child: RadioGroup<ThemeMode>(
                    groupValue: currentThemeMode,
                    onChanged: (val) {
                      if (val != null) _updateTheme(val);
                    },
                    child: Column(
                      children: [
                        RadioListTile<ThemeMode>(
                          title: Text(l10n.systemDefault),
                          subtitle: Text(l10n.followSystemThemeSubtitle),
                          secondary: const Icon(Icons.brightness_auto_outlined),
                          value: ThemeMode.system,
                        ),
                        const Divider(height: 1),
                        RadioListTile<ThemeMode>(
                          title: Text(l10n.lightTheme),
                          secondary: const Icon(Icons.light_mode_outlined),
                          value: ThemeMode.light,
                        ),
                        const Divider(height: 1),
                        RadioListTile<ThemeMode>(
                          title: Text(l10n.darkTheme),
                          secondary: const Icon(Icons.dark_mode_outlined),
                          value: ThemeMode.dark,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                // Language Section
                Text(
                  l10n.languageSection,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Card(
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                    side: BorderSide(
                      color: theme.colorScheme.outlineVariant.withValues(alpha: 0.4),
                    ),
                  ),
                  child: RadioGroup<String>(
                    groupValue: currentLanguageMode,
                    onChanged: (val) {
                      if (val != null) _updateLanguage(val);
                    },
                    child: Column(
                      children: [
                        RadioListTile<String>(
                          title: Text(l10n.systemDefault),
                          subtitle: Text(l10n.followDeviceLanguageSubtitle),
                          secondary: const Icon(Icons.translate),
                          value: 'system',
                        ),
                        const Divider(height: 1),
                        RadioListTile<String>(
                          title: Text(l10n.languageEnglish),
                          secondary: const Icon(Icons.language),
                          value: 'en',
                        ),
                        const Divider(height: 1),
                        RadioListTile<String>(
                          title: Text(l10n.languageIndonesian),
                          secondary: const Icon(Icons.language),
                          value: 'id',
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                // Timezone Section
                Text(
                  l10n.timezoneSection,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Card(
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                    side: BorderSide(
                      color: theme.colorScheme.outlineVariant.withValues(alpha: 0.4),
                    ),
                  ),
                  child: RadioGroup<String>(
                    groupValue: isSystemTimezone ? 'system' : 'manual',
                    onChanged: (val) {
                      if (val == 'system') {
                        _updateTimezone('system');
                      } else if (val == 'manual') {
                        _pickManualTimezone();
                      }
                    },
                    child: Column(
                      children: [
                        ListTile(
                          leading: const Icon(Icons.public),
                          title: Text(l10n.systemDefault),
                          subtitle: Text(l10n.timezoneFollowDeviceSubtitle),
                          trailing: const Radio<String>(value: 'system'),
                          onTap: () => _updateTimezone('system'),
                        ),
                        const Divider(height: 1),
                        ListTile(
                          leading: const Icon(Icons.schedule),
                          title: Text(l10n.timezoneManual),
                          subtitle: Text(manualSubtitle),
                          trailing: const Radio<String>(value: 'manual'),
                          onTap: _pickManualTimezone,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                // Database Statistics
                Text(
                  l10n.databaseStatsSection,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Card(
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                    side: BorderSide(
                      color: theme.colorScheme.outlineVariant.withValues(alpha: 0.4),
                    ),
                  ),
                  child: Column(
                    children: [
                      ListTile(
                        leading: Icon(Icons.movie_outlined, color: theme.colorScheme.primary),
                        title: Text(l10n.totalAnimeStored),
                        trailing: Text(
                          '$_animeCount',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const Divider(height: 1),
                      ListTile(
                        leading: Icon(Icons.playlist_add_check, color: theme.colorScheme.primary),
                        title: Text(l10n.watchlistEntries),
                        trailing: Text(
                          '$_watchlistCount',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // Data Management
                Text(
                  l10n.dataManagementSection,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Card(
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                    side: BorderSide(
                      color: theme.colorScheme.outlineVariant.withValues(alpha: 0.4),
                    ),
                  ),
                  child: ListTile(
                    leading: const Icon(Icons.delete_forever, color: Colors.red),
                    title: Text(
                      l10n.clearAllData,
                      style: const TextStyle(color: Colors.red),
                    ),
                    subtitle: Text(l10n.clearAllDataSubtitle),
                    onTap: _confirmClearData,
                  ),
                ),
                const SizedBox(height: 24),

                // About Wakanime
                Text(
                  l10n.aboutSection,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Card(
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                    side: BorderSide(
                      color: theme.colorScheme.outlineVariant.withValues(alpha: 0.4),
                    ),
                  ),
                  child: Column(
                    children: [
                      ListTile(
                        leading: Icon(Icons.info_outline, color: theme.colorScheme.primary),
                        title: Text(l10n.appTitle),
                        subtitle: Text(l10n.appSubtitle),
                        trailing: Text(
                          _appVersion,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }
}
