// Gunun Vecizesi canli senkronu: risaletennur sitesinde (Firestore "articles",
// status == published) yayimlanan vecizeleri acilista ceker; uygulamadaki
// havuzda olmayanlari ekler ve cevrimdisi icin saklar. Ayrintili aktarim
// (eser/bolum, makale kartlari, konular) tooling/icerik/vecize_senkron.js ile.
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:nur_pusulasi/app/content_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class VecizeSiteServisi {
  VecizeSiteServisi._();
  static final instance = VecizeSiteServisi._();

  static const _proje = 'studio-6166519591-99889';
  static final _adres = Uri.parse(
      'https://firestore.googleapis.com/v1/projects/$_proje/databases/(default)/documents:runQuery');
  static const _onbellek = 'site_vecizeleri_v1';

  /// Testte sahte istemci verilebilir.
  http.Client Function() istemci = http.Client.new;

  /// Sitedeki kategori -> gorunen ad (tooling/icerik/vecize_site_aktar.js ile ayni).
  static const _kategoriler = {
    'İMAN ESASLARI': 'İman Esasları',
    'ALLAH’I TANIMAK': 'Allah’ı Tanımak',
    'İBADET VE KULLUK': 'İbadet ve Kulluk',
    'AHLAK VE NEFİS': 'Ahlak ve Nefis',
    'HAYAT VE TOPLUM': 'Hayat ve Toplum',
    'İLİM VE HİZMET': 'İlim ve Hizmet',
  };

  static String temiz(String? s) => (s ?? '')
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim()
      .replaceAll(RegExp('^["“”\']+|["“”\']+\$'), '')
      .trim();

  static Object? _duz(Map<String, dynamic>? v) {
    if (v == null) return null;
    if (v.containsKey('stringValue')) return v['stringValue'];
    if (v.containsKey('integerValue')) {
      return int.tryParse('${v['integerValue']}');
    }
    if (v.containsKey('doubleValue')) return (v['doubleValue'] as num).toInt();
    if (v.containsKey('timestampValue')) {
      return DateTime.tryParse('${v['timestampValue']}')
          ?.millisecondsSinceEpoch;
    }
    if (v.containsKey('arrayValue')) {
      return [
        for (final x in (v['arrayValue']['values'] as List? ?? const []))
          _duz(Map<String, dynamic>.from(x as Map)),
      ];
    }
    return null;
  }

  /// runQuery yanitindan gunluk_vecizeler.json bicimindeki kayitlar.
  static List<Map<String, dynamic>> ayikla(String govde) {
    final liste = <Map<String, dynamic>>[];
    for (final satir in jsonDecode(govde) as List) {
      final d = (satir as Map)['document'] as Map?;
      if (d == null) continue;
      final f = Map<String, dynamic>.from(d['fields'] as Map? ?? const {});
      Object? al(String k) =>
          _duz(f[k] == null ? null : Map<String, dynamic>.from(f[k] as Map));
      final latin = temiz(al('prompt') as String?);
      final osmanlica = temiz(al('ottomanContent') as String?);
      if (latin.isEmpty || osmanlica.isEmpty) continue;
      final kat = (al('categories') as List? ?? const [])
          .map((e) => _kategoriler[e])
          .whereType<String>()
          .firstOrNull;
      final eklenme = al('createdAt');
      liste.add({
        'latin': latin,
        'osmanlica': osmanlica,
        'baslik': temiz(al('title') as String?),
        'kategori': kat ?? 'Vecize',
        'siteId': '${d['name']}'.split('/').last,
        if (eklenme is int) 'eklenme': eklenme,
      });
    }
    return liste;
  }

  /// Once saklanan kayitlari ekler, sonra siteden tazeler. Hata sessizdir.
  Future<void> senkronla() async {
    final prefs = await SharedPreferences.getInstance();
    final eski = prefs.getString(_onbellek);
    if (eski != null) {
      try {
        ContentService.instance.siteVecizeleriniEkle([
          for (final e in jsonDecode(eski) as List)
            Map<String, dynamic>.from(e as Map),
        ]);
      } catch (e) {
        debugPrint('site vecize onbellek: $e');
      }
    }
    final c = istemci();
    try {
      final r = await c
          .post(_adres,
              headers: {'Content-Type': 'application/json'},
              body: jsonEncode({
                'structuredQuery': {
                  'from': [
                    {'collectionId': 'articles'}
                  ],
                  'select': {
                    'fields': [
                      for (final a in [
                        'prompt',
                        'ottomanContent',
                        'title',
                        'categories',
                        'createdAt',
                      ])
                        {'fieldPath': a},
                    ],
                  },
                  'where': {
                    'fieldFilter': {
                      'field': {'fieldPath': 'status'},
                      'op': 'EQUAL',
                      'value': {'stringValue': 'published'},
                    },
                  },
                },
              }))
          .timeout(const Duration(seconds: 20));
      if (r.statusCode != 200) return;
      final cs = ContentService.instance;
      // Uygulamada (varlikta) zaten olanlar saklanmaz.
      final var_ = {
        for (final i in cs.getPool(ContentType.vecize))
          if (i.extra?['site'] != true) i.icerik
      };
      final kayitlar = ayikla(utf8.decode(r.bodyBytes))
          .where((k) => !var_.contains(k['latin']))
          .toList();
      await prefs.setString(_onbellek, jsonEncode(kayitlar));
      final n = cs.siteVecizeleriniEkle(kayitlar);
      if (n > 0) debugPrint('siteden $n yeni vecize');
    } catch (e) {
      debugPrint('site vecize senkronu: $e');
    } finally {
      c.close();
    }
  }
}
