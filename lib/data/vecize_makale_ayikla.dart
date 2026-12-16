// tooling/icerik/vecize_makale.js ve vecize_site_aktar.js'in birebir Dart karsiligi:
// sitedeki (risaletennur) vecize kaydindan uygulama kaydi ve makale kartlari.
// Iki taraf ayni ciktiyi vermeli: test/vecize_makale_ayikla_test.dart (Node ciktisiyla
// karsilastirir). Birini degistirirsen digerini de degistir.

// ---------------------------------------------------------------- vecize kaydi

String vecizeTemiz(String? s) => (s ?? '')
    .replaceAll(RegExp(r'\s+'), ' ')
    .trim()
    .replaceAll(RegExp('^["“”\']+|["“”\']+\$'), '')
    .trim();

const _eserler = [
  (r'sözler|sozler', 'Sözler'),
  (r'mektubat', 'Mektûbât'),
  (r'lem.?alar|lema\b', "Lem'alar"),
  (r'[şs]ualar|[şs]ua\b', 'Şuâlar'),
  (r'mesnev[iî]', 'Mesnevî-i Nûriye'),
  (r'[iİ][şs]ar[aâ]t', "İşârâtü'l-İ'câz"),
  (r'm[üu]nazarat', 'Münâzarât'),
  (r'muh[aâ]kem[aâ]t', 'Muhâkemât'),
  (r'asa-?yı m[uû]sa', 'Asâ-yı Mûsâ'),
  (r'l[aâ]hika', 'Lâhikalar'),
  (r'[şs]ualar', 'Şuâlar'),
  (r'sikke', 'Sikke-i Tasdîk-i Gaybî'),
];

/// Kaynak metninden eser ve bolum (yazar ve kulliyat adi eser sayilmaz).
({String eser, String bolum}) vecizeEserBolum(String? kaynak) {
  final k = (kaynak ?? '')
      .replaceAll(RegExp('[()]'), ' ')
      .replaceAll(
          RegExp(r'Bedi[üu]zzama[nm] Said Nurs[iî]', caseSensitive: false), '')
      .replaceAll(
          RegExp(r'Risale-?\s?i Nur( K[üu]ll[iü]yat[ıi])?',
              caseSensitive: false),
          '')
      .split(RegExp('[,\\-–]'))
      .map((x) => x.trim())
      .where((x) => x.isNotEmpty)
      .toList();
  for (var i = 0; i < k.length; i++) {
    for (final (r, ad) in _eserler) {
      if (RegExp(r, caseSensitive: false).hasMatch(k[i])) {
        return (eser: ad, bolum: k.sublist(i + 1).join(' · '));
      }
    }
  }
  return (eser: '', bolum: '');
}

const _kategoriler = [
  ('İMAN ESASLARI', 'İman Esasları'),
  ('ALLAH’I TANIMAK', 'Allah’ı Tanımak'),
  ('İBADET VE KULLUK', 'İbadet ve Kulluk'),
  ('AHLAK VE NEFİS', 'Ahlak ve Nefis'),
  ('HAYAT VE TOPLUM', 'Hayat ve Toplum'),
  ('İLİM VE HİZMET', 'İlim ve Hizmet'),
  ('İMAN', 'İman'),
  ('İNSAN', 'İnsan'),
  ('KÂİNAT', 'Kâinat'),
  ('TARİH', 'Tarih'),
  ('BİLİM & AKIL', 'Bilim ve Akıl'),
];

String vecizeKategorisi(List categories) {
  for (final (k, ad) in _kategoriler) {
    if (categories.contains(k)) return ad;
  }
  return 'Vecize';
}

// ------------------------------------------------------------- makale kartlari

const _ent = {
  '&nbsp;': ' ',
  '&amp;': '&',
  '&quot;': '"',
  '&#39;': "'",
  '&lt;': '<',
  '&gt;': '>',
  '&rsquo;': '’',
  '&lsquo;': '‘',
  '&ldquo;': '“',
  '&rdquo;': '”',
  '&hellip;': '…',
  '&ndash;': '–',
  '&mdash;': '—',
};

RegExp _r(String p, {bool i = false, bool u = false}) =>
    RegExp(p, caseSensitive: !i, unicode: u);

