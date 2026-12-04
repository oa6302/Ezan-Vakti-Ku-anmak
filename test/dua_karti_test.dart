// Dua karti: tam Arapca -> okunus -> anlam sirasi, kesilme yok, EZBERLE calisir.
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nur_pusulasi/app/content_service.dart';
import 'package:nur_pusulasi/app/dua_ezber_servisi.dart';
import 'package:nur_pusulasi/app/favorites_service.dart';
import 'package:nur_pusulasi/features/hazine/dua/dua_ezber_page.dart';
import 'package:nur_pusulasi/features/hazine/dua/dua_gorunum.dart';
import 'package:nur_pusulasi/features/hazine/dua/dua_karti.dart';
import 'package:nur_pusulasi/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

Widget _uygulama(Widget w) => MaterialApp(
      locale: const Locale('tr'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: Scaffold(body: SingleChildScrollView(child: w)),
    );

/// Gunluk dua kaydini uygulamadaki gibi ContentItem'a cevirir.
DuaGorunum _gunluk(Map<String, dynamic> d) => DuaGorunum.icerikten(ContentItem(
      id: 'gdua_${d['gun']}',
      type: ContentType.dua,
      baslik: d['baslik'] as String,
      icerik: d['okunus'] as String,
      altIcerik: d['anlam'] as String,
      arapca: d['arapca'] as String,
      kaynak: d['kaynak'] as String,
      kategori: d['kategori'] as String?,
      durum: ContentStatus.yayinlandi,
      extra: {'sihhat': d['sihhat']},
    ));

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final gunluk = [
    for (final e in jsonDecode(
        // Arapcasi dogrulanmis dualar (ana sayfa artik kitaptaki duayi gosterir)
        File('tooling/icerik/dua365/dogrulanmis_hadis_dualari_2026-12-04.json').readAsStringSync()) as List)
      Map<String, dynamic>.from(e as Map)
  ];

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    DuaEzberServisi.instance.testIcinSifirla();
    await DuaEzberServisi.instance.yukle();
    await FavoritesService.instance.load();
  });

  testWidgets('Sira: Arapca, okunus, anlam; metin tam ve kesilmeden',
      (t) async {
    // En uzun dua (istihare) dar ekranda
    final uzun = gunluk.reduce((a, b) =>
        (a['arapca'] as String).length >= (b['arapca'] as String).length
            ? a
            : b);
    await t.binding.setSurfaceSize(const Size(320, 4000));
    final g = _gunluk(uzun);
    await t.pumpWidget(_uygulama(DuaKarti(dua: g)));
    await t.pumpAndSettle();

    final ar = find.byKey(const ValueKey('dua_karti_arapca'));
    final ok = find.byKey(const ValueKey('dua_karti_okunus'));
    final an = find.byKey(const ValueKey('dua_karti_anlam'));
    expect(t.getTopLeft(ar).dy, lessThan(t.getTopLeft(ok).dy));
    expect(t.getTopLeft(ok).dy, lessThan(t.getTopLeft(an).dy));

    final arText = t.widget<Text>(ar);
    expect(arText.data, uzun['arapca']);
    expect(arText.maxLines, isNull);
    expect(arText.overflow, isNot(TextOverflow.ellipsis));
    expect(arText.textAlign, TextAlign.center);
    final dir = t.widget<Directionality>(
        find.ancestor(of: ar, matching: find.byType(Directionality)).first);
    expect(dir.textDirection, TextDirection.rtl);
    expect(t.widget<Text>(ok).data, uzun['okunus']);
    expect(t.widget<Text>(an).data, uzun['anlam']);
    expect(t.takeException(), isNull);
    await t.binding.setSurfaceSize(null);
  });

  testWidgets('EZBERLE butonu ezber ekranini acar', (t) async {
    await t.binding.setSurfaceSize(const Size(400, 1800));
    await t.pumpWidget(_uygulama(DuaKarti(dua: _gunluk(gunluk.first))));
    await t.pumpAndSettle();
    expect(find.text('EZBERLE'), findsOneWidget);
    expect(find.byIcon(Icons.menu_book_rounded), findsOneWidget);
    await t.tap(find.byKey(const ValueKey('dua_karti_ezberle')));
    await t.pumpAndSettle();
    expect(find.byType(DuaEzberPage), findsOneWidget);
    expect(t.takeException(), isNull);
    await t.binding.setSurfaceSize(null);
  });

  testWidgets('Ezber ilerlemesi kartta gorunur', (t) async {
    final g = _gunluk(gunluk[2]);
    await DuaEzberServisi.instance.parcaDegistir(g.id, 0);
    await t.binding.setSurfaceSize(const Size(400, 1800));
    await t.pumpWidget(_uygulama(DuaKarti(dua: g)));
    await t.pumpAndSettle();
    expect(find.byType(LinearProgressIndicator), findsOneWidget);
    expect(find.textContaining('Parça 1/'), findsOneWidget);
    await t.binding.setSurfaceSize(null);
  });
}
