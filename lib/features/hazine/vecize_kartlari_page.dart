// Vecize makale kartlari: vecize kapagi + makale kartlari + kapanis; asagi dogru
// kaydirilir. Her kart indirilir (Reels, Hikaye, 1:1) veya paylasilir.
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:share_plus/share_plus.dart';

import 'package:nur_pusulasi/app/arabic_fonts.dart';
import 'package:nur_pusulasi/app/content_service.dart';
import 'package:nur_pusulasi/data/hakikat.dart';
import 'package:nur_pusulasi/data/vecize_makale.dart';
import 'package:nur_pusulasi/l10n/app_localizations.dart';
import 'package:nur_pusulasi/widgets/indirme_formati.dart';

import 'hakikat/hakikat_ortak.dart' show konuAdi;

const _lacivert = Color(0xFF0B1736);
const _kirmizi = Color(0xFFD91E36);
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

  /// Indirilebilir kartlarin (vecize + makale kartlari) goruntu anahtarlari.
  final _anahtarlar = <GlobalKey>[];
  bool _isleniyor = false;

  GlobalKey _anahtar(int i) {
    while (_anahtarlar.length <= i) {
      _anahtarlar.add(GlobalKey());
    }
    return _anahtarlar[i];
  }

  /// Kart goruntusu 1080 px genislikte alinir.
  Future<Uint8List?> _yakala(GlobalKey k) async {
    final r = k.currentContext?.findRenderObject() as RenderRepaintBoundary?;
    if (r == null || r.size.width == 0) return null;
    final img = await r.toImage(pixelRatio: 1080 / r.size.width);
    final veri = await img.toByteData(format: ui.ImageByteFormat.png);
    img.dispose();
    return veri?.buffer.asUint8List();
  }

  void _bildir(String m) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(m)));
  }

  Future<void> _indir(List<GlobalKey> kartlar) async {
    if (_isleniyor) return;
    final t = AppLocalizations.of(context);
    if (kIsWeb) return _paylas(kartlar.first);
    setState(() => _isleniyor = true);
    try {
      final sayi = await bicimliGaleriyeKaydet(context, () async {
        final l = <Uint8List>[];
        for (final k in kartlar) {
          final b = await _yakala(k);
          if (b != null) l.add(b);
        }
        return l;
      });
      if (sayi > 0) _bildir(t.uiGaleriyeKaydedildi);
      if (sayi == 0) _bildir(t.uiKartGoruntusuAlinamadi);
    } catch (e) {
      _bildir(t.uiKartGoruntusuAlinamadi);
    } finally {
      if (mounted) setState(() => _isleniyor = false);
    }
  }

  Future<void> _paylas(GlobalKey k) async {
    final t = AppLocalizations.of(context);
    final b = await _yakala(k);
    if (b == null) return _bildir(t.uiKartGoruntusuAlinamadi);
    await SharePlus.instance.share(ShareParams(
      files: [
        XFile.fromData(b,
            mimeType: 'image/png',
            name: 'vecize_${DateTime.now().millisecondsSinceEpoch}.png')
      ],
      text: vecizePaylasimMetni(widget.vecize),
    ));
  }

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
        actions: [
          IconButton(
            key: const ValueKey('vecize_kart_tumunu_indir'),
            tooltip: t.vmIndir,
            icon: _isleniyor
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2))
                : const Icon(Icons.download_rounded),
            onPressed:
                _anahtarlar.isEmpty ? null : () => _indir(List.of(_anahtarlar)),
          ),
        ],
      ),
      body: FutureBuilder<VecizeMakalesi?>(
        future: _makale,
        builder: (context, snap) {
          if (snap.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          final kartlar = snap.data?.kartlar ?? const <MakaleKarti>[];
          final toplam = kartlar.length + 2;
          final gorseller = <Widget>[
            _VecizeKapak(vecize: widget.vecize),
            for (var i = 0; i < kartlar.length; i++)
              if (kartlar[i].yeniSablon)
                _SablonSayfasi(
                    kart: kartlar[i], vecize: widget.vecize, sira: i + 1)
              else
                _MakaleSayfasi(
                    kart: kartlar[i],
                    vecize: widget.vecize,
                    sira: i + 1,
                    adet: kartlar.length),
          ];
          if (_anahtarlar.length < gorseller.length) {
            _anahtar(gorseller.length - 1);
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (mounted) setState(() {});
            });
          }
          // Kartlar asagi dogru kaydirilir; hepsi kurulur (toplu indirme icin).
          return SingleChildScrollView(
            key: const ValueKey('vecize_kartlari'),
            padding: const EdgeInsets.fromLTRB(14, 6, 14, 28),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 560),
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (var i = 0; i < gorseller.length; i++) ...[
                        _Sira(sira: i + 1, toplam: toplam),
                        RepaintBoundary(
                            key: _anahtar(i),
                            child: ColoredBox(
                                color: Colors.white, child: gorseller[i])),
                        _KartDugmeleri(
                          indir: () => _indir([_anahtar(i)]),
                          paylas: () => _paylas(_anahtar(i)),
                        ),
                        const SizedBox(height: 18),
                      ],
                      _Sira(sira: toplam, toplam: toplam),
                      _KapanisSayfasi(
                          vecize: widget.vecize,
                          ikon: makaleIkonu(snap.data?.ikon ?? '')),
                    ]),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _Sira extends StatelessWidget {
  final int sira;
  final int toplam;
  const _Sira({required this.sira, required this.toplam});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 6, right: 4),
        child: Text('$sira/$toplam',
            textAlign: TextAlign.end,
            style: const TextStyle(
                color: Color(0xFF4A5A7A),
                fontWeight: FontWeight.w800,
                fontSize: 13)),
      );
}

