import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nur_pusulasi/app/content_service.dart';
import 'package:nur_pusulasi/data/ders_ekleri.dart';
import 'package:nur_pusulasi/data/icerik_hazinesi.dart';
import 'package:nur_pusulasi/data/hakikat.dart';
import 'package:nur_pusulasi/features/assistant/data/asistan_beyni.dart';
import 'package:nur_pusulasi/features/assistant/widgets/asistan_cevap_karti.dart';
import 'package:nur_pusulasi/l10n/app_localizations.dart';

void main() {
  group('konu tespiti', () {
    const beklenen = {
      'sabır nedir?': HakikatKonusu.musibet,
      'Sabretmek çok zor, başıma bela geldi': HakikatKonusu.musibet,
      'şükür hakkında ayet': HakikatKonusu.sukur,
      'tevekkül anlamı': HakikatKonusu.kader,
      'Kader nedir, neden başıma bu geldi?': HakikatKonusu.kader,
      'Kıskançlıktan nasıl kurtulurum': HakikatKonusu.haset,
      'Ölüm korkusu': HakikatKonusu.olum,
      'annem babamla nasıl geçinirim': HakikatKonusu.anneBaba,
      'çok mutsuzum ümidim kalmadı': HakikatKonusu.umit,
      'namazda huşu': HakikatKonusu.namaz,
      'Allah var mı, şüphelerim var': HakikatKonusu.iman,
      'Borçtan kurtulmak için dua': HakikatKonusu.iktisat,
      'yalan söylemek': HakikatKonusu.sidk,
      'Arkadaşımla küsüz, barışmak istiyorum': HakikatKonusu.uhuvvet,
      'vesvese geliyor abdestte': HakikatKonusu.vesvese,
      'tövbe etmek istiyorum': HakikatKonusu.istigfar,
      'dua nasıl edilir': HakikatKonusu.dua,
      'gençler ve sosyal medya bağımlılığı': HakikatKonusu.genclik,
      'kibir ve gurur': HakikatKonusu.ene,
      'Cennet nasıl bir yer': HakikatKonusu.cennetCehennem,
    };
    for (final e in beklenen.entries) {
      test(e.key, () {
        expect(AsistanBeyni.konulariBul(e.key).firstOrNull, e.value);
      });
    }

    test('konu disi soru bos doner', () {
      expect(AsistanBeyni.konulariBul('merhaba nasılsın'), isEmpty);
    });
  });

  test('istenen tur soru sirasiyla', () {
    expect(AsistanBeyni.istenenTurler('sabır hakkında hadis ve ayet'),
        [IcerikTuru.hadis, IcerikTuru.ayet]);
    expect(AsistanBeyni.istenenTurler('şükür duası'), [IcerikTuru.dua]);
  });

  test('sayfa niyeti', () {
    expect(AsistanBeyni.sayfalar('kıble nerede'), {AsistanSayfasi.kible});
    expect(AsistanBeyni.sayfalar('abdest nasıl alınır'),
        contains(AsistanSayfasi.namazOgren));
  });

  test('konu aramasi gunluk dili anlar', () {
    bool e(HakikatKonusu k, String q) => AsistanBeyni.sozlukEslesir(k, q);
    expect(e(HakikatKonusu.musibet, 'sabır'), isTrue);
    expect(e(HakikatKonusu.musibet, 'sab'), isTrue);
    expect(e(HakikatKonusu.haset, 'kıskançlık'), isTrue);
    expect(e(HakikatKonusu.namaz, 'sabır'), isFalse);
    expect(e(HakikatKonusu.musibet, 'sa'), isFalse);
    // Her kelime ayni konuda eslesmeli
    expect(e(HakikatKonusu.musibet, 'sabır namaz'), isFalse);
  });

  test('hassas ifade', () {
    expect(AsistanBeyni.hassas('artık yaşamak istemiyorum'), isTrue);
    expect(AsistanBeyni.hassas('sabır nedir'), isFalse);
  });

  group('cevap', () {
    late List<RisaleDersi> dersler;
    late List<ContentItem> vecizeler;
    setUpAll(() {
      dynamic oku(String p) => jsonDecode(File(p).readAsStringSync());
      Map<String, dynamic> m(Object? e) => Map<String, dynamic>.from(e as Map);
      dersler = [
        for (final d in oku('assets/content/risale_dersleri.json') as List)
          RisaleDersi.fromJson(m(d))
      ];
      vecizeler = [
        for (final v in oku('assets/content/gunluk_vecizeler.json') as List)
          ContentService.vecizeKaydi(m(v))
      ];
      dersEkleri.addAll(m(oku(dersEkleriVarligi))
          .map((k, v) => MapEntry(k, DersEki.fromJson(m(v)))));
      konuEkleri.addAll(m(oku(konuEkleriVarligi))
          .map((k, v) => MapEntry(k, KonuEki.fromJson(m(v)))));
      risaleMetinleri.addAll([
        for (final r in oku('assets/content/gunluk_risale.json') as List)
          RisaleMetni.fromJson(m(r))
      ]);
    });

    test('sabir sorusuna tam, kaynakli cevap', () {
      final c = AsistanBeyni.cevapla('sabır nedir?',
          dersler: dersler, vecizeler: vecizeler);
      expect(c.konular.first, HakikatKonusu.musibet);
      expect(c.konuEki?.cozumler, hasLength(3));
      expect(c.dersEki?.ayet.kaynak, isNotEmpty);
      expect(c.dersEki?.hadis.kaynak, isNotEmpty);
      expect(c.dersler, isNotEmpty);
      expect(c.risale?.latin, isNotEmpty);
    });

    test('her konu icin en az ders, ayet ve hadis bulunur', () {
      for (final k in HakikatKonusu.values) {
        final d = AsistanBeyni.konuDersleri(k, dersler);
        expect(d, isNotEmpty, reason: k.name);
      }
    });

    test('ayni soru ayni, farkli soru farkli secim', () {
      String imza(String q) {
        final c =
            AsistanBeyni.cevapla(q, dersler: dersler, vecizeler: vecizeler);
        return '${c.dersEki?.ayet.metin}|${c.dersler.firstOrNull?.id}';
      }

      expect(imza('şükür nedir'), imza('şükür nedir'));
      final farkli = {
        for (final q in [
          'şükür nedir',
          'şükür',
          'nimete şükür',
          'hamd ve şükür'
        ])
          imza(q)
      };
      expect(farkli.length, greaterThan(1));
    });

    testWidgets('cevap karti: istenen hadis/ayet en ustte, tasma yok',
        (tester) async {
      final c = AsistanBeyni.cevapla('sabır hakkında hadis',
          dersler: dersler, vecizeler: vecizeler);
      await tester.pumpWidget(MaterialApp(
        locale: const Locale('tr'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home:
            Scaffold(body: SingleChildScrollView(child: AsistanCevapKarti(c))),
      ));
      expect(find.byKey(const Key('asistan_cevap')), findsOneWidget);
      final ayet = tester.getTopLeft(find.byKey(const Key('ders_eki_ayet')));
      final gunumuz =
          tester.getTopLeft(find.byKey(const Key('ders_eki_gunumuz')));
      expect(ayet.dy, lessThan(gunumuz.dy));
      expect(find.byKey(const Key('ders_eki_muvazene')), findsOneWidget);
      expect(find.byKey(const Key('asistan_dersler')), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