String _varlik(String e) {
  final s = _ent[e];
  if (s != null) return s;
  if (!e.startsWith('&#')) return ' ';
  final g = e.substring(2, e.length - 1);
  final n = g.startsWith('x')
      ? int.tryParse(g.substring(1), radix: 16)
      : int.tryParse(g);
  if (n == null || n > 0x10FFFF) return ' ';
  return String.fromCharCode(n);
}

String _metin(String? h) => (h ?? '')
    .replaceAll(_r(r'<br\s*\/?>', i: true), ' ')
    .replaceAll(_r(r'<[^>]+>'), '')
    .replaceAllMapped(_r(r'&[a-z#0-9]+;', i: true), (m) => _varlik(m[0]!))
    .replaceAll(_r(r'\s+'), ' ')
    .trim();

final _emoji = [
  (r'💎|💠', 'mucevher'),
  (r'🕊', 'baris'),
  (r'✨|🌟|⭐|💫', 'yildiz'),
  (r'📖|📕|📚|📜|📘', 'kitap'),
  (r'🌿|🌱|🍃|🌸|🌺|🌹', 'yaprak'),
  (r'💡', 'isik'),
  (r'❤|💖|💗|💞|🤍|💕', 'kalp'),
  (r'🔥', 'ates'),
  (r'🌙|🌛|🌜', 'ay'),
  (r'⚖', 'terazi'),
  (r'🧭', 'pusula'),
  (r'🌍|🌎|🌏', 'dunya'),
  (r'🛡', 'kalkan'),
  (r'⏳|⌛|🕰|⏰', 'zaman'),
  (r'🎯', 'hedef'),
  (r'🤲|🙏', 'dua'),
  (r'🕌', 'cami'),
  (r'🌊|💧', 'su'),
  (r'🧠', 'akil'),
  (r'👁|🔍|🔎', 'goz'),
  (r'⚡', 'simsek'),
  (r'🌪|🌫', 'firtina'),
  (r'♾', 'sonsuz'),
  (r'☀|🌞|🌅|🌄', 'gunes'),
  (r'🏛|🏰', 'saray'),
  (r'🌌|🪐|🌠', 'kainat'),
  (r'👤|🧍|👥', 'insan'),
  (r'🚀|🏹', 'hedef'),
  (r'🗝|🔑', 'anahtar'),
  (r'🏔|⛰', 'dag'),
  (r'🌳|🌲', 'yaprak'),
  (r'❓|❔|🤔', 'soru'),
  (r'🏆|🥇|🎖', 'odul'),
  (r'🧩|⚙', 'akil'),
].map((e) => (_r(e.$1, u: true), e.$2)).toList();

const _lucide = {
  'book-open': 'kitap',
  'book': 'kitap',
  'book-text': 'kitap',
  'lightbulb': 'isik',
  'sparkles': 'yildiz',
  'star': 'yildiz',
  'infinity': 'sonsuz',
  'heart': 'kalp',
  'hand-heart': 'kalp',
  'compass': 'pusula',
  'user': 'insan',
  'users': 'insan',
  'target': 'hedef',
  'globe': 'dunya',
  'eye': 'goz',
  'eye-off': 'goz',
  'search': 'goz',
  'brain': 'akil',
  'gem': 'mucevher',
  'flower': 'yaprak',
  'leaf': 'yaprak',
  'sprout': 'yaprak',
  'zap': 'simsek',
  'shield': 'kalkan',
  'award': 'odul',
  'sun': 'gunes',
  'moon': 'ay',
  'scale': 'terazi',
  'clock': 'zaman',
  'hourglass': 'zaman',
  'flame': 'ates',
  'mountain': 'dag',
  'help-circle': 'soru',
  'frown': 'firtina',
  'anchor': 'pusula',
  'key': 'anahtar',
  'crown': 'saray',
  'feather': 'baris',
};