class _KartDugmeleri extends StatelessWidget {
  final VoidCallback indir;
  final VoidCallback paylas;
  const _KartDugmeleri({required this.indir, required this.paylas});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
        TextButton.icon(
            style: TextButton.styleFrom(foregroundColor: _lacivert),
            onPressed: indir,
            icon: const Icon(Icons.download_rounded, size: 18),
            label: Text(t.vmIndir,
                style: const TextStyle(fontWeight: FontWeight.w800))),
        const SizedBox(width: 8),
        TextButton.icon(
            style: TextButton.styleFrom(foregroundColor: _kirmizi),
            onPressed: paylas,
            icon: const Icon(Icons.share_rounded, size: 18),
            label: Text(t.share,
                style: const TextStyle(fontWeight: FontWeight.w800))),
      ]),
    );
  }
}

// ───────────────────────── Kart sablonu ─────────────────────────

const _altin = Color(0xFFC9973A);
const _koyuAltin = Color(0xFF9A6B1F);
const _kenar = Color(0xFFE6EAF0);
const _yaziGolgesi = [
  Shadow(color: Color(0x33000000), blurRadius: 3, offset: Offset(0, 1.5)),
];

// Yeni sablon renkleri (standartlar/vecize_kart_sablonu.html ile ayni)
const _baslikKirmizi = Color(0xFFB91C1C);
const _koyuKirmizi = Color(0xFF8F1414);
const _acikAltin = Color(0xFFE3BE78);
const _kaynakAltin = Color(0xFF80530F);
const _buz = Color(0xFFEEF3FA);
const _gul = Color(0xFFF6DEDE);
const _acikGul = Color(0xFFFDF0F0);

/// Yeni sablon govde yazisi
const _govde = TextStyle(color: Color(0xFF16203A), fontSize: 15.5, height: 1.45);

TextStyle _serifStil(
        {double boyut = 15,
        Color renk = _lacivert,
        FontWeight kalinlik = FontWeight.w500,
        double yukseklik = 1.5,
        double aralik = 0,
        List<Shadow>? golge}) =>
    TextStyle(
        fontFamily: _serif,
        fontFamilyFallback: ArabicFonts.yedek,
        fontSize: boyut,
        color: renk,
        fontWeight: kalinlik,
        height: yukseklik,
        letterSpacing: aralik,
        shadows: golge);

