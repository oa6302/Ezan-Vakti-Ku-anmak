// Risale-i Nur / Hakikat bolumunun veri katmani: konular, kulliyat ve
// dogrulanmis Risale metinleri (gunluk_risale + risale_vecizeleri). Metinler
// risale.online'dan aynen alinmistir; burada yalniz siniflandirilir.
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:nur_pusulasi/data/ders_ekleri.dart';

import 'icerik_hazinesi.dart';

/// Hakikat konulari (55). Tek kaynak: tooling/icerik/konular.js; gorunen ad l10n.
enum HakikatKonusu {
  // KONULAR-BAS (tooling/icerik/konu_uret.js)
  ahlak(Icons.spa_rounded,
      r'ahl[aâ]k|edeb|(?<![a-zçğıöşüâîû])edep|faz[iî]let|haslet|seciye|hayâ(?![a-zçğıöşüâîû])'),
  irkcilik(Icons.diversity_3_rounded,
      r'unsuriyet|kavmiyet|milliyet|(?<![a-zçğıöşüâîû])ırk'),
  zikir(Icons.blur_circular_rounded,
      r'tesb[iî]h|zikr|zikir|z[aâ]kir|evr[aâ]d|virdi'),
  istigfar(
      Icons.replay_rounded, r'isti[gğ]f[aâ]r|tevbe|tövbe|ma[gğ]firet|af ve'),
  sehadet(Icons.record_voice_over_rounded,
      r'l[aâ] il[aâ]he|kelime-i (ş|s)eh[aâ]det|kelime-i tevh[iî]d|eşhedü'),
  lisan(Icons.translate_rounded,
      r'lis[aâ]n|mec[aâ]z|temsil|teşb[iî]h|üsl[uû]b|üslup|bel[aâ][gğ]at|i.?c[aâ]z'),
  cesaret(Icons.shield_rounded,
      r'ces[aâ]ret|şec[aâ]at|korkak|ceb[aâ]net|korku|havf'),
  niyet(Icons.lightbulb_rounded, r'niyet|niyyet'),
  umit(Icons.wb_sunny_rounded,
      r'ümi[td]|ye.?is|me.?y[uû]s|rec[aâ](?![a-zçğıöşüâîû])|ümitsiz'),
  ictihad(Icons.gavel_rounded,
      r'i[cç]tih[aâ]d|müçtehid|mezheb|mezhep|fıkıh|fıkh|f[uü]r[uû][aâ]t'),
  zat(Icons.all_inclusive_rounded,
      r'ezel|v[aâ]cib|kad[iî]m-i|z[aâ]t-ı (ak|ehad|v[aâ]cib|zül)|b[aâ]k[iî]-i ha|mahiyet-i il'),
  siyaset(Icons.account_balance_rounded, r'siy[aâ]set|politika|tarafgir'),
  nubuvvet(Icons.brightness_7_rounded,
      r'nübüvvet|peygamber|ris[aâ]let|enbiy[aâ]|neb[iî](?![a-zçğıöşüâîû])|res[uû]ller|mucize|mu.?cize'),
  zekat(Icons.payments_rounded,
      r'zek[aâ]t|sadaka|faiz|rib[aâ](?![a-zçğıöşüâîû])|inf[aâ]k|seh[aâ]vet'),
  oruc(Icons.nightlight_round, r'oru[cç]|savm|ramaz[aâ]n|iftar'),
  vesvese(Icons.psychology_alt_rounded,
      r'vesvese|vehim|vehm|evh[aâ]m|des[iî]se|şeyt[aâ]n'),
  haset(Icons.visibility_off_rounded,
      r'gıybet|gıpta|has[ae]d|haset|(?<![a-zçğıöşüâîû])in[aâ][dt]|kıskan|reka[bp]et'),
  hastalik(Icons.healing_rounded,
      r'hastalık|hasta(?![a-zçğıöşüâîû])|hastal|maraz|şif[aâ]|tabib|tabîb|dert|derd'),
  mubarekGunler(Icons.event_rounded,
      r'receb|şa.?b[aâ]n|leyle-i|kadir gece|mevlid|mi.?r[aâ]c|ber[aâ]t|kandil|üç aylar|mübarek (gün|gece|vakit)|cuma(?![a-zçğıöşüâîû])|bayram'),
  peygamber(Icons.star_rounded,
      r'muhammed|ahmed|ahmediye|sal[aâ]v[aâ]t|res[uû]l-i ekrem|hab[iî]b|aleyhiss|fahr-i [aâ]lem'),
  esma(Icons.auto_awesome_rounded,
      r'esm[aâ]|sıf[aâ]t|şu[uû]n[aâ]t|tecell[iî]|ism-i|isimler'),
  iktisat(Icons.savings_rounded,
      r'iktis[aâ][dt]|isr[aâ]f|kan[aâ]at|hırs|tama.?(?![a-zçğıöşüâîû])|tamah'),
  celal(Icons.diamond_rounded,
      r'cel[aâ]l|cem[aâ]l|kem[aâ]l-i|hüsn|azamet|kibriy[aâ]'),
  kuran(Icons.menu_book_rounded,
      r'kur.?[aâ]n|furk[aâ]n|[aâ]y[aâ]t-ı|kel[aâ]mull'),
  besmele(Icons.edit_note_rounded, r'besmele|bismill[aâ]h'),
  kader(Icons.balance_rounded,
      r'kader|kaz[aâ]-yı|kaz[aâ] ve|tesl[iî]m|cüz.?-i ihtiy[aâ]r'),
  risaleNur(
      Icons.local_library_rounded, r'ris[aâ]le-i n[uû]r|ris[aâ]letün-n[uû]r'),
  hizmet(Icons.handshake_rounded, r'hizmet|tebli[gğ]|irş[aâ]d|da.?vet'),
  ilimKudret(Icons.bolt_rounded,
      r'kudret|ir[aâ]de-i|meşiet|il[mi]-i il[aâ]h|ilm-i ezel|kad[iî]r-i|al[iî]m-i'),
  ilim(Icons.school_rounded,
      r'(?<![a-zçğıöşüâîû])ilim|(?<![a-zçğıöşüâîû])ul[uû]m|cehil|cehalet|c[aâ]hil|nas[iî]hat|mekteb|medrese|f[eü]n[nl]'),
  tevhid(Icons.filter_1_rounded,
      r'tevh[iî]d|vahdet|v[aâ]hid|ehad|şirk|sühulet|vücud-u v'),
  sidk(Icons.verified_rounded, r'sıdk|kizb|yalan|doğruluk|iftir[aâ]|s[aâ]dık'),
  sunnet(Icons.route_rounded, r'sünnet|ittib[aâ]|ed[eb]b-i nebev'),
  adaletHikmet(Icons.scale_rounded,
      r'hikmet|rub[uû]biyet|hak[iî]m-i|adl-i|ad[aâ]let-i il'),
  anneBaba(Icons.elderly_rounded,
      r'peder|v[aâ]lide|(?<![a-zçğıöşüâîû])anne|(?<![a-zçğıöşüâîû])baba|ihtiyar|p[iî]r(?![a-zçğıöşüâîû])|ebeveyn|ihtiyarl'),
  tefekkur(Icons.psychology_rounded,
      r'tefekkür|ibret|tem[aâ]ş[aâ]|k[aâ]in[aâ]t kit|mütalaa|tefekkur'),
  ibadet(Icons.self_improvement_rounded,
      r'ib[aâ]det|ub[uû]diyet|kulluk|(?<![a-zçğıöşüâîû])abd(?![a-zçğıöşüâîû])|abdiyet'),
  uhuvvet(Icons.groups_rounded,
      r'ad[aâ]vet|ihtil[aâ]f|ittih[aâ]d|tesanüd|uhuvvet|kardeş|(?<![a-zçğıöşüâîû])kin(?![a-zçğıöşüâîû])|nif[aâ]k|ittifak'),
  cennetCehennem(Icons.park_rounded, r'cennet|cehennem|cin[aâ]n|n[aâ]r-ı'),
  rahmet(Icons.favorite_rounded,
      r'rahmet|şefkat|rah[iî]m|rahm[aâ]n|san.?at|saltanat'),
  ihlas(Icons.water_drop_rounded,
      r'ihl[aâ]s|rız[aâ]-yı|riy[aâ](?![a-zçğıöşüâîû])|riy[aâ]k[aâ]r|samimiyet'),
  iman(Icons.wb_twilight_rounded, r'[iî]m[aâ]n|intis[aâ]b|mü.?min'),
  takva(
      Icons.eco_rounded, r'takv[aâ]|amel-i s[aâ]lih|keb[aâ]ir|günah|ma.?siyet'),
  musibet(Icons.crisis_alert_rounded,
      r'zelzele|deprem|mus[iî]bet|bel[aâ](?![a-zçğıöşüâîû])|bel[aâ]lar|fel[aâ]ket|[aâ]fet'),
  dua(Icons.back_hand_rounded,
      r'du[aâ](?![a-zçğıöşüâîû])|du[aâ]sı|du[aâ]n|du[aâ]lar|mün[aâ]c[aâ]t|niy[aâ]z|iltic[aâ]'),
  namaz(Icons.mosque_rounded,
      r'namaz|sal[aâ]t(?![a-zçğıöşüâîû])|secde|rük[uû]|ezan|cem[aâ]at'),
  ene(Icons.person_rounded,
      r'(?<![a-zçğıöşüâîû])ene(?![a-zçğıöşüâîû])|en[aâ]niyet|gurur|kibir|kibr|ucub|firavun|hodbin|hodg[aâ]m|nefs-i emm'),
  aile(Icons.family_restroom_rounded,
      r'aile|kadın|han[iı]m|zevce|nik[aâ]h|çocuk|tesettür|evl[aâ]t'),
  sukur(Icons.celebration_rounded,
      r'şükür|şükr|hamd|sen[aâ](?![a-zçğıöşüâîû])|nimet'),
  dunya(Icons.public_rounded, r'dünya|f[aâ]n[iî]|misafirh[aâ]ne|gaflet'),
  olum(Icons.hourglass_bottom_rounded,
      r'mevt|ölüm|ecel|kabir|kabr|kıyamet|seker[aâ]t|vef[aâ]t'),
  ahiret(Icons.nights_stay_rounded,
      r'[aâ]hiret|haşir|haşr|bek[aâ](?![a-zçğıöşüâîû])|bek[aâ]-|ebed[iî] saadet|d[aâ]r-ı bek'),
  genclik(Icons.emoji_people_rounded,
      r'gençlik|genç|hel[aâ]l|har[aâ]m|sefahet|gayr-ı meşr'),
  adalet(Icons.policy_rounded,
      r'ad[aâ]let|ceza|hesap|hes[aâ]b|mük[aâ]f[aâ]t|müc[aâ]z[aâ]t|zulüm|zulm|z[aâ]lim|mazlum'),
  marifet(Icons.local_florist_rounded,
      r'ma.?rifet|muhabbetull|muhabbet-i il[aâ]h|marifet|Allah.?ı tanı');
  // KONULAR-SON

