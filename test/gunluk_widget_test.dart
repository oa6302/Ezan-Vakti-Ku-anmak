// Ana ekran widget'lari: dua, vecize, kissa, risale ana sayfa kartlariyla ayni.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:nur_pusulasi/app/content_service.dart';
import 'package:nur_pusulasi/app/widget_sync_service.dart';
import 'package:nur_pusulasi/data/islami_kissalar.dart';
import 'package:nur_pusulasi/features/hazine/dua/dua_gorunum.dart';
import 'package:nur_pusulasi/features/home/widgets/v2/kissa_365_card.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _turler = ['ayet', 'dua', 'vecize', 'kissa', 'risale'];

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await ContentService.instance.load();
    await kissalariYukle();
  });

  test('Widget icerigi ana sayfa kartlariyla ayni kayit', () {
    final gun = DateTime(2026, 12, 3, 12);
    final m = WidgetSyncService.gununIcerikleri(gun);
    String k(String s) => WidgetSyncService.kisalt(s);
    ContentItem havuz(ContentType t) =>
        ContentService.instance.getDailyPoolItem(t, gun)!;

    expect(m.keys, containsAll(_turler));
    final dua = DuaGorunum.icerikten(havuz(ContentType.dua));
    expect(m['dua']!['metin'], k(dua.anlam));
    // Kitaptaki dualarin yalniz Turkcesi var; Arapca uydurulmaz
    expect(m['dua']!['arapca'], dua.arapca);
    expect(m['vecize']!['metin'], k(havuz(ContentType.vecize).icerik));
    expect(m['kissa']!['baslik'], gununKissasi(gun)!.baslik);
    expect(m['kissa']!['metin'], k(gununKissasi(gun)!.baslangic));
    expect(m['risale']!['metin'], k(havuz(ContentType.risale).icerik));
  });

  test('14 gunluk paket: her gun dolu, gunler farkli, JSON olur', () {
    final p = WidgetSyncService.gunlukPaket(DateTime(2026, 12, 25, 23, 50));
    expect(p.length, 14);
    expect(p.keys.first, '2026-12-25');
    expect(p.keys.last, '2027-01-07');
    for (final g in p.values) {
      for (final t in _turler) {
        expect(g[t]!['metin']!.trim(), isNotEmpty, reason: t);
      }
    }
    expect(p.values.map((g) => g['vecize']!['metin']).toSet().length, 14);
    expect((jsonDecode(jsonEncode(p)) as Map).length, 14);
  });

  test('Uzun metin kelime sinirinda kisalir', () {
    final s = WidgetSyncService.kisalt('kelime ' * 200);
    expect(s.length, lessThanOrEqualTo(421));
    expect(s.endsWith('kelime…'), isTrue);
    expect(WidgetSyncService.kisalt('kısa  metin'), 'kısa metin');
  });

  // RemoteViews duz <View> kabul etmez; widget hic yuklenmez.
  test('Widget yerlesimlerinde izinsiz <View> yok', () {
    final kok = Directory('android/app/src/main/res/layout');
    for (final f in kok.listSync().whereType<File>()) {
      if (!f.path.contains('widget_')) continue;
      expect(f.readAsStringSync(), isNot(matches(RegExp(r'<View\b'))),
          reason: f.path);
    }
  });

  test('Her widget manifestte kayitli', () {
    final m =
        File('android/app/src/main/AndroidManifest.xml').readAsStringSync();
    for (final t in ['Verse', 'Dua', 'Vecize', 'Kissa', 'Risale']) {
      expect(m, contains('.Daily${t}WidgetProvider'));
    }
  });
}
