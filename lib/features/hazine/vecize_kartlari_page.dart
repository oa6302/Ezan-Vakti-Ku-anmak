// Vecize makale kartlari: 1 vecize karti + makalenin kartlari + kapanis karti.
// Tum kartlar tek sablonu kullanir; icerik ve ikon vecizenin kendi makalesinden.
import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';

import 'package:nur_pusulasi/app/arabic_fonts.dart';
import 'package:nur_pusulasi/app/content_service.dart';
import 'package:nur_pusulasi/data/vecize_makale.dart';
import 'package:nur_pusulasi/l10n/app_localizations.dart';

const _lacivert = Color(0xFF0B1736);
const _kirmizi = Color(0xFFC8102E);
const _sari = Color(0xFFF5C451);
const _mavi = Color(0xFFEEF3FB);
const _pembe = Color(0xFFFDECEE);
const _koyuKirmizi = Color(0xFF8E1B1B);
const _zemin = Color(0xFFF4F6FA);

/// Turkce buyuk harf (i -> İ, ı -> I); Dart'in toUpperCase'i Turkce degildir.
String trBuyuk(String s) =>
    s.replaceAll('i', 'İ').replaceAll('ı', 'I').toUpperCase();

String vecizePaylasimMetni(ContentItem v) => [
      v.icerik,
      if ((v.altIcerik ?? '').trim().isNotEmpty) v.altIcerik!,
      '— ${v.kaynak ?? 'Bedîüzzaman Said Nursî'}',
    ].join('\n\n');

class VecizeKartlariPage extends StatefulWidget {
  final ContentItem vecize;
  const VecizeKartlariPage({super.key, required this.vecize});

  @override
  State<VecizeKartlariPage> createState() => _VecizeKartlariPageState();
}

class _VecizeKartlariPageState extends State<VecizeKartlariPage> {
  late final Future<VecizeMakalesi?> _makale =
      VecizeMakaleServisi.instance.makale(widget.vecize.icerik);

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: _zemin,
      appBar: AppBar(
        backgroundColor: _zemin,
        foregroundColor: _lacivert,
        elevation: 0,
        title: Text(t.vmMakale,
            style: const TextStyle(fontWeight: FontWeight.w800)),
      ),
      body: FutureBuilder<VecizeMakalesi?>(
        future: _makale,
        builder: (context, snap) {
          if (snap.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          final kartlar = snap.data?.kartlar ?? const <MakaleKarti>[];
          final ikon = makaleIkonu(snap.data?.ikon ?? '');
          final toplam = kartlar.length + 2;
          return PageView.builder(
            key: const ValueKey('vecize_kartlari'),
            itemCount: toplam,
            itemBuilder: (context, i) {
              final Widget icerik;
              if (i == 0) {
                icerik = _VecizeSayfasi(vecize: widget.vecize);
              } else if (i == toplam - 1) {
                icerik = _KapanisSayfasi(vecize: widget.vecize, ikon: ikon);
              } else {
                icerik = _MakaleSayfasi(
                    kart: kartlar[i - 1], sira: i, adet: kartlar.length);
              }
              return _Sayfa(sira: i + 1, toplam: toplam, child: icerik);
            },
          );
        },
      ),
    );
  }
}

class _Sayfa extends StatelessWidget {
  final int sira;
  final int toplam;
  final Widget child;
  const _Sayfa({required this.sira, required this.toplam, required this.child});

  @override
  Widget build(BuildContext context) => Column(children: [
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(18, 8, 18, 8),
            child: child,
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(18, 0, 22, 14),
          child: Align(
            alignment: AlignmentDirectional.centerEnd,
            child: Text('$sira/$toplam',
                style: const TextStyle(
                    color: Color(0xFF4A5A7A),
                    fontWeight: FontWeight.w800,
                    fontSize: 13)),
          ),
        ),
      ]);
}

class _Rozet extends StatelessWidget {
  final String metin;
  const _Rozet(this.metin);

