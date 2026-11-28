import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:nur_pusulasi/app/content_service.dart';
import 'package:nur_pusulasi/app/state/app_state.dart';
import 'package:nur_pusulasi/features/prayer/data/prayer_service.dart';

/// Android ana ekran widget'larini uygulamayla esitler.
/// Namaz vakitleri (bugun + yarin), gunun ayeti (ana sayfa karti ile ayni
/// kayit) ve zikir sayaci widget'lara aktarilir.
class WidgetSyncService {
  static const MethodChannel _channel = MethodChannel('nur_pusulasi/widgets');

  /// Ana sayfadaki "Gunun Ayeti" kartiyla ayni secim: planli gunluk kayit
  /// varsa o, yoksa gunluk ayet havuzu.
  @visibleForTesting
  static ({String arapca, String meal, String kaynak})? gununAyeti(
      DateTime now) {
    final cs = ContentService.instance;
    final kayit = cs.getDailyRecordForDate(now);
    final ek = kayit?.extra ?? const {};
    final gunlukAyet = ek['ayet']?.toString() ?? kayit?.icerik ?? '';
    final gunluk =
        gunlukAyet.trim().isNotEmpty && !cs.planliMi(ContentType.ayet, now);
    if (gunluk) {
      return (
        arapca: ek['ayetArapca']?.toString() ?? '',
        meal: gunlukAyet,
        kaynak: ek['ayetKaynak']?.toString() ?? kayit?.kaynak ?? '',
      );
    }
    final a = cs.getDailyPoolItem(ContentType.ayet, now);
    if (a == null) return null;
    final meal = a.kaynak?.trim() ?? '';
    return (
      arapca: a.arapca ?? '',
      meal: a.altIcerik ?? '',
      kaynak: meal.isEmpty ? a.baslik : '${a.baslik} · $meal',
    );
  }

  /// Vakitleri widget'a gonderilecek anahtarlara cevirir; yarinki vakitler
  /// "yarin_" onekiyle gider (Yatsi sonrasi geri sayim icin).
  @visibleForTesting
  static Map<String, int> vakitHaritasi(
      PrayerTimeResult? bugun, PrayerTimeResult? yarin) {
    final m = <String, int>{};
    bugun?.times.forEach((k, v) => m[k] = v.millisecondsSinceEpoch);
    yarin?.times.forEach((k, v) => m['yarin_$k'] = v.millisecondsSinceEpoch);
    return m;
  }

  static Future<void> sync(AppState state) async {
    try {
      final now = DateTime.now();
      final yarin = DateTime(now.year, now.month, now.day + 1);
      final ayet = gununAyeti(now);

      final ps = PrayerService();
      final lat = state.lat;
      final lng = state.lng;
      Future<PrayerTimeResult?> hesapla(DateTime gun) =>
          lat != null && lng != null
              ? ps.calculateForCoordinates(lat, lng, state.city, date: gun)
              : ps.calculateForCity(state.city, date: gun);

      final vakitler = vakitHaritasi(await hesapla(now), await hesapla(yarin));

      await _channel.invokeMethod<void>('sync', <String, Object>{
        'city': state.locationName.isNotEmpty ? state.locationName : state.city,
        'prayerTimes': vakitler,
        'verseArabic': ayet?.arapca ?? '',
        'verseMeal': ayet?.meal ?? '',
        'verseSource': ayet?.kaynak ?? '',
      });
    } catch (error, stackTrace) {
      debugPrint('Widget senkronizasyonu başarısız: $error');
      debugPrintStack(stackTrace: stackTrace);
    }
  }

  /// Widget'lari mevcut verilerle yeniden cizer (or. zikir sayaci degisince).
  static Future<void> refresh() async {
    try {
      await _channel.invokeMethod<void>('refresh');
    } catch (error) {
      debugPrint('Widget yenileme başarısız: $error');
    }
  }
}
