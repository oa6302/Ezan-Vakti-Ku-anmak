// Risale derslerine ekler: dogrulanmis ayet/hadis havuzundan secilen ayet ve
// hadis, Peygamberimiz ve sahabeden ornek kissa (ders basina) ile gunumuz
// insaninin durumu, cozum yollari ve muvazeneler (konu basina).
// Uretim: tooling/icerik/ders_ekleri.js
import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;

const dersEkleriVarligi = 'assets/content/ders_ekleri.json';
const konuEkleriVarligi = 'assets/content/hakikat_konu_ekleri.json';

class KaynakliMetin {
  final String metin;
  final String kaynak;
  const KaynakliMetin(this.metin, this.kaynak);

  factory KaynakliMetin.fromJson(Map<String, dynamic> j) => KaynakliMetin(
      j['metin'] as String? ?? '', j['kaynak'] as String? ?? '');
}

class OrnekKissa {
  final String kissaId;
  final String kategori;
  final String baslik;
  final String ozet;
  const OrnekKissa(
      {required this.kissaId,
      required this.kategori,
      required this.baslik,
      required this.ozet});

  factory OrnekKissa.fromJson(Map<String, dynamic> j) => OrnekKissa(
        kissaId: j['kissaId'] as String? ?? '',
        kategori: j['kategori'] as String? ?? '',
        baslik: j['baslik'] as String? ?? '',
        ozet: j['ozet'] as String? ?? '',
      );
}

class DersEki {
  final String tema;
  final KaynakliMetin ayet;
  final KaynakliMetin hadis;
  final OrnekKissa? ornek;
  const DersEki(
      {required this.tema,
      required this.ayet,
      required this.hadis,
      this.ornek});

  factory DersEki.fromJson(Map<String, dynamic> j) {
    Map<String, dynamic> m(Object? e) => Map<String, dynamic>.from(e as Map);
    return DersEki(
      tema: j['tema'] as String? ?? '',
      ayet: KaynakliMetin.fromJson(m(j['ayet'])),
      hadis: KaynakliMetin.fromJson(m(j['hadis'])),
      ornek: j['ornek'] == null ? null : OrnekKissa.fromJson(m(j['ornek'])),
    );
  }
}

/// Iki zit tavrin karsilastirmasi (iman/kufur, uygulama/uygulamama...).
class Muvazene {
  final String olumluBaslik;
  final String olumlu;
  final String olumsuzBaslik;
  final String olumsuz;
  const Muvazene(
      this.olumluBaslik, this.olumlu, this.olumsuzBaslik, this.olumsuz);

  factory Muvazene.fromJson(Map<String, dynamic> j) {
    final o = List<String>.from(j['olumlu'] as List);
    final s = List<String>.from(j['olumsuz'] as List);
    return Muvazene(o[0], o[1], s[0], s[1]);
  }
}

class KonuEki {
  final String durum;
  final List<String> cozumler;
  final List<Muvazene> muvazeneler;
  const KonuEki(
      {required this.durum,
      required this.cozumler,
      required this.muvazeneler});

  factory KonuEki.fromJson(Map<String, dynamic> j) => KonuEki(
        durum: j['durum'] as String? ?? '',
        cozumler: List<String>.from(j['cozumler'] as List? ?? const []),
        muvazeneler: [
          for (final m in j['muvazeneler'] as List? ?? const [])
            Muvazene.fromJson(Map<String, dynamic>.from(m as Map)),
        ],
      );
}

final Map<String, DersEki> dersEkleri = {};
final Map<String, KonuEki> konuEkleri = {};

/// Yerel varliklardan okur; tekrar cagrilinca yeniden okumaz.
Future<void> dersEkleriniYukle({bool zorla = false}) async {
  if (dersEkleri.isNotEmpty && !zorla) return;
  Future<Map<String, dynamic>> oku(String p) async =>
      Map<String, dynamic>.from(
          jsonDecode(await rootBundle.loadString(p)) as Map);
  final d = await oku(dersEkleriVarligi);
  final k = await oku(konuEkleriVarligi);
  dersEkleri
    ..clear()
    ..addAll(d.map((id, v) =>
        MapEntry(id, DersEki.fromJson(Map<String, dynamic>.from(v as Map)))));
  konuEkleri
    ..clear()
    ..addAll(k.map((id, v) =>
        MapEntry(id, KonuEki.fromJson(Map<String, dynamic>.from(v as Map)))));
}
