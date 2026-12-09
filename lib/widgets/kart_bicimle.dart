// Karti indirme bicimine gore yeniden dizer: ekrandaki goruntuyu kucultmek yerine
// kart ekran disinda farkli genisliklerde cizilir ve tuvali (Reels/Hikaye 9:16,
// Kare 1:1) en buyuk yazi boyuyla dolduran genislik secilir. Kare'de kart genisler,
// satirlar kisalir; 9:16'da dar ve uzun kalir.
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

import 'indirme_formati.dart';

/// Denenecek mantiksal kart genislikleri.
const kartGenislikleri = [
  320.0,
  360.0,
  400.0,
  440.0,
  480.0,
  540.0,
  600.0,
  680.0,
  760.0
];

/// Yerlesim siniri: bu boydan uzun cikan kart "sinirsiz boy" sayilir.
const _azamiBoy = 6000.0;

/// Bir genislikteki yerlesim olcusu ve tuvale sigma orani.
class KartOlcusu {
  final double en;
  final double boy;
  final double olcek;
  const KartOlcusu(this.en, this.boy, this.olcek);
}

/// Tuvalde kartin kaplayabilecegi alan (piksel).
Size bicimAlani(IndirmeFormati f) =>
    Size(f.en - 2 * 40.0, f.boy - 2.0 * f.dikeyBosluk);

/// Olculerden yaziyi en buyuk gosteren genisligi secer.
KartOlcusu enIyiOlcu(List<Size> olculer, IndirmeFormati f) {
  final alan = bicimAlani(f);
  KartOlcusu? en;
  for (final o in olculer) {
    if (o.height <= 0 || o.height >= _azamiBoy - 1) continue;
    final s = [alan.width / o.width, alan.height / o.height]
        .reduce((a, b) => a < b ? a : b);
    if (en == null || s > en.olcek + 1e-6)
      en = KartOlcusu(o.width, o.height, s);
  }
  return en ?? const KartOlcusu(0, 0, 0);
}

/// [kart]i ekran disinda [en] genislikte cizer; [pikselOrani] > 0 ise goruntu de
/// alinir. Baglamdaki tema, yerellestirme ve MediaQuery aynen tasinir.
Future<({Size boyut, ui.Image? resim})> _ekranDisi(
    BuildContext baglam, Widget kart, double en,
    {double pikselOrani = 0}) async {
  final sinir = RenderRepaintBoundary();
  final kok = RenderPositionedBox(alignment: Alignment.topCenter, child: sinir);
  final gorunum = RenderView(
    view: View.of(baglam),
    child: kok,
    configuration: ViewConfiguration(
      logicalConstraints: BoxConstraints.tight(Size(en, _azamiBoy)),
      physicalConstraints: BoxConstraints.tight(
          Size(en, _azamiBoy) * (pikselOrani > 0 ? pikselOrani : 1)),
      devicePixelRatio: pikselOrani > 0 ? pikselOrani : 1,
    ),
  );
  final boru = PipelineOwner()..rootNode = gorunum;
  gorunum.prepareInitialFrame();
  final sahip = BuildOwner(focusManager: FocusManager());
  final mq = MediaQuery.of(baglam);
  // Kart, ekrandaki gibi kaydirilabilir alanda (dikeyde sinirsiz) dizilir.
  final agac = InheritedTheme.captureAll(
    baglam,
    MediaQuery(
      data: mq.copyWith(size: Size(en, _azamiBoy)),
      child: Localizations.override(
        context: baglam,
        child: Material(
          type: MaterialType.transparency,
          child: UnconstrainedBox(
            alignment: Alignment.topCenter,
            constrainedAxis: Axis.horizontal,
            clipBehavior: Clip.hardEdge,
            child: RepaintBoundary(
              child: SizedBox(width: en, child: kart),
            ),
          ),
        ),
      ),
    ),
  );
  final eleman = RenderObjectToWidgetAdapter<RenderBox>(
    container: sinir,
    child: agac,
  ).attachToRenderTree(sahip);
  try {
    // Gecikmeli dolan icerik icin birkac tur
    for (var i = 0; i < 3; i++) {
      sahip.buildScope(eleman);
      sahip.finalizeTree();
      boru.flushLayout();
      if (i < 2) await Future<void>.delayed(const Duration(milliseconds: 16));
    }
    // GlobalKey ana agaca kayitli; ic sinir render agacinda aranir.
    final ic = _ilkSinir(sinir);
    if (ic == null) {
      return (boyut: const Size(0, 0), resim: null);
    }
    final boyut = ic.size;
    ui.Image? resim;
    if (pikselOrani > 0 && boyut.height < _azamiBoy) {
      boru.flushCompositingBits();
      boru.flushPaint();
      resim = await ic.toImage(pixelRatio: pikselOrani);
    }
    return (boyut: boyut, resim: resim);
  } finally {
    // Durumlari serbest birak
    RenderObjectToWidgetAdapter<RenderBox>(container: sinir)
        .attachToRenderTree(sahip, eleman);
    sahip.finalizeTree();
  }
}

/// [kok]un altindaki ilk RepaintBoundary (kokun kendisi haric).
RenderRepaintBoundary? _ilkSinir(RenderObject kok) {
  RenderRepaintBoundary? bulunan;
  void gez(RenderObject r) {
    if (bulunan != null) return;
    if (r is RenderRepaintBoundary && r != kok) {
      bulunan = r;
      return;
    }
    r.visitChildren(gez);
  }

  kok.visitChildren(gez);
  return bulunan;
}

/// Karti [format]a gore dizip tuvale yerlestirir (PNG). Kart sinirsiz boy
/// istiyorsa (orn. Spacer) null doner; cagiran eski yonteme duser.
Future<Uint8List?> kartiBicimeGoreCiz(
    BuildContext baglam, Widget kart, IndirmeFormati format,
    {Color zemin = Colors.white}) async {
  final olculer = <Size>[
    for (final en in kartGenislikleri)
      (await _ekranDisi(baglam, kart, en)).boyut,
  ];
  if (!baglam.mounted) return null;
  final sec = enIyiOlcu(olculer, format);
  if (sec.olcek <= 0) return null;
  final r = await _ekranDisi(baglam, kart, sec.en, pikselOrani: sec.olcek);
  final resim = r.resim;
  if (resim == null) return null;
  final kayit = ui.PictureRecorder();
  final tuval = Canvas(kayit);
  final en = format.en.toDouble();
  final boy = format.boy.toDouble();
  tuval.drawRect(Rect.fromLTWH(0, 0, en, boy), Paint()..color = zemin);
  tuval.drawImage(
    resim,
    Offset((en - resim.width) / 2, (boy - resim.height) / 2),
    Paint()
      ..filterQuality = FilterQuality.high
      ..isAntiAlias = true,
  );
  final cikti = await kayit.endRecording().toImage(format.en, format.boy);
  final veri = await cikti.toByteData(format: ui.ImageByteFormat.png);
  resim.dispose();
  cikti.dispose();
  return veri?.buffer.asUint8List();
}
