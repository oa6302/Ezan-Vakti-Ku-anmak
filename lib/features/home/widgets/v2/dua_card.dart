// Ana sayfa "Gunun Duasi" karti: tam Arapca, okunus ve anlam (kesilmeden),
// calisan EZBERLE ve Oku butonlari. Paylasim ve admin sarmalayici korunur.
import 'package:flutter/material.dart';
import 'package:nur_pusulasi/data/icerik_hazinesi.dart';
import 'package:nur_pusulasi/features/hazine/dua/dua_gorunum.dart';
import 'package:nur_pusulasi/features/hazine/dua/dua_karti.dart';
import 'package:nur_pusulasi/features/hazine/dua_hazinesi_page.dart';
import 'package:nur_pusulasi/widgets/nur_kart.dart';
import 'package:nur_pusulasi/l10n/app_localizations.dart';
import '../../../../app/content_service.dart';
import '../../../../widgets/admin_card_wrapper.dart';

const _navy = Color(0xFF142747);

class DuaCard extends StatelessWidget {
  const DuaCard({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: ContentService.instance,
      builder: (context, _) {
        final now = DateTime.now();
        final daily = ContentService.instance.getDailyRecordForDate(now);
        final dailyExtra = daily?.extra ?? {};
        final hasDailyDua = !ContentService.instance
                .planliMi(ContentType.dua, now) &&
            ((dailyExtra['duaArapca']?.toString().trim().isNotEmpty ?? false) ||
                (dailyExtra['duaAnlam']?.toString().trim().isNotEmpty ??
                    false) ||
                (dailyExtra['duaOkunus']?.toString().trim().isNotEmpty ??
                    false)) &&
            // Gunluk kayit uzunsa kisa dualardan secilen havuz kaydi gosterilir.
            ContentService.kisaMi(ContentType.dua, [
              dailyExtra['duaArapca']?.toString(),
              dailyExtra['duaAnlam']?.toString(),
              dailyExtra['duaOkunus']?.toString(),
            ]);
        final poolDua =
            ContentService.instance.getDailyPoolItem(ContentType.dua, now);
        final dua = hasDailyDua ? daily : poolDua;
        if (dua == null) return const SizedBox.shrink();

        // Dua Hazinesi kaydi ise hazinedeki gorunumle acilir: ezber, favori
        // ve onceki/sonraki gezinme hazine ile ortak.
        final hazineId = dua.extra?['hazineId'];
        final kayit = duaHazinesi.where((d) => d.id == hazineId).firstOrNull;
        final g = kayit != null
            ? DuaGorunum.kayittan(kayit)
            : DuaGorunum.icerikten(dua);
        final havuz = duaHazinesi.isNotEmpty
            ? duaHazinesi.map(DuaGorunum.kayittan).toList()
            : ContentService.instance
                .getPool(ContentType.dua)
                .map(DuaGorunum.icerikten)
                .toList();
        final kategori = g.kategori.isEmpty ? 'Genel' : g.kategori;

        return AdminCaptureCard(
          item: dua,
          shareText: 'Günün Duası: ${g.duzMetin}',
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 14),
            padding: const EdgeInsets.only(bottom: 48),
            decoration: NurKartStili.kutu(),
            child: DuaKarti(
              dua: g,
              liste: havuz.any((d) => d.id == g.id) ? havuz : [g],
              cerceve: false,
              ustSatir: Row(
                children: [
                  Icon(ContentService.instance.iconFor(dua),
                      color: _navy, size: 20),
                  const SizedBox(width: 6),
                  Text(AppLocalizations.of(context).duaOfDay,
                      style: const TextStyle(
                          color: _navy,
                          fontSize: 14,
                          fontWeight: FontWeight.w900)),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: ContentService.instance
                            .colorFor(dua)
                            .withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(kategori,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                              color: ContentService.instance.colorFor(dua),
                              fontSize: 9,
                              fontWeight: FontWeight.w700)),
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    tooltip: AppLocalizations.of(context).duaHazinesiTitle,
                    visualDensity: VisualDensity.compact,
                    icon: const Icon(Icons.front_hand_rounded,
                        color: _navy, size: 20),
                    onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute<void>(
                            builder: (_) => const DuaHazinesiPage())),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
