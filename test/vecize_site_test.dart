import 'dart:convert';

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:nur_pusulasi/data/vecize_makale.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:nur_pusulasi/app/content_service.dart';
import 'package:nur_pusulasi/app/vecize_site_servisi.dart';

Map<String, dynamic> _belge(String id, String latin, int eklenme,
        {String kat = 'İMAN ESASLARI'}) =>
    {
      'document': {
        'name': 'projects/p/databases/(default)/documents/articles/$id',
        'fields': {
          'prompt': {'stringValue': '“$latin\n”'},
          'ottomanContent': {'stringValue': 'ایمان نوردر'},
          'title': {'stringValue': 'Başlık $id'},
          'categories': {
            'arrayValue': {
              'values': [
                {'stringValue': kat}
              ]
            }
          },
          'createdAt': {'integerValue': '$eklenme'},
        },
      },
    };

void main() {
  test('runQuery yaniti vecize kaydina cevrilir', () {
    final govde = jsonEncode([
      _belge('a1', 'İman hem nurdur  hem kuvvettir.', 1000),
      {'readTime': 'x'},
      _belge('a2', 'Osmanlıcasız', 2000)
        ..['document']['fields'].remove('ottomanContent'),
    ]);
    final l = VecizeSiteServisi.ayikla(govde);
    expect(l, hasLength(1));
    expect(l.first['latin'], 'İman hem nurdur hem kuvvettir.');
    expect(l.first['kategori'], 'İman Esasları');
    expect(l.first['siteId'], 'a1');
    expect(l.first['eklenme'], 1000);
  });

  test('sitede bugun eklenen vecize gunun vecizesi olur', () {
    final bugun = DateTime(2026, 12, 9, 10);
    final dun = bugun.subtract(const Duration(days: 1));
    final havuz = [
      for (final (i, t) in [
        (1, dun),
        (2, bugun),
        (3, bugun.add(const Duration(hours: 2)))
      ])
        ContentService.vecizeKaydi({
          'latin': 'vecize $i',
          'osmanlica': 'و',
          'eklenme': t.millisecondsSinceEpoch,
        }),
      ContentService.vecizeKaydi({'latin': 'eski', 'osmanlica': 'و'}),
    ];
    expect(ContentService.gunEklenenVecize(havuz, bugun)?.icerik, 'vecize 3');
    expect(ContentService.gunEklenenVecize(havuz, dun)?.icerik, 'vecize 1');
    expect(
        ContentService.gunEklenenVecize(
            havuz, bugun.add(const Duration(days: 3))),
        isNull);
  });

  test('site vecizesi havuza bir kez eklenir', () {
    final cs = ContentService.instance;
    final once = cs.getPool(ContentType.vecize).length;
    final k = {'latin': 'Test vecizesi xyz', 'osmanlica': 'و', 'eklenme': 5};
    expect(cs.siteVecizeleriniEkle([k, k]), 1);
    expect(cs.siteVecizeleriniEkle([k]), 0);
    final yeni = cs.getPool(ContentType.vecize).last;
    expect(cs.getPool(ContentType.vecize).length, once + 1);
    expect(yeni.extra?['site'], isTrue);
    expect(yeni.kaynak, 'BEDÎÜZZAMAN SAİD NURSÎ');
  });

  test('senkron: yeni vecize makale kartlariyla gelir, makale bir kez iner',
      () async {
    SharedPreferences.setMockInitialValues({});
    final ornek = (jsonDecode(File('test/veri/vecize_makale_ornekleri.json')
            .readAsStringSync()) as List)
        .first as Map<String, dynamic>;
    var makaleIstegi = 0;
    final belge = _belge('yeni1', 'Senkron deneme vecizesi', 7)
      ..['document']['fields']['updatedAt'] = {'integerValue': '9'};
    VecizeSiteServisi.instance.istemci = () => MockClient((r) async {
          if (r.method == 'POST') {
            return http.Response.bytes(utf8.encode(jsonEncode([belge])), 200);
          }
          makaleIstegi++;
          return http.Response.bytes(
              utf8.encode(jsonEncode({
                'fields': {
                  'content': {'stringValue': ornek['html']}
                }
              })),
              200);
        });
    await VecizeSiteServisi.instance.senkronla();
    final m =
        await VecizeMakaleServisi.instance.makale('Senkron deneme vecizesi');
    expect(m?.kartlar, isNotEmpty);
    expect(
        ContentService.instance
            .getPool(ContentType.vecize)
            .any((i) => i.icerik == 'Senkron deneme vecizesi'),
        isTrue);
    await VecizeSiteServisi.instance.senkronla();
    expect(makaleIstegi, 1);
  });
}
