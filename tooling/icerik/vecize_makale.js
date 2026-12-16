// Vecize makale kartlari: sitedeki (risaletennur) her vecizenin kendi makalesinden
// ortak sablona uygun kartlar cikarir. Metin uretilmez; yalniz makaledeki metin bolunur.
//  - "REELS KART" bicimi: rozet, baslik, iman/gaflet kutusu, ayet, ⚡ slogan birebir alinir.
//  - Diger makaleler: her baslik (h1-h4) bir kart; paragraf/madde kutu, alinti/ayet kutusu.
// Ikon: kartin emojisi veya lucide ikonundan; yoksa vecizenin kategorisinden.
// Dart karsiligi: lib/data/vecize_makale_ayikla.dart (birebir ayni kalmali).

const ENT = { '&nbsp;': ' ', '&amp;': '&', '&quot;': '"', '&#39;': "'", '&lt;': '<', '&gt;': '>', '&rsquo;': '’', '&lsquo;': '‘', '&ldquo;': '“', '&rdquo;': '”', '&hellip;': '…', '&ndash;': '–', '&mdash;': '—' };
const metin = (h) => (h || '')
  .replace(/<br\s*\/?>/gi, ' ').replace(/<[^>]+>/g, '')
  .replace(/&[a-z#0-9]+;/gi, (e) => ENT[e] ?? (e.startsWith('&#') ? String.fromCodePoint(parseInt(e.slice(2).replace(/^x/, '0x'))) : ' '))
  .replace(/\s+/g, ' ').trim();

// Emoji / lucide -> uygulamadaki ikon anahtari
const EMOJI = [
  [/💎|💠/u, 'mucevher'], [/🕊/u, 'baris'], [/✨|🌟|⭐|💫/u, 'yildiz'], [/📖|📕|📚|📜|📘/u, 'kitap'],
  [/🌿|🌱|🍃|🌸|🌺|🌹/u, 'yaprak'], [/💡/u, 'isik'], [/❤|💖|💗|💞|🤍|💕/u, 'kalp'], [/🔥/u, 'ates'],
  [/🌙|🌛|🌜/u, 'ay'], [/⚖/u, 'terazi'], [/🧭/u, 'pusula'], [/🌍|🌎|🌏/u, 'dunya'], [/🛡/u, 'kalkan'],
  [/⏳|⌛|🕰|⏰/u, 'zaman'], [/🎯/u, 'hedef'], [/🤲|🙏/u, 'dua'], [/🕌/u, 'cami'], [/🌊|💧/u, 'su'],
  [/🧠/u, 'akil'], [/👁|🔍|🔎/u, 'goz'], [/⚡/u, 'simsek'], [/🌪|🌫/u, 'firtina'], [/♾/u, 'sonsuz'],
  [/☀|🌞|🌅|🌄/u, 'gunes'], [/🏛|🏰/u, 'saray'], [/🌌|🪐|🌠/u, 'kainat'], [/👤|🧍|👥/u, 'insan'], [/🚀|🏹/u, 'hedef'], [/🗝|🔑/u, 'anahtar'], [/🏔|⛰/u, 'dag'], [/🌳|🌲/u, 'yaprak'], [/❓|❔|🤔/u, 'soru'], [/🏆|🥇|🎖/u, 'odul'], [/🧩|⚙/u, 'akil'],
];
const LUCIDE = {
  'book-open': 'kitap', book: 'kitap', 'book-text': 'kitap', lightbulb: 'isik', sparkles: 'yildiz',
  star: 'yildiz', infinity: 'sonsuz', heart: 'kalp', 'hand-heart': 'kalp', compass: 'pusula',
  user: 'insan', users: 'insan', target: 'hedef', globe: 'dunya', eye: 'goz', 'eye-off': 'goz',
  search: 'goz', brain: 'akil', gem: 'mucevher', flower: 'yaprak', leaf: 'yaprak', sprout: 'yaprak',
  zap: 'simsek', shield: 'kalkan', award: 'odul', sun: 'gunes', moon: 'ay', scale: 'terazi',
  clock: 'zaman', hourglass: 'zaman', flame: 'ates', mountain: 'dag', 'help-circle': 'soru',
  frown: 'firtina', anchor: 'pusula', key: 'anahtar', crown: 'saray', feather: 'baris',
};
const KATEGORI_IKON = {
  'İman': 'isik', 'İnsan': 'insan', 'Kâinat': 'kainat', 'Tarih': 'zaman', 'Bilim ve Akıl': 'akil',
  'İman Esasları': 'isik', 'Allah’ı Tanımak': 'gunes', 'İbadet ve Kulluk': 'cami',
  'Ahlak ve Nefis': 'kalp', 'Hayat ve Toplum': 'insan', 'İlim ve Hizmet': 'kitap',
};
const ikonBul = (ham) => {
  for (const [r, k] of EMOJI) if (r.test(ham)) return k;
  const l = (ham.match(/lucide-([a-z-]+)/) || [])[1];
  return l && LUCIDE[l] ? LUCIDE[l] : '';
};
const emojisiz = (s) => s.replace(/[\p{Extended_Pictographic}\u{FE0F}\u{200D}]/gu, '').replace(/\s+/g, ' ').trim();
const AYET_REF = /\(([^()]{2,40}?,?\s*\d+\s*[/:\-–]\s*\d+(?:\s*[-–]\s*\d+)?|[^()]{2,25}?\s+(?:Sûresi|Suresi)[^()]{0,20})\)\s*$/u;

function reels(html) {
  const parcalar = html.split(/<!--\s*REELS KART[^>]*-->/i).slice(1);
  return parcalar.map((p) => {
    const etiketHam = metin((p.match(/<span[^>]*>([\s\S]*?)<\/span>/i) || [])[1]);
    const baslik = metin((p.match(/<h2[^>]*>([\s\S]*?)<\/h2>/i) || [])[1]);
    const kutular = [];
    let ayet = null;
    let slogan = '';
    for (const m of p.matchAll(/<p[^>]*>([\s\S]*?)<\/p>/gi)) {
      const ham = m[1];
      const t = metin(ham);
      if (!t) continue;
      if (/📖|📕/u.test(t)) {
        const s = emojisiz(t);
        const r = s.match(AYET_REF);
        ayet = { metin: r ? s.slice(0, r.index).trim() : s, kaynak: r ? r[1].trim() : '' };
        continue;
      }
      const etk = metin((ham.match(/<strong[^>]*>([\s\S]*?)<\/strong>/i) || [])[1]);
      kutular.push({
        tur: kutular.length === 0 ? 'olumlu' : 'olumsuz',
        baslik: emojisiz(etk).replace(/:$/, ''),
        metin: etk ? t.slice(t.indexOf(etk) + etk.length).replace(/^[:\s]+/, '') : t,
      });
    }
    const son = [...p.matchAll(/<div[^>]*>([^<]*⚡[\s\S]*?)<\/div>/giu)].pop();
    if (son) slogan = emojisiz(metin(son[1]));
    return { etiket: emojisiz(etiketHam), ikon: ikonBul(etiketHam), baslik, kutular, ayet, slogan };
  }).filter((k) => k.baslik || k.kutular.length);
}

function genel(html, varsayilanBaslik) {
  let h = html
    .replace(/<(script|style|head|button|footer|title)[\s\S]*?<\/\1>/gi, ' ')
    .replace(/<!--[\s\S]*?-->/g, ' ');
  // Basliktaki ikonu metne isaret olarak tasi, sonra svg'leri at
  h = h.replace(/<h([1-4])[^>]*>([\s\S]*?)<\/h\1>/gi, (_, __, ic) => {
    const l = (ic.match(/lucide-([a-z-]+)/) || [])[1] || '';
    return `\n§H§${l}§${metin(ic.replace(/<svg[\s\S]*?<\/svg>/gi, ''))}\n`;
  });
  h = h.replace(/<svg[\s\S]*?<\/svg>/gi, ' ')
    .replace(/<blockquote[^>]*>([\s\S]*?)<\/blockquote>/gi, (_, ic) => `\n§Q§${metin(ic)}\n`)
    .replace(/<li[^>]*>([\s\S]*?)<\/li>/gi, (_, ic) => `\n§L§${metin(ic)}\n`)
    .replace(/<\/(p|div|h[1-6]|ul|ol|section|article)>|<hr[^>]*>/gi, '\n');
  const satir = h.split('\n').map((s) => (s.startsWith('§') ? s : metin(s))).filter((s) => s.trim());

  const kartlar = [];
  let k = null;
  const yeni = (baslik, ikonHam) => {
    k = { etiket: '', ikon: ikonBul(ikonHam), baslik, kutular: [], ayet: null, slogan: '', _p: [] };
    kartlar.push(k);
  };
  for (const s of satir) {
    if (s.startsWith('§H§')) {
      const [, l, t] = s.match(/^§H§([^§]*)§(.*)$/);
      const temiz = emojisiz(t);
      if (!temiz || /indir|download|paylaş/i.test(temiz) && temiz.length < 25) continue;
      yeni(temiz, (l ? `lucide-${l}` : '') + t);
      continue;
    }
    if (!k) yeni(varsayilanBaslik, '');
    if (s.startsWith('§Q§')) {
      const q = emojisiz(s.slice(3));
      if (!q) continue;
      const r = q.match(AYET_REF);
      if (r && !k.ayet) k.ayet = { metin: q.slice(0, r.index).trim(), kaynak: r[1].trim() };
      else k._p.push(q);
    } else if (s.startsWith('§L§')) {
      const t = emojisiz(s.slice(3));
      if (t) k._p.push(`• ${t}`);
    } else {
      const t = emojisiz(s);
      if (t.length > 1 && !/^(indir|paylaş|kopyala|görseli indir)/i.test(t)) k._p.push(t);
    }
  }
  // Paragraflari kutulara: maddeler bir arada, paragraflar en fazla ikiser
  for (const c of kartlar) {
    const kutu = [];
    for (const p of c._p) {
      const son = kutu[kutu.length - 1];
      const madde = p.startsWith('• ');
      if (son && (madde ? son.madde : (!son.madde && son.n < 2))) {
        son.metin += madde ? `\n${p}` : ` ${p}`;
        son.n++;
      } else kutu.push({ metin: p, madde, n: 1 });
    }
    c.kutular = kutu.map((x) => ({ tur: 'notr', baslik: '', metin: x.metin }));
    delete c._p;
  }
  // Kaynak makale yarida kesilmisse son yarim cumle atilir (metin uydurulmaz)
  const son = kartlar[kartlar.length - 1];
  const sonKutu = son && son.kutular[son.kutular.length - 1];
  if (sonKutu && !/[.!?…”"’)\]:]$/u.test(sonKutu.metin)) {
    const i = Math.max(...['. ', '! ', '? ', '… '].map((x) => sonKutu.metin.lastIndexOf(x)));
    if (i > 0) sonKutu.metin = sonKutu.metin.slice(0, i + 1);
    else son.kutular.pop();
  }
  return kartlar.filter((c) => c.kutular.length || c.ayet);
}

// Sitenin 2026-12 kart bicimi: .card > .number, h2, .section blue/red/source, .footer
const KART_SINIFI = /<div class="card">/i;
function kartSinifi(html) {
  return html.split(KART_SINIFI).slice(1).map((p) => {
    const al = (r) => (p.match(r) || [])[1] || '';
    const etiketHam = metin(al(/class="number"[^>]*>([\s\S]*?)<\/span>/i));
    const kutular = [];
    for (const m of p.matchAll(/class="section (blue|red)"[^>]*>([\s\S]*?)<\/div>/gi)) {
      const t = metin(m[2]);
      const etk = metin((m[2].match(/<strong[^>]*>([\s\S]*?)<\/strong>/i) || [])[1]);
      kutular.push({
        tur: m[1].toLowerCase() === 'red' ? 'olumsuz' : 'olumlu',
        baslik: emojisiz(etk).replace(/:$/, ''),
        metin: etk ? t.slice(t.indexOf(etk) + etk.length).replace(/^[:\s]+/, '') : t,
      });
    }
    const alinti = al(/class="section source"[^>]*>([\s\S]*?)<\/div>/i);
    const ayet = alinti ? {
      metin: metin((alinti.match(/class="verse"[^>]*>([\s\S]*?)<\/span>/i) || [])[1]) || emojisiz(metin(alinti)),
      kaynak: metin((alinti.match(/<strong[^>]*>([\s\S]*?)<\/strong>/i) || [])[1]).replace(/^\(|\)$/g, ''),
    } : null;
    return {
      etiket: emojisiz(etiketHam).replace(/^\d+\s*\/\s*\d+\s*[•·-]?\s*/, ''),
      ikon: ikonBul(etiketHam),
      baslik: metin(al(/<h2[^>]*>([\s\S]*?)<\/h2>/i)),
      kutular, ayet,
      slogan: emojisiz(metin(al(/class="footer"[^>]*>([\s\S]*?)<\/div>/i))),
    };
  }).filter((k) => k.baslik && k.kutular.length);
}

// Yeni kart sablonu (2026-12-16; sitede lib/kart-sablonu.ts): yalniz bu sablonla yazilan
// makaleler bu yolla okunur, oncekiler yukaridaki ayiklayicilarla aynen kalir.
// Ornek: standartlar/vecize_kart_sablonu.html
const YENI_SABLON = /class="temsil"/i;
const HADIS_KAYNAGI = /Buh[âa]r[îi]|M[üu]slim|Tirmiz[îi]|D[âa]v[ûu]d|Nes[âa][îi]|M[âa]ce|Ahmed|M[üu]sned|Muvatta|hadis/i;

// Paragraf, madde ve cift <br> sinirlari satir olarak korunur; metin aynen kalir.
const satirli = (h) => (h || '').replace(/\s+/g, ' ')
  .replace(/<li[^>]*>/gi, '\n• ')
  .replace(/<br\s*\/?>\s*<br\s*\/?>|<\/(?:p|li|ul|ol|h3)>|<hr[^>]*>/gi, '\n')
  .split('\n').map(metin).filter((x) => x && x !== '•');

// Kutu basligi: .section-title / h3 ya da kutunun en basindaki <strong>.
function kutuAyikla(tur, ham) {
  const b = ham.match(/<(p|h3)(?: class="section-title")?[^>]*>([\s\S]*?)<\/\1>/i);
  const baslikli = b && (/^<h3/i.test(b[0]) || /section-title/.test(b[0]));
  let baslik = '';
  let govde = ham;
  if (baslikli) {
    baslik = metin(b[2]);
    govde = ham.replace(b[0], '');
  } else {
    const g = ham.match(/^([\s\S]*?)<strong[^>]*>([\s\S]*?)<\/strong>/i);
    if (g && !/<li/i.test(g[1]) && !emojisiz(metin(g[1]))) {
      baslik = metin(g[2]);
      govde = ham.slice(g[0].length);
    }
  }
  return {
    tur,
    baslik: emojisiz(baslik).replace(/:$/, ''),
    metin: satirli(govde).join('\n').replace(/^[:\s]+/, ''),
  };
}

// Kaynak kutulari: her alinti kendi kaynagiyla [{tur: ayet|hadis|soz, metin, kaynak}]
function kaynakAyikla(p) {
  const c = [];
  for (const m of p.matchAll(/<(div|section) class="(section source|section gold|hadith)"[^>]*>([\s\S]*?)<\/\1>/gi)) {
    let hazir = ''; // "Kaynak: ..." satiri
    let satirlar = satirli(m[3].replace(/<h3[^>]*>[\s\S]*?<\/h3>/gi, '')).map(emojisiz).filter(Boolean);
    if (satirlar.some((x) => x.includes('Kaynak:'))) {
      const t = satirlar.join(' ');
      const i = t.indexOf('Kaynak:');
      hazir = t.slice(i + 7).trim().replace(/\.$/, '');
      satirlar = [t.slice(0, i).trim()];
    }
    for (const x of satirlar) {
      const t = x.replace(/^(?:[ÂA]yet|Hadis)[^:“"]{0,20}(?::\s*|(?=[“"]))/, '');
      const r = t.match(/\(([^()]+)\)\s*\.?$/);
      const alinti = (r ? t.slice(0, r.index) : t).trim().replace(/^[“"]([^“”"]*)[”"]\.?$/, '$1');
      const kaynak = r ? r[1].trim() : hazir;
      if (!alinti) {
        if (kaynak && c.length && !c[c.length - 1].kaynak) c[c.length - 1].kaynak = kaynak;
        continue;
      }
      if (!kaynak && !/[“"]/.test(t)) continue; // "Âyet ve Hadis" gibi ara baslik
      const tur = /hadis değil/i.test(kaynak) ? 'soz'
        : HADIS_KAYNAGI.test(kaynak) ? 'hadis'
          : /\d+\s*\/\s*\d+/.test(kaynak) ? 'ayet' : 'soz';
      c.push({ tur, metin: alinti, kaynak });
    }
  }
  return c;
}

function yeniSablon(html) {
  return html.split(KART_SINIFI).slice(1).map((p) => {
    const al = (r) => (p.match(r) || [])[1] || '';
    const etiketHam = metin(al(/class="number"[^>]*>([\s\S]*?)<\/(?:span|div)>/i));
    const kutular = [...p.matchAll(/<(div|section) class="section (blue|red)"[^>]*>([\s\S]*?)<\/\1>/gi)]
      .map((m) => kutuAyikla(m[2].toLowerCase() === 'red' ? 'olumsuz' : 'olumlu', m[3]));
    const kaynaklar = kaynakAyikla(p);
    const i = kaynaklar.findIndex((x) => x.tur === 'ayet');
    const ayet = i < 0 ? null : { metin: kaynaklar[i].metin, kaynak: kaynaklar[i].kaynak };
    const ek = kaynaklar.filter((_, j) => j !== i);
    const ozet = metin(al(/class="(?:ozet|subtitle)"[^>]*>([\s\S]*?)<\/(?:p|div)>/i));
    const temsil = metin(al(/class="temsil"[^>]*>([\s\S]*?)<\/p>/i));
    const soru = metin(al(/class="soru"[^>]*>([\s\S]*?)<\/p>/i)).replace(/^Kendine sor:\s*/i, '');
    return {
      etiket: emojisiz(etiketHam).replace(/^◈?\s*\d+(?:\s*\/\s*\d+)?\s*[•·-]?\s*/, ''),
      ikon: ikonBul(etiketHam),
      baslik: metin(al(/<h2[^>]*>([\s\S]*?)<\/h2>/i)),
      ...(ozet ? { ozet } : {}),
      ...(temsil ? { temsil } : {}),
      kutular, ayet,
      ...(ek.length ? { ek } : {}),
      ...(soru ? { soru } : {}),
      slogan: emojisiz(metin(al(/class="footer"[^>]*>([\s\S]*?)<\/(?:div|footer)>/i))),
    };
  }).filter((k) => k.baslik && k.kutular.length);
}

/// Bir vecizenin makale kartlari (en fazla 8) ve vecizenin ikonu.
function vecizeMakalesi(html, { baslik, kategori }) {
  const kartlar = (YENI_SABLON.test(html || '') ? yeniSablon(html)
    : /REELS KART/i.test(html || '') ? reels(html)
    : KART_SINIFI.test(html || '') && /class="number"/.test(html) ? kartSinifi(html) : genel(html || '', baslik || 'Tefekkür'))
    .slice(0, 8);
  const ikon = (kartlar.find((k) => k.ikon) || {}).ikon || KATEGORI_IKON[kategori] || 'yildiz';
  for (const k of kartlar) if (!k.ikon) k.ikon = ikon;
  return { ikon, kartlar };
}

module.exports = { vecizeMakalesi };