  const HakikatKonusu(this.ikon, this.desen);
  final IconData ikon;
  final String desen;

  RegExp get regex => RegExp(desen, caseSensitive: false);

  static HakikatKonusu? ara(String ad) {
    for (final k in values) {
      if (k.name == ad) return k;
    }
    return null;
  }
}

/// Eski kategoriden konu (kayitta `konular` yoksa).
HakikatKonusu _kategoridenKonu(RisaleKategori k) => switch (k) {
      RisaleKategori.iman => HakikatKonusu.iman,
      RisaleKategori.kuran => HakikatKonusu.kuran,
      RisaleKategori.ahiret => HakikatKonusu.ahiret,
      RisaleKategori.nefis => HakikatKonusu.ene,
      RisaleKategori.kainat => HakikatKonusu.tefekkur,
      RisaleKategori.ibadet => HakikatKonusu.ibadet,
      RisaleKategori.risaleler => HakikatKonusu.risaleNur,
    };

extension RisaleDersiKonu on RisaleDersi {
  List<HakikatKonusu> get hakikatKonulari {
    final l = konular.map(HakikatKonusu.ara).whereType<HakikatKonusu>();
    return l.isEmpty ? [_kategoridenKonu(kategori)] : l.toList();
  }

  /// Kaynaklardaki Risale-i Nur eserleri (sayfa uydurulmaz).
  List<String> get risaleKaynaklari => [
        for (final k in kaynaklar)
          if (k.contains('Said Nursî')) k.split('Said Nursî, ').last
      ];
}

