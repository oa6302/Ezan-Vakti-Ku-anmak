// Gunun Hadisi karti: Devamini oku tam metni acar, Kopyala panoya yazar.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nur_pusulasi/app/admin_session.dart';
import 'package:nur_pusulasi/app/content_service.dart';
import 'package:nur_pusulasi/app/favorites_service.dart';
import 'package:nur_pusulasi/features/home/widgets/v2/content_pair.dart';
import 'package:nur_pusulasi/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    SharedPreferences.setMockInitialValues({});
    await FavoritesService.instance.load();
    await AdminSession.instance.load();
  });

  final uzun = List.filled(40, 'Ameller niyetlere goredir.').join(' ');
  final hadis = ContentItem(
    id: 'hadis_test',
    type: ContentType.hadis,
    baslik: 'Niyet',
    icerik: uzun,
    altIcerik: 'Buhari 1',
    kaynak: 'Buhari, Bed-ul-vahy',
    durum: ContentStatus.yayinlandi,
  );

  Future<void> kur(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(
      locale: const Locale('tr'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home:
          Scaffold(body: SingleChildScrollView(child: HadisKarti(item: hadis))),
    ));
    await tester.pump();
  }

  testWidgets('Kart: hadis on planda, kaynak ve konu, soluk dugmeler',
      (tester) async {
    await kur(tester);
    expect(find.text('Niyet'), findsOneWidget);
    expect(find.text('Buhari, Bed-ul-vahy, Buhari 1'), findsOneWidget);
    final metin =
        tester.widget<Text>(find.byKey(const ValueKey('hadis_karti_metin')));
    expect(metin.data, '“$uzun”');
    expect(metin.maxLines, 8);
    expect(metin.style!.fontSize, greaterThanOrEqualTo(18));
    // Dugmeler dolu/cerceveli degil, kucuk metin dugmesi
    expect(find.byType(FilledButton), findsNothing);
    expect(find.byType(OutlinedButton), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Devamini oku tam metni secilebilir gosterir', (tester) async {
    await kur(tester);
    await tester.tap(find.byKey(const ValueKey('hadis_karti_devami')));
    await tester.pumpAndSettle();
    expect(find.byType(SelectableText), findsOneWidget);
    expect(find.byType(BottomSheet), findsOneWidget);
  });

  testWidgets('Kopyala hadisi ve kaynagi panoya yazar', (tester) async {
    String? pano;
    tester.binding.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, (c) async {
      if (c.method == 'Clipboard.setData') {
        pano = (c.arguments as Map)['text'] as String;
      }
      return null;
    });
    await kur(tester);
    await tester.tap(find.byKey(const ValueKey('hadis_karti_kopyala')));
    await tester.pump();
    expect(pano, contains(uzun));
    expect(pano, contains('Buhari 1'));
    expect(find.text('Hadis panoya kopyalandı'), findsOneWidget);
  });
}
