// Vakit oncesi uyari (50 dk) ve ana ekran widget esitlemesi.
import 'package:flutter_test/flutter_test.dart';
import 'package:nur_pusulasi/app/content_service.dart';
import 'package:nur_pusulasi/app/widget_sync_service.dart';
import 'package:nur_pusulasi/features/notifications/data/notification_service.dart';
import 'package:nur_pusulasi/features/prayer/data/prayer_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Vakit oncesi uyari', () {
    test('Varsayilan 50 dakika', () {
      expect(NotificationService.varsayilanOnceDakika, 50);
    });

    test('Uyari vakitten 50 dk once; gecmis uyari kurulmaz', () {
      final vakit = DateTime(2026, 11, 28, 13, 5);
      expect(
          NotificationService.onceUyariZamani(
              vakit, 50, DateTime(2026, 11, 28, 9)),
          DateTime(2026, 11, 28, 12, 15));
      // 50 dakikadan az kaldiysa uyari gecmiste kalir
      expect(
          NotificationService.onceUyariZamani(
              vakit, 50, DateTime(2026, 11, 28, 12, 30)),
          isNull);
      expect(
          NotificationService.onceUyariZamani(
              vakit, 0, DateTime(2026, 11, 28, 9)),
          isNull);
    });

    test('Vakit adlari Turkce harflerle', () {
      expect(NotificationService.vakitAdlari['Ogle'], 'Öğle');
      expect(NotificationService.vakitAdlari['Yatsi'], 'Yatsı');
      expect(NotificationService.vakitAdlari['Imsak'], 'İmsak');
    });
  });

  group('Widget esitleme', () {
    test('Bugun ve yarin vakitleri gonderilir', () {
      PrayerTimeResult r(int gun) => PrayerTimeResult(
            cityName: 'İstanbul',
            date: DateTime(2026, 11, gun),
            times: {
              'Imsak': DateTime(2026, 11, gun, 6, 10),
              'Yatsi': DateTime(2026, 11, gun, 18, 40),
            },
          );
      final m = WidgetSyncService.vakitHaritasi(r(28), r(29));
      expect(m['Imsak'], DateTime(2026, 11, 28, 6, 10).millisecondsSinceEpoch);
      expect(m['yarin_Imsak'],
          DateTime(2026, 11, 29, 6, 10).millisecondsSinceEpoch);
      expect(m.length, 4);
    });

    test('Widget ayeti ana sayfa kartiyla ayni kayit', () async {
      SharedPreferences.setMockInitialValues({});
      await ContentService.instance.load();
      final now = DateTime(2026, 11, 28);
      final a = WidgetSyncService.gununAyeti(now)!;
      final kart =
          ContentService.instance.getDailyPoolItem(ContentType.ayet, now)!;
      expect(a.meal, kart.altIcerik);
      expect(a.arapca, kart.arapca);
      expect(a.kaynak, kart.kaynak);
      expect(a.kaynak, matches(RegExp(r'Sûresi, \d+\. Ayet$')));
    });
  });
}
