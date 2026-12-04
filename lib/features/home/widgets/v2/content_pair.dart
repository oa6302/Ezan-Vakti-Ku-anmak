import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:nur_pusulasi/app/arabic_fonts.dart';
import 'package:nur_pusulasi/features/hazine/hakikat/risale_pasaj_page.dart'
    show okumaDakikasi;
import 'package:nur_pusulasi/widgets/nur_kart.dart';
import 'package:nur_pusulasi/l10n/app_localizations.dart';
import '../../../../app/content_service.dart';
import '../../../../widgets/admin_card_wrapper.dart';

class ContentPair extends StatelessWidget {
  const ContentPair({super.key});

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14),
      child: ListenableBuilder(
        listenable: ContentService.instance,
        builder: (context, _) {
          final daily = ContentService.instance.getDailyRecordForDate(now);
          final extra = daily?.extra ?? {};
          final dailyHadis =
              extra['hadis']?.toString() ?? daily?.altIcerik ?? '';
          final hasDailyHadis = dailyHadis.trim().isNotEmpty &&
              !ContentService.instance.planliMi(ContentType.hadis, now);
          final poolHadis =
              ContentService.instance.getDailyPoolItem(ContentType.hadis, now);

          final ContentItem? hadis = hasDailyHadis
              ? ContentItem(
                  id: '${daily!.id}_hadis',
                  type: ContentType.hadis,
                  baslik: daily.baslik,
                  icerik: dailyHadis,
                  kaynak:
                      extra['hadisKaynak']?.toString() ?? daily.kaynak ?? '',
                  durum: ContentStatus.yayinlandi,
                )
              : poolHadis;

          if (hadis == null) return const SizedBox.shrink();
          return HadisKarti(item: hadis);
        },
      ),
    );
  }
}

const _lacivert = Color(0xFF142747);
const _kirmizi = Color(0xFFC8102E);
const _gri = Color(0xFF687386);
const _acikKirmizi = Color(0xFFFCE8EB);

/// Gunun Hadisi: Risale-i Nur kartinin dilinde, sade ve okunakli.
class HadisKarti extends StatelessWidget {
  final ContentItem item;
  const HadisKarti({super.key, required this.item});

  String get _kaynak {
    final k = (item.kaynak ?? '').trim();
    final ref = (item.altIcerik ?? '').trim();
    if (ref.isEmpty || k.contains(ref)) return k;
    return k.isEmpty ? ref : '$k, $ref';
  }

