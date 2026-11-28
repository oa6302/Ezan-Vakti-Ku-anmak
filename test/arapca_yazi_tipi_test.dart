// Tum Arapca metinler Gunun Vecizesi ile ayni yazi tipini (varsayilan Rika) kullanir.
import 'package:flutter_test/flutter_test.dart';
import 'package:nur_pusulasi/app/app_settings.dart';
import 'package:nur_pusulasi/app/arabic_fonts.dart';
import 'package:nur_pusulasi/app/settings_service.dart';
import 'package:nur_pusulasi/features/hazine/dua/dua_okuma_page.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('Ilk acilista Rika; eski matbu tercihi bir kez Rika olur', () async {
    SharedPreferences.setMockInitialValues({'arabic_font_style': 'matbu'});
    await SettingsService.loadAll();
    expect(ArabicFonts.aktif(), ArabicFonts.rika);
    expect(arapcaYaziTipi(), ArabicFonts.rika);
  });

  test('Gecisten sonra kullanici Matbu secerse her yerde Matbu', () async {
    await SettingsService.saveFontStyle('matbu');
    await SettingsService.loadAll();
    expect(ArabicFonts.aktif(), ArabicFonts.matbu);
    await SettingsService.saveFontStyle('rika');
    expect(AppSettings.instance.fontStyle.value, 'rika');
  });
}
