import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class PreferencesService {
  static Future<ThemeMode> loadTheme() async {
    final p = await SharedPreferences.getInstance();
    return ThemeMode.values[p.getInt('themeMode') ?? 0];
  }
  static Future<void> saveTheme(ThemeMode mode) async {
    final p = await SharedPreferences.getInstance();
    await p.setInt('themeMode', mode.index);
  }
}
