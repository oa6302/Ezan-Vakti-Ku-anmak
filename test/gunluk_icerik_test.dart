// 365 gunluk ayet ve hadis listeleri: eksiksiz, benzersiz, kaynakli ve uygulamada kullaniliyor.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:nur_pusulasi/app/content_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

List<Map<String, dynamic>> _oku(String p) =>
    (jsonDecode(File(p).readAsStringSync()) as List)
        .map((e) => Map<String, dynamic>.from(e as Map))
        .toList();

final _arap = RegExp(r'[؀-ۿ]');

void main() {
  final ayetler = _oku('assets/content/gunluk_ayetler.json');
  final hadisler = _oku('assets/content/gunluk_hadisler.json');

  test('365 ayet: gun sirasi, benzersiz, Arapca + meal + kaynak', () {
    expect(ayetler.length, 365);
    expect(ayetler.map((a) => a['gun']).toList(),
        List.generate(365, (i) => i + 1));
    // Kitap bazi ayetleri farkli konularda tekrar verir
    expect(ayetler.map((a) => a['anahtar']).toSet().length, greaterThan(300));
    for (final a in ayetler) {
      expect(_arap.hasMatch(a['arapca'] as String), isTrue,
          reason: '${a['anahtar']}');
      // Kisa ayetlerin meali de kisadir (or. 90:13); bos/kesik meal yakalanir
      expect((a['meal'] as String).length, greaterThan(10));
      expect(a['meal'], isNot(matches(RegExp(r'[Tt]anr[ıi]'))),
          reason: '${a['anahtar']}: ilâh yerine tanrı yazılmaz');
      expect(a['kaynak'], matches(RegExp(r', \d+/\d+(-\d+)?$')));
      // Kart etiketi: sure adi + ayet numarasi (meal adi yazilmaz)
      expect(
          a['etiket'],
          matches(RegExp('^${RegExp.escape(a['sure'] as String)} Sûresi, '
              '${a['ayetNo']}(-\\d+)?\\. Ayet\$')));
      expect(a['metinKaynagi'], contains('Din Görevlisi ile 365 Gün'));
    }
  });

  test('365 hadis: gun sirasi, benzersiz numara, metin + kaynak + sihhat', () {
    expect(hadisler.length, 365);
    expect(hadisler.map((h) => h['gun']).toList(),
        List.generate(365, (i) => i + 1));
    expect(hadisler.map((h) => h['numara']).toSet().length, 365);
    for (final h in hadisler) {
      expect((h['metin'] as String).length, greaterThan(15));
      // Ravi zinciri yazilmaz; ravili hali ayrica saklanir
      expect(h['raviliMetin'], isNotEmpty);
      expect(h['metin'], isNot(startsWith('Ebû Hüreyre')));
      expect(h['metin'], isNot(contains('rivayet edildiğine göre')));
      expect((h['kaynak'] as String).trim(), isNotEmpty);
      expect((h['sihhat'] as String).trim(), isNotEmpty);
    }
  });

  test('Gunluk dualar: Din Gorevlisi ile 365 Gun, her gun bir dua', () {
    final dualar = _oku('assets/content/gunluk_dualar.json');
    expect(dualar.length, 365);
    expect(
        dualar.map((d) => d['gun']).toList(), List.generate(365, (i) => i + 1));
    for (final d in dualar) {
      final ad = '${d['gun']} ${d['kaynak']}';
      expect((d['anlam'] as String).length, greaterThan(15), reason: ad);
      expect((d['kaynak'] as String).trim(), isNotEmpty, reason: ad);
      expect(d['metinKaynagi'], contains('Din Görevlisi ile 365 Gün'));
      // Kitapta duanin Arapcasi yok; uydurulmaz
      expect(d['arapca'], isEmpty, reason: ad);
      expect(d['anlam'], isNot(matches(RegExp('Ã|Ä±|Å|â€|�'))), reason: ad);
    }
  });

  test('Dua Hazinesi hadis dualari: tam Arapca + okunus, ara- nushasindan', () {
    final dualar = _oku('assets/content/dua_hazinesi.json')
        .where((d) => (d['id'] as String).startsWith('dua_h'))
        .toList();
    expect(dualar.length, greaterThanOrEqualTo(170));
    expect(dualar.map((d) => d['anlam']).toSet().length, dualar.length);
    for (final d in dualar) {
      final ad = '${d['id']} ${d['kaynak']}';
      final arapca = d['arapca'] as String;
      final okunus = d['okunus'] as String;
      expect(_arap.hasMatch(arapca), isTrue, reason: ad);
      expect(RegExp(r'[ً-ْ]').hasMatch(arapca), isTrue, reason: ad);
      for (final m in [arapca, okunus, d['anlam'] as String]) {
        expect(m.trim(), isNot(matches(RegExp(r'(\.\.\.|…)$'))), reason: ad);
        expect(m, isNot(matches(RegExp('Ã|Ä±|Å|â€|�'))), reason: ad);
      }
      expect(d['anlam'], isNot(matches(RegExp(r'[Tt]anr[ıi]'))), reason: ad);
      expect(okunus.length, greaterThan(8), reason: ad);
      expect(_arap.hasMatch(okunus), isFalse, reason: ad);
    }
  });

  test('Gunluk dualar: Peygamber duasi olmayan rivayetler alinmaz', () {
    // Elle incelendi: tabiin/sahabenin kisisel duasi, recez veya ozel durum.
    const disarida = {
      'Buhârî, 3743', // Alkame'nin kisisel duasi
      'Buhârî, 6278', // ayni olay
      'Buhârî, 6148', // Amir'in recezi
      'Müslim, 1802', // ayni recez
      'Tirmizî, 3527', // bir adamin duasi
      'Tirmizî, 1092', // ozel durum duasi
    };
    final dualar = _oku('assets/content/dua_hazinesi.json');
    for (final d in dualar) {
      expect(disarida.contains(d['kaynak']), isFalse,
          reason: '${d['kaynak']}: ${d['baslik']}');
    }
  });

  test('Gunluk Risale pasajlari: aynen, eser + bolum + Osmanlica', () {
    final r = _oku('assets/content/gunluk_risale.json');
    expect(r.length, greaterThanOrEqualTo(30));
    for (final x in r) {
      final l = x['latin'] as String;
      expect(l.length, inInclusiveRange(260, 720));
      expect(RegExp(r'^[A-ZÇĞİÖŞÜÂÎÛ]').hasMatch(l), isTrue, reason: l);
      expect(_arap.hasMatch(x['osmanlica'] as String), isTrue);
      expect((x['eser'] as String).isNotEmpty && x['sayfa'] is int, isTrue);
    }
  });

  test('Uygulama gunluk havuzlari bu listelerden kurar; her gun farkli',
      () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    SharedPreferences.setMockInitialValues({});
    await ContentService.instance.load();
    expect(ContentService.instance.getPool(ContentType.ayet).length, 365);
    expect(ContentService.instance.getPool(ContentType.hadis).length, 365);
    // Yonetim panelindeki Kissa sekmesi 365 kissayi listeler
    expect(ContentService.instance.getPool(ContentType.kissa).length, 365);
    expect(
        ContentService.instance
            .getPool(ContentType.hadis)
            .every((h) => (h.arapca ?? '').isEmpty),
        isTrue);
    // Dua havuzu yalniz dogrulanmis kayitlardan; eski dua_havuzu*.dart girmez
    final dua = ContentService.instance.getPool(ContentType.dua);
    expect(dua.length, greaterThanOrEqualTo(285));
    expect(dua.every((d) => d.dogrulandi && d.id.startsWith('gdua_')), isTrue);
    // Vecizeler kullanicinin sitesindeki (risaletennur) vecizelerin tamami
    final vecizeler = ContentService.instance.getPool(ContentType.vecize);
    expect(
        vecizeler.length, _oku('assets/content/gunluk_vecizeler.json').length);
    expect(vecizeler.length, greaterThanOrEqualTo(365));
    expect(
        vecizeler.first.icerik, startsWith('İman hem nurdur hem kuvvettir.'));
    expect(
        vecizeler.every((v) => (v.altIcerik ?? '').trim().isNotEmpty), isTrue);
    final yil =
        List.generate(365, (i) => DateTime(2026, 1, 1).add(Duration(days: i)));
    final gunluk = yil
        .map((d) =>
            ContentService.instance.getDailyPoolItem(ContentType.ayet, d)!.id)
        .toSet();
    expect(gunluk.length, 365);
  });
}
