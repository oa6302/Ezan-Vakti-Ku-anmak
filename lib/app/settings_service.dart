import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'app_settings.dart';

class SettingsService {
  static const _keyLocale = 'app_locale';
  static const _keyFontStyle = 'arabic_font_style';
  static const _keyRikaGecis = 'arabic_font_rika_gecis_v1';

  static Future<void> loadAll() async {
    final prefs = await SharedPreferences.getInstance();
    final code = prefs.getString(_keyLocale) ?? 'tr';
    // Tek seferlik gecis: tum Arapca metinler Rika hattina alinir.
    if (!(prefs.getBool(_keyRikaGecis) ?? false)) {
      await prefs.setString(_keyFontStyle, 'rika');
      await prefs.setBool(_keyRikaGecis, true);
    }
    final font = prefs.getString(_keyFontStyle) ?? 'rika';
    AppSettings.instance.locale.value = Locale(code);
    AppSettings.instance.fontStyle.value = font;
  }

  static Future<void> saveLocale(String code) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyLocale, code);
    AppSettings.instance.locale.value = Locale(code);
  }

  static Future<void> saveFontStyle(String style) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyFontStyle, style);
    AppSettings.instance.fontStyle.value = style;
  }
}