  @override
  Widget build(BuildContext context) => Center(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 9),
          decoration: BoxDecoration(
            color: _kirmizi,
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                  color: _kirmizi.withValues(alpha: 0.35),
                  blurRadius: 14,
                  offset: const Offset(0, 5)),
            ],
          ),
          child: Text(metin,
              textAlign: TextAlign.center,
              style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w900,
                  fontSize: 12,
                  letterSpacing: 0.8)),
        ),
      );
}

BoxDecoration _golgeliKutu(Color renk, {double yaricap = 16}) => BoxDecoration(
      color: renk,
      borderRadius: BorderRadius.circular(yaricap),
      boxShadow: const [
        BoxShadow(
            color: Color(0x1A0B1736), blurRadius: 14, offset: Offset(0, 6)),
      ],
    );

/// 1. kart: Osmanlica asil metin + Latin yazilis (giris ibaresi vurgulu)
class _VecizeSayfasi extends StatelessWidget {
  final ContentItem vecize;
  const _VecizeSayfasi({required this.vecize});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final latin = vecize.icerik;
    // Giris ibaresi: ilk noktali virgul / iki noktaya kadar (metnin ilk yarisinda ise)
    final kes = RegExp(r'[;:]').firstMatch(latin);
    final vurgu = kes != null && kes.start < latin.length * 0.6
        ? latin.substring(0, kes.end)
        : '';
    final osm = (vecize.altIcerik ?? '').trim();
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      _Rozet(t.vmGununVecizesi),
      const SizedBox(height: 18),
      if (osm.isNotEmpty)
        Container(
          padding: const EdgeInsets.fromLTRB(18, 18, 18, 18),
          decoration: _golgeliKutu(Colors.white).copyWith(
              border: const Border(top: BorderSide(color: _kirmizi, width: 4))),
          child: Text(osm,
              textAlign: TextAlign.center,
              textDirection: TextDirection.rtl,
              style: TextStyle(
                  fontFamily: ArabicFonts.aktif(),
                  fontFamilyFallback: ArabicFonts.yedek,
                  color: _lacivert,
                  fontSize: 22,
                  height: 2.0)),
        ),
      const SizedBox(height: 14),
      Container(
        padding: const EdgeInsets.fromLTRB(20, 22, 20, 22),
        decoration: _golgeliKutu(const Color(0xFF0E1E4A)),
        child: Text.rich(
          TextSpan(children: [
            if (vurgu.isNotEmpty)
              TextSpan(
                  text: vurgu,
                  style: const TextStyle(
                      color: _sari, fontWeight: FontWeight.w800)),
            TextSpan(text: latin.substring(vurgu.length)),
          ]),
          key: const ValueKey('vecize_kart_latin'),
          textAlign: TextAlign.center,
          style: const TextStyle(
              color: Colors.white,
              fontSize: 16,
              height: 1.55,
              fontWeight: FontWeight.w500,
              fontFamilyFallback: ArabicFonts.yedek),
        ),
      ),
      const SizedBox(height: 14),
      Text(trBuyuk(vecize.kaynak ?? 'Bedîüzzaman Said Nursî'),
          textAlign: TextAlign.center,
          style: const TextStyle(
              color: _lacivert,
              fontWeight: FontWeight.w900,
              fontSize: 12,
              letterSpacing: 3)),
    ]);
  }
}

