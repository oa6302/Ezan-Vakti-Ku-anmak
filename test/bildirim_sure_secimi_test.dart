// Vakit oncesi uyari suresi ayarlar sayfasindan secilebilir.
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nur_pusulasi/app/state/app_state.dart';
import 'package:nur_pusulasi/features/notifications/data/notification_service.dart';
import 'package:nur_pusulasi/features/notifications/notification_settings_page.dart';
import 'package:nur_pusulasi/l10n/app_localizations.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('Sure secilince kaydedilir ve baslik guncellenir',
      (tester) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({});
    final appState = AppState();
    await appState.load();

    await tester.pumpWidget(ChangeNotifierProvider<AppState>.value(
      value: appState,
      child: const MaterialApp(
        locale: Locale('tr'),
        supportedLocales: [Locale('tr'), Locale('en'), Locale('ar')],
        localizationsDelegates: [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        home: NotificationSettingsPage(),
      ),
    ));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
        find.byKey(const ValueKey('once_dk_60')), 200,
        scrollable: find.byType(Scrollable).first);
    await tester.pumpAndSettle();

    expect(find.text('Vakitten 50 dakika önce hatırlat'), findsOneWidget);
    for (final dk in NotificationService.onceDakikaSecenekleri) {
      expect(find.byKey(ValueKey('once_dk_$dk')), findsOneWidget);
    }

    final cip = find.byKey(const ValueKey('once_dk_30'));
    await tester.ensureVisible(cip);
    await tester.tap(cip);
    await tester.pumpAndSettle();

    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getInt(NotificationService.onceDakikaAnahtar), 30);
    expect(find.text('Vakitten 30 dakika önce hatırlat'), findsOneWidget);
  });
}
