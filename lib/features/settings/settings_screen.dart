import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'settings_provider.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final notifier = ref.read(settingsProvider.notifier);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
      ),
      body: ListView(
        children: [
          // Appearance section
          _SectionHeader(title: 'Appearance'),
          ListTile(
            leading: const Icon(Icons.palette),
            title: const Text('Theme'),
            subtitle: Text(_getThemeName(settings.themeMode)),
            onTap: () => _showThemeDialog(context, settings, notifier),
          ),
          ListTile(
            leading: const Icon(Icons.language),
            title: const Text('Language'),
            subtitle: Text(_getLocaleName(settings.locale)),
            onTap: () => _showLanguageDialog(context, settings, notifier),
          ),

          const Divider(),

          // Editor section
          _SectionHeader(title: 'Editor'),
          ListTile(
            leading: const Icon(Icons.format_size),
            title: const Text('Font Size'),
            subtitle: Text('${settings.fontSize.toInt()} pt'),
            onTap: () => _showFontSizeDialog(context, settings, notifier),
          ),
          SwitchListTile(
            secondary: const Icon(Icons.format_list_numbered),
            title: const Text('Show Line Numbers'),
            value: settings.showLineNumbers,
            onChanged: notifier.setShowLineNumbers,
          ),

          const Divider(),

          // Auto-save section
          _SectionHeader(title: 'Auto-save'),
          SwitchListTile(
            secondary: const Icon(Icons.save),
            title: const Text('Enable Auto-save'),
            subtitle: const Text('Automatically save changes'),
            value: settings.autoSave,
            onChanged: notifier.setAutoSave,
          ),
          if (settings.autoSave)
            ListTile(
              leading: const Icon(Icons.timer),
              title: const Text('Auto-save Interval'),
              subtitle: Text('${settings.autoSaveInterval} seconds'),
              onTap: () =>
                  _showAutoSaveIntervalDialog(context, settings, notifier),
            ),

          const Divider(),

          // About section
          _SectionHeader(title: 'About'),
          ListTile(
            leading: const Icon(Icons.info),
            title: const Text('Version'),
            subtitle: const Text('1.0.0'),
          ),
          ListTile(
            leading: const Icon(Icons.restore),
            title: const Text('Reset to Defaults'),
            onTap: () => _showResetDialog(context, notifier),
          ),
        ],
      ),
    );
  }

  String _getThemeName(ThemeMode mode) {
    switch (mode) {
      case ThemeMode.system:
        return 'System';
      case ThemeMode.light:
        return 'Light';
      case ThemeMode.dark:
        return 'Dark';
    }
  }

  String _getLocaleName(Locale locale) {
    switch (locale.languageCode) {
      case 'ko':
        return '한국어';
      case 'en':
        return 'English';
      default:
        return locale.languageCode;
    }
  }

  void _showThemeDialog(
    BuildContext context,
    AppSettings settings,
    SettingsNotifier notifier,
  ) {
    showDialog(
      context: context,
      builder: (context) => SimpleDialog(
        title: const Text('Theme'),
        children: ThemeMode.values.map((mode) {
          return RadioListTile<ThemeMode>(
            title: Text(_getThemeName(mode)),
            value: mode,
            groupValue: settings.themeMode,
            onChanged: (value) {
              if (value != null) {
                notifier.setThemeMode(value);
                Navigator.pop(context);
              }
            },
          );
        }).toList(),
      ),
    );
  }

  void _showLanguageDialog(
    BuildContext context,
    AppSettings settings,
    SettingsNotifier notifier,
  ) {
    final locales = [
      const Locale('ko', 'KR'),
      const Locale('en', 'US'),
    ];

    showDialog(
      context: context,
      builder: (context) => SimpleDialog(
        title: const Text('Language'),
        children: locales.map((locale) {
          return RadioListTile<Locale>(
            title: Text(_getLocaleName(locale)),
            value: locale,
            groupValue: settings.locale,
            onChanged: (value) {
              if (value != null) {
                notifier.setLocale(value);
                Navigator.pop(context);
              }
            },
          );
        }).toList(),
      ),
    );
  }

  void _showFontSizeDialog(
    BuildContext context,
    AppSettings settings,
    SettingsNotifier notifier,
  ) {
    double tempSize = settings.fontSize;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Font Size'),
        content: StatefulBuilder(
          builder: (context, setState) {
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '${tempSize.toInt()} pt',
                  style: const TextStyle(fontSize: 24),
                ),
                Slider(
                  value: tempSize,
                  min: 10,
                  max: 24,
                  divisions: 14,
                  onChanged: (value) {
                    setState(() => tempSize = value);
                  },
                ),
              ],
            );
          },
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              notifier.setFontSize(tempSize);
              Navigator.pop(context);
            },
            child: const Text('Apply'),
          ),
        ],
      ),
    );
  }

  void _showAutoSaveIntervalDialog(
    BuildContext context,
    AppSettings settings,
    SettingsNotifier notifier,
  ) {
    final intervals = [30, 60, 120, 300, 600];

    showDialog(
      context: context,
      builder: (context) => SimpleDialog(
        title: const Text('Auto-save Interval'),
        children: intervals.map((seconds) {
          final label = seconds < 60
              ? '$seconds seconds'
              : '${seconds ~/ 60} minute${seconds >= 120 ? "s" : ""}';
          return RadioListTile<int>(
            title: Text(label),
            value: seconds,
            groupValue: settings.autoSaveInterval,
            onChanged: (value) {
              if (value != null) {
                notifier.setAutoSaveInterval(value);
                Navigator.pop(context);
              }
            },
          );
        }).toList(),
      ),
    );
  }

  void _showResetDialog(BuildContext context, SettingsNotifier notifier) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reset Settings'),
        content: const Text(
          'Are you sure you want to reset all settings to their defaults?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              notifier.resetToDefaults();
              Navigator.pop(context);
            },
            child: const Text('Reset'),
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;

  const _SectionHeader({required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Text(
        title,
        style: Theme.of(context).textTheme.titleSmall?.copyWith(
              color: Theme.of(context).colorScheme.primary,
              fontWeight: FontWeight.bold,
            ),
      ),
    );
  }
}