const _kategoriIkon = {
  'İman': 'isik',
  'İnsan': 'insan',
  'Kâinat': 'kainat',
  'Tarih': 'zaman',
  'Bilim ve Akıl': 'akil',
  'İman Esasları': 'isik',
  'Allah’ı Tanımak': 'gunes',
  'İbadet ve Kulluk': 'cami',
  'Ahlak ve Nefis': 'kalp',
  'Hayat ve Toplum': 'insan',
  'İlim ve Hizmet': 'kitap',
};

String _ikonBul(String ham) {
  for (final (r, k) in _emoji) {
    if (r.hasMatch(ham)) return k;
  }
  final l = _r(r'lucide-([a-z-]+)').firstMatch(ham)?[1];
  return l != null && _lucide.containsKey(l) ? _lucide[l]! : '';
}

final _piktograf = _r(r'[\p{Extended_Pictographic}\u{FE0F}\u{200D}]', u: true);
String _emojisiz(String s) =>
    s.replaceAll(_piktograf, '').replaceAll(_r(r'\s+'), ' ').trim();

final _ayetRef = _r(
    r'\(([^()]{2,40}?,?\s*\d+\s*[/:\-–]\s*\d+(?:\s*[-–]\s*\d+)?|[^()]{2,25}?\s+(?:Sûresi|Suresi)[^()]{0,20})\)\s*$',
    u: true);

String? _ilk(String p, RegExp r) => r.firstMatch(p)?[1];

/// "Etiket: metin" kutusunda etiketten sonrasi (JS slice/indexOf ile ayni).
String _etiketSonrasi(String t, String etk) {
  if (etk.isEmpty) return t;
  final bas = t.indexOf(etk) + etk.length;
  return (bas >= t.length ? '' : t.substring(bas))
      .replaceFirst(_r(r'^[:\s]+'), '');
}

Map<String, dynamic> _kutu(String tur, String etk, String t) => {
      'tur': tur,
      'baslik': _emojisiz(etk).replaceFirst(_r(r':$'), ''),
      'metin': _etiketSonrasi(t, etk),
    };

List<Map<String, dynamic>> _reels(String html) {
  final parcalar =
      html.split(_r(r'<!--\s*REELS KART[^>]*-->', i: true)).skip(1);
  return [
    for (final p in parcalar)
      () {
        final etiketHam =
            _metin(_ilk(p, _r(r'<span[^>]*>([\s\S]*?)<\/span>', i: true)));
        final baslik =
            _metin(_ilk(p, _r(r'<h2[^>]*>([\s\S]*?)<\/h2>', i: true)));
        final kutular = <Map<String, dynamic>>[];
        Map<String, dynamic>? ayet;
        var slogan = '';
        for (final m in _r(r'<p[^>]*>([\s\S]*?)<\/p>', i: true).allMatches(p)) {
          final ham = m[1]!;
          final t = _metin(ham);
          if (t.isEmpty) continue;
          if (_r(r'📖|📕', u: true).hasMatch(t)) {
            final s = _emojisiz(t);
            final r = _ayetRef.firstMatch(s);
            ayet = {
              'metin': r != null ? s.substring(0, r.start).trim() : s,
              'kaynak': r != null ? r[1]!.trim() : '',
            };
            continue;
          }
          final etk = _metin(
              _ilk(ham, _r(r'<strong[^>]*>([\s\S]*?)<\/strong>', i: true)));
          kutular.add(_kutu(kutular.isEmpty ? 'olumlu' : 'olumsuz', etk, t));
        }
        final sonlar =
            _r(r'<div[^>]*>([^<]*⚡[\s\S]*?)<\/div>', i: true, u: true)
                .allMatches(p)
                .toList();
        if (sonlar.isNotEmpty) slogan = _emojisiz(_metin(sonlar.last[1]));
        return <String, dynamic>{
          'etiket': _emojisiz(etiketHam),
          'ikon': _ikonBul(etiketHam),
          'baslik': baslik,
          'kutular': kutular,
          'ayet': ayet,
          'slogan': slogan,
        };
      }(),
  ]
      .where((k) =>
          (k['baslik'] as String).isNotEmpty ||
          (k['kutular'] as List).isNotEmpty)
      .toList();
}

