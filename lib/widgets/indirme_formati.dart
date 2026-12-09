// Gorsel indirme bicimleri: Reels (9:16), Hikaye (9:16, ust/alt guvenli alan)
// ve Kare (1:1). Kart goruntusu bicimin tuvaline ortalanip sigdirilir.
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:gal/gal.dart';

import 'package:nur_pusulasi/l10n/app_localizations.dart';

enum IndirmeFormati {
  reels(1080, 1920, 90),
  hikaye(1080, 1920, 250),
  kare(1080, 1080, 60);

  final int en;
  final int boy;

  /// Ust ve alt bosluk (Hikaye'de profil ve yanit alani kapanmasin diye genis).
  final int dikeyBosluk;
  const IndirmeFormati(this.en, this.boy, this.dikeyBosluk);
}

/// Kullaniciya bicim sorar; vazgecerse null.
Future<IndirmeFormati?> indirmeFormatiSor(BuildContext context) {
  final t = AppLocalizations.of(context);
  Widget secenek(BuildContext ctx, IndirmeFormati f, IconData ikon, String ad,
          String alt) =>
      ListTile(
        key: ValueKey('indirme_${f.name}'),
        leading: Icon(ikon, color: const Color(0xFF0B1736)),
        title: Text(ad, style: const TextStyle(fontWeight: FontWeight.w800)),
        subtitle: Text(alt),
        onTap: () => Navigator.pop(ctx, f),
      );
  return showModalBottomSheet<IndirmeFormati>(
    context: context,
    showDragHandle: true,
    builder: (ctx) => SafeArea(
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Text(t.indirmeBicimi,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
        const SizedBox(height: 6),
        secenek(ctx, IndirmeFormati.reels, Icons.movie_rounded, t.indirmeReels,
            '9:16 · 1080×1920'),
        secenek(ctx, IndirmeFormati.hikaye, Icons.amp_stories_rounded,
            t.indirmeHikaye, '9:16 · 1080×1920'),
        secenek(ctx, IndirmeFormati.kare, Icons.crop_square_rounded,
            t.indirmeKare, '1:1 · 1080×1080'),
        const SizedBox(height: 8),
      ]),
    ),
  );
}

/// [kart] PNG'sini [format] tuvaline (zemin rengi [zemin]) ortalayarak yerlestirir.
Future<Uint8List> formataYerlestir(Uint8List kart, IndirmeFormati format,
    {Color zemin = Colors.white}) async {
  final codec = await ui.instantiateImageCodec(kart);
  final resim = (await codec.getNextFrame()).image;
  final kayit = ui.PictureRecorder();
  final tuval = Canvas(kayit);
  final en = format.en.toDouble();
  final boy = format.boy.toDouble();
  tuval.drawRect(Rect.fromLTWH(0, 0, en, boy), Paint()..color = zemin);
  const yanBosluk = 40.0;
  final alanEn = en - 2 * yanBosluk;
  final alanBoy = boy - 2 * format.dikeyBosluk;
  final olcek = [alanEn / resim.width, alanBoy / resim.height]
      .reduce((a, b) => a < b ? a : b);
  final w = resim.width * olcek;
  final h = resim.height * olcek;
  tuval.drawImageRect(
    resim,
    Rect.fromLTWH(0, 0, resim.width.toDouble(), resim.height.toDouble()),
    Rect.fromLTWH((en - w) / 2, (boy - h) / 2, w, h),
    Paint()
      ..filterQuality = FilterQuality.high
      ..isAntiAlias = true,
  );
  final cikti = await kayit.endRecording().toImage(format.en, format.boy);
  final veri = await cikti.toByteData(format: ui.ImageByteFormat.png);
  resim.dispose();
  cikti.dispose();
  return veri!.buffer.asUint8List();
}

/// Galeri izni (yoksa ister).
Future<bool> galeriIzni() async =>
    await Gal.hasAccess() || await Gal.requestAccess();

/// Hazir bicimli PNG'yi galeriye kaydeder.
Future<void> bicimliPngKaydet(Uint8List png, IndirmeFormati format,
        {int sira = 0}) =>
    Gal.putImageBytes(png,
        name: 'nur_pusulasi_${format.name}_'
            '${DateTime.now().millisecondsSinceEpoch}_$sira');

/// Bicim sorar, kartlari o bicimde galeriye kaydeder. Kaydedilen sayi (iptalde -1).
Future<int> bicimliGaleriyeKaydet(
    BuildContext context, Future<List<Uint8List>> Function() kartlar,
    {Color zemin = Colors.white}) async {
  final format = await indirmeFormatiSor(context);
  if (format == null) return -1;
  if (!await Gal.hasAccess()) {
    if (!await Gal.requestAccess()) return 0;
  }
  var sayi = 0;
  for (final k in await kartlar()) {
    final png = await formataYerlestir(k, format, zemin: zemin);
    await Gal.putImageBytes(png,
        name: 'nur_pusulasi_${format.name}_'
            '${DateTime.now().millisecondsSinceEpoch}_$sayi');
    sayi++;
  }
  return sayi;
}
