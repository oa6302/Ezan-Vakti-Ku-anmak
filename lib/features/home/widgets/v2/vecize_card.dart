import 'package:nur_pusulasi/app/arabic_fonts.dart';
import 'package:flutter/material.dart';
import 'package:nur_pusulasi/widgets/nur_kart.dart';
import 'package:nur_pusulasi/app/content_service.dart';
import 'package:nur_pusulasi/app/app_settings.dart';
import 'package:nur_pusulasi/widgets/admin_card_wrapper.dart';
import 'package:nur_pusulasi/data/icerik_hazinesi.dart';
import 'package:nur_pusulasi/features/hazine/vecize_detay_page.dart';
import 'package:nur_pusulasi/features/hazine/vecize_kartlari_page.dart';
import 'package:nur_pusulasi/features/hazine/dua/dua_ezber_page.dart';
import 'package:nur_pusulasi/features/hazine/dua/dua_gorunum.dart';
import 'package:nur_pusulasi/l10n/app_localizations.dart';

const _navy = Color(0xFF142747);
const _gold = Color(0xFFC8102E);
const _orange = Color(0xFFC8102E);

const _textShadow = [
  Shadow(color: Color(0x45000000), offset: Offset(0, 2), blurRadius: 6),
  Shadow(color: Color(0x30000000), offset: Offset(0, 4), blurRadius: 14),
];

const _arabicShadow = [
  Shadow(color: Color(0x38000000), offset: Offset(0, 1), blurRadius: 5),
  Shadow(color: Color(0x20000000), offset: Offset(0, 3), blurRadius: 10),
];

class VecizeCard extends StatelessWidget {
  const VecizeCard({super.key});

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();

    return ListenableBuilder(
      listenable: Listenable.merge(
          [ContentService.instance, AppSettings.instance.fontStyle]),
      builder: (context, _) {
        final vecize =
            ContentService.instance.getDailyPoolItem(ContentType.vecize, now) ??
                ContentService.instance.fallback(ContentType.vecize);

        final lang = Localizations.localeOf(context).languageCode;
        final isAr = lang == 'ar';
        final isEn = lang == 'en';
        final arabicFont = ArabicFonts.aktif();
        final ottomanSize = isAr ? 26.0 : (isEn ? 18.0 : 22.0);
        final latinSize = isAr ? 12.0 : (isEn ? 15.0 : 13.0);
        final title = switch (lang) {
          'en' => 'VERSE OF THE DAY',
          'ar' => 'حكمة اليوم',
          _ => 'GÜNÜN VECİZESİ',
        };

        // Dokununca, standarda yukseltilmis vecizenin detay sayfasi acilir
        final detay = vecizeDetaylari[vecize.icerik];
        // Dokununca vecizenin makale kartlari (eski standart detayi varsa o)
        return GestureDetector(
          onTap: () => Navigator.push(
              context,
              MaterialPageRoute<void>(
                  builder: (_) => detay == null
                      ? VecizeKartlariPage(vecize: vecize)
                      : VecizeDetayPage(
                          osmanlica: vecize.altIcerik ?? '',
                          latin: vecize.icerik,
                          detay: detay))),
          child: AdminCaptureCard(
            item: vecize,
            shareText:
                '${vecize.icerik}\n\n— ${vecize.kaynak ?? "Bedîüzzaman Said Nursî"}',
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 14),
              decoration: NurKartStili.kutu(),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 22, 20, 56),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Center(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 20, vertical: 8),
                        decoration: BoxDecoration(
                          color: _orange,
                          borderRadius: BorderRadius.circular(24),
                          boxShadow: [
                            BoxShadow(
                              color: _orange.withValues(alpha: 0.45),
                              blurRadius: 16,
                              offset: const Offset(0, 6),
                            ),
                          ],
                        ),
                        child: Text(
                          title,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 2,
                            shadows: _textShadow,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    if ((vecize.altIcerik ?? '').trim().isNotEmpty)
                      Directionality(
                        textDirection: TextDirection.rtl,
                        child: Text(
                          vecize.altIcerik!,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: ottomanSize,
                            height: 2.1,
                            fontFamily: arabicFont,
                            fontFamilyFallback: ArabicFonts.yedek,
                            color: _navy,
                            fontWeight: FontWeight.w500,
                            shadows: _arabicShadow,
                          ),
                        ),
                      ),
                    const SizedBox(height: 20),
                    Container(
                      height: 1,
                      color: _gold.withValues(alpha: 0.3),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      vecize.icerik,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: _navy,
                        fontSize: latinSize,
                        height: 1.7,
                        fontWeight: FontWeight.w700,
                        fontStyle: FontStyle.italic,
                        // Latin metin icindeki Arapca ibareler kutu olmasin
                        fontFamilyFallback: ArabicFonts.yedek,
                        shadows: _textShadow,
                      ),
                    ),
                    const SizedBox(height: 18),
                    Center(
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 24,
                            height: 1,
                            color: _gold.withValues(alpha: 0.6),
                          ),
                          const SizedBox(width: 10),
                          // Uzun eser adlari satira sigmayinca alt satira gecer
                          Flexible(
                              child: Text(
                            (vecize.kaynak ?? 'BEDÎÜZZAMAN SAİD NURSÎ'),
                            textAlign: TextAlign.center,
                            softWrap: true,
                            style: TextStyle(
                              color: Colors.black54,
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 2.5,
                              shadows: _textShadow,
                            ),
                          )),
                          const SizedBox(width: 10),
                          Container(
                            width: 24,
                            height: 1,
                            color: _gold.withValues(alpha: 0.6),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    // Makale kartlari ve parca parca ezberleme (dua ezberiyle ayni sistem)
                    Row(children: [
                      Expanded(
                        child: FilledButton.icon(
                          key: const ValueKey('vecize_ezberle'),
                          style: FilledButton.styleFrom(
                              backgroundColor: _navy,
                              foregroundColor: Colors.white,
                              padding:
                                  const EdgeInsets.symmetric(vertical: 10)),
                          onPressed: () => Navigator.push(
                              context,
                              MaterialPageRoute<void>(
                                  builder: (_) => DuaEzberPage(
                                      dua: DuaGorunum.vecizeden(vecize)))),
                          icon: const Icon(Icons.menu_book_rounded, size: 18),
                          label: Text(
                              AppLocalizations.of(context).dkEzberleButon,
                              overflow: TextOverflow.ellipsis,
                              style:
                                  const TextStyle(fontWeight: FontWeight.w800)),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: OutlinedButton.icon(
                          key: const ValueKey('vecize_makale'),
                          style: OutlinedButton.styleFrom(
                              foregroundColor: _gold,
                              side: const BorderSide(color: _gold),
                              padding:
                                  const EdgeInsets.symmetric(vertical: 10)),
                          onPressed: () => Navigator.push(
                              context,
                              MaterialPageRoute<void>(
                                  builder: (_) =>
                                      VecizeKartlariPage(vecize: vecize))),
                          icon:
                              const Icon(Icons.view_carousel_rounded, size: 18),
                          label: Text(AppLocalizations.of(context).vmMakale,
                              overflow: TextOverflow.ellipsis,
                              style:
                                  const TextStyle(fontWeight: FontWeight.w800)),
                        ),
                      ),
                    ]),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
