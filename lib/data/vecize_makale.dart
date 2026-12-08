// Vecize makale kartlari: her makale 5 kart (tema, iman/gaflet nazari, ayet + hadis,
// slogan). Uretim: tooling/icerik/makale5/makale5_derle.js.
// Varlik: assets/content/vecize_makaleleri.json (anahtar: vecizenin Latin metni).
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;

const vecizeMakaleVarligi = 'assets/content/vecize_makaleleri.json';

class MakaleKutusu {
  /// olumlu (iman nazari), olumsuz (gaflet/dalalet nazari), notr (aciklama)
  final String tur;
  final String baslik;
  final String metin;
  const MakaleKutusu(this.tur, this.baslik, this.metin);

  factory MakaleKutusu.fromJson(Map<String, dynamic> j) => MakaleKutusu(
      j['tur'] as String? ?? 'notr',
      j['baslik'] as String? ?? '',
      j['metin'] as String? ?? '');
}

class MakaleKarti {
  final String etiket;
  final String ikon;
  final String baslik;
  final List<MakaleKutusu> kutular;
  final String ayet;
  final String ayetKaynak;
  final String hadis;
  final String hadisKaynak;
  final String slogan;
  const MakaleKarti({
    required this.etiket,
    required this.ikon,
    required this.baslik,
    required this.kutular,
    this.ayet = '',
    this.ayetKaynak = '',
    this.hadis = '',
    this.hadisKaynak = '',
    this.slogan = '',
  });

  factory MakaleKarti.fromJson(Map<String, dynamic> j) {
    final a = j['ayet'] as Map<String, dynamic>?;
    final h = j['hadis'] as Map<String, dynamic>?;
    return MakaleKarti(
      etiket: j['etiket'] as String? ?? '',
      ikon: j['ikon'] as String? ?? '',
      baslik: j['baslik'] as String? ?? '',
      kutular: [
        for (final k in (j['kutular'] as List? ?? const []))
          MakaleKutusu.fromJson(k as Map<String, dynamic>)
      ],
      ayet: a?['metin'] as String? ?? '',
      ayetKaynak: a?['kaynak'] as String? ?? '',
      hadis: h?['metin'] as String? ?? '',
      hadisKaynak: h?['kaynak'] as String? ?? '',
      slogan: j['slogan'] as String? ?? '',
    );
  }
}

class VecizeMakalesi {
  final String ikon;
  final List<MakaleKarti> kartlar;
  const VecizeMakalesi(this.ikon, this.kartlar);

  factory VecizeMakalesi.fromJson(Map<String, dynamic> j) => VecizeMakalesi(
        j['ikon'] as String? ?? '',
        [
          for (final k in (j['kartlar'] as List? ?? const []))
            MakaleKarti.fromJson(k as Map<String, dynamic>)
        ],
      );
}

/// Makaleler ilk istekte bir kez yuklenir (buyuk varlik; uygulama acilisini yormaz).
class VecizeMakaleServisi {
  VecizeMakaleServisi._();
  static final instance = VecizeMakaleServisi._();

  Map<String, VecizeMakalesi>? _hepsi;

  /// Siteden canli gelen vecizelerin kartlari (varlikta henuz yok).
  final Map<String, VecizeMakalesi> _canli = {};

  void canliEkle(String latin, VecizeMakalesi m) => _canli[latin] = m;

  Future<Map<String, VecizeMakalesi>> yukle() async {
    if (_hepsi != null) return _hepsi!;
    try {
      final ham = jsonDecode(await rootBundle.loadString(vecizeMakaleVarligi))
          as Map<String, dynamic>;
      _hepsi = ham.map((k, v) =>
          MapEntry(k, VecizeMakalesi.fromJson(v as Map<String, dynamic>)));
    } catch (e) {
      debugPrint('vecize_makaleleri: $e');
      _hepsi = const {};
    }
    return _hepsi!;
  }

  Future<VecizeMakalesi?> makale(String latin) async =>
      (await yukle())[latin] ?? _canli[latin];
}

/// Kart ikon anahtari -> ikon (vecize_makale.js ile ayni anahtarlar)
IconData makaleIkonu(String anahtar) => switch (anahtar) {
      'mucevher' => Icons.diamond_rounded,
      'baris' => Icons.flutter_dash_rounded,
      'yildiz' => Icons.auto_awesome_rounded,
      'kitap' => Icons.menu_book_rounded,
      'yaprak' => Icons.eco_rounded,
      'isik' => Icons.lightbulb_rounded,
      'kalp' => Icons.favorite_rounded,
      'ates' => Icons.local_fire_department_rounded,
      'ay' => Icons.nightlight_round,
      'terazi' => Icons.balance_rounded,
      'pusula' => Icons.explore_rounded,
      'dunya' => Icons.public_rounded,
      'kalkan' => Icons.shield_rounded,
      'zaman' => Icons.hourglass_bottom_rounded,
      'hedef' => Icons.track_changes_rounded,
      'dua' => Icons.volunteer_activism_rounded,
      'cami' => Icons.mosque_rounded,
      'su' => Icons.water_drop_rounded,
      'akil' => Icons.psychology_rounded,
      'goz' => Icons.visibility_rounded,
      'simsek' => Icons.bolt_rounded,
      'firtina' => Icons.cyclone_rounded,
      'sonsuz' => Icons.all_inclusive_rounded,
      'gunes' => Icons.wb_sunny_rounded,
      'saray' => Icons.account_balance_rounded,
      'kainat' => Icons.blur_on_rounded,
      'insan' => Icons.person_rounded,
      'anahtar' => Icons.key_rounded,
      'dag' => Icons.terrain_rounded,
      'soru' => Icons.help_rounded,
      'odul' => Icons.emoji_events_rounded,
      _ => Icons.auto_awesome_rounded,
    };