/// Dogrulanmis Risale-i Nur metni (pasaj veya vecize).
class RisaleMetni {
  final String latin;
  final String osmanlica;
  final String eser;
  final String bolum;
  final bool vecize;

  /// Icerige gore atanmis konular (tooling/icerik/konu_ata.js); bossa anahtar
  /// kelime eslesmesi kullanilir.
  final List<HakikatKonusu> konular;
  const RisaleMetni(
      {required this.latin,
      required this.osmanlica,
      required this.eser,
      required this.bolum,
      required this.vecize,
      this.konular = const []});

  factory RisaleMetni.fromJson(Map<String, dynamic> j, {bool vecize = false}) =>
      RisaleMetni(
        latin: j['latin'] as String? ?? '',
        osmanlica: j['osmanlica'] as String? ?? '',
        eser: j['eser'] as String? ?? '',
        bolum: j['bolum'] as String? ?? '',
        vecize: vecize,
        konular: [
          for (final k in j['konular'] as List? ?? const [])
            if (HakikatKonusu.ara('$k') != null) HakikatKonusu.ara('$k')!
        ],
      );

  String get kaynak => bolum.isEmpty ? eser : '$eser · $bolum';

  bool konuyaAit(HakikatKonusu k) =>
      konular.isEmpty ? k.regex.hasMatch(latin) : konular.contains(k);
}