/// Kartlardaki alt baslik: eser (ve bolum) biliniyorsa o, yoksa vecizenin konusu.
String vecizeAltBasligi(ContentItem v) {
  String al(String k) => (v.extra?[k] as String? ?? '').trim();
  final eser = al('eser');
  if (eser.isNotEmpty) {
    final bolum = al('bolum');
    return 'Risale-i Nur Külliyatı • $eser${bolum.isEmpty ? '' : ', $bolum'}';
  }
  final konu = al('konuBaslik');
  return konu.isEmpty
      ? 'Risale-i Nur Külliyatı'
      : 'Risale-i Nur Külliyatı • $konu';
}

/// Kart alt imzasi: BEDİÜZZAMAN SAİD NURSİ · RİSALETENNUR
class _Imza extends StatelessWidget {
  const _Imza();
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(4, 26, 4, 4),
        child: Row(children: [
          Expanded(
            child: FittedBox(
              alignment: Alignment.centerLeft,
              fit: BoxFit.scaleDown,
              child: Text('BEDİÜZZAMAN SAİD NURSİ',
                  style: _serifStil(
                      boyut: 13,
                      renk: _koyuAltin,
                      kalinlik: FontWeight.w700,
                      aralik: 3)),
            ),
          ),
          const SizedBox(width: 12),
          Text('RİSALETENNUR',
              style: _serifStil(
                  boyut: 13,
                  renk: const Color(0xFF4A5A7A),
                  kalinlik: FontWeight.w700,
                  aralik: 3)),
        ]),
      );
}

/// Lacivert yuvarlak ikon (kartin ikonu)
class _Yuvarlak extends StatelessWidget {
  final IconData ikon;
  const _Yuvarlak(this.ikon);
  @override
  Widget build(BuildContext context) => Container(
        width: 40,
        height: 40,
        decoration: const BoxDecoration(
          shape: BoxShape.circle,
          gradient: LinearGradient(
              colors: [Color(0xFF1E3A6E), _lacivert],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight),
          boxShadow: [
            BoxShadow(
                color: Color(0x400B1736), blurRadius: 10, offset: Offset(0, 5)),
          ],
        ),
        child: Icon(ikon, color: Colors.white, size: 20),
      );
}

BoxDecoration _beyazKutu({Color kenar = _kenar, bool golge = false}) =>
    BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      border: Border.all(color: kenar),
      boxShadow: golge
          ? const [
              BoxShadow(
                  color: Color(0x1A0B1736),
                  blurRadius: 16,
                  offset: Offset(0, 6)),
            ]
          : null,
    );

/// Kart ikonuna gore kutu basligi emojisi
String _emoji(String ikon) => switch (ikon) {
      'mucevher' => '💎',
      'yaprak' => '🌿',
      'isik' => '🕯️',
      'gunes' => '☀️',
      'terazi' => '⚖️',
      'kalp' => '❤️',
      'ay' => '🌙',
      'yildiz' => '⭐',
      'kitap' => '📖',
      'su' => '💧',
      'ates' => '🔥',
      'dua' => '🤲',
      'cami' => '🕌',
      'dag' => '⛰️',
      'zaman' => '⏳',
      'anahtar' => '🗝️',
      'kalkan' => '🛡️',
      'pusula' => '🧭',
      'dunya' => '🌍',
      'odul' => '🏆',
      _ => '✨',
    };

/// Metni cumlelere boler (madde imli liste icin; en fazla 3 madde).
List<String> _maddeler(String metin) {
  final c = metin
      .split(RegExp(r'(?<=[.;!?])\s+'))
      .map((s) => s.trim())
      .where((s) => s.isNotEmpty)
      .toList();
  if (c.length <= 3) return c;
  return [c[0], c[1], c.sublist(2).join(' ')];
}

