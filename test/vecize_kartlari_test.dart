// Vecize makale kartlari: her vecizenin kartlari var; sira vecize + kartlar +
// kapanis, asagi dogru kaydirilir. EKRAN=true ile build/ekran/vecize_kart_*.png goruntuleri yazilir.
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nur_pusulasi/app/content_service.dart';
import 'package:nur_pusulasi/data/vecize_makale.dart';
import 'package:nur_pusulasi/features/hazine/vecize_kartlari_page.dart';
import 'package:nur_pusulasi/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'yardimci/fontlar.dart';

const _ekran = bool.fromEnvironment('EKRAN');

Map<String, dynamic> _json(String p) =>
    jsonDecode(File(p).readAsStringSync()) as Map<String, dynamic>;

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await gercekFontlariYukle();
    SharedPreferences.setMockInitialValues({});
    await ContentService.instance.load();
  });

  test('Her vecizenin makale kartlari var; kartlar bos degil', () {
    final makale = _json(vecizeMakaleVarligi);
    final vecizeler = (jsonDecode(
            File('assets/content/gunluk_vecizeler.json').readAsStringSync())
        as List);
    // Makalesi sitede henuz bos olan vecizeler (kart uydurulmaz)
    final bos = <String>[];
    for (final v in vecizeler) {
      final m = VecizeMakalesi.fromJson(
          makale[(v as Map)['latin']] as Map<String, dynamic>);
      if (m.kartlar.isEmpty) bos.add(v['latin'] as String);
      for (final k in m.kartlar) {
        expect(k.baslik.trim(), isNotEmpty);
        expect(k.kutular.isNotEmpty || k.ayet.isNotEmpty, isTrue);
        expect(makaleIkonu(k.ikon), isNotNull);
      }
    }
    expect(bos.length, lessThanOrEqualTo(3), reason: bos.join(' | '));
  });

  test('5 kartlik makaleler: iki nazar, dogrulanmis ayet ve hadis, slogan', () {
    final makale = _json(vecizeMakaleVarligi);
    // Diyanet meali (tooling/icerik/makale5) ve DIB 365 gun hadisleri
    final meal = (jsonDecode(File('tooling/icerik/makale5/meal_diyanet.json')
            .readAsStringSync()) as List)
        .map((s) => (s as Map)['ayetler'] as List)
        .toList();
    final hadisler = {
      for (final h in jsonDecode(
              File('assets/content/gunluk_hadisler.json').readAsStringSync())
          as List)
        (h as Map)['metin'] as String: h['kaynak'] as String
    };
    var adet = 0;
    for (final e in makale.entries) {
      final m = VecizeMakalesi.fromJson(e.value as Map<String, dynamic>);
      if (!m.kartlar.any((k) => k.hadis.isNotEmpty)) continue;
      adet++;
      expect(m.kartlar.length, 5, reason: e.key);
      for (final k in m.kartlar) {
        final yer = '${e.key} / ${k.baslik}';
        expect([k.etiket, k.baslik, k.slogan].every((s) => s.trim().isNotEmpty),
            isTrue,
            reason: yer);
        expect(k.kutular.map((x) => x.tur).toList(), ['olumlu', 'olumsuz'],
            reason: yer);
        expect(
            k.kutular.every((x) => x.baslik.isNotEmpty && x.metin.isNotEmpty),
            isTrue,
            reason: yer);
        final ref =
            RegExp(r'^(.+), (\d+)/(\d+)(?:-(\d+))?$').firstMatch(k.ayetKaynak);
        expect(ref, isNotNull, reason: yer);
        final sure = meal[int.parse(ref!.group(2)!) - 1];
        final ayet = sure[int.parse(ref.group(3)!) - 1] as String;
        expect(ayet.contains(k.ayet), isTrue, reason: '$yer: ${k.ayet}');
        expect(hadisler[k.hadis], k.hadisKaynak, reason: yer);
      }
    }
    expect(adet, greaterThan(0));
  });

  testWidgets('Sayfalar: vecize, makale kartlari, kapanis', (tester) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 2.6;
    addTearDown(tester.view.reset);
    final v = ContentService.instance.getPool(ContentType.vecize).firstWhere(
        (x) => x.icerik.startsWith(const String.fromEnvironment('VECIZE',
            defaultValue: 'Eğer iman-ı âhiret')));
    final m = (await tester
        .runAsync(() => VecizeMakaleServisi.instance.makale(v.icerik)))!;
    final anahtar = GlobalKey();
    await tester.pumpWidget(RepaintBoundary(
      key: anahtar,
      child: MaterialApp(
        theme: ThemeData(fontFamily: 'Roboto'),
        locale: const Locale('tr'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        home: VecizeKartlariPage(vecize: v),
      ),
    ));
    for (var i = 0; i < 4; i++) {
      await tester.pump(const Duration(milliseconds: 200));
    }
    final toplam = m.kartlar.length + 2;
    // Kartlar asagi dogru kaydirilir; tum kartlar tek sayfada kurulur.
    for (var s = 1; s <= toplam; s++) {
      expect(find.text('$s/$toplam'), findsOneWidget);
    }
    // Her makale kartinda baslik ve slogan var (metin aynen).
    for (final k in m.kartlar) {
      expect(find.text(k.baslik), findsOneWidget);
      expect(find.text(k.slogan), findsOneWidget);
    }
    expect(find.byKey(const ValueKey('vecize_kart_latin')), findsOneWidget);

    Future<void> cek(int n) async {
      if (!_ekran) return;
      await tester.runAsync(() async {
        final r = anahtar.currentContext!.findRenderObject()!
            as RenderRepaintBoundary;
        final img = await r.toImage(pixelRatio: 1);
        final b = await img.toByteData(format: ui.ImageByteFormat.png);
        File('build/ekran/vecize_kart_$n.png')
          ..createSync(recursive: true)
          ..writeAsBytesSync(b!.buffer.asUint8List());
      });
    }

    await cek(1);
    for (var s = 2; s <= 3; s++) {
      await tester.drag(
          find.byKey(const ValueKey('vecize_kartlari')), const Offset(0, -700));
      await tester.pumpAndSettle();
      await cek(s);
    }
    await tester.scrollUntilVisible(
        find.byKey(const ValueKey('vecize_kart_paylas')), 400,
        scrollable: find.descendant(
            of: find.byKey(const ValueKey('vecize_kartlari')),
            matching: find.byType(Scrollable)));
    await cek(toplam);
    expect(find.byKey(const ValueKey('vecize_kart_paylas')), findsOneWidget);
    expect(find.byKey(const ValueKey('vecize_kart_diger')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  test('Turkce buyuk harf', () {
    expect(trBuyuk('Giriş ve öz: ilim'), 'GİRİŞ VE ÖZ: İLİM');
    expect(trBuyuk('ışık'), 'IŞIK');
  });
}
