// Vecize makale kartlari: her vecizenin kartlari var; sayfa sirasi vecize + kartlar
// + kapanis. EKRAN=true ile build/ekran/vecize_kart_*.png goruntuleri yazilir.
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
    expect(find.text('1/$toplam'), findsOneWidget);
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
    for (var s = 2; s <= toplam; s++) {
      await tester.drag(
          find.byKey(const ValueKey('vecize_kartlari')), const Offset(-500, 0));
      await tester.pumpAndSettle();
      expect(find.text('$s/$toplam'), findsOneWidget);
      if (s == 2 || s == toplam) await cek(s);
    }
    expect(find.byKey(const ValueKey('vecize_kart_paylas')), findsOneWidget);
    expect(find.byKey(const ValueKey('vecize_kart_diger')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  test('Turkce buyuk harf', () {
    expect(trBuyuk('Giriş ve öz: ilim'), 'GİRİŞ VE ÖZ: İLİM');
    expect(trBuyuk('ışık'), 'IŞIK');
  });
}