/// Iman (olumlu) veya gaflet (olumsuz) nazari kutusu
class _NazarKutusu extends StatelessWidget {
  final MakaleKutusu kutu;
  final String ikon;
  const _NazarKutusu({required this.kutu, required this.ikon});

  @override
  Widget build(BuildContext context) {
    final olumsuz = kutu.tur == 'olumsuz';
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
            color: olumsuz ? const Color(0xFFF2C9C9) : const Color(0xFFE3E7EE)),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('${olumsuz ? '⚠️' : _emoji(ikon)} ${trBuyuk(kutu.baslik)}',
            style: _serifStil(boyut: 15.5, golge: _yaziGolgesi)),
        const SizedBox(height: 6),
        for (final m in _maddeler(kutu.metin))
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Padding(
                padding: EdgeInsets.only(top: 7, right: 8),
                child: Icon(Icons.square_rounded,
                    size: 7, color: Color(0xFFC8102E)),
              ),
              Expanded(
                  child: Text(m,
                      style: _serifStil(
                          boyut: 15, yukseklik: 1.55, golge: _yaziGolgesi))),
            ]),
          ),
      ]),
    );
  }
}

/// Makale karti: sira + etiket rozeti, baslik, vecize alintisi ve iki nazar,
/// Ayet kutusu, Hadis kutusu, slogan seridi ve imza.
class _MakaleSayfasi extends StatelessWidget {
  final MakaleKarti kart;
  final ContentItem vecize;
  final int sira;
  final int adet;
  const _MakaleSayfasi(
      {required this.kart,
      required this.vecize,
      required this.sira,
      required this.adet});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    String iki(int n) => n.toString().padLeft(2, '0');
    final etiket = kart.etiket.isNotEmpty ? kart.etiket : t.vmTefekkur;
    final ikon = makaleIkonu(kart.ikon);
    final kaynak = vecizeAltBasligi(vecize);
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 14),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                  colors: [Color(0xFFE02A3C), Color(0xFFB3121F)]),
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                    color: _kirmizi.withValues(alpha: 0.35),
                    blurRadius: 12,
                    offset: const Offset(0, 5)),
              ],
            ),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              Container(
                  width: 6,
                  height: 6,
                  decoration: const BoxDecoration(
                      color: Colors.white, shape: BoxShape.circle)),
              const SizedBox(width: 8),
              Text('${iki(sira)} / ${iki(adet)}',
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.w900)),
            ]),
          ),
          const SizedBox(width: 8),
          Flexible(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
              decoration: BoxDecoration(
                  color: const Color(0xFFEEF2F7),
                  borderRadius: BorderRadius.circular(20)),
              child: Text(trBuyuk(etiket),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: _serifStil(
                      boyut: 10.5, kalinlik: FontWeight.w800, yukseklik: 1.2)),
            ),
          ),
        ]),
        const SizedBox(height: 14),
        const Icon(Icons.menu_book_rounded, color: _altin, size: 26),
        const SizedBox(height: 8),
        Text(trBuyuk(kart.baslik),
            textAlign: TextAlign.center,
            style: _serifStil(
                boyut: 19,
                kalinlik: FontWeight.w800,
                yukseklik: 1.3,
                golge: _yaziGolgesi)),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.fromLTRB(12, 16, 12, 14),
          decoration: _beyazKutu(),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            _Yuvarlak(ikon),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('“${vecize.icerik}”',
                        style: _serifStil(boyut: 15.5, golge: _yaziGolgesi)),
                    if (kaynak.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Text(kaynak,
                          style: _serifStil(
                              boyut: 14.5,
                              renk: const Color(0xFF1E2B4A),
                              golge: _yaziGolgesi)),
                    ],
                    for (final k in kart.kutular) ...[
                      const SizedBox(height: 12),
                      _NazarKutusu(kutu: k, ikon: kart.ikon),
                    ],
                  ]),
            ),
          ]),
        ),
        if (kart.ayet.isNotEmpty) ...[
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
            decoration: _beyazKutu(golge: true),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Icon(Icons.menu_book_rounded, color: _altin, size: 22),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(trBuyuk(t.vmAyet),
                          style: _serifStil(
                              boyut: 14,
                              renk: _koyuAltin,
                              kalinlik: FontWeight.w800,
                              golge: _yaziGolgesi)),
                      const SizedBox(height: 6),
                      Text('“${kart.ayet}”',
                          style: _serifStil(
                              boyut: 14.5,
                              kalinlik: FontWeight.w800,
                              golge: _yaziGolgesi)),
                      if (kart.ayetKaynak.isNotEmpty) ...[
                        const SizedBox(height: 10),
                        Center(
                          child: Text(kart.ayetKaynak,
                              style: _serifStil(
                                  boyut: 13,
                                  kalinlik: FontWeight.w600,
                                  golge: _yaziGolgesi)),
                        ),
                      ],
                    ]),
              ),
            ]),
          ),
        ],
        if (kart.hadis.isNotEmpty) ...[
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.fromLTRB(12, 14, 14, 14),
            decoration: _beyazKutu(),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              _Yuvarlak(ikon),
              const SizedBox(width: 12),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.only(top: 6),
                  decoration: const BoxDecoration(
                      border: Border(top: BorderSide(color: _kenar))),
                  child: Text.rich(
                    TextSpan(children: [
                      TextSpan(
                          text: '🌙 ${t.vmHadis}: ',
                          style: const TextStyle(
                              color: Color(0xFFC8102E),
                              fontWeight: FontWeight.w800)),
                      TextSpan(text: '“${kart.hadis}”'),
                      if (kart.hadisKaynak.isNotEmpty)
                        TextSpan(
                            text: ' (${kart.hadisKaynak})',
                            style: const TextStyle(
                                color: Color(0xFFC8102E),
                                fontWeight: FontWeight.w800)),
                    ]),
                    style: _serifStil(boyut: 15, golge: _yaziGolgesi),
                  ),
                ),
              ),
            ]),
          ),
        ],
        if (kart.slogan.isNotEmpty) ...[
          const SizedBox(height: 14),
          _SloganSeridi(kart.slogan),
        ],
        const _Imza(),
      ]),
    );
  }
}

