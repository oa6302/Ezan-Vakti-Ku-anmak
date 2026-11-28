// Ortak dua karti: sirasiyla tam Arapca (RTL, ortali), Turkce okunus ve anlam.
// Metin kesilmez, kisaltilmaz. Her kartta calisan EZBERLE ve Oku butonu var.
import 'package:nur_pusulasi/app/arabic_fonts.dart';
import 'package:flutter/material.dart';
import 'package:nur_pusulasi/app/dua_ezber_servisi.dart';
import 'package:nur_pusulasi/l10n/app_localizations.dart';

import 'dua_ezber_page.dart';
import 'dua_gorunum.dart';
import 'dua_okuma_page.dart';

const _lacivert = Color(0xFF142747);
const _altin = Color(0xFFB8860B);

class DuaKarti extends StatelessWidget {
  final DuaGorunum dua;
  final List<DuaGorunum> liste;

  /// Ust satirda baslik yerine gosterilecek ozel baslik (or. "Gunun Duasi").
  final Widget? ustSatir;

  /// Kart cercevesi disaridan veriliyorsa (ana sayfa) false.
  final bool cerceve;

  const DuaKarti({
    super.key,
    required this.dua,
    this.liste = const [],
    this.ustSatir,
    this.cerceve = true,
  });

  void _oku(BuildContext context) => Navigator.push(
      context,
      MaterialPageRoute<void>(
          builder: (_) =>
              DuaOkumaPage(dua: dua, liste: liste.isEmpty ? [dua] : liste)));

  void _ezberle(BuildContext context) => Navigator.push(
      context, MaterialPageRoute<void>(builder: (_) => DuaEzberPage(dua: dua)));

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    Widget etiket(String s) => Text(s,
        textAlign: TextAlign.center,
        style: const TextStyle(
            color: _altin,
            fontSize: 10.5,
            letterSpacing: 1.1,
            fontWeight: FontWeight.w800));
    const ara = SizedBox(height: 14);

    final icerik = Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ustSatir ??
              Text(dua.baslik,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                      color: _lacivert,
                      fontSize: 15,
                      fontWeight: FontWeight.w900)),
          if (ustSatir != null) ...[
            const SizedBox(height: 6),
            Text(dua.baslik,
                textAlign: TextAlign.center,
                style: const TextStyle(
                    color: _lacivert,
                    fontSize: 14,
                    fontWeight: FontWeight.w800)),
          ],
          // 1) Arapca: tam metin, sagdan sola, ortali
          if (dua.arapca.trim().isNotEmpty) ...[
            ara,
            etiket(t.dkArapca),
            const SizedBox(height: 6),
            Directionality(
              textDirection: TextDirection.rtl,
              child: Text(dua.arapca,
                  key: const ValueKey('dua_karti_arapca'),
                  textAlign: TextAlign.center,
                  softWrap: true,
                  style: TextStyle(
                      fontFamily: arapcaYaziTipi(),
                      fontFamilyFallback: ArabicFonts.yedek,
                      fontSize: 23,
                      height: 1.9,
                      color: _lacivert)),
            ),
          ],
          // 2) Turkce okunus
          if (dua.okunus.trim().isNotEmpty) ...[
            ara,
            etiket(t.dkOkunus),
            const SizedBox(height: 6),
            Text(dua.okunus,
                key: const ValueKey('dua_karti_okunus'),
                textAlign: TextAlign.center,
                style: const TextStyle(
                    color: _lacivert,
                    fontSize: 14,
                    height: 1.55,
                    fontStyle: FontStyle.italic,
                    fontWeight: FontWeight.w600)),
          ],
          // 3) Turkce anlam (ve varsa aciklama ayri)
          if (dua.anlam.trim().isNotEmpty) ...[
            ara,
            etiket(t.dkAnlam),
            const SizedBox(height: 6),
            Text(dua.anlam,
                key: const ValueKey('dua_karti_anlam'),
                textAlign: TextAlign.center,
                style: const TextStyle(
                    color: Color(0xFF2B3A55), fontSize: 13.5, height: 1.6)),
          ],
          if (dua.aciklama.trim().isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(dua.aciklama,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.black54, fontSize: 12)),
          ],
          if (dua.kaynak.trim().isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(
                [dua.kaynak, if (dua.sihhat.isNotEmpty) dua.sihhat].join(' · '),
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.black45, fontSize: 11)),
          ],
          const SizedBox(height: 12),
          _Eylemler(
              dua: dua,
              onEzberle: () => _ezberle(context),
              onOku: () => _oku(context)),
        ],
      ),
    );
    if (!cerceve) return icerik;
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      clipBehavior: Clip.antiAlias,
      child: InkWell(onTap: () => _oku(context), child: icerik),
    );
  }
}

class _Eylemler extends StatelessWidget {
  final DuaGorunum dua;
  final VoidCallback onEzberle;
  final VoidCallback onOku;
  const _Eylemler(
      {required this.dua, required this.onEzberle, required this.onOku});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final ez = DuaEzberServisi.instance;
    return ListenableBuilder(
      listenable: ez,
      builder: (context, _) {
        final n = ezberParcalari(dua).length;
        final bitti = ez.kayit(dua.id).parcalar.length.clamp(0, n);
        final tamam = ez.tamamlandiMi(dua.id, n);
        return Column(children: [
          if (bitti > 0 && n > 0) ...[
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                  value: bitti / n,
                  minHeight: 5,
                  color: tamam ? const Color(0xFF2E7D32) : _altin,
                  backgroundColor: const Color(0x1A142747)),
            ),
            const SizedBox(height: 4),
            Text(tamam ? t.dkEzberTamam : t.dkParca(bitti, n),
                style: const TextStyle(fontSize: 11, color: Colors.black54)),
            const SizedBox(height: 8),
          ],
          Row(children: [
            Expanded(
              child: FilledButton.icon(
                key: const ValueKey('dua_karti_ezberle'),
                style: FilledButton.styleFrom(
                    backgroundColor: _lacivert,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 12)),
                onPressed: onEzberle,
                icon: const Icon(Icons.menu_book_rounded, size: 18),
                label: Text(t.dkEzberleButon,
                    style: const TextStyle(fontWeight: FontWeight.w800)),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: OutlinedButton.icon(
                key: const ValueKey('dua_karti_oku'),
                style: OutlinedButton.styleFrom(
                    foregroundColor: _lacivert,
                    padding: const EdgeInsets.symmetric(vertical: 12)),
                onPressed: onOku,
                icon: const Icon(Icons.import_contacts_rounded, size: 18),
                label: Text(t.dkOkuButon),
              ),
            ),
          ]),
        ]);
      },
    );
  }
}
