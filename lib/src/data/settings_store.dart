import 'package:shared_preferences/shared_preferences.dart';

import '../i18n/strings.dart';

class AppSettings {
  const AppSettings({
    required this.interfaceLanguage,
    required this.reportLanguage,
    required this.appLockEnabled,
  });

  final AppLanguage interfaceLanguage;
  final AppLanguage reportLanguage;
  final bool appLockEnabled;

  AppSettings copyWith({
    AppLanguage? interfaceLanguage,
    AppLanguage? reportLanguage,
    bool? appLockEnabled,
  }) {
    return AppSettings(
      interfaceLanguage: interfaceLanguage ?? this.interfaceLanguage,
      reportLanguage: reportLanguage ?? this.reportLanguage,
      appLockEnabled: appLockEnabled ?? this.appLockEnabled,
    );
  }
}

class SettingsStore {
  static const _interfaceLanguageKey = 'interface_language';
  static const _reportLanguageKey = 'report_language';
  static const _appLockEnabledKey = 'app_lock_enabled';

  Future<AppSettings> load() async {
    final prefs = await SharedPreferences.getInstance();
    return AppSettings(
      interfaceLanguage: AppLanguage.fromCode(
        prefs.getString(_interfaceLanguageKey),
      ),
      reportLanguage: AppLanguage.fromCode(prefs.getString(_reportLanguageKey)),
      appLockEnabled: prefs.getBool(_appLockEnabledKey) ?? false,
    );
  }

  Future<void> save(AppSettings settings) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _interfaceLanguageKey,
      settings.interfaceLanguage.code,
    );
    await prefs.setString(_reportLanguageKey, settings.reportLanguage.code);
    await prefs.setBool(_appLockEnabledKey, settings.appLockEnabled);
  }
}