/// Lacivert slogan seridi; slogan iki parcaliysa ikinci satir altin renkli.
class _SloganSeridi extends StatelessWidget {
  final String slogan;
  const _SloganSeridi(this.slogan);

  @override
  Widget build(BuildContext context) {
    final b = trBuyuk(slogan);
    final kes = RegExp(r'[;,]\s').firstMatch(b);
    final ilk = kes == null ? b : b.substring(0, kes.start + 1);
    final ikinci = kes == null ? '' : b.substring(kes.end).trim();
    final stil = _serifStil(
        boyut: 15.5,
        renk: Colors.white,
        kalinlik: FontWeight.w800,
        yukseklik: 1.4,
        golge: const [
          Shadow(color: Color(0x66000000), blurRadius: 4, offset: Offset(0, 2))
        ]);
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 16, 16, 16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        gradient: const LinearGradient(
            colors: [Color(0xFF1E3A6E), _lacivert],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter),
        boxShadow: const [
          BoxShadow(
              color: Color(0x330B1736), blurRadius: 14, offset: Offset(0, 6)),
        ],
      ),
      child: Row(children: [
        Container(
          width: 30,
          height: 30,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.white.withValues(alpha: 0.12),
            border: Border.all(color: Colors.white.withValues(alpha: 0.35)),
          ),
          child: const Icon(Icons.bolt_rounded, color: Colors.white, size: 18),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text.rich(
            TextSpan(children: [
              TextSpan(text: ilk),
              if (ikinci.isNotEmpty)
                TextSpan(
                    text: '\n$ikinci',
                    style: const TextStyle(color: Color(0xFFF5D06F))),
            ]),
            style: stil,
          ),
        ),
      ]),
    );
  }
}

/// Sekiz koseli yildiz icinde kart sirasi
class _YildizSira extends StatelessWidget {
  final int sira;
  const _YildizSira(this.sira);

