import 'package:flutter/material.dart';
import '../theme/theme_storage.dart';

class ThemeProvider with ChangeNotifier {
  ThemeProvider({ThemeStorage? storage})
      : _storage = storage ?? ThemeStorage.instance {
    _loadTheme();
  }

  final ThemeStorage _storage;
  ThemeMode _themeMode = ThemeMode.light;

  ThemeMode get themeMode => _themeMode;

  bool get isDarkMode => _themeMode == ThemeMode.dark;

  Future<void> _loadTheme() async {
    _themeMode = await _storage.getThemeMode();
    notifyListeners();
  }

  void toggleTheme() {
    _themeMode = _themeMode == ThemeMode.light ? ThemeMode.dark : ThemeMode.light;
    _storage.saveThemeMode(_themeMode);
    notifyListeners();
  }

  void setThemeMode(ThemeMode mode) {
    if (_themeMode != mode) {
      _themeMode = mode;
      _storage.saveThemeMode(_themeMode);
      notifyListeners();
    }
  }
}