class KulliyatEseri {
  final String id;
  final String ad;
  final bool risale; // eser icindeki bir risale mi
  final String konum;
  final String tanitim;
  final String anaKonu;
  final List<String> meseleler;
  final List<HakikatKonusu> konular;
  final String eser; // risale metinlerindeki eser adi
  final String bolum; // bolum on eki, '|' ile coklu (bos = tum eser)
  final List<String> anahtarlar; // ders kaynaklarinda aranir

  const KulliyatEseri({
    required this.id,
    required this.ad,
    required this.risale,
    required this.konum,
    required this.tanitim,
    required this.anaKonu,
    required this.meseleler,
    required this.konular,
    required this.eser,
    required this.bolum,
    required this.anahtarlar,
  });

  factory KulliyatEseri.fromJson(Map<String, dynamic> j) => KulliyatEseri(
        id: j['id'] as String? ?? '',
        ad: j['ad'] as String? ?? '',
        risale: j['tur'] == 'risale',
        konum: j['konum'] as String? ?? '',
        tanitim: j['tanitim'] as String? ?? '',
        anaKonu: j['anaKonu'] as String? ?? '',
        meseleler: List<String>.from(j['meseleler'] as List? ?? const []),
        konular: [
          for (final k in j['konular'] as List? ?? const [])
            if (HakikatKonusu.ara('$k') != null) HakikatKonusu.ara('$k')!
        ],
        eser: j['eser'] as String? ?? '',
        bolum: j['bolum'] as String? ?? '',
        anahtarlar: List<String>.from(j['anahtarlar'] as List? ?? const []),
      );

  /// [bolum] '|' ile ayrilmis birden fazla on ek olabilir.
  bool metniKapsar(RisaleMetni m) =>
      m.eser.startsWith(eser) &&
      (bolum.isEmpty || bolum.split('|').any(m.bolum.startsWith));

  bool dersiKapsar(RisaleDersi d) => d.kaynaklar.any((k) =>
      k.contains('Said Nursî') &&
      anahtarlar.any((a) => k.toLowerCase().contains(a.toLowerCase())));
}

const risaleKulliyatVarligi = 'assets/content/risale_kulliyat.json';
const _risaleMetinVarligi = 'assets/content/gunluk_risale.json';
const _vecizeVarligi = 'assets/content/risale_vecizeleri.json';

/// Hakikat derslerinde alintilanan, risale.online'dan aynen alinmis paragraflar.
const risaleAlintiVarligi = 'assets/content/risale_alinti_havuzu.json';

final List<KulliyatEseri> risaleKulliyati = [];
final List<RisaleMetni> risaleMetinleri = [];

/// Yerel varliklardan okur (internet gerekmez). Tekrar cagrilinca yeniden okumaz.
Future<void> hakikatVerisiniYukle({bool zorla = false}) async {
  if (risaleKulliyati.isNotEmpty && !zorla) return;
  await dersEkleriniYukle(zorla: zorla);
  Future<List> oku(String p) async =>
      jsonDecode(await rootBundle.loadString(p)) as List;
  Map<String, dynamic> m(e) => Map<String, dynamic>.from(e as Map);
  final kulliyat = (await oku(risaleKulliyatVarligi))
      .map((e) => KulliyatEseri.fromJson(m(e)));
  final pasaj =
      (await oku(_risaleMetinVarligi)).map((e) => RisaleMetni.fromJson(m(e)));
  final vecize = (await oku(_vecizeVarligi))
      .map((e) => RisaleMetni.fromJson(m(e), vecize: true));
  final alinti =
      (await oku(risaleAlintiVarligi)).map((e) => RisaleMetni.fromJson(m(e)));
  risaleKulliyati
    ..clear()
    ..addAll(kulliyat);
  risaleMetinleri
    ..clear()
    ..addAll(pasaj)
    ..addAll(vecize)
    ..addAll(alinti);
}

/// Bir konuyla ilgili dogrulanmis metinler (atanmis konu, yoksa anahtar kelime).
List<RisaleMetni> konuMetinleri(HakikatKonusu k, {int sinir = 12}) =>
    risaleMetinleri.where((m) => m.konuyaAit(k)).take(sinir).toList();

String _sade(String s) => s
    .toLowerCase()
    .replaceAll(RegExp('[âáà]'), 'a')
    .replaceAll(RegExp('[îí]'), 'i')
    .replaceAll(RegExp('[ûú]'), 'u')
    .replaceAll(RegExp('[‘’\'`]'), '')
    .replaceAll('ā', 'a')
    .replaceAll('İ', 'i')
    .replaceAll('I', 'ı');

/// Arama: Turkce buyuk/kucuk harf ve sapkalari yok sayar.
bool aramaEslesir(String metin, String sorgu) {
  final s = _sade(sorgu.trim());
  if (s.isEmpty) return true;
  final m = _sade(metin);
  return s.split(RegExp(r'\s+')).every(m.contains);
}