  @override
  Widget build(BuildContext context) {
    final kare = Container(
      width: 28,
      height: 28,
      decoration: BoxDecoration(
          color: _lacivert, borderRadius: BorderRadius.circular(3)),
    );
    return SizedBox(
      width: 42,
      height: 42,
      child: Stack(alignment: Alignment.center, children: [
        kare,
        Transform.rotate(angle: math.pi / 4, child: kare),
        Text('$sira',
            style: _serifStil(
                boyut: 17,
                renk: _acikAltin,
                kalinlik: FontWeight.w700,
                yukseklik: 1)),
      ]),
    );
  }
}

/// Baslikli bilgi kutusu: aciklama (buz mavisi) veya dikkat (acik gul)
class _BilgiKutusu extends StatelessWidget {
  final MakaleKutusu kutu;
  const _BilgiKutusu(this.kutu);

  @override
  Widget build(BuildContext context) {
    final dikkat = kutu.tur == 'olumsuz';
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 15),
      decoration: BoxDecoration(
          color: dikkat ? _acikGul : _buz,
          borderRadius: BorderRadius.circular(14)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        if (kutu.baslik.isNotEmpty) ...[
          Text(kutu.baslik,
              style: _serifStil(
                  boyut: 17,
                  renk: dikkat ? _baslikKirmizi : _lacivert,
                  kalinlik: FontWeight.w700,
                  yukseklik: 1.3)),
          const SizedBox(height: 4),
        ],
        Text(kutu.metin, style: _govde),
      ]),
    );
  }
}

/// Ayni konuya iki nazar: lacivertte iman, gulde gaflet. Kisa metinler yan yana,
/// uzun metinler alt alta.
class _IkiNazar extends StatelessWidget {
  static const _yanYanaSinir = 170;
  final String konu;
  final MakaleKutusu olumlu;
  final MakaleKutusu olumsuz;
  const _IkiNazar(
      {required this.konu, required this.olumlu, required this.olumsuz});

  Widget _taraf(MakaleKutusu k) {
    final iman = k.tur != 'olumsuz';
    return Container(
      color: iman ? _lacivert : _gul,
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        if (k.baslik.isNotEmpty) ...[
          Text(k.baslik,
              style: _govde.copyWith(
                  color: iman ? _acikAltin : _koyuKirmizi,
                  fontWeight: FontWeight.w800,
                  height: 1.25)),
          const SizedBox(height: 6),
        ],
        Text(k.metin,
            style: iman ? _govde.copyWith(color: Colors.white) : _govde),
      ]),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (konu.isEmpty) return _pano();
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Text(konu,
          style: _serifStil(
              boyut: 18, kalinlik: FontWeight.w700, yukseklik: 1.3)),
      const SizedBox(height: 8),
      _pano(),
    ]);
  }

  Widget _pano() => ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: LayoutBuilder(builder: (context, c) {
          final yanYana = c.maxWidth >= 300 &&
              olumlu.metin.length <= _yanYanaSinir &&
              olumsuz.metin.length <= _yanYanaSinir;
          if (!yanYana) {
            return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [_taraf(olumlu), _taraf(olumsuz)]);
          }
          return IntrinsicHeight(
            child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(child: _taraf(olumlu)),
                  Expanded(child: _taraf(olumsuz)),
                ]),
          );
        }),
      );
}

/// Ayet, hadis veya soz: altin cizgili alinti ve altinda kaynagi
class _Alinti extends StatelessWidget {
  final String metin;
  final String kaynak;

  /// Kaynagin basindaki etiket (Ayet, Hadis); sozde bos
  final String tur;
  const _Alinti({required this.metin, required this.kaynak, this.tur = ''});

