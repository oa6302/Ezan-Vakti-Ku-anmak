// Gunun Vecizesi canli senkronu: risaletennur sitesinde (Firestore "articles",
// status == published) yayimlanan vecizeleri acilista ceker; uygulamada olmayanlari
// kendi makale kartlariyla ekler ve cevrimdisi icin saklar. Kayit ve kartlar
// tooling/icerik (vecize_site_aktar.js + vecize_makale.js) ile ayni mantikla
// uretilir: lib/data/vecize_makale_ayikla.dart. Gunluk varlik guncellemesi:
// .github/workflows/vecize_senkron.yml.
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:nur_pusulasi/app/content_service.dart';
import 'package:nur_pusulasi/data/vecize_makale.dart';
import 'package:nur_pusulasi/data/vecize_makale_ayikla.dart';
import 'package:shared_preferences/shared_preferences.dart';

class VecizeSiteServisi {
  VecizeSiteServisi._();
  static final instance = VecizeSiteServisi._();

  static const _kok =
      'https://firestore.googleapis.com/v1/projects/studio-6166519591-99889/databases/(default)/documents';
  static final _sorgu = Uri.parse('$_kok:runQuery');
  static const _onbellek = 'site_vecizeleri_v2';

  /// Testte sahte istemci verilebilir.
  http.Client Function() istemci = http.Client.new;

  static String temiz(String? s) => vecizeTemiz(s);

  static Object? _duz(Object? ham) {
    if (ham is! Map) return null;
    final v = Map<String, dynamic>.from(ham);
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
          _duz(x),
      ];
    }
    return null;
  }

  /// runQuery yanitindan gunluk_vecizeler.json bicimindeki kayitlar
  /// (vecize_site_aktar.js ile ayni alanlar; makale ayrica eklenir).
  static List<Map<String, dynamic>> ayikla(String govde) {
    final liste = <Map<String, dynamic>>[];
    for (final satir in jsonDecode(govde) as List) {
      final d = (satir as Map)['document'] as Map?;
      if (d == null) continue;
      final f = Map<String, dynamic>.from(d['fields'] as Map? ?? const {});
      Object? al(String k) => _duz(f[k]);
      final latin = vecizeTemiz(al('prompt') as String?);
      final osmanlica = vecizeTemiz(al('ottomanContent') as String?);
      if (latin.isEmpty || osmanlica.isEmpty) continue;
      final eb = vecizeEserBolum(al('source') as String?);
      final eklenme = al('createdAt');
      final guncelleme = al('updatedAt');
      liste.add({
        'latin': latin,
        'osmanlica': osmanlica,
        'eser': eb.eser,
        'bolum': eb.bolum,
        'baslik': vecizeTemiz(al('title') as String?),
        'kategori': vecizeKategorisi(al('categories') as List? ?? const []),
        'siteId': '${d['name']}'.split('/').last,
        if (eklenme is int) 'eklenme': eklenme,
        if (guncelleme is int) 'guncelleme': guncelleme,
      });
    }
    return liste;
  }

  /// Kayitlari havuza, makalelerini makale servisine ekler.
  static int _ekle(List<Map<String, dynamic>> kayitlar) {
    for (final k in kayitlar) {
      final m = k['makale'];
      if (m is Map) {
        VecizeMakaleServisi.instance.canliEkle(
            k['latin'] as String,
            VecizeMakalesi.fromJson(
                jsonDecode(jsonEncode(m)) as Map<String, dynamic>));
      }
    }
    return ContentService.instance.siteVecizeleriniEkle(kayitlar);
  }

  /// Once saklanan kayitlari ekler, sonra siteden tazeler. Hata sessizdir.
  Future<void> senkronla() async {
    final prefs = await SharedPreferences.getInstance();
    final saklanan = <String, Map<String, dynamic>>{};
    final eski = prefs.getString(_onbellek);
    if (eski != null) {
      try {
        for (final e in jsonDecode(eski) as List) {
          final k = Map<String, dynamic>.from(e as Map);
          saklanan[k['siteId'] as String] = k;
        }
        _ekle(saklanan.values.toList());
      } catch (e) {
        debugPrint('site vecize onbellek: $e');
      }
    }
    final c = istemci();
    try {
      final r = await c
          .post(_sorgu,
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
                        'source',
                        'createdAt',
                        'updatedAt',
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
      // Uygulamada (varlikta) zaten olanlar alinmaz; kartlari varlikta.
      final varlikta = {
        for (final i in ContentService.instance.getPool(ContentType.vecize))
          if (i.extra?['site'] != true) i.icerik
      };
      final yeniler = <Map<String, dynamic>>[];
      final gorulen = <String>{};
      for (final k in ayikla(utf8.decode(r.bodyBytes))) {
        final latin = k['latin'] as String;
        if (varlikta.contains(latin) || !gorulen.add(latin)) continue;
        final once = saklanan[k['siteId']];
        if (once != null &&
            once['guncelleme'] == k['guncelleme'] &&
            once['makale'] is Map) {
          k['makale'] = once['makale'];
        } else {
          k['makale'] = await _makale(c, k);
        }
        yeniler.add(k);
      }
      await prefs.setString(_onbellek, jsonEncode(yeniler));
      final n = _ekle(yeniler);
      if (n > 0) debugPrint('siteden $n yeni vecize');
    } catch (e) {
      debugPrint('site vecize senkronu: $e');
    } finally {
      c.close();
    }
  }

  /// Sitedeki makaleden kartlar (vecize_makale.js ile ayni).
  Future<Map<String, dynamic>?> _makale(
      http.Client c, Map<String, dynamic> k) async {
    try {
      final r = await c
          .get(Uri.parse(
              '$_kok/articles/${k['siteId']}?mask.fieldPaths=content'))
          .timeout(const Duration(seconds: 20));
      if (r.statusCode != 200) return null;
      final d = jsonDecode(utf8.decode(r.bodyBytes)) as Map;
      final html = _duz((d['fields'] as Map?)?['content']) as String?;
      return vecizeMakalesiAyikla(html,
          baslik: k['baslik'] as String, kategori: k['kategori'] as String);
    } catch (e) {
      debugPrint('site makale ${k['siteId']}: $e');
      return null;
    }
  }
}
