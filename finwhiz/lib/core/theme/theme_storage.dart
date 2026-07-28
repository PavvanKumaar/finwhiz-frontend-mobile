import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ThemeStorage {
  ThemeStorage({SharedPreferences? preferences}) : _preferences = preferences;
  static final ThemeStorage instance = ThemeStorage();

  SharedPreferences? _preferences;
  static const _themeKey = 'app_theme_mode';

  Future<SharedPreferences> get _prefs async =>
      _preferences ??= await SharedPreferences.getInstance();

  Future<void> saveThemeMode(ThemeMode mode) async {
    final prefs = await _prefs;
    await prefs.setString(_themeKey, mode.name);
  }

  Future<ThemeMode> getThemeMode() async {
    final prefs = await _prefs;
    final str = prefs.getString(_themeKey);
    if (str == ThemeMode.dark.name) return ThemeMode.dark;
    if (str == ThemeMode.system.name) return ThemeMode.system;
    return ThemeMode.light;
  }
}
