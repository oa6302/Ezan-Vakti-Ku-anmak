// Vecize makale kartlari: 1 vecize karti + makalenin kartlari + kapanis karti.
// Tum kartlar tek sablonu kullanir; icerik ve ikon vecizenin kendi makalesinden.
import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';

import 'package:nur_pusulasi/app/arabic_fonts.dart';
import 'package:nur_pusulasi/app/content_service.dart';
import 'package:nur_pusulasi/data/hakikat.dart';
import 'package:nur_pusulasi/data/vecize_makale.dart';
import 'package:nur_pusulasi/l10n/app_localizations.dart';

import 'hakikat/hakikat_ortak.dart' show konuAdi;

const _lacivert = Color(0xFF0B1736);
const _kirmizi = Color(0xFFD91E36);
const _sari = Color(0xFFF5C451);
const _mavi = Color(0xFFF1F5F9);
const _pembe = Color(0xFFFFF1F2);
const _zemin = Color(0xFFF4F6FA);

/// Makale kartlari: Times New Roman benzeri serif (gomulu Amiri'nin Latin harfleri)
const _serif = 'Matbu';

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

/// Makale karti (5 kartlik bicim): rozet, baslik, iman nazari (mavi), gaflet
/// nazari (kirmizi), Ayet + Hadis kaynak kutusu, ⚡ slogan.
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
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 20, 18, 18),
      decoration: _golgeliKutu(Colors.white, yaricap: 18),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        _Rozet('${iki(sira)} / ${iki(adet)} • ${trBuyuk(etiket)}'),
        const SizedBox(height: 16),
        Text(kart.baslik,
            textAlign: TextAlign.center,
            style: const TextStyle(
                fontFamily: _serif,
                color: _lacivert,
                fontSize: 22,
                height: 1.3,
                fontWeight: FontWeight.w700)),
        const SizedBox(height: 16),
        for (final k in kart.kutular) ...[
          _Kutu(kutu: k),
          const SizedBox(height: 12),
        ],
        if (kart.ayet.isNotEmpty || kart.hadis.isNotEmpty) ...[
          Container(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
            decoration: BoxDecoration(
              color: const Color(0xFFEEF2F6),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: const Color(0xFF94A3B8)),
            ),
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              if (kart.ayet.isNotEmpty)
                _Kaynak(t.vmAyet, kart.ayet, kart.ayetKaynak),
              if (kart.ayet.isNotEmpty && kart.hadis.isNotEmpty)
                const Divider(color: Color(0xFF94A3B8), height: 20),
              if (kart.hadis.isNotEmpty)
                _Kaynak(t.vmHadis, kart.hadis, kart.hadisKaynak),
            ]),
          ),
          const SizedBox(height: 14),
        ],
        if (kart.slogan.isNotEmpty)
          Container(
            padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              gradient:
                  const LinearGradient(colors: [_lacivert, Color(0xFF1E3A6E)]),
            ),
            child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              const Icon(Icons.bolt_rounded,
                  color: Color(0xFFFACC15), size: 20),
              const SizedBox(width: 6),
              Flexible(
                child: Text(kart.slogan,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                        fontFamily: _serif,
                        color: Colors.white,
                        fontSize: 15.5,
                        height: 1.4,
                        fontWeight: FontWeight.w700)),
              ),
            ]),
          ),
      ]),
    );
  }
}

/// Kaynak kutusundaki tek satir: "Âyet:" / "Hadis:" + metin + (kaynak)
class _Kaynak extends StatelessWidget {
  final String etiket;
  final String metin;
  final String kaynak;
  const _Kaynak(this.etiket, this.metin, this.kaynak);

  @override
  Widget build(BuildContext context) => Text.rich(
        TextSpan(children: [
          TextSpan(
              text: '$etiket: ',
              style: const TextStyle(fontWeight: FontWeight.w700)),
          TextSpan(
              text: metin, style: const TextStyle(fontStyle: FontStyle.italic)),
          if (kaynak.isNotEmpty)
            TextSpan(
                text: ' ($kaynak)',
                style: const TextStyle(
                    color: Color(0xFF475569), fontWeight: FontWeight.w700)),
        ]),
        style: const TextStyle(
            fontFamily: _serif, color: _lacivert, fontSize: 14.5, height: 1.5),
      );
}

class _Kutu extends StatelessWidget {
  final MakaleKutusu kutu;
  const _Kutu({required this.kutu});

  @override
  Widget build(BuildContext context) {
    final olumsuz = kutu.tur == 'olumsuz';
    final vurgu = olumsuz ? _kirmizi : _lacivert;
    return Container(
      decoration: BoxDecoration(
        color: olumsuz ? _pembe : _mavi,
        borderRadius: BorderRadius.circular(10),
        border: Border(left: BorderSide(color: vurgu, width: 5)),
      ),
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      child: Text.rich(
        TextSpan(children: [
          if (kutu.baslik.isNotEmpty)
            TextSpan(
                text: '${kutu.baslik}: ',
                style: TextStyle(color: vurgu, fontWeight: FontWeight.w700)),
          TextSpan(text: kutu.metin),
        ]),
        style: const TextStyle(
            fontFamily: _serif,
            color: Color(0xFF1E293B),
            fontSize: 15.5,
            height: 1.55),
      ),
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

/// Bir hakikat konusuna atanmis vecizeler (gunluk_vecizeler.hakikatKonulari).
bool vecizeKonudaMi(ContentItem v, HakikatKonusu k) =>
    ((v.extra?['konular'] as List?) ?? const []).contains(k.name);

List<ContentItem> konuVecizeleri(HakikatKonusu k) => ContentService.instance
    .getPool(ContentType.vecize)
    .where((v) => vecizeKonudaMi(v, k))
    .toList();

/// Tum vecizeler: arama + konu suzgeci + dokununca makale kartlari
class VecizeListesiPage extends StatefulWidget {
  final HakikatKonusu? konu;
  const VecizeListesiPage({super.key, this.konu});

  @override
  State<VecizeListesiPage> createState() => _VecizeListesiPageState();
}

class _VecizeListesiPageState extends State<VecizeListesiPage> {
  String _ara = '';
  late HakikatKonusu? _konu = widget.konu;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final q = _ara.toLowerCase();
    final liste = ContentService.instance
        .getPool(ContentType.vecize)
        .where((v) => q.isEmpty || v.icerik.toLowerCase().contains(q))
        .where((v) => _konu == null || vecizeKonudaMi(v, _konu!))
        .toList();
    final havuz = ContentService.instance.getPool(ContentType.vecize);
    final konular = [
      for (final k in HakikatKonusu.values)
        if (havuz.any((v) => vecizeKonudaMi(v, k))) k
    ];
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
        if (konular.isNotEmpty)
          SizedBox(
            height: 44,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: [
                Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: ChoiceChip(
                      label: Text(t.hkTumu),
                      selected: _konu == null,
                      onSelected: (_) => setState(() => _konu = null)),
                ),
                for (final k in konular)
                  Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: ChoiceChip(
                        avatar: Icon(k.ikon, size: 16),
                        label: Text(konuAdi(t, k)),
                        selected: _konu == k,
                        onSelected: (_) =>
                            setState(() => _konu = _konu == k ? null : k)),
                  ),
              ],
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
