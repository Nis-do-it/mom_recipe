import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Remembers the dark-mode choice between app launches.
class SettingsStorage extends ChangeNotifier {
  SettingsStorage._();
  static final SettingsStorage instance = SettingsStorage._();

  static const String _darkKey = 'dark_mode';

  // Until the user chooses, follow the phone's own setting.
  ThemeMode _themeMode = ThemeMode.system;
  ThemeMode get themeMode => _themeMode;

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final dark = prefs.getBool(_darkKey);
    if (dark != null) {
      _themeMode = dark ? ThemeMode.dark : ThemeMode.light;
    }
  }

  Future<void> setDarkMode(bool dark) async {
    _themeMode = dark ? ThemeMode.dark : ThemeMode.light;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_darkKey, dark);
  }
}
