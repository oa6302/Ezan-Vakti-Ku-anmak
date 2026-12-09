import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nur_pusulasi/app/content_service.dart';
import 'package:nur_pusulasi/features/home/widgets/v2/vecize_card.dart';
import 'package:nur_pusulasi/l10n/app_localizations.dart';
import 'package:nur_pusulasi/widgets/indirme_formati.dart';
import 'package:nur_pusulasi/widgets/kart_bicimle.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('kare icin genis, 9:16 icin dar genislik secilir', () {
    // Uzun metinli kart: genislik arttikca boy azalir (yaklasik en*boy sabit)
    final olculer = [
      for (final en in kartGenislikleri) Size(en, 360 * 900 / en + 80)
    ];
    final kare = enIyiOlcu(olculer, IndirmeFormati.kare);
    final reels = enIyiOlcu(olculer, IndirmeFormati.reels);
    expect(kare.en, greaterThan(reels.en));
    // Secilen olcu tuvale sigar
    for (final (f, o) in [
      (IndirmeFormati.kare, kare),
      (IndirmeFormati.reels, reels)
    ]) {
      final alan = bicimAlani(f);
      expect(o.en * o.olcek, lessThanOrEqualTo(alan.width + 0.5));
      expect(o.boy * o.olcek, lessThanOrEqualTo(alan.height + 0.5));
    }
  });

  test('sinirsiz boylu kart secilmez', () {
    final o = enIyiOlcu([const Size(360, 6000)], IndirmeFormati.kare);
    expect(o.olcek, 0);
  });

  testWidgets('gunun vecizesi karti bicime gore dizilir', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.runAsync(ContentService.instance.load);
    final anahtar = GlobalKey();
    await tester.pumpWidget(MaterialApp(
      locale: const Locale('tr'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: SingleChildScrollView(
          child: RepaintBoundary(key: anahtar, child: const VecizeCard()),
        ),
      ),
    ));
    final baglam = anahtar.currentContext!;
    final kart = (baglam.widget as RepaintBoundary).child!;
    for (final f in IndirmeFormati.values) {
      final png =
          await tester.runAsync(() => kartiBicimeGoreCiz(baglam, kart, f));
      expect(png, isNotNull, reason: f.name);
      final resim = await tester.runAsync(() async =>
          (await (await ui.instantiateImageCodec(png!)).getNextFrame()).image);
      expect([resim!.width, resim.height], [f.en, f.boy]);
      Directory('build/kart_bicimle').createSync(recursive: true);
      File('build/kart_bicimle/${f.name}.png').writeAsBytesSync(png!);
    }
    expect(tester.takeException(), isNull);
  });
}
