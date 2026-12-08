import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nur_pusulasi/data/ders_ekleri.dart';
import 'package:nur_pusulasi/data/hakikat.dart';
import 'package:nur_pusulasi/features/hazine/hakikat/ders_ekleri_bolumleri.dart';
import 'package:nur_pusulasi/l10n/app_localizations.dart';

dynamic _oku(String p) => jsonDecode(File(p).readAsStringSync());

Map<String, dynamic> _m(Object? e) => Map<String, dynamic>.from(e as Map);

void main() {
  final dersler = (_oku('assets/content/risale_dersleri.json') as List)
      .map((e) => _m(e)['id'] as String)
      .toList();
  final ekler = _m(_oku(dersEkleriVarligi))
      .map((k, v) => MapEntry(k, DersEki.fromJson(_m(v))));
  final konular = _m(_oku(konuEkleriVarligi))
      .map((k, v) => MapEntry(k, KonuEki.fromJson(_m(v))));

  test('her dersin dogrulanmis havuzdan ayet ve hadisi var', () {
    final ayetler = {
      for (final a in _oku('assets/content/gunluk_ayetler.json') as List)
        _m(a)['meal'] as String
    };
    final hadisler = {
      for (final h in _oku('assets/content/gunluk_hadisler.json') as List)
        _m(h)['metin'] as String
    };
    for (final id in dersler) {
      final e = ekler[id];
      expect(e, isNotNull, reason: id);
      expect(ayetler, contains(e!.ayet.metin), reason: id);
      expect(hadisler, contains(e.hadis.metin), reason: id);
      expect(e.ayet.kaynak, isNotEmpty, reason: id);
      expect(e.hadis.kaynak, isNotEmpty, reason: id);
    }
  });

  test('ornekler Peygamberimiz, sahabe ve peygamber kissalarindan', () {
    final kissalar = {
      for (final k in _oku('assets/content/kissalar_365.json') as List)
        _m(k)['id'] as String: _m(k)['kategori'] as String
    };
    final ornekli = ekler.values.where((e) => e.ornek != null).toList();
    expect(ornekli.length, greaterThan(dersler.length * 0.8));
    for (final e in ornekli) {
      expect(['efendimiz', 'sahabe', 'peygamberler'],
          contains(kissalar[e.ornek!.kissaId]));
    }
  });

  test('55 konunun hepsinde durum, 3 cozum ve 3 muvazene var', () {
    for (final k in HakikatKonusu.values) {
      final e = konular[k.name];
      expect(e, isNotNull, reason: k.name);
      expect(e!.durum.length, greaterThan(80), reason: k.name);
      expect(e.cozumler, hasLength(3), reason: k.name);
      expect(e.muvazeneler, hasLength(3), reason: k.name);
      for (final m in e.muvazeneler) {
        expect([m.olumluBaslik, m.olumlu, m.olumsuzBaslik, m.olumsuz],
            everyElement(isNotEmpty));
      }
    }
  });

  testWidgets('ek bolumleri cizilir', (tester) async {
    final ek = ekler[dersler.first]!;
    final konu = konular['iman']!;
    await tester.pumpWidget(MaterialApp(
      locale: const Locale('tr'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: SingleChildScrollView(
          child: Column(children: [
            AyetHadisBolumu(ek),
            GunumuzBolumu(konu),
            MuvazeneBolumu(konu),
            if (ek.ornek != null) HayattanOrnekBolumu(ek.ornek!),
          ]),
        ),
      ),
    ));
    expect(find.byKey(const Key('ders_eki_ayet')), findsOneWidget);
    expect(find.byKey(const Key('ders_eki_hadis')), findsOneWidget);
    expect(find.byKey(const Key('ders_eki_gunumuz')), findsOneWidget);
    expect(find.text('İman nazarı'), findsOneWidget);
    expect(find.text('Küfür nazarı'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