  @override
  Widget build(BuildContext context) {
    // Alinti kendi tirnagiyla geldiyse ikinci kez tirnaklanmaz.
    final tirnakli = metin.startsWith('"') || metin.startsWith('“');
    return Container(
      padding: const EdgeInsets.only(left: 14),
      decoration: const BoxDecoration(
          border: Border(left: BorderSide(color: _altin, width: 3))),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(tirnakli ? metin : '“$metin”',
            style: _serifStil(boyut: 17, yukseklik: 1.42)),
        if (kaynak.isNotEmpty) ...[
          const SizedBox(height: 4),
          Text(tur.isEmpty ? kaynak : '$tur: $kaynak',
              style: const TextStyle(
                  color: _kaynakAltin,
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                  height: 1.35)),
        ],
      ]),
    );
  }
}

/// Yeni sablonla yazilan makalenin karti: yildizli sira ve tema, baslik, (ozet), iki nazar, ayet ve hadis,
/// (kendine sor), imza ve lacivert slogan. Metinler aynen gosterilir.
class _SablonSayfasi extends StatelessWidget {
  final MakaleKarti kart;
  final ContentItem vecize;
  final int sira;
  const _SablonSayfasi(
      {required this.kart, required this.vecize, required this.sira});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    // Iki nazar: son olumlu + ilk olumsuz; kalan kutular once/sonra ayri durur.
    final io = kart.kutular.lastIndexWhere((k) => k.tur == 'olumlu');
    final iz = kart.kutular.indexWhere((k) => k.tur == 'olumsuz');
    final ciftVar = io >= 0 && iz >= 0;
    final once = <MakaleKutusu>[];
    final sonra = <MakaleKutusu>[];
    for (var i = 0; i < kart.kutular.length; i++) {
      if (ciftVar && (i == io || i == iz)) continue;
      final k = kart.kutular[i];
      (k.tur == 'olumsuz' ? sonra : once).add(k);
    }
    final bolumler = <Widget>[
      for (final k in once) _BilgiKutusu(k),
      if (ciftVar)
        _IkiNazar(
            konu: kart.temsil,
            olumlu: kart.kutular[io],
            olumsuz: kart.kutular[iz]),
      for (final k in sonra) _BilgiKutusu(k),
      if (kart.ayet.isNotEmpty)
        _Alinti(metin: kart.ayet, kaynak: kart.ayetKaynak, tur: t.vmAyet),
      if (kart.hadis.isNotEmpty)
        _Alinti(metin: kart.hadis, kaynak: kart.hadisKaynak, tur: t.vmHadis),
      for (final e in kart.ek)
        _Alinti(
            metin: e.metin,
            kaynak: e.kaynak,
            tur: switch (e.tur) {
              'ayet' => t.vmAyet,
              'hadis' => t.vmHadis,
              _ => '',
            }),
      if (kart.soru.isNotEmpty)
        Text.rich(
          TextSpan(children: [
            TextSpan(
                text: '${t.vmKendineSor} ',
                style: const TextStyle(
                    color: _baslikKirmizi, fontWeight: FontWeight.w800)),
            TextSpan(text: kart.soru),
          ]),
          style: _govde,
        ),
    ];
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(18, 20, 18, 14),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Row(children: [
            _YildizSira(sira),
            const SizedBox(width: 12),
            Expanded(
              child: Text(kart.etiket.isNotEmpty ? kart.etiket : t.vmTefekkur,
                  style: const TextStyle(
                      color: Color(0xFF1A3263),
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      height: 1.25)),
            ),
          ]),
          const SizedBox(height: 14),
          Text(kart.baslik,
              style: _serifStil(
                  boyut: 25,
                  renk: _baslikKirmizi,
                  kalinlik: FontWeight.w700,
                  yukseklik: 1.2)),
          if (kart.ozet.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(kart.ozet, style: _govde.copyWith(fontSize: 16.5)),
          ],
          for (final b in bolumler) ...[const SizedBox(height: 16), b],
          const SizedBox(height: 18),
          Text(vecizeAltBasligi(vecize),
              style: _govde.copyWith(
                  color: const Color(0xFF4A566E), fontSize: 13.5)),
          const _Imza(),
        ]),
      ),
      if (kart.slogan.isNotEmpty)
        Container(
          color: _lacivert,
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
          child: Text(kart.slogan,
              textAlign: TextAlign.center,
              style: _serifStil(
                  boyut: 18,
                  renk: Colors.white,
                  kalinlik: FontWeight.w700,
                  yukseklik: 1.35)),
        ),
    ]);
  }
}