/// Makale karti: rozet, baslik, kutular, ayet, slogan (sitedeki kart duzeni)
class _MakaleSayfasi extends StatelessWidget {
  final MakaleKarti kart;
  final int sira;
  final int adet;
  const _MakaleSayfasi(
      {required this.kart, required this.sira, required this.adet});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    String iki(int n) => n.toString().padLeft(2, '0');
    final etiket = kart.etiket.isNotEmpty ? kart.etiket : t.vmTefekkur;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      _Rozet('${iki(sira)} / ${iki(adet)} • ${trBuyuk(etiket)}'),
      const SizedBox(height: 16),
      Row(mainAxisAlignment: MainAxisAlignment.center, children: [
        Icon(makaleIkonu(kart.ikon), color: _kirmizi, size: 24),
      ]),
      const SizedBox(height: 8),
      Text(trBuyuk(kart.baslik),
          textAlign: TextAlign.center,
          style: const TextStyle(
              color: _lacivert,
              fontSize: 21,
              height: 1.25,
              fontWeight: FontWeight.w900,
              shadows: [
                Shadow(
                    color: Color(0x330B1736),
                    blurRadius: 6,
                    offset: Offset(0, 2)),
              ])),
      const SizedBox(height: 16),
      for (final k in kart.kutular) ...[
        _Kutu(kutu: k),
        const SizedBox(height: 12),
      ],
      if (kart.ayet.isNotEmpty) ...[
        Container(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
          decoration: _golgeliKutu(const Color(0xFFE9EEF6)).copyWith(
              border: const Border(top: BorderSide(color: _kirmizi, width: 3))),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Padding(
                padding: EdgeInsets.only(top: 3),
                child: Icon(Icons.menu_book_rounded, color: _kirmizi, size: 18),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(kart.ayet,
                    style: const TextStyle(
                        color: _lacivert,
                        fontSize: 15,
                        height: 1.5,
                        fontStyle: FontStyle.italic)),
              ),
            ]),
            if (kart.ayetKaynak.isNotEmpty) ...[
              const SizedBox(height: 6),
              Text('(${kart.ayetKaynak})',
                  style: const TextStyle(
                      color: _kirmizi,
                      fontSize: 14,
                      fontWeight: FontWeight.w800)),
            ],
          ]),
        ),
        const SizedBox(height: 16),
      ],
      if (kart.slogan.isNotEmpty)
        Container(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
          decoration: _golgeliKutu(const Color(0xFF0E1E4A), yaricap: 14)
              .copyWith(
                  border: const Border(
                      bottom: BorderSide(color: _kirmizi, width: 5))),
          child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            const Icon(Icons.bolt_rounded, color: Colors.white, size: 20),
            const SizedBox(width: 6),
            Flexible(
              child: Text(trBuyuk(kart.slogan),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                      height: 1.35,
                      fontWeight: FontWeight.w900)),
            ),
          ]),
        ),
    ]);
  }
}

class _Kutu extends StatelessWidget {
  final MakaleKutusu kutu;
  const _Kutu({required this.kutu});

  @override
  Widget build(BuildContext context) {
    final olumsuz = kutu.tur == 'olumsuz';
    final kenar = olumsuz ? _kirmizi : _lacivert;
    final yazi = olumsuz ? _koyuKirmizi : _lacivert;
    return Container(
      decoration: _golgeliKutu(olumsuz ? _pembe : _mavi)
          .copyWith(border: Border(left: BorderSide(color: kenar, width: 6))),
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        if (kutu.baslik.isNotEmpty) ...[
          Row(children: [
            Container(
                width: 9,
                height: 9,
                decoration: BoxDecoration(
                    color: olumsuz ? _kirmizi : _lacivert,
                    shape: BoxShape.circle)),
            const SizedBox(width: 8),
            Expanded(
              child: Text('${kutu.baslik}:',
                  style: TextStyle(
                      color: olumsuz ? _kirmizi : _lacivert,
                      fontSize: 17,
                      fontWeight: FontWeight.w900)),
            ),
          ]),
          const SizedBox(height: 6),
        ],
        Text(kutu.metin,
            style: TextStyle(
                color: yazi,
                fontSize: 15,
                height: 1.5,
                fontWeight: FontWeight.w600)),
      ]),
    );
  }
}

