// Gunun ayeti, hadisi ve duasi kartlarda kullanici dostu olsun diye kisa
// kayitlardan secilir (ContentService.kartSiniri).
import 'package:flutter_test/flutter_test.dart';
import 'package:nur_pusulasi/app/content_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    SharedPreferences.setMockInitialValues({});
    await ContentService.instance.load();
  });

  test('Yil boyunca ayet, hadis ve dua kisa kayitlardan secilir', () {
    final cs = ContentService.instance;
    for (final tur in [ContentType.ayet, ContentType.hadis, ContentType.dua]) {
      final havuz = cs.getPool(tur);
      final kisa = havuz.where((i) => ContentService.kartaSigar(tur, i));
      expect(kisa.length, greaterThanOrEqualTo(30), reason: tur.name);
      final gorulen = <String>{};
      for (var g = 0; g < 365; g++) {
        final k = cs.otomatikGunlukKayit(tur, DateTime(2026, 1, 1 + g))!;
        expect(ContentService.kartaSigar(tur, k), isTrue,
            reason: '${tur.name} gun $g');
        gorulen.add(k.id);
      }
      // Kisa kayitlar arasinda donulur (her gun ayni kayit gelmez)
      expect(gorulen.length, greaterThan(100), reason: tur.name);
    }
  });

  test('Sinir: uzun metin kartaSigar degil', () {
    final uzun = 'a' * 400;
    expect(ContentService.kisaMi(ContentType.hadis, [uzun]), isFalse);
    expect(ContentService.kisaMi(ContentType.hadis, ['kisa']), isTrue);
    expect(ContentService.kisaMi(ContentType.vecize, [uzun]), isTrue);
  });
}
