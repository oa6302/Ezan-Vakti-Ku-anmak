import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:nur_pusulasi/data/vecize_makale.dart';
import 'package:nur_pusulasi/data/vecize_makale_ayikla.dart';

// Node (tooling/icerik/vecize_makale.js) ile ayni sonuc.
// Ornekler: node tooling/icerik/vecize_makale_ornek.js <dokum> test/veri/vecize_makale_ornekleri.json
// Tam denetim (yerel): ... build/vecize_makale_tum.json --tum
void _karsilastir(String yol) {
  final ornekler = jsonDecode(File(yol).readAsStringSync()) as List;
  var i = 0;
  for (final o in ornekler.cast<Map<String, dynamic>>()) {
    final b = o['beklenen'] as Map<String, dynamic>;
    final neden = '$yol #$i ${o['title']}';
    expect(vecizeTemiz(o['title'] as String), b['baslik'], reason: neden);
    expect(vecizeKategorisi(o['categories'] as List), b['kategori'],
        reason: neden);
    final eb = vecizeEserBolum(o['source'] as String);
    expect([eb.eser, eb.bolum], [b['eser'], b['bolum']], reason: neden);
    final m = vecizeMakalesiAyikla(o['html'] as String,
        baslik: b['baslik'] as String, kategori: b['kategori'] as String);
    // JSON uzerinden: tur farklari (int/double, Map tipleri) karistirilmaz
    expect(jsonDecode(jsonEncode(m)), b['makale'], reason: neden);
    i++;
  }
}

void main() {
  test('site makalesi Node ile ayni kartlara ayrilir (ornekler)', () {
    _karsilastir('test/veri/vecize_makale_ornekleri.json');
  });

  test('tam liste (varsa)', () {
    const tum = 'build/vecize_makale_tum.json';
    if (!File(tum).existsSync()) return;
    _karsilastir(tum);
  });

  test('yeni kart sablonu: ozet, temsil, soru ve ek kaynak okunur', () {
    final html =
        File('standartlar/vecize_kart_sablonu.html').readAsStringSync();
    final m = VecizeMakalesi.fromJson(
        jsonDecode(jsonEncode(vecizeMakalesiAyikla(html)))
            as Map<String, dynamic>);
    expect(m.kartlar.length, 5);
    for (final k in m.kartlar) {
      expect([k.etiket, k.baslik, k.ozet, k.temsil, k.soru, k.slogan],
          everyElement(isNotEmpty));
      expect(k.kutular.map((x) => x.tur),
          ['olumlu', 'olumlu', 'olumsuz', 'olumsuz']);
    }
  });

  test('ayiklanan makale uygulama modeline okunur', () {
    final o = (jsonDecode(File('test/veri/vecize_makale_ornekleri.json')
            .readAsStringSync()) as List)
        .first as Map<String, dynamic>;
    final m = VecizeMakalesi.fromJson(
        jsonDecode(jsonEncode(vecizeMakalesiAyikla(o['html'] as String)))
            as Map<String, dynamic>);
    expect(m.kartlar, isNotEmpty);
    expect(m.ikon, isNotEmpty);
  });
}