/// Kapanis karti: paylasma ve diger vecizelere gecis
class _KapanisSayfasi extends StatelessWidget {
  final ContentItem vecize;
  final IconData ikon;
  const _KapanisSayfasi({required this.vecize, required this.ikon});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return Container(
      margin: const EdgeInsets.only(top: 24),
      padding: const EdgeInsets.fromLTRB(18, 22, 18, 18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
            colors: [Color(0xFF10264B), Color(0xFF1B3A66)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight),
        borderRadius: BorderRadius.circular(26),
        border:
            const Border(top: BorderSide(color: Color(0xFFC08A3E), width: 5)),
        boxShadow: const [
          BoxShadow(
              color: Color(0x330B1736), blurRadius: 20, offset: Offset(0, 8)),
        ],
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Container(
            width: 56,
            height: 56,
            margin: const EdgeInsets.only(top: 40, right: 14),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                  colors: [Color(0xFFE0832F), _kirmizi],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(ikon, color: Colors.white, size: 28),
          ),
          Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(t.vmBirlikte,
                  style: const TextStyle(
                      color: Color(0xFFC08A3E),
                      fontWeight: FontWeight.w800,
                      fontSize: 13,
                      letterSpacing: 2)),
              const SizedBox(height: 10),
              Text(t.vmTefekkurBaslik,
                  style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                      fontSize: 19,
                      height: 1.3)),
              const SizedBox(height: 10),
              Text(t.vmTefekkurMetin,
                  style: const TextStyle(
                      color: Color(0xFFD9E1EE), fontSize: 14, height: 1.55)),
              const SizedBox(height: 14),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(14, 12, 12, 12),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(12),
                  border: const Border(
                      left: BorderSide(color: Color(0xFFC08A3E), width: 4)),
                ),
                child: Text('“${t.vmTefekkurAlinti}”',
                    style: const TextStyle(
                        color: Color(0xFFE6ECF5),
                        fontStyle: FontStyle.italic,
                        fontSize: 15,
                        height: 1.45)),
              ),
            ]),
          ),
        ]),
        const SizedBox(height: 18),
        Row(children: [
          Expanded(
            child: FilledButton.icon(
              key: const ValueKey('vecize_kart_paylas'),
              style: FilledButton.styleFrom(
                  backgroundColor: _kirmizi,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14))),
              onPressed: () => SharePlus.instance
                  .share(ShareParams(text: vecizePaylasimMetni(vecize))),
              icon: const Icon(Icons.share_rounded, size: 18),
              label: Text(t.vmPaylas, overflow: TextOverflow.ellipsis),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: OutlinedButton(
              key: const ValueKey('vecize_kart_diger'),
              style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.white,
                  backgroundColor: Colors.white.withValues(alpha: 0.08),
                  side: BorderSide(color: Colors.white.withValues(alpha: 0.4)),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14))),
              onPressed: () => Navigator.pushReplacement(
                  context,
                  MaterialPageRoute<void>(
                      builder: (_) => const VecizeListesiPage())),
              child: Text(t.vmDiger,
                  textAlign: TextAlign.center, overflow: TextOverflow.ellipsis),
            ),
          ),
        ]),
      ]),
    );
  }
}

/// Tum vecizeler: arama + dokununca makale kartlari
class VecizeListesiPage extends StatefulWidget {
  const VecizeListesiPage({super.key});

  @override
  State<VecizeListesiPage> createState() => _VecizeListesiPageState();
}

class _VecizeListesiPageState extends State<VecizeListesiPage> {
  String _ara = '';

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final q = _ara.toLowerCase();
    final liste = ContentService.instance
        .getPool(ContentType.vecize)
        .where((v) => q.isEmpty || v.icerik.toLowerCase().contains(q))
        .toList();
    return Scaffold(
      backgroundColor: _zemin,
      appBar: AppBar(
          backgroundColor: _zemin,
          foregroundColor: _lacivert,
          title: Text(t.vmVecizeler,
              style: const TextStyle(fontWeight: FontWeight.w800))),
      body: Column(children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
          child: TextField(
            key: const ValueKey('vecize_ara'),
            onChanged: (s) => setState(() => _ara = s),
            decoration: InputDecoration(
              hintText: t.vmAra,
              prefixIcon: const Icon(Icons.search_rounded),
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide.none),
            ),
          ),
        ),
        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
            itemCount: liste.length,
            separatorBuilder: (_, __) => const SizedBox(height: 10),
            itemBuilder: (context, i) {
              final v = liste[i];
              return Material(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                child: InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute<void>(
                          builder: (_) => VecizeKartlariPage(vecize: v))),
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Row(children: [
                      const Icon(Icons.format_quote_rounded, color: _kirmizi),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(v.icerik,
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                                color: _lacivert,
                                height: 1.4,
                                fontWeight: FontWeight.w600)),
                      ),
                    ]),
                  ),
                ),
              );
            },
          ),
        ),
      ]),
    );
  }
}
