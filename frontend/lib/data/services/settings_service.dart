import 'package:shared_preferences/shared_preferences.dart';
import '../../core/constants/app_constants.dart';
import 'package:flutter/foundation.dart';

/// Persistance des préférences utilisateur via SharedPreferences
class SettingsService {
  static final ValueNotifier<bool> darkModeNotifier = ValueNotifier(true);
  static const _keyServerUrl   = 'server_url';
  static const _keySourceLang  = 'source_lang';
  static const _keyTargetLang  = 'target_lang';
  static const _keyAutoScroll  = 'auto_scroll';
  static const _keyDarkMode    = 'dark_mode';

  final SharedPreferences _prefs;

  SettingsService._(this._prefs);

  static Future<SettingsService> create() async {
    final prefs = await SharedPreferences.getInstance();
    final service = SettingsService._(prefs);
    darkModeNotifier.value = service.darkMode;
    return service;
  }

  String get serverUrl =>
      _prefs.getString(_keyServerUrl) ?? AppConstants.backendBaseUrl;
  Future<void> setServerUrl(String v) => _prefs.setString(_keyServerUrl, v);

  String get sourceLang => _prefs.getString(_keySourceLang) ?? 'en';
  Future<void> setSourceLang(String v) => _prefs.setString(_keySourceLang, v);

  String get targetLang => _prefs.getString(_keyTargetLang) ?? 'fr';
  Future<void> setTargetLang(String v) => _prefs.setString(_keyTargetLang, v);

  bool get autoScroll => _prefs.getBool(_keyAutoScroll) ?? false;
  Future<void> setAutoScroll(bool v) => _prefs.setBool(_keyAutoScroll, v);

  bool get darkMode => _prefs.getBool(_keyDarkMode) ?? true; // Dark par défaut
  Future<void> setDarkMode(bool v) async {
    await _prefs.setBool(_keyDarkMode, v);
    darkModeNotifier.value = v;
  }
}
