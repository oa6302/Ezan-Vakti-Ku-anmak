// Risale dersi ekleri: ayet ve hadis, gunumuz insani (durum ve cozum),
// muvazene ve Peygamberimiz/sahabeden ornek kissa.
import 'package:flutter/material.dart';
import 'package:nur_pusulasi/data/ders_ekleri.dart';
import 'package:nur_pusulasi/data/hakikat.dart';
import 'package:nur_pusulasi/data/icerik_hazinesi.dart';
import 'package:nur_pusulasi/data/islami_kissalar.dart';
import 'package:nur_pusulasi/features/kissa/pages/kissa_kutuphanesi_page.dart';
import 'package:nur_pusulasi/l10n/app_localizations.dart';

import '../ortak.dart';

const _yesil = Color(0xFF2E7D32);
const _kirmizi = Color(0xFFC62828);

/// Dersin konularindan ilk eki olan konu.
KonuEki? dersinKonuEki(RisaleDersi d) {
  for (final k in d.hakikatKonulari) {
    final e = konuEkleri[k.name];
    if (e != null) return e;
  }
  return null;
}

class AyetHadisBolumu extends StatelessWidget {
  final DersEki ek;
  const AyetHadisBolumu(this.ek, {super.key});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    Widget alinti(String ikon, KaynakliMetin m, Key key) => Padding(
          key: key,
          padding: const EdgeInsets.only(top: 6),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('$ikon “${m.metin}”',
                style: const TextStyle(
                    fontSize: 15.5, height: 1.6, fontStyle: FontStyle.italic)),
            const SizedBox(height: 4),
            Text('— ${m.kaynak}',
                style: const TextStyle(fontSize: 12, color: Colors.black54)),
          ]),
        );
    return HazineBolum(
      baslik: '📜 ${t.hkAyetHadis}',
      renk: const Color(0xFF00695C),
      cocuk: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        alinti('📖', ek.ayet, const Key('ders_eki_ayet')),
        const Divider(height: 22),
        alinti('🌹', ek.hadis, const Key('ders_eki_hadis')),
      ]),
    );
  }
}

class GunumuzBolumu extends StatelessWidget {
  final KonuEki ek;
  const GunumuzBolumu(this.ek, {super.key});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return HazineBolum(
      key: const Key('ders_eki_gunumuz'),
      baslik: '🌍 ${t.hkGunumuz}',
      renk: const Color(0xFF1565C0),
      cocuk: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(ek.durum, style: const TextStyle(fontSize: 15.5, height: 1.6)),
        const SizedBox(height: 10),
        Text(t.hkCozumYollari,
            style: const TextStyle(fontWeight: FontWeight.w800)),
        for (var i = 0; i < ek.cozumler.length; i++)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text('${i + 1}. ${ek.cozumler[i]}',
                style: const TextStyle(height: 1.5)),
          ),
      ]),
    );
  }
}

class MuvazeneBolumu extends StatelessWidget {
  final KonuEki ek;
  const MuvazeneBolumu(this.ek, {super.key});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    Widget taraf(String baslik, String metin, Color renk, IconData ikon) =>
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: renk.withValues(alpha: 0.07),
            borderRadius: BorderRadius.circular(12),
            border: Border(left: BorderSide(color: renk, width: 3)),
          ),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Icon(ikon, size: 16, color: renk),
              const SizedBox(width: 6),
              Expanded(
                child: Text(baslik,
                    style: TextStyle(fontWeight: FontWeight.w800, color: renk)),
              ),
            ]),
            const SizedBox(height: 4),
            Text(metin, style: const TextStyle(height: 1.45)),
          ]),
        );
    return HazineBolum(
      key: const Key('ders_eki_muvazene'),
      baslik: '⚖️ ${t.hkMuvazene}',
      renk: const Color(0xFF6A4C93),
      cocuk: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        for (final m in ek.muvazeneler) ...[
          const SizedBox(height: 8),
          taraf(m.olumluBaslik, m.olumlu, _yesil, Icons.check_circle_rounded),
          const SizedBox(height: 6),
          taraf(m.olumsuzBaslik, m.olumsuz, _kirmizi, Icons.cancel_rounded),
        ],
      ]),
    );
  }
}

class HayattanOrnekBolumu extends StatelessWidget {
  final OrnekKissa ornek;
  const HayattanOrnekBolumu(this.ornek, {super.key});

  Future<void> _ac(BuildContext context) async {
    if (islamiKissalar.isEmpty) await kissalariYukle();
    final k = islamiKissalar.where((e) => e.id == ornek.kissaId).firstOrNull;
    if (k == null || !context.mounted) return;
    await Navigator.push(context,
        MaterialPageRoute<void>(builder: (_) => KissaDetayPage(kissa: k)));
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return HazineBolum(
      key: const Key('ders_eki_ornek'),
      baslik: '🕌 ${t.hkHayattanOrnek}',
      renk: hazineKirmizi,
      cocuk: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(ornek.baslik,
            style:
                const TextStyle(fontWeight: FontWeight.w800, fontSize: 15.5)),
        const SizedBox(height: 6),
        Text(ornek.ozet, style: const TextStyle(height: 1.55)),
        Align(
          alignment: AlignmentDirectional.centerEnd,
          child: TextButton.icon(
            onPressed: () => _ac(context),
            icon: const Icon(Icons.menu_book_rounded, size: 18),
            label: Text(t.hkKissayiOku),
          ),
        ),
      ]),
    );
  }
}