List<Map<String, dynamic>> _genel(String html, String varsayilanBaslik) {
  var h = html
      .replaceAll(
          _r(r'<(script|style|head|button|footer|title)[\s\S]*?<\/\1>',
              i: true),
          ' ')
      .replaceAll(_r(r'<!--[\s\S]*?-->'), ' ');
  // Basliktaki ikonu metne isaret olarak tasi, sonra svg'leri at
  h = h.replaceAllMapped(_r(r'<h([1-4])[^>]*>([\s\S]*?)<\/h\1>', i: true), (m) {
    final ic = m[2]!;
    final l = _ilk(ic, _r(r'lucide-([a-z-]+)')) ?? '';
    return '\n§H§$l§${_metin(ic.replaceAll(_r(r'<svg[\s\S]*?<\/svg>', i: true), ''))}\n';
  });
  h = h
      .replaceAll(_r(r'<svg[\s\S]*?<\/svg>', i: true), ' ')
      .replaceAllMapped(
          _r(r'<blockquote[^>]*>([\s\S]*?)<\/blockquote>', i: true),
          (m) => '\n§Q§${_metin(m[1])}\n')
      .replaceAllMapped(_r(r'<li[^>]*>([\s\S]*?)<\/li>', i: true),
          (m) => '\n§L§${_metin(m[1])}\n')
      .replaceAll(
          _r(r'<\/(p|div|h[1-6]|ul|ol|section|article)>|<hr[^>]*>', i: true),
          '\n');
  final satirlar = h
      .split('\n')
      .map((s) => s.startsWith('§') ? s : _metin(s))
      .where((s) => s.trim().isNotEmpty);

  final kartlar = <Map<String, dynamic>>[];
  final paragraflar = <List<String>>[];
  Map<String, dynamic>? k;
  void yeni(String baslik, String ikonHam) {
    k = {
      'etiket': '',
      'ikon': _ikonBul(ikonHam),
      'baslik': baslik,
      'kutular': <Map<String, dynamic>>[],
      'ayet': null,
      'slogan': '',
    };
    kartlar.add(k!);
    paragraflar.add([]);
  }

  final baslikRe = _r(r'^§H§([^§]*)§(.*)$');
  for (final s in satirlar) {
    if (s.startsWith('§H§')) {
      final m = baslikRe.firstMatch(s);
      if (m == null) continue;
      final l = m[1]!;
      final t = m[2]!;
      final temiz = _emojisiz(t);
      if (temiz.isEmpty ||
          (_r('indir|download|paylaş', i: true).hasMatch(temiz) &&
              temiz.length < 25)) {
        continue;
      }
      yeni(temiz, (l.isNotEmpty ? 'lucide-$l' : '') + t);
      continue;
    }
    if (k == null) yeni(varsayilanBaslik, '');
    final p = paragraflar.last;
    if (s.startsWith('§Q§')) {
      final q = _emojisiz(s.substring(3));
      if (q.isEmpty) continue;
      final r = _ayetRef.firstMatch(q);
      if (r != null && k!['ayet'] == null) {
        k!['ayet'] = {
          'metin': q.substring(0, r.start).trim(),
          'kaynak': r[1]!.trim(),
        };
      } else {
        p.add(q);
      }
    } else if (s.startsWith('§L§')) {
      final t = _emojisiz(s.substring(3));
      if (t.isNotEmpty) p.add('• $t');
    } else {
      final t = _emojisiz(s);
      if (t.length > 1 &&
          !_r(r'^(indir|paylaş|kopyala|görseli indir)', i: true).hasMatch(t)) {
        p.add(t);
      }
    }
  }
  // Paragraflari kutulara: maddeler bir arada, paragraflar en fazla ikiser
  for (var c = 0; c < kartlar.length; c++) {
    final kutu = <({String metin, bool madde, int n})>[];
    for (final p in paragraflar[c]) {
      final madde = p.startsWith('• ');
      final son = kutu.isEmpty ? null : kutu.last;
      if (son != null && (madde ? son.madde : (!son.madde && son.n < 2))) {
        kutu.last = (
          metin: son.metin + (madde ? '\n$p' : ' $p'),
          madde: son.madde,
          n: son.n + 1,
        );
      } else {
        kutu.add((metin: p, madde: madde, n: 1));
      }
    }
    kartlar[c]['kutular'] = <Map<String, dynamic>>[
      for (final x in kutu) {'tur': 'notr', 'baslik': '', 'metin': x.metin}
    ];
  }
  // Kaynak makale yarida kesilmisse son yarim cumle atilir (metin uydurulmaz)
  if (kartlar.isNotEmpty) {
    final kutular = kartlar.last['kutular'] as List<Map<String, dynamic>>;
    if (kutular.isNotEmpty) {
      final m = kutular.last['metin'] as String;
      if (!_r(r'[.!?…”"’)\]:]$', u: true).hasMatch(m)) {
        final i = ['. ', '! ', '? ', '… ']
            .map(m.lastIndexOf)
            .reduce((a, b) => a > b ? a : b);
        if (i > 0) {
          kutular.last['metin'] = m.substring(0, i + 1);
        } else {
          kutular.removeLast();
        }
      }
    }
  }
  return kartlar
      .where((c) => (c['kutular'] as List).isNotEmpty || c['ayet'] != null)
      .toList();
}

