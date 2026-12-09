import 'package:flutter/material.dart';
import 'package:nur_pusulasi/l10n/app_localizations.dart';
import 'package:nur_pusulasi/app/shadows.dart';
import 'package:nur_pusulasi/data/hybrid_content_repository.dart';
import 'package:nur_pusulasi/app/content_service.dart'
    show ContentService, ContentType;
import 'package:nur_pusulasi/app/hakikat_servisi.dart';
import 'package:nur_pusulasi/data/hakikat.dart';
import 'package:nur_pusulasi/data/icerik_hazinesi.dart';
import 'package:nur_pusulasi/data/islami_kissalar.dart';
import 'package:nur_pusulasi/features/combo/pages/combo_page.dart';
import 'package:nur_pusulasi/features/hazine/dua_hazinesi_page.dart';
import 'package:nur_pusulasi/features/hazine/hakikat/hakikat_ortak.dart';
import 'package:nur_pusulasi/features/hazine/hakikat/hakikat_sayfalari.dart';
import 'package:nur_pusulasi/features/hazine/risale_dersleri_page.dart';
import 'package:nur_pusulasi/features/hijri/pages/hijri_page.dart';
import 'package:nur_pusulasi/features/kandil/pages/kandil_page.dart';
import 'package:nur_pusulasi/features/kissa/pages/kissa_kutuphanesi_page.dart';
import 'package:nur_pusulasi/features/learn/pages/learn_page.dart';
import 'package:nur_pusulasi/features/qibla/qibla_page.dart';
import 'package:nur_pusulasi/features/quran/pages/quran_page.dart';
import '../data/asistan_beyni.dart';
import '../data/assistant_engine.dart';
import '../widgets/asistan_cevap_karti.dart';

const _navy = Color(0xFF0A1F44);
const _navyDeep = Color(0xFF05132B);
const _gold = Color(0xFFC9A961);
const _green = Color(0xFF2FAE7F);

class AssistantPage extends StatefulWidget {
  const AssistantPage({super.key});
  @override
  State<AssistantPage> createState() => _AssistantPageState();
}

class _AssistantPageState extends State<AssistantPage> {
  final _ctrl = TextEditingController();
  final _repo = HybridContentRepository();
  List<AssistantMatch> _results = [];
  AsistanCevabi? _cevap;
  String _query = '';
  bool _loading = false;
  bool _searched = false;

  static const _oneri = [
    'sabır nedir?',
    'kıskançlıktan nasıl kurtulurum?',
    'ölüm korkusu',
    'şükür hakkında hadis',
    'annemle babamla ilişkim',
    'tevekkül anlamı',
    'abdest nasıl alınır?',
  ];

