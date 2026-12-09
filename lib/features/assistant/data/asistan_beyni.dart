// Cevrimdisi akilli asistan: sorudan konuyu (55 Hakikat konusu) ve istenen
// icerik turunu anlar, uygulamadaki DOGRULANMIS iceriklerden tek bir duzenli
// cevap kurar (ayet, hadis, Risale, vecize, dua, kissa, gunumuz/cozum, muvazene).
// Metin uretilmez; her parca mevcut, kaynakli kayittir.
import 'package:nur_pusulasi/data/ders_ekleri.dart';
import 'package:nur_pusulasi/data/hakikat.dart';
import 'package:nur_pusulasi/data/icerik_hazinesi.dart';
import 'package:nur_pusulasi/app/content_service.dart' show ContentItem;

import 'assistant_engine.dart';

/// Asistanin acabilecegi uygulama bolumleri.
enum AsistanSayfasi {
  kible,
  tesbih,
  namazOgren,
  kandil,
  hicri,
  kuran,
  dualar,
  kissalar,
  risale
}

/// Istenen icerik turu (soruda gecen sirayla one alinir).
enum IcerikTuru { ayet, hadis, dua, kissa, vecize, risale }

class AsistanCevabi {
  final String soru;
  final List<HakikatKonusu> konular;
  final List<IcerikTuru> istenen;
  final Set<AsistanSayfasi> sayfalar;
  final bool hassas;
  final KonuEki? konuEki;
  final DersEki? dersEki;
  final RisaleMetni? risale;
  final ContentItem? vecize;
  final KisaDua? dua;
  final String duaDersi;
  final OrnekKissa? ornek;
  final List<RisaleDersi> dersler;

  const AsistanCevabi({
    required this.soru,
    this.konular = const [],
    this.istenen = const [],
    this.sayfalar = const {},
    this.hassas = false,
    this.konuEki,
    this.dersEki,
    this.risale,
    this.vecize,
    this.dua,
    this.duaDersi = '',
    this.ornek,
    this.dersler = const [],
  });

  bool get konuVar => konular.isNotEmpty;
}

class AsistanBeyni {
  AsistanBeyni._();