final _kartSinifi = _r(r'<div class="card">', i: true);

List<Map<String, dynamic>> _kartSinifiAyikla(String html) {
  return [
    for (final p in html.split(_kartSinifi).skip(1))
      () {
        String al(RegExp r) => _ilk(p, r) ?? '';
        final etiketHam =
            _metin(al(_r(r'class="number"[^>]*>([\s\S]*?)<\/span>', i: true)));
        final kutular = <Map<String, dynamic>>[];
        for (final m
            in _r(r'class="section (blue|red)"[^>]*>([\s\S]*?)<\/div>', i: true)
                .allMatches(p)) {
          final t = _metin(m[2]);
          final etk = _metin(
              _ilk(m[2]!, _r(r'<strong[^>]*>([\s\S]*?)<\/strong>', i: true)));
          kutular.add(_kutu(
              m[1]!.toLowerCase() == 'red' ? 'olumsuz' : 'olumlu', etk, t));
        }
        final alinti =
            al(_r(r'class="section source"[^>]*>([\s\S]*?)<\/div>', i: true));
        final ayetMetni = _metin(_ilk(
            alinti, _r(r'class="verse"[^>]*>([\s\S]*?)<\/span>', i: true)));
        return <String, dynamic>{
          'etiket': _emojisiz(etiketHam)
              .replaceFirst(_r(r'^\d+\s*\/\s*\d+\s*[•·-]?\s*'), ''),
          'ikon': _ikonBul(etiketHam),
          'baslik': _metin(al(_r(r'<h2[^>]*>([\s\S]*?)<\/h2>', i: true))),
          'kutular': kutular,
          'ayet': alinti.isEmpty
              ? null
              : {
                  'metin': ayetMetni.isNotEmpty
                      ? ayetMetni
                      : _emojisiz(_metin(alinti)),
                  'kaynak': _metin(_ilk(alinti,
                          _r(r'<strong[^>]*>([\s\S]*?)<\/strong>', i: true)))
                      .replaceAll(_r(r'^\(|\)$'), ''),
                },
          'slogan': _emojisiz(_metin(
              al(_r(r'class="footer"[^>]*>([\s\S]*?)<\/div>', i: true)))),
        };
      }(),
  ]
      .where((k) =>
          (k['baslik'] as String).isNotEmpty &&
          (k['kutular'] as List).isNotEmpty)
      .toList();
}

/// Yeni kart sablonu (2026-12-16): yalniz bu sablonla yazilan makaleler bu yolla
/// okunur; oncekiler yukaridaki ayiklayicilarla aynen kalir.
final _yeniSablon = _r(r'class="temsil"', i: true);
final _hadisKaynagi = _r(
    r'Buh[âa]r[îi]|M[üu]slim|Tirmiz[îi]|D[âa]v[ûu]d|Nes[âa][îi]|M[âa]ce|Ahmed|M[üu]sned|Muvatta|hadis',
    i: true);

