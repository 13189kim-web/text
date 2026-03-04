import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppSettings {
  final ThemeMode themeMode;
  final Locale locale;
  final double fontSize;
  final String fontFamily;
  final bool showLineNumbers;
  final bool autoSave;
  final int autoSaveInterval;

  const AppSettings({
    this.themeMode = ThemeMode.system,
    this.locale = const Locale('ko', 'KR'),
    this.fontSize = 14.0,
    this.fontFamily = 'Noto Sans Mono',
    this.showLineNumbers = true,
    this.autoSave = false,
    this.autoSaveInterval = 60,
  });

  AppSettings copyWith({
    ThemeMode? themeMode,
    Locale? locale,
    double? fontSize,
    String? fontFamily,
    bool? showLineNumbers,
    bool? autoSave,
    int? autoSaveInterval,
  }) {
    return AppSettings(
      themeMode: themeMode ?? this.themeMode,
      locale: locale ?? this.locale,
      fontSize: fontSize ?? this.fontSize,
      fontFamily: fontFamily ?? this.fontFamily,
      showLineNumbers: showLineNumbers ?? this.showLineNumbers,
      autoSave: autoSave ?? this.autoSave,
      autoSaveInterval: autoSaveInterval ?? this.autoSaveInterval,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'themeMode': themeMode.index,
      'locale': '${locale.languageCode}_${locale.countryCode}',
      'fontSize': fontSize,
      'fontFamily': fontFamily,
      'showLineNumbers': showLineNumbers,
      'autoSave': autoSave,
      'autoSaveInterval': autoSaveInterval,
    };
  }

  factory AppSettings.fromJson(Map<String, dynamic> json) {
    final localeParts = (json['locale'] as String?)?.split('_') ?? ['ko', 'KR'];
    return AppSettings(
      themeMode: ThemeMode.values[json['themeMode'] as int? ?? 0],
      locale: Locale(localeParts[0], localeParts.length > 1 ? localeParts[1] : null),
      fontSize: (json['fontSize'] as num?)?.toDouble() ?? 14.0,
      fontFamily: json['fontFamily'] as String? ?? 'Noto Sans Mono',
      showLineNumbers: json['showLineNumbers'] as bool? ?? true,
      autoSave: json['autoSave'] as bool? ?? false,
      autoSaveInterval: json['autoSaveInterval'] as int? ?? 60,
    );
  }
}

class SettingsNotifier extends StateNotifier<AppSettings> {
  final SharedPreferences _prefs;

  SettingsNotifier(this._prefs) : super(const AppSettings()) {
    _loadSettings();
  }

  static const _keyPrefix = 'settings_';

  void _loadSettings() {
    try {
      state = AppSettings(
        themeMode: ThemeMode.values[_prefs.getInt('${_keyPrefix}themeMode') ?? 0],
        locale: Locale(
          _prefs.getString('${_keyPrefix}localeLanguage') ?? 'ko',
          _prefs.getString('${_keyPrefix}localeCountry') ?? 'KR',
        ),
        fontSize: _prefs.getDouble('${_keyPrefix}fontSize') ?? 14.0,
        fontFamily: _prefs.getString('${_keyPrefix}fontFamily') ?? 'Noto Sans Mono',
        showLineNumbers: _prefs.getBool('${_keyPrefix}showLineNumbers') ?? true,
        autoSave: _prefs.getBool('${_keyPrefix}autoSave') ?? false,
        autoSaveInterval: _prefs.getInt('${_keyPrefix}autoSaveInterval') ?? 60,
      );
    } catch (e) {
      state = const AppSettings();
    }
  }

  Future<void> _saveSettings() async {
    await _prefs.setInt('${_keyPrefix}themeMode', state.themeMode.index);
    await _prefs.setString('${_keyPrefix}localeLanguage', state.locale.languageCode);
    await _prefs.setString('${_keyPrefix}localeCountry', state.locale.countryCode ?? 'KR');
    await _prefs.setDouble('${_keyPrefix}fontSize', state.fontSize);
    await _prefs.setString('${_keyPrefix}fontFamily', state.fontFamily);
    await _prefs.setBool('${_keyPrefix}showLineNumbers', state.showLineNumbers);
    await _prefs.setBool('${_keyPrefix}autoSave', state.autoSave);
    await _prefs.setInt('${_keyPrefix}autoSaveInterval', state.autoSaveInterval);
  }

  void setThemeMode(ThemeMode mode) {
    state = state.copyWith(themeMode: mode);
    _saveSettings();
  }

  void setLocale(Locale locale) {
    state = state.copyWith(locale: locale);
    _saveSettings();
  }

  void setFontSize(double size) {
    state = state.copyWith(fontSize: size);
    _saveSettings();
  }

  void setFontFamily(String family) {
    state = state.copyWith(fontFamily: family);
    _saveSettings();
  }

  void setShowLineNumbers(bool show) {
    state = state.copyWith(showLineNumbers: show);
    _saveSettings();
  }

  void setAutoSave(bool enabled) {
    state = state.copyWith(autoSave: enabled);
    _saveSettings();
  }

  void setAutoSaveInterval(int seconds) {
    state = state.copyWith(autoSaveInterval: seconds);
    _saveSettings();
  }

  void resetToDefaults() {
    state = const AppSettings();
    _saveSettings();
  }
}

final sharedPreferencesProvider = FutureProvider<SharedPreferences>((ref) {
  return SharedPreferences.getInstance();
});

final settingsProvider =
    StateNotifierProvider<SettingsNotifier, AppSettings>((ref) {
  final prefs = ref.watch(sharedPreferencesProvider).valueOrNull;
  if (prefs == null) {
    return SettingsNotifier(SharedPreferencesStub());
  }
  return SettingsNotifier(prefs);
});

// Stub for initial load
class SharedPreferencesStub implements SharedPreferences {
  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}
