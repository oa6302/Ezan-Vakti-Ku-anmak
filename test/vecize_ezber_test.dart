// Gunun Vecizesi: site vecizeleri yuklenir, EZBERLE vecizeyi parca parca acar.
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nur_pusulasi/app/admin_session.dart';
import 'package:nur_pusulasi/app/favorites_service.dart';
import 'package:nur_pusulasi/features/hazine/dua/dua_ezber_page.dart';
import 'package:nur_pusulasi/features/home/widgets/v2/vecize_card.dart';
import 'package:nur_pusulasi/l10n/app_localizations.dart';
import 'package:nur_pusulasi/app/content_service.dart';
import 'package:nur_pusulasi/features/hazine/dua/dua_gorunum.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('Parcalar birlesince vecizenin kendisi cikar', () {
    const v = 'İman hem nurdur hem kuvvettir. Hakiki imanı elde eden adem '
        'kainata meydan okuyabilir.';
    final p = vecizeParcalari(v);
    expect(p.length, greaterThan(1));
    expect(p.map((x) => x.okunus).join(' '), v);
    expect(p.every((x) => x.okunus.split(' ').length <= 9), isTrue);
  });

  test('Her vecize ezberlenebilir; kimlik vecizeye ozel', () async {
    SharedPreferences.setMockInitialValues({});
    await ContentService.instance.load();
    final havuz = ContentService.instance.getPool(ContentType.vecize);
    final kimlik = <String>{};
    for (final v in havuz) {
      final d = DuaGorunum.vecizeden(v);
      expect(ezberParcalari(d), isNotEmpty, reason: v.icerik);
      expect(ezberParcalari(d).map((x) => x.okunus).join(' '),
          v.icerik.trim().replaceAll(RegExp(r'\s+'), ' '));
      kimlik.add(d.id);
    }
    expect(kimlik.length, havuz.length);
  });

  testWidgets('Karttaki EZBERLE ezber ekranini acar', (tester) async {
    tester.view.physicalSize = const Size(1080, 4000);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.runAsync(() async {
      SharedPreferences.setMockInitialValues({});
      await ContentService.instance.load();
      await FavoritesService.instance.load();
      await AdminSession.instance.load();
    });
    await tester.pumpWidget(const MaterialApp(
      locale: Locale('tr'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: Scaffold(body: SingleChildScrollView(child: VecizeCard())),
    ));
    await tester.pump();
    await tester.ensureVisible(find.byKey(const ValueKey('vecize_ezberle')));
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('vecize_ezberle')));
    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(milliseconds: 200));
    }
    expect(find.byType(DuaEzberPage), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