/// Paragraf, madde ve cift br sinirlari satir olarak korunur; metin aynen kalir.
List<String> _satirli(String h) => h
    .replaceAll(_r(r'\s+'), ' ')
    .replaceAll(_r(r'<li[^>]*>', i: true), '\n• ')
    .replaceAll(
        _r(r'<br\s*\/?>\s*<br\s*\/?>|<\/(?:p|li|ul|ol|h3)>|<hr[^>]*>', i: true),
        '\n')
    .split('\n')
    .map(_metin)
    .where((x) => x.isNotEmpty && x != '•')
    .toList();

/// Kutu basligi: .section-title / h3 ya da kutunun en basindaki strong.
Map<String, dynamic> _kutuAyikla(String tur, String ham) {
  final b = _r(
          r'<(p|h3)(?: class="section-title")?[^>]*>([\s\S]*?)<\/\1>',
          i: true)
      .firstMatch(ham);
  var baslik = '';
  var govde = ham;
  if (b != null &&
      (_r(r'^<h3', i: true).hasMatch(b[0]!) ||
          b[0]!.contains('section-title'))) {
    baslik = _metin(b[2]);
    govde = ham.replaceRange(b.start, b.end, '');
  } else {
    final g = _r(r'^([\s\S]*?)<strong[^>]*>([\s\S]*?)<\/strong>', i: true)
        .firstMatch(ham);
    if (g != null &&
        !_r(r'<li', i: true).hasMatch(g[1]!) &&
        _emojisiz(_metin(g[1])).isEmpty) {
      baslik = _metin(g[2]);
      govde = ham.substring(g.end);
    }
  }
  return {
    'tur': tur,
    'baslik': _emojisiz(baslik).replaceFirst(_r(r':$'), ''),
    'metin': _satirli(govde).join('\n').replaceFirst(_r(r'^[:\s]+'), ''),
  };
}

/// Kaynak kutulari: her alinti kendi kaynagiyla {tur: ayet|hadis|soz, metin, kaynak}.
List<Map<String, dynamic>> _kaynakAyikla(String p) {
  final c = <Map<String, dynamic>>[];
  final kutuRe = _r(
      r'<(div|section) class="(section source|section gold|hadith)"[^>]*>([\s\S]*?)<\/\1>',
      i: true);
  for (final m in kutuRe.allMatches(p)) {
    var hazir = ''; // "Kaynak: ..." satiri
    var satirlar = _satirli(m[3]!
            .replaceAll(_r(r'<h3[^>]*>[\s\S]*?<\/h3>', i: true), ''))
        .map(_emojisiz)
        .where((x) => x.isNotEmpty)
        .toList();
    if (satirlar.any((x) => x.contains('Kaynak:'))) {
      final t = satirlar.join(' ');
      final i = t.indexOf('Kaynak:');
      hazir = t.substring(i + 7).trim().replaceFirst(_r(r'\.$'), '');
      satirlar = [t.substring(0, i).trim()];
    }
    for (final x in satirlar) {
      final t = x.replaceFirst(
          _r(r'^(?:[ÂA]yet|Hadis)[^:“"]{0,20}(?::\s*|(?=[“"]))'), '');
      final r = _r(r'\(([^()]+)\)\s*\.?$').firstMatch(t);
      final alinti = (r != null ? t.substring(0, r.start) : t)
          .trim()
          .replaceFirstMapped(
              _r(r'^[“"]([^“”"]*)[”"]\.?$'), (a) => a[1]!);
      final kaynak = r != null ? r[1]!.trim() : hazir;
      if (alinti.isEmpty) {
        if (kaynak.isNotEmpty &&
            c.isNotEmpty &&
            (c.last['kaynak'] as String).isEmpty) {
          c.last['kaynak'] = kaynak;
        }
        continue;
      }
      // "Âyet ve Hadis" gibi ara baslik
      if (kaynak.isEmpty && !_r(r'[“"]').hasMatch(t)) continue;
      final String tur;
      if (_r(r'hadis değil', i: true).hasMatch(kaynak)) {
        tur = 'soz';
      } else if (_hadisKaynagi.hasMatch(kaynak)) {
        tur = 'hadis';
      } else if (_r(r'\d+\s*\/\s*\d+').hasMatch(kaynak)) {
        tur = 'ayet';
      } else {
        tur = 'soz';
      }
      c.add({'tur': tur, 'metin': alinti, 'kaynak': kaynak});
    }
  }
  return c;
}