  /// Gunluk dilden konuya: kelime basi (kok), '=kelime' tam kelime,
  /// bosluklu ifade metin icinde aranir. Normalize edilmis (ascii) yazilir.
  static const Map<HakikatKonusu, String> sozluk = {
    HakikatKonusu.ahlak:
        'ahlak edep edeb terbiye nezaket gorgu karakter =huy huylu ofke sinirli sinirlen kaba',
    HakikatKonusu.irkcilik:
        'irkci irkcilik milliyetci ayrimci kavmiyet unsuriyet',
    HakikatKonusu.zikir: 'zikir zikr tesbih tespih tesbihat virt evrad',
    HakikatKonusu.istigfar:
        'tevbe tovbe istigfar pisman affet affeder bagisla magfiret =af',
    HakikatKonusu.sehadet: 'sehadet sahadet kelimei sehit',
    HakikatKonusu.lisan:
        'dedikodu iftira konusma =soz =dil lisan kufretme argo',
    HakikatKonusu.cesaret: 'cesaret korku korkuyor korkak cekingen yigit',
    HakikatKonusu.niyet: 'niyet maksat amac',
    HakikatKonusu.umit:
        'umit umut umitsiz karamsar depresyon moral huzun huzunlu mutsuz bunalim yalniz intihar',
    HakikatKonusu.ictihad: 'mezhep mezheb fetva fikih ictihat ictihad caiz',
    HakikatKonusu.zat: 'ezeli ebedi zati',
    HakikatKonusu.siyaset: 'siyaset politika secim parti devlet yonetim',
    HakikatKonusu.nubuvvet: 'peygamberlik nubuvvet mucize vahiy nebi',
    HakikatKonusu.zekat: 'zekat sadaka faiz infak bagis fitre yardim',
    HakikatKonusu.oruc: 'oruc ramazan iftar sahur',
    HakikatKonusu.vesvese: 'vesvese takinti obsesif kuruntu seytan',
    HakikatKonusu.haset: 'kiskan haset hased gipta nazar',
    HakikatKonusu.hastalik:
        'hasta hastalik sifa ameliyat kanser agri tedavi doktor',
    HakikatKonusu.mubarekGunler:
        'kandil bayram cuma regaib regaip mirac berat mevlid mevlit kadir_gecesi',
    HakikatKonusu.peygamber:
        'peygamber muhammed resulullah efendimiz salavat siyer',
    HakikatKonusu.esma: 'esma esmaul esmaulhusna isimleri',
    HakikatKonusu.iktisat:
        'israf para borc tasarruf kanaat harcama ekonomi alisveris kredi maas',
    HakikatKonusu.celal: 'celal azamet heybet',
    HakikatKonusu.kuran: 'kuran mushaf hatim tilavet tecvid',
    HakikatKonusu.besmele: 'besmele bismillah',
    HakikatKonusu.kader: 'kader kaza tevekkul yazgi takdir teslimiyet',
    HakikatKonusu.risaleNur: 'nursi bediuzzaman',
    HakikatKonusu.hizmet: 'hizmet gonullu davet teblig',
    HakikatKonusu.ilimKudret: 'bilim evrim evren yaratilis tesaduf',
    HakikatKonusu.ilim: 'ilim ogren egitim okul sinav universite kitap ders',
    HakikatKonusu.tevhid: 'tevhid sirk =tek putperest',
    HakikatKonusu.sidk: 'dogruluk durust yalan sadakat guven',
    HakikatKonusu.sunnet: 'sunnet',
    HakikatKonusu.adaletHikmet: 'hikmet denge',
    HakikatKonusu.anneBaba: 'anne annem baba babam ebeveyn yasli dede nine',
    HakikatKonusu.tefekkur: 'tefekkur dusun ibret doga tabiat',
    HakikatKonusu.ibadet: 'ibadet kulluk',
    HakikatKonusu.uhuvvet:
        'kardes arkadas dost kavga kus kirgin baris kin nefret',
    HakikatKonusu.cennetCehennem: 'cennet cehennem azap',
    HakikatKonusu.rahmet: 'rahmet merhamet sefkat hayvan',
    HakikatKonusu.ihlas: 'ihlas riya gosteris samimi begeni',
    HakikatKonusu.takva: 'takva gunah haram',
    HakikatKonusu.musibet:
        'musibet sabir sabr bela deprem afet kayip zorluk sikinti imtihan dert felaket =aci',
    HakikatKonusu.dua: 'dua',
    HakikatKonusu.namaz: 'namaz secde ruku ezan cemaat',
    HakikatKonusu.ene: 'kibir gurur =ego benlik enaniyet narsis',
    HakikatKonusu.aile:
        'aile =es =esim evlilik evlen cocuk karim kocam bosan nikah tesettur kizim oglum',
    HakikatKonusu.sukur: 'sukur hamd nimet tesekkur',
    HakikatKonusu.dunya:
        'dunya =mal sohret kariyer makam tuketim telefon ekran sosyal_medya',
    HakikatKonusu.olum: 'olum olmek olen vefat kabir cenaze ecel =yas',
    HakikatKonusu.ahiret: 'ahiret kiyamet hasir dirilis hesap_gunu',
    HakikatKonusu.genclik:
        'genc genclik ergen nesil bagimli alkol sigara kumar',
    HakikatKonusu.adalet: 'adalet zulum haksizlik =hak hakki',
    HakikatKonusu.marifet: 'marifet tanimak muhabbetullah',
    HakikatKonusu.iman:
        'iman inanc inanmak ateist ateizm deist deizm suphe imansiz',
  };

  /// Yalniz tur belirten kelimeler konu puaninda zayif sayilir.
  static const _turKokleri = {
    IcerikTuru.ayet: ['ayet', 'meal'],
    IcerikTuru.hadis: ['hadis'],
    IcerikTuru.dua: ['dua'],
    IcerikTuru.kissa: ['kissa', 'hikaye', 'ornek', 'sahabe'],
    IcerikTuru.vecize: ['vecize', 'soz'],
    IcerikTuru.risale: ['risale'],
  };

