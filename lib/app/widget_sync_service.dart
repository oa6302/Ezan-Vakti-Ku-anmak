import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:nur_pusulasi/app/content_service.dart';
import 'package:nur_pusulasi/app/state/app_state.dart';
import 'package:nur_pusulasi/features/hazine/dua/dua_gorunum.dart';
import 'package:nur_pusulasi/features/home/widgets/v2/kissa_365_card.dart'
    show gununKissasi;
import 'package:nur_pusulasi/features/prayer/data/prayer_service.dart';

/// Android ana ekran widget'larini uygulamayla esitler.
/// Namaz vakitleri (bugun + yarin), zikir sayaci ve ana sayfa kartlariyla ayni
/// gunluk icerikler (ayet, dua, vecize, kissa, risale) aktarilir.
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
    final gunluk = gunlukAyet.trim().isNotEmpty &&
        !cs.planliMi(ContentType.ayet, now) &&
        ContentService.kisaMi(
            ContentType.ayet, [gunlukAyet, ek['ayetArapca']?.toString()]);
    if (gunluk) {
      return (
        arapca: ek['ayetArapca']?.toString() ?? '',
        meal: gunlukAyet,
        kaynak: ek['ayetKaynak']?.toString() ?? kayit?.kaynak ?? '',
      );
    }
    final a = cs.getDailyPoolItem(ContentType.ayet, now);
    if (a == null) return null;
    final etiket = a.kaynak?.trim() ?? '';
    return (
      arapca: a.arapca ?? '',
      meal: a.altIcerik ?? '',
      kaynak: etiket.isEmpty ? a.baslik : etiket,
    );
  }

  /// Widget'ta tutulan gun sayisi: uygulama acilmasa da gun kendiliginden doner.
  static const gunSayisi = 14;

  /// Widget kaydirilamaz; uzun metin kelime sinirinda kisaltilir.
  @visibleForTesting
  static String kisalt(String metin, [int sinir = 420]) {
    final m = metin.replaceAll(RegExp(r'\s+'), ' ').trim();
    if (m.length <= sinir) return m;
    final i = m.lastIndexOf(' ', sinir);
    return '${m.substring(0, i > 0 ? i : sinir)}…';
  }

  /// Bir gunun widget icerikleri; ana sayfa kartlariyla ayni kayitlar.
  @visibleForTesting
  static Map<String, Map<String, String>> gununIcerikleri(DateTime gun) {
    final cs = ContentService.instance;
    final kayit = cs.getDailyRecordForDate(gun);
    final ek = kayit?.extra ?? const {};
    String al(String k) => ek[k]?.toString().trim() ?? '';
    final m = <String, Map<String, String>>{};
    void koy(String tur,
        {String arapca = '',
        String baslik = '',
        String metin = '',
        String kaynak = ''}) {
      if (arapca.trim().isEmpty && metin.trim().isEmpty) return;
      m[tur] = {
        'arapca': kisalt(arapca, 260),
        'baslik': baslik.trim(),
        'metin': kisalt(metin),
        'kaynak': kaynak.trim(),
      };
    }

    final ayet = gununAyeti(gun);
    if (ayet != null) {
      koy('ayet', arapca: ayet.arapca, metin: ayet.meal, kaynak: ayet.kaynak);
    }

    final gunlukDua = !cs.planliMi(ContentType.dua, gun) &&
        ['duaArapca', 'duaAnlam', 'duaOkunus'].any((k) => al(k).isNotEmpty) &&
        ContentService.kisaMi(ContentType.dua,
            [al('duaArapca'), al('duaAnlam'), al('duaOkunus')]);
    final dua = gunlukDua ? kayit : cs.getDailyPoolItem(ContentType.dua, gun);
    if (dua != null) {
      final g = DuaGorunum.icerikten(dua);
      koy('dua',
          arapca: g.arapca,
          baslik: g.baslik,
          metin: g.anlam.isNotEmpty ? g.anlam : g.okunus,
          kaynak: g.kaynak);
    }

    final vecize = cs.getDailyPoolItem(ContentType.vecize, gun) ??
        cs.fallback(ContentType.vecize);
    koy('vecize',
        arapca: vecize.altIcerik ?? '',
        metin: vecize.icerik,
        kaynak: vecize.kaynak ?? '');

    final kissa = gununKissasi(gun);
    if (kissa != null) {
      koy('kissa',
          baslik: kissa.baslik,
          metin: kissa.baslangic.isNotEmpty ? kissa.baslangic : kissa.hisse,
          kaynak: kissa.kategori.ad);
    }

    final gunlukRisale =
        al('risaleHakikat').isNotEmpty && !cs.planliMi(ContentType.risale, gun);
    if (gunlukRisale) {
      koy('risale',
          baslik: kayit!.baslik,
          metin: al('risaleHakikat'),
          kaynak: al('risaleEser'));
    } else {
      final r = cs.getDailyPoolItem(ContentType.risale, gun);
      if (r != null) {
        koy('risale',
            baslik: r.baslik, metin: r.icerik, kaynak: r.kaynak ?? r.baslik);
      }
    }
    return m;
  }

  /// yyyy-AA-gg -> o gunun icerikleri (bugunden baslayarak [gunSayisi] gun).
  @visibleForTesting
  static Map<String, Map<String, Map<String, String>>> gunlukPaket(
      DateTime simdi) {
    final paket = <String, Map<String, Map<String, String>>>{};
    for (var i = 0; i < gunSayisi; i++) {
      // Ogle saati: yaz saati gecisinde gun kaymaz
      final g = DateTime(simdi.year, simdi.month, simdi.day + i, 12);
      final anahtar = '${g.year}-${g.month.toString().padLeft(2, '0')}-'
          '${g.day.toString().padLeft(2, '0')}';
      paket[anahtar] = gununIcerikleri(g);
    }
    return paket;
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
        'gunluk': jsonEncode(gunlukPaket(now)),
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
