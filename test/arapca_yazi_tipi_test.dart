// Uygulama acildiginda tum Arapca metinler (ve widget'lar) Matbu hatla yazilir.
import 'package:flutter_test/flutter_test.dart';
import 'package:nur_pusulasi/app/arabic_fonts.dart';
import 'package:nur_pusulasi/app/settings_service.dart';
import 'package:nur_pusulasi/features/hazine/dua/dua_okuma_page.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('Acilista her zaman Matbu; eski Rika tercihi de Matbu olur', () async {
    SharedPreferences.setMockInitialValues({'arabic_font_style': 'rika'});
    await SettingsService.loadAll();
    expect(ArabicFonts.aktif(), ArabicFonts.matbu);
    expect(arapcaYaziTipi(), ArabicFonts.matbu);
    // Widget'lar ayni tercihi okur.
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('arabic_font_style'), 'matbu');
  });

  test('Tercih olmasa da Matbu', () async {
    SharedPreferences.setMockInitialValues({});
    await SettingsService.loadAll();
    expect(ArabicFonts.aktif(), ArabicFonts.matbu);
  });
}