  static const _sayfaKokleri = {
    AsistanSayfasi.kible: ['kible'],
    AsistanSayfasi.tesbih: ['tesbihat', 'zikirmatik', 'sayac'],
    AsistanSayfasi.namazOgren: [
      'abdest',
      'gusul',
      'teyemmum',
      'kilinir',
      'nasil kil'
    ],
    AsistanSayfasi.kandil: ['kandil', 'bayram'],
    AsistanSayfasi.hicri: ['hicri'],
    AsistanSayfasi.kuran: ['kuran oku', 'mushaf', 'hatim'],
    AsistanSayfasi.dualar: ['dualar'],
    AsistanSayfasi.kissalar: ['kissalar'],
    AsistanSayfasi.risale: ['risale dersleri', 'risale'],
  };

  static List<String> _kelimeler(String n) =>
      n.split(' ').where((w) => w.isNotEmpty).toList();

  /// Kokun soruda ilk gectigi kelime sirasi (yoksa -1).
  static int _yer(String n, List<String> kelimeler, String kok) {
    if (kok.contains('_') || kok.contains(' ')) {
      final i = ' $n '.indexOf(' ${kok.replaceAll('_', ' ')}');
      return i < 0 ? -1 : _kelimeler(n.substring(0, i)).length;
    }
    if (kok.startsWith('=')) return kelimeler.indexOf(kok.substring(1));
    return kelimeler.indexWhere((w) => w.startsWith(kok));
  }

  static bool _eslesir(String n, List<String> kelimeler, String kok) {
    if (kok.contains(' ')) return ' $n '.contains(' $kok');
    if (kok.startsWith('=')) return kelimeler.contains(kok.substring(1));
    return kelimeler.any((w) => w.startsWith(kok));
  }

  /// Konu aramasi icin: sorgunun her kelimesi (en az 3 harf) konunun bir
  /// sozluk kokuyle eslesir mi ("sab" -> sabir -> Musibet).
  static bool sozlukEslesir(HakikatKonusu konu, String sorgu) {
    final k = _kelimeler(AssistantEngine.normalize(sorgu))
        .where((w) => w.length >= 3)
        .toList();
    if (k.isEmpty) return false;
    final kokler = (sozluk[konu] ?? '').split(' ').where((x) => x.isNotEmpty);
    return k.every((w) => kokler.any((kok) {
          final s = kok.replaceAll('=', '').replaceAll('_', ' ');
          return s.startsWith(w) || (!kok.startsWith('=') && w.startsWith(s));
        }));
  }

  /// Sorudaki konular, guclu olandan zayifa (en fazla 2).
  static List<HakikatKonusu> konulariBul(String soru,
      {String Function(HakikatKonusu)? ad}) {
    final n = AssistantEngine.normalize(soru);
    final k = _kelimeler(n);
    if (k.isEmpty) return const [];
    final kucuk = soru.toLowerCase();
    final turKelimesi = {
      for (final l in _turKokleri.values) ...l,
    };
    final puan = <HakikatKonusu, double>{};
    final ilk = <HakikatKonusu, int>{};
    for (final konu in HakikatKonusu.values) {
      var p = 0.0;
      for (final kok in (sozluk[konu] ?? '').split(' ')) {
        if (kok.isEmpty) continue;
        final y = _yer(n, k, kok);
        if (y < 0) continue;
        ilk[konu] = ilk[konu] == null || y < ilk[konu]! ? y : ilk[konu]!;
        // "dua", "kuran" gibi tur kelimeleri baska konu yoksa belirleyici
        p += turKelimesi.contains(kok) ? 1 : 3;
      }
      if (konu.regex.hasMatch(kucuk)) p += 2;
      if (ad != null) {
        for (final w in _kelimeler(AssistantEngine.normalize(ad(konu)))) {
          if (w.length >= 4 && k.any((x) => x.startsWith(w.substring(0, 4)))) {
            p += 1;
            break;
          }
        }
      }
      if (p > 0) puan[konu] = p;
    }
    if (puan.isEmpty) return const [];
    final sirali = puan.entries.toList()
      // Esit puanda soruda once gecen konu
      ..sort((a, b) {
        final c = b.value.compareTo(a.value);
        return c != 0 ? c : (ilk[a.key] ?? 99).compareTo(ilk[b.key] ?? 99);
      });
    final en = sirali.first.value;
    return [
      for (final e in sirali.take(2))
        if (e.value >= en * 0.6 && e.value >= 2) e.key
    ];
  }

