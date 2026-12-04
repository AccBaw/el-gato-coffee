import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ThemeProvider extends ChangeNotifier {
  static const String _themeKey = 'el_gato_dark_mode';

  final SharedPreferences _preferences;

  bool _isDarkMode;

  ThemeProvider(this._preferences)
    : _isDarkMode = _preferences.getBool(_themeKey) ?? false;

  bool get isDarkMode => _isDarkMode;

  ThemeMode get themeMode {
    return _isDarkMode ? ThemeMode.dark : ThemeMode.light;
  }

  Future<void> toggleTheme() async {
    await setDarkMode(!_isDarkMode);
  }

  Future<void> setDarkMode(bool value) async {
    if (_isDarkMode == value) return;

    _isDarkMode = value;

    notifyListeners();

    await _preferences.setBool(_themeKey, _isDarkMode);
  }
}