List<Map<String, dynamic>> _yeniSablonAyikla(String html) {
  return [
    for (final p in html.split(_kartSinifi).skip(1))
      () {
        String al(RegExp r) => _ilk(p, r) ?? '';
        final etiketHam = _metin(al(
            _r(r'class="number"[^>]*>([\s\S]*?)<\/(?:span|div)>', i: true)));
        final kutular = [
          for (final m in _r(
                  r'<(div|section) class="section (blue|red)"[^>]*>([\s\S]*?)<\/\1>',
                  i: true)
              .allMatches(p))
            _kutuAyikla(
                m[2]!.toLowerCase() == 'red' ? 'olumsuz' : 'olumlu', m[3]!)
        ];
        final kaynaklar = _kaynakAyikla(p);
        final i = kaynaklar.indexWhere((x) => x['tur'] == 'ayet');
        final ek = [
          for (var j = 0; j < kaynaklar.length; j++)
            if (j != i) kaynaklar[j]
        ];
        final ozet = _metin(al(_r(
            r'class="(?:ozet|subtitle)"[^>]*>([\s\S]*?)<\/(?:p|div)>',
            i: true)));
        final temsil =
            _metin(al(_r(r'class="temsil"[^>]*>([\s\S]*?)<\/p>', i: true)));
        final soru =
            _metin(al(_r(r'class="soru"[^>]*>([\s\S]*?)<\/p>', i: true)))
                .replaceFirst(_r(r'^Kendine sor:\s*', i: true), '');
        return <String, dynamic>{
          'etiket': _emojisiz(etiketHam).replaceFirst(
              _r(r'^◈?\s*\d+(?:\s*\/\s*\d+)?\s*[•·-]?\s*'), ''),
          'ikon': _ikonBul(etiketHam),
          'baslik': _metin(al(_r(r'<h2[^>]*>([\s\S]*?)<\/h2>', i: true))),
          if (ozet.isNotEmpty) 'ozet': ozet,
          if (temsil.isNotEmpty) 'temsil': temsil,
          'kutular': kutular,
          'ayet': i < 0
              ? null
              : {
                  'metin': kaynaklar[i]['metin'],
                  'kaynak': kaynaklar[i]['kaynak'],
                },
          if (ek.isNotEmpty) 'ek': ek,
          if (soru.isNotEmpty) 'soru': soru,
          'slogan': _emojisiz(_metin(al(_r(
              r'class="footer"[^>]*>([\s\S]*?)<\/(?:div|footer)>',
              i: true)))),
        };
      }(),
  ]
      .where((k) =>
          (k['baslik'] as String).isNotEmpty &&
          (k['kutular'] as List).isNotEmpty)
      .toList();
}

/// Bir vecizenin makale kartlari (en fazla 8) ve ikonu; vecize_makaleleri.json
/// kaydiyla ayni bicim ({ikon, kartlar}).
Map<String, dynamic> vecizeMakalesiAyikla(String? html,
    {String baslik = '', String kategori = ''}) {
  final h = html ?? '';
  final List<Map<String, dynamic>> tum;
  if (_yeniSablon.hasMatch(h)) {
    tum = _yeniSablonAyikla(h);
  } else if (_r('REELS KART', i: true).hasMatch(h)) {
    tum = _reels(h);
  } else if (_kartSinifi.hasMatch(h) && _r('class="number"').hasMatch(h)) {
    tum = _kartSinifiAyikla(h);
  } else {
    tum = _genel(h, baslik.isNotEmpty ? baslik : 'Tefekkür');
  }
  final kartlar = tum.take(8).toList();
  final ikon = kartlar
          .map((k) => k['ikon'] as String)
          .firstWhere((i) => i.isNotEmpty, orElse: () => '')
          .nullIfEmpty ??
      _kategoriIkon[kategori] ??
      'yildiz';
  for (final k in kartlar) {
    if ((k['ikon'] as String).isEmpty) k['ikon'] = ikon;
  }
  return {'ikon': ikon, 'kartlar': kartlar};
}

extension on String {
  String? get nullIfEmpty => isEmpty ? null : this;
}