  /// Cevap ilk istekte hazirlanacak veriler (ders ekleri, Risale metinleri).
  static Future<void> _veriHazirla() async {
    if (islamiKissalar.isEmpty) await kissalariYukle();
    await hakikatVerisiniYukle();
    await HakikatServisi.instance.yukle();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  Future<void> _search(String q) async {
    if (q.trim().isEmpty) return;
    setState(() {
      _loading = true;
      _query = q;
      _searched = true;
    });
    final t = AppLocalizations.of(context);
    try {
      await _veriHazirla();
    } catch (e) {
      debugPrint('asistan verisi: $e');
    }
    final all = await _repo.all();
    final found = AssistantEngine.search(q, all);
    final dersler = HakikatServisi.instance.yayindakiler;
    final cevap = AsistanBeyni.cevapla(q,
        dersler: dersler.isEmpty ? risaleDersleri : dersler,
        vecizeler: ContentService.instance.getPool(ContentType.vecize),
        ad: (k) => konuAdi(t, k));
    if (!mounted) return;
    setState(() {
      _results = found;
      _cevap = cevap;
      _loading = false;
    });
  }

  void _pickOneri(String s) {
    _ctrl.text = s;
    _search(s);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3F6FA),
      appBar: AppBar(
        title: Text(AppLocalizations.of(context).assistantTitle,
            style: TextStyle(
                color: _navy, fontSize: 18, fontWeight: FontWeight.w900)),
      ),
      body: ListView(
        padding: const EdgeInsets.all(14),
        children: [
          _hero(),
          const SizedBox(height: 14),
          _searchBar(),
          const SizedBox(height: 12),
          if (!_searched) _oneriWrap(),
          const SizedBox(height: 14),
          if (_loading)
            const Center(child: CircularProgressIndicator())
          else if (_searched)
            _resultsView(),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _hero() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [_navy, _navyDeep],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(22),
        boxShadow: AppShadows.deep(),
      ),
      child: Row(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.12),
              shape: BoxShape.circle,
              border: Border.all(color: _gold, width: 2),
            ),
            child: const Icon(Icons.psychology_rounded, color: _gold, size: 28),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(AppLocalizations.of(context).uiKaynakliRehber,
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w900)),
                SizedBox(height: 4),
                Text(AppLocalizations.of(context).uiSorunuIceriklerArasindaAra,
                    style: TextStyle(color: Colors.white70, fontSize: 12)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _searchBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: AppShadows.medium(),
      ),
      child: Row(
        children: [
          const Icon(Icons.search_rounded, color: _navy),
          const SizedBox(width: 8),
          Expanded(
            child: TextField(
              controller: _ctrl,
              decoration: InputDecoration(
                hintText: AppLocalizations.of(context).uiOrnSabirSukurAbdest,
                border: InputBorder.none,
                contentPadding: EdgeInsets.symmetric(vertical: 16),
              ),
              onSubmitted: _search,
            ),
          ),
          IconButton(
            onPressed: () => _search(_ctrl.text),
            icon: const Icon(Icons.send_rounded, color: _gold),
          ),
        ],
      ),
    );
  }

  Widget _oneriWrap() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: AppShadows.medium(),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(AppLocalizations.of(context).uiOrnekSorular,
              style: TextStyle(
                  color: _navy, fontSize: 13, fontWeight: FontWeight.w900)),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _oneri
                .map((s) => Material(
                      color: const Color(0xFFF3F6FA),
                      borderRadius: BorderRadius.circular(12),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(12),
                        onTap: () => _pickOneri(s),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 8),
                          child: Text(s,
                              style:
                                  const TextStyle(color: _navy, fontSize: 12)),
                        ),
                      ),
                    ))
                .toList(),
          ),
        ],
      ),
    );
  }

  Widget _resultsView() {
    final t = AppLocalizations.of(context);
    final c = _cevap;
    final konuVar = c?.konuVar ?? false;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (c?.hassas ?? false) ...[
          Container(
            key: const Key('asistan_hassas'),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFFC62828).withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                  color: const Color(0xFFC62828).withValues(alpha: 0.4)),
            ),
            child: Row(children: [
              const Icon(Icons.favorite_rounded, color: Color(0xFFC62828)),
              const SizedBox(width: 10),
              Expanded(
                child: Text(t.asHassas,
                    style: const TextStyle(
                        color: _navy,
                        fontWeight: FontWeight.w700,
                        height: 1.5)),
              ),
            ]),
          ),
          const SizedBox(height: 14),
        ],
        if (c != null && c.sayfalar.isNotEmpty) ...[
          Wrap(spacing: 8, runSpacing: 8, children: [
            for (final p in c.sayfalar)
              ActionChip(
                avatar: const Icon(Icons.open_in_new_rounded,
                    size: 16, color: _green),
                label: Text(_sayfaAdi(t, p)),
                onPressed: () => Navigator.push(context,
                    MaterialPageRoute<void>(builder: (_) => _sayfa(p))),
              ),
          ]),
          const SizedBox(height: 14),
        ],
        if (konuVar) AsistanCevapKarti(c!),
        if (!konuVar && _results.isEmpty && (c?.sayfalar.isEmpty ?? true))
          _bulunamadi(t),
        if (_results.isNotEmpty) ...[
          const SizedBox(height: 18),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Text(
                konuVar
                    ? t.asDigerIcerikler
                    : t.uiFSonucBulundu(_results.length),
                style: const TextStyle(
                    color: _navy, fontSize: 13, fontWeight: FontWeight.w900)),
          ),
          const SizedBox(height: 10),
          ..._results.take(konuVar ? 3 : 5).map((r) => _resultCard(r)),
        ],
      ],
    );
  }

  Widget _bulunamadi(AppLocalizations t) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: AppShadows.medium(),
      ),
      child: Column(
        children: [
          const Icon(Icons.search_off_rounded, color: Colors.black26, size: 40),
          const SizedBox(height: 10),
          Text(t.uiFIcinSonucBulunamadi(_query),
              textAlign: TextAlign.center,
              style: const TextStyle(
                  color: _navy, fontSize: 13, fontWeight: FontWeight.w700)),
          const SizedBox(height: 6),
          Text(t.asAnlamadim,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.black54, fontSize: 12)),
          const SizedBox(height: 10),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            alignment: WrapAlignment.center,
            children: [
              for (final k in const [
                HakikatKonusu.iman,
                HakikatKonusu.musibet,
                HakikatKonusu.sukur,
                HakikatKonusu.kader,
                HakikatKonusu.namaz,
                HakikatKonusu.olum,
              ])
                ActionChip(
                  label: Text(konuAdi(t, k)),
                  onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute<void>(
                          builder: (_) => HakikatKonuPage(konu: k))),
                ),
            ],
          ),
        ],
      ),
    );
  }

  static String _sayfaAdi(AppLocalizations t, AsistanSayfasi p) => switch (p) {
        AsistanSayfasi.kible => t.asSayfaKible,
        AsistanSayfasi.tesbih => t.asSayfaTesbih,
        AsistanSayfasi.namazOgren => t.asSayfaNamazOgren,
        AsistanSayfasi.kandil => t.asSayfaKandil,
        AsistanSayfasi.hicri => t.asSayfaHicri,
        AsistanSayfasi.kuran => t.asSayfaKuran,
        AsistanSayfasi.dualar => t.asSayfaDualar,
        AsistanSayfasi.kissalar => t.asSayfaKissalar,
        AsistanSayfasi.risale => t.asSayfaRisale,
      };

  static Widget _sayfa(AsistanSayfasi p) => switch (p) {
        AsistanSayfasi.kible => const QiblaPage(),
        AsistanSayfasi.tesbih => const ComboPage(),
        AsistanSayfasi.namazOgren => const LearnPage(),
        AsistanSayfasi.kandil => const KandilPage(),
        AsistanSayfasi.hicri => const HijriPage(),
        AsistanSayfasi.kuran => const QuranPage(),
        AsistanSayfasi.dualar => const DuaHazinesiPage(),
        AsistanSayfasi.kissalar => const KissaKutuphanesiPage(),
        AsistanSayfasi.risale => const RisaleDersleriPage(),
      };

  Widget _resultCard(AssistantMatch r) {
    final item = r.item;
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: AppShadows.medium(),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: _gold.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(item.kategori.toUpperCase(),
                    style: const TextStyle(
                        color: _gold,
                        fontSize: 9,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1)),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: _green.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                    AppLocalizations.of(context)
                        .uiFPuan((r.score * 10).toStringAsFixed(1)),
                    style: const TextStyle(
                        color: _green,
                        fontSize: 9,
                        fontWeight: FontWeight.w800)),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(item.baslik,
              style: const TextStyle(
                  color: _navy, fontSize: 14, fontWeight: FontWeight.w900)),
          const SizedBox(height: 6),
          Text(item.metin,
              style: const TextStyle(
                  color: Colors.black87, fontSize: 12, height: 1.6),
              maxLines: 4,
              overflow: TextOverflow.ellipsis),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: _gold.withValues(alpha: 0.06),
              borderRadius: BorderRadius.circular(8),
              border: Border(left: BorderSide(color: _gold, width: 3)),
            ),
            child: Row(
              children: [
                const Icon(Icons.book_outlined, color: _gold, size: 12),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(item.kaynak,
                      style: const TextStyle(
                          color: _navy,
                          fontSize: 10,
                          fontWeight: FontWeight.w600)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