  static List<IcerikTuru> istenenTurler(String soru) {
    final n = AssistantEngine.normalize(soru);
    final k = _kelimeler(n);
    final yer = <IcerikTuru, int>{};
    for (final e in _turKokleri.entries) {
      for (var i = 0; i < k.length; i++) {
        if (e.value.any(k[i].startsWith)) {
          yer[e.key] = i;
          break;
        }
      }
    }
    return (yer.entries.toList()..sort((a, b) => a.value.compareTo(b.value)))
        .map((e) => e.key)
        .toList();
  }

  static Set<AsistanSayfasi> sayfalar(String soru) {
    final n = AssistantEngine.normalize(soru);
    final k = _kelimeler(n);
    return {
      for (final e in _sayfaKokleri.entries)
        if (e.value.any((kok) => _eslesir(n, k, kok))) e.key
    };
  }

  /// Kendine zarar verme gibi acil yardim gerektiren ifadeler.
  static bool hassas(String soru) {
    final n = AssistantEngine.normalize(soru);
    return const [
      'intihar',
      'kendimi oldur',
      'olmek istiyorum',
      'yasamak istemiyorum',
      'kendime zarar'
    ].any(n.contains);
  }

  /// Ayni soru ayni cevabi, farkli soru farkli secimi verir.
  static int _tohum(String s) {
    var h = 7;
    for (final c in AssistantEngine.normalize(s).codeUnits) {
      h = (h * 31 + c) & 0x3fffffff;
    }
    return h;
  }

  static T? _sec<T>(List<T> l, int tohum) =>
      l.isEmpty ? null : l[tohum % l.length];

  /// Konunun dersleri: asil konusu olanlar once.
  static List<RisaleDersi> konuDersleri(
          HakikatKonusu konu, List<RisaleDersi> dersler) =>
      [
        ...dersler.where((d) => d.hakikatKonulari.first == konu),
        ...dersler.where((d) =>
            d.hakikatKonulari.first != konu &&
            d.hakikatKonulari.contains(konu)),
      ];

  static AsistanCevabi cevapla(
    String soru, {
    required List<RisaleDersi> dersler,
    required List<ContentItem> vecizeler,
    String Function(HakikatKonusu)? ad,
  }) {
    final konular = konulariBul(soru, ad: ad);
    final istenen = istenenTurler(soru);
    final temel = AsistanCevabi(
      soru: soru,
      konular: konular,
      istenen: istenen,
      sayfalar: sayfalar(soru),
      hassas: hassas(soru),
    );
    if (konular.isEmpty) return temel;
    final konu = konular.first;
    final t = _tohum(soru);
    final adaylar = konuDersleri(konu, dersler);
    // Tohumdan baslayarak dondurulmus sira: secimler ayni bolgeden gelir
    final sira = adaylar.isEmpty
        ? <RisaleDersi>[]
        : [
            for (var i = 0; i < adaylar.length; i++)
              adaylar[(t + i) % adaylar.length]
          ];
    final ekli = sira.where((d) => dersEkleri[d.id] != null).toList();
    final ornekli = sira.where((d) => dersEkleri[d.id]?.ornek != null).toList();
    final dualI = sira
        .where((d) => d.dua.anlam.isNotEmpty && d.dua.kaynak.isNotEmpty)
        .toList();
    final metinler = konuMetinleri(konu, sinir: 60);
    final pasajlar = metinler.where((m) => !m.vecize).toList();
    final konuVecizeleri = vecizeler
        .where((v) =>
            ((v.extra?['konular'] as List?) ?? const []).contains(konu.name))
        .toList();
    return AsistanCevabi(
      soru: soru,
      konular: konular,
      istenen: istenen,
      sayfalar: temel.sayfalar,
      hassas: temel.hassas,
      konuEki: konuEkleri[konu.name],
      dersEki: ekli.isEmpty ? null : dersEkleri[ekli.first.id],
      risale: _sec(pasajlar.isEmpty ? metinler : pasajlar, t),
      vecize: _sec(konuVecizeleri, t),
      dua: dualI.isEmpty ? null : dualI.first.dua,
      duaDersi: dualI.isEmpty ? '' : dualI.first.baslik,
      ornek: ornekli.isEmpty ? null : dersEkleri[ornekli.first.id]!.ornek,
      dersler: sira.take(3).toList(),
    );
  }
}
