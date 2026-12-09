// Akilli asistanin cevabi: konu, gunumuz/cozum, ayet-hadis, Risale, vecize,
// dua, hayattan ornek, muvazene ve ilgili dersler. Istenen tur (ornegin
// "sabir hakkinda hadis") one alinir. Parcalar ders ekleri bolumleriyle ortak.
import 'package:flutter/material.dart';
import 'package:nur_pusulasi/data/hakikat.dart';
import 'package:nur_pusulasi/features/hazine/hakikat/ders_ekleri_bolumleri.dart';
import 'package:nur_pusulasi/features/hazine/hakikat/hakikat_ortak.dart';
import 'package:nur_pusulasi/features/hazine/hakikat/hakikat_sayfalari.dart';
import 'package:nur_pusulasi/features/hazine/ortak.dart';
import 'package:nur_pusulasi/features/hazine/risale_dersleri_page.dart';
import 'package:nur_pusulasi/l10n/app_localizations.dart';

import '../data/asistan_beyni.dart';

const _navy = Color(0xFF0A1F44);

class AsistanCevapKarti extends StatelessWidget {
  final AsistanCevabi cevap;
  const AsistanCevapKarti(this.cevap, {super.key});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final c = cevap;
    final konu = c.konular.first;

    final bolumler = <IcerikTuru?, Widget>{
      null: c.konuEki == null
          ? const SizedBox.shrink()
          : GunumuzBolumu(c.konuEki!),
      IcerikTuru.ayet: c.dersEki == null
          ? const SizedBox.shrink()
          : AyetHadisBolumu(c.dersEki!),
      IcerikTuru.risale: c.risale == null
          ? const SizedBox.shrink()
          : HazineBolum(
              key: const Key('asistan_risale'),
              baslik: '📜 ${t.asRisaleden}',
              renk: const Color(0xFF6A4C93),
              cocuk: _Alinti(c.risale!.latin, c.risale!.kaynak),
            ),
      IcerikTuru.vecize: c.vecize == null
          ? const SizedBox.shrink()
          : HazineBolum(
              key: const Key('asistan_vecize'),
              baslik: '✨ ${t.asVecize}',
              renk: const Color(0xFF2FAE7F),
              cocuk: _Alinti(c.vecize!.icerik, c.vecize!.kaynak ?? ''),
            ),
      IcerikTuru.dua: c.dua == null
          ? const SizedBox.shrink()
          : HazineBolum(
              key: const Key('asistan_dua'),
              baslik: '🤲 ${t.asDua}',
              renk: const Color(0xFF00695C),
              cocuk: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (c.dua!.arapca.isNotEmpty)
                      ArapcaMetin(c.dua!.arapca, boyut: 22),
                    if (c.dua!.okunus.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Text(c.dua!.okunus,
                          style: const TextStyle(fontStyle: FontStyle.italic)),
                    ],
                    const SizedBox(height: 6),
                    Text(c.dua!.anlam, style: const TextStyle(height: 1.6)),
                    const SizedBox(height: 6),
                    Text('📚 ${c.dua!.kaynak}',
                        style: const TextStyle(
                            fontSize: 12, color: Colors.black54)),
                  ]),
            ),
      IcerikTuru.kissa: c.ornek == null
          ? const SizedBox.shrink()
          : HayattanOrnekBolumu(c.ornek!),
    };
    // Soruda istenen turler once (hadis ayetle ayni bolumde), kalanlar olagan sirada
    final once = [
      for (final i in c.istenen) i == IcerikTuru.hadis ? IcerikTuru.ayet : i
    ];
    final sira = <IcerikTuru?>[
      ...once.toSet(),
      for (final k in bolumler.keys)
        if (!once.contains(k)) k,
    ];

    return Column(
      key: const Key('asistan_cevap'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: 6,
          runSpacing: 6,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text('${t.asKonu}:',
                style: const TextStyle(
                    color: _navy, fontWeight: FontWeight.w900, fontSize: 13)),
            for (final k in c.konular) _KonuCipi(k),
          ],
        ),
        for (final k in sira) bolumler[k]!,
        if (c.konuEki != null) MuvazeneBolumu(c.konuEki!),
        if (c.dersler.isNotEmpty)
          HazineBolum(
            key: const Key('asistan_dersler'),
            baslik: '📚 ${t.asIlgiliDersler}',
            cocuk: Material(
                type: MaterialType.transparency,
                child: Column(children: [
                  for (final d in c.dersler)
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      dense: true,
                      leading: Icon(konu.ikon, color: HkRenk.lacivert),
                      title: Text(d.baslik,
                          style: const TextStyle(fontWeight: FontWeight.w700)),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute<void>(
                              builder: (_) => RisaleDersPage(ders: d))),
                    ),
                  Align(
                    alignment: AlignmentDirectional.centerEnd,
                    child: TextButton.icon(
                      onPressed: () => Navigator.push(
                          context,
                          MaterialPageRoute<void>(
                              builder: (_) => HakikatKonuPage(konu: konu))),
                      icon: const Icon(Icons.travel_explore_rounded, size: 18),
                      label: Text(t.asKonuSayfasi),
                    ),
                  ),
                ])),
          ),
        const SizedBox(height: 10),
        Text(t.asCevapNotu,
            style: const TextStyle(fontSize: 11, color: Colors.black54)),
      ],
    );
  }
}

class _KonuCipi extends StatelessWidget {
  final HakikatKonusu konu;
  const _KonuCipi(this.konu);

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return ActionChip(
      avatar: Icon(konu.ikon, size: 16, color: HkRenk.lacivert),
      label: Text(konuAdi(t, konu), style: const TextStyle(fontSize: 12)),
      visualDensity: VisualDensity.compact,
      onPressed: () => Navigator.push(context,
          MaterialPageRoute<void>(builder: (_) => HakikatKonuPage(konu: konu))),
    );
  }
}

class _Alinti extends StatelessWidget {
  final String metin;
  final String kaynak;
  const _Alinti(this.metin, this.kaynak);

  @override
  Widget build(BuildContext context) =>
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('“$metin”',
            style: const TextStyle(
                fontSize: 15.5, height: 1.6, fontStyle: FontStyle.italic)),
        if (kaynak.isNotEmpty) ...[
          const SizedBox(height: 4),
          Text('— $kaynak',
              style: const TextStyle(fontSize: 12, color: Colors.black54)),
        ],
      ]);
}