/// Vecize kapagi: ustte Osmanlica (Matbu), altta lacivert zeminde Latin metin.
class _VecizeKapak extends StatelessWidget {
  final ContentItem vecize;
  const _VecizeKapak({required this.vecize});

  @override
  Widget build(BuildContext context) {
    final osm = (vecize.altIcerik ?? '').trim();
    const yazar = 'BEDİÜZZAMAN SAİD NURSİ';
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Container(
        color: Colors.white,
        padding: const EdgeInsets.fromLTRB(22, 34, 22, 30),
        child: Column(children: [
          Text('VECİZE',
              style: _serifStil(
                  boyut: 12,
                  renk: _koyuAltin,
                  kalinlik: FontWeight.w700,
                  aralik: 5)),
          if (osm.isNotEmpty) ...[
            const SizedBox(height: 18),
            Text(osm,
                textAlign: TextAlign.center,
                textDirection: TextDirection.rtl,
                style: TextStyle(
                    fontFamily: ArabicFonts.matbu,
                    fontFamilyFallback: ArabicFonts.yedek,
                    color: const Color(0xFF142747),
                    fontSize: 27,
                    height: 1.9,
                    shadows: const [
                      Shadow(
                          color: Color(0x40000000),
                          blurRadius: 6,
                          offset: Offset(0, 3)),
                    ])),
          ],
        ]),
      ),
      Container(height: 4, color: const Color(0xFFD22B36)),
      CustomPaint(
        painter: _DesenBoyasi(),
        child: Container(
          padding: const EdgeInsets.fromLTRB(24, 30, 24, 30),
          child: Column(children: [
            Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              Container(
                  width: 60, height: 1, color: _altin.withValues(alpha: 0.6)),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 10),
                child: Icon(Icons.square_rounded, color: _altin, size: 11),
              ),
              Container(
                  width: 60, height: 1, color: _altin.withValues(alpha: 0.6)),
            ]),
            const SizedBox(height: 22),
            Text('“${vecize.icerik}”',
                key: const ValueKey('vecize_kart_latin'),
                textAlign: TextAlign.center,
                style: _serifStil(
                    boyut: 20,
                    renk: Colors.white,
                    yukseklik: 1.45,
                    golge: const [
                      Shadow(
                          color: Color(0x80000000),
                          blurRadius: 4,
                          offset: Offset(0, 2))
                    ])),
            const SizedBox(height: 22),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(yazar,
                  style: _serifStil(
                      boyut: 13,
                      renk: const Color(0xFFE2B04A),
                      kalinlik: FontWeight.w700,
                      aralik: 4)),
            ),
          ]),
        ),
      ),
      Container(
        color: const Color(0xFF101836),
        padding: const EdgeInsets.symmetric(vertical: 22),
        child: Text('RİSALETENNUR',
            textAlign: TextAlign.center,
            style: _serifStil(
                boyut: 12,
                renk: const Color(0xFF8A94AD),
                kalinlik: FontWeight.w600,
                aralik: 4)),
      ),
    ]);
  }
}

/// Lacivert zemin + soluk kemer deseni
class _DesenBoyasi extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(
        Offset.zero & size, Paint()..color = const Color(0xFF141D42));
    final cizgi = Paint()
      ..color = Colors.white.withValues(alpha: 0.035)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    const a = 22.0;
    for (var y = 0.0; y < size.height + a; y += a) {
      for (var x = 0.0; x < size.width + a; x += a * 2) {
        final dx = (y ~/ a).isOdd ? a : 0.0;
        canvas.drawArc(Rect.fromLTWH(x + dx - a, y - a / 2, a * 2, a), 3.1416,
            3.1416, false, cizgi);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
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