  void _kopyala(BuildContext context) {
    final t = AppLocalizations.of(context);
    Clipboard.setData(ClipboardData(text: '"${item.icerik}"\n$_kaynak'));
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
          content: Text(t.uiHadisKopyalandi),
          behavior: SnackBarBehavior.floating));
  }

  void _devami(BuildContext context) => showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.white,
        shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
        builder: (_) => DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.7,
          maxChildSize: 0.95,
          builder: (c, kaydir) => ListView(
            controller: kaydir,
            padding: const EdgeInsets.fromLTRB(22, 12, 22, 28),
            children: [
              Center(
                child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                        color: const Color(0xFFD5DBE5),
                        borderRadius: BorderRadius.circular(2))),
              ),
              const SizedBox(height: 16),
              Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: _Etiket(AppLocalizations.of(context).uiHadisISerif)),
              if (item.baslik.trim().isNotEmpty) ...[
                const SizedBox(height: 12),
                Text(item.baslik,
                    style: const TextStyle(
                        color: _lacivert,
                        fontSize: 19,
                        fontWeight: FontWeight.w900,
                        height: 1.3)),
              ],
              if ((item.arapca ?? '').trim().isNotEmpty) ...[
                const SizedBox(height: 14),
                _ArapcaKutu(item.arapca!, satir: null),
              ],
              const SizedBox(height: 14),
              SelectableText(item.icerik,
                  style: const TextStyle(
                      color: _lacivert, fontSize: 16, height: 1.75)),
              if (_kaynak.isNotEmpty) ...[
                const SizedBox(height: 14),
                Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: _KaynakSatiri(_kaynak)),
              ],
              const SizedBox(height: 18),
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                    foregroundColor: _kirmizi,
                    side: const BorderSide(color: _kirmizi),
                    padding: const EdgeInsets.symmetric(vertical: 12)),
                onPressed: () => _kopyala(c),
                icon: const Icon(Icons.copy_rounded, size: 17),
                label: Text(AppLocalizations.of(context).dkKopyala),
              ),
            ],
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final arapca = (item.arapca ?? '').trim();

    return AdminCaptureCard(
      item: item,
      isDark: false,
      shareText: '"${item.icerik}"\n$_kaynak',
      child: Container(
        width: double.infinity,
        margin: const EdgeInsets.symmetric(vertical: 4),
        decoration: NurKartStili.kutu(),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            key: const ValueKey('hadis_karti'),
            borderRadius: BorderRadius.circular(22),
            onTap: () => _devami(context),
            child: Stack(children: [
              const Positioned(
                right: -14,
                top: -18,
                child: Opacity(
                  opacity: 0.08,
                  child: Icon(Icons.format_quote_rounded,
                      size: 150, color: _kirmizi),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 18, 18, 54),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(children: [
                      _Etiket(t.uiHadisISerif),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(t.hadithOfDay,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                                color: _gri,
                                fontSize: 11,
                                fontWeight: FontWeight.w700)),
                      ),
                      const SizedBox(width: 30),
                    ]),
                    const SizedBox(height: 14),
                    if (item.baslik.trim().isNotEmpty) ...[
                      Text(item.baslik,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                              color: _lacivert,
                              fontSize: 17,
                              fontWeight: FontWeight.w900,
                              height: 1.3)),
                      const SizedBox(height: 4),
                    ],
                    Text(t.uiPeygamberimizinSAV,
                        style: const TextStyle(
                            color: _kirmizi,
                            fontSize: 9,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.8)),
                    const SizedBox(height: 12),
                    if (arapca.isNotEmpty) ...[
                      _ArapcaKutu(arapca, satir: 3),
                      const SizedBox(height: 12),
                    ],
                    Container(
                      width: double.infinity,
                      padding:
                          const EdgeInsetsDirectional.fromSTEB(12, 4, 4, 4),
                      decoration: const BoxDecoration(
                        border: BorderDirectional(
                            start: BorderSide(color: _kirmizi, width: 3)),
                      ),
                      child: Text(
                        item.icerik,
                        maxLines: 6,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            color: Color(0xFF26364D),
                            fontSize: 14,
                            height: 1.6,
                            fontWeight: FontWeight.w500),
                      ),
                    ),
                    if (_kaynak.isNotEmpty) ...[
                      const SizedBox(height: 12),
                      _KaynakSatiri(_kaynak),
                    ],
                    const SizedBox(height: 14),
                    Row(children: [
                      Expanded(
                        child: FilledButton.icon(
                          key: const ValueKey('hadis_karti_devami'),
                          style: FilledButton.styleFrom(
                              backgroundColor: _lacivert,
                              foregroundColor: Colors.white,
                              padding:
                                  const EdgeInsets.symmetric(vertical: 10)),
                          onPressed: () => _devami(context),
                          icon: const Icon(Icons.menu_book_rounded, size: 17),
                          label: Text(t.hkDevaminiOku,
                              overflow: TextOverflow.ellipsis),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: OutlinedButton.icon(
                          key: const ValueKey('hadis_karti_kopyala'),
                          style: OutlinedButton.styleFrom(
                              foregroundColor: _kirmizi,
                              side: const BorderSide(color: _kirmizi),
                              padding:
                                  const EdgeInsets.symmetric(vertical: 10)),
                          onPressed: () => _kopyala(context),
                          icon: const Icon(Icons.copy_rounded, size: 17),
                          label: Text(t.dkKopyala,
                              overflow: TextOverflow.ellipsis),
                        ),
                      ),
                    ]),
                    const SizedBox(height: 12),
                    Row(children: [
                      const Spacer(),
                      const Icon(Icons.access_time_rounded,
                          color: _gri, size: 12),
                      const SizedBox(width: 4),
                      Text(t.hkOkumaSuresi(okumaDakikasi(item.icerik)),
                          style: const TextStyle(color: _gri, fontSize: 10)),
                    ]),
                  ],
                ),
              ),
            ]),
          ),
        ),
      ),
    );
  }
}

class _Etiket extends StatelessWidget {
  final String metin;
  const _Etiket(this.metin);

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
            color: _kirmizi, borderRadius: BorderRadius.circular(8)),
        child: Text(metin,
            style: const TextStyle(
                color: Colors.white,
                fontSize: 10,
                fontWeight: FontWeight.w900,
                letterSpacing: 1)),
      );
}

class _ArapcaKutu extends StatelessWidget {
  final String metin;
  final int? satir;
  const _ArapcaKutu(this.metin, {required this.satir});

  @override
  Widget build(BuildContext context) => Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
            color: const Color(0xFFF3F6FB),
            borderRadius: BorderRadius.circular(14)),
        child: Text(metin,
            textDirection: TextDirection.rtl,
            textAlign: TextAlign.center,
            maxLines: satir,
            overflow: satir == null ? null : TextOverflow.ellipsis,
            style: TextStyle(
                fontFamily: ArabicFonts.aktif(),
                fontFamilyFallback: ArabicFonts.yedek,
                color: _lacivert,
                fontSize: 21,
                height: 1.9)),
      );
}

class _KaynakSatiri extends StatelessWidget {
  final String metin;
  const _KaynakSatiri(this.metin);

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
        decoration: BoxDecoration(
            color: _acikKirmizi, borderRadius: BorderRadius.circular(6)),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          const Icon(Icons.menu_book_outlined, color: _lacivert, size: 13),
          const SizedBox(width: 5),
          Flexible(
            child: Text(metin,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                    color: _lacivert,
                    fontSize: 11,
                    fontWeight: FontWeight.w700)),
          ),
        ]),
      );
}
