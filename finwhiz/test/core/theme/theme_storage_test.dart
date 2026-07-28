import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:finwhiz/core/theme/theme_storage.dart';

void main() {
  group('ThemeStorage Tests', () {
    setUp(() {
      SharedPreferences.setMockInitialValues({});
    });

    test('default theme is light when nothing saved', () async {
      final storage = ThemeStorage();
      final mode = await storage.getThemeMode();
      expect(mode, ThemeMode.light);
    });

    test('save and read dark theme', () async {
      final storage = ThemeStorage();
      await storage.saveThemeMode(ThemeMode.dark);
      final mode = await storage.getThemeMode();
      expect(mode, ThemeMode.dark);
    });

    test('save and read system theme', () async {
      final storage = ThemeStorage();
      await storage.saveThemeMode(ThemeMode.system);
      final mode = await storage.getThemeMode();
      expect(mode, ThemeMode.system);
    });
  });
}
