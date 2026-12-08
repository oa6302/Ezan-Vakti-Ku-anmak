// Indirme bicimleri: kart goruntusu Reels/Hikaye (1080x1920) ve Kare (1080x1080)
// tuvaline ortalanir.
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nur_pusulasi/widgets/indirme_formati.dart';

Future<List<int>> _png(int en, int boy) async {
  final kayit = ui.PictureRecorder();
  Canvas(kayit).drawRect(Rect.fromLTWH(0, 0, en.toDouble(), boy.toDouble()),
      Paint()..color = const Color(0xFF0B1736));
  final img = await kayit.endRecording().toImage(en, boy);
  final veri = await img.toByteData(format: ui.ImageByteFormat.png);
  return veri!.buffer.asUint8List();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('Her bicim dogru olculerde', () async {
    final kart = Uint8List.fromList(await _png(1080, 1350));
    for (final f in IndirmeFormati.values) {
      final cikti = await formataYerlestir(kart, f, zemin: Colors.white);
      final codec = await ui.instantiateImageCodec(cikti);
      final img = (await codec.getNextFrame()).image;
      expect([img.width, img.height], [f.en, f.boy], reason: f.name);
      // Kenarlar zemin rengi, orta kart rengi
      final p = (await img.toByteData())!;
      int px(int x, int y) => p.getUint32((y * img.width + x) * 4);
      expect(px(2, 2), 0xFFFFFFFF, reason: f.name);
      expect(px(img.width ~/ 2, img.height ~/ 2), 0x0B1736FF, reason: f.name);
    }
  });

  test('Hikaye ust/alt guvenli alani Reels\'ten genis', () {
    expect(IndirmeFormati.hikaye.dikeyBosluk,
        greaterThan(IndirmeFormati.reels.dikeyBosluk));
    expect(IndirmeFormati.kare.en, IndirmeFormati.kare.boy);
  });
}
