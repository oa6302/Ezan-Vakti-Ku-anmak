// "Din Gorevlisi ile 365 Gun" (DIB yayini): her gunun ayeti, hadisi ve duasi ana sayfaya.
// Girdi: OCR'dan ayristirilmis gunler (tooling/icerik/din365/gunler.json).
// Ayet meali ve kaynagi kitaptan; Arapca metin kitabin verdigi sure/ayet numarasiyla
// api.quran.com'dan (Uthmani) alinir, OCR'a guvenilmez. Hadis ve dua kitaptaki Turkce
// metin ve kaynaktir (kitapta duanin Arapcasi yok; uydurulmaz).
// node tooling/icerik/din365_aktar.js tooling/icerik/din365/gunler.json
const fs = require('fs');
const path = require('path');

const KAYNAK = 'Din Görevlisi ile 365 Gün (Diyanet İşleri Başkanlığı Yayınları)';
const SURE = JSON.parse(fs.readFileSync(path.join(__dirname, 'din365', 'sure_adlari.json'), 'utf8'));
const gunler = JSON.parse(fs.readFileSync(process.argv[2], 'utf8'));
const bekle = (ms) => new Promise((r) => setTimeout(r, ms));

/// "(Mâide, 5/6)" -> {sure: 5, ayetler: [6]}; "2/155-157" -> [155..157]
function ayetRef(kaynak) {
  const m = (kaynak || '').match(/(\d{1,3})\s*[/:]\s*(\d{1,3})(?:\s*[-–]\s*(\d{1,3}))?/);
  if (!m) return null;
  const sure = +m[1];
  const bas = +m[2];
  const son = m[3] ? +m[3] : bas;
  if (sure < 1 || sure > 114 || son < bas || son - bas > 12) return null;
  return { sure, bas, son };
}

async function arapca({ sure, bas, son }) {
  const parca = [];
  for (let a = bas; a <= son; a++) {
    for (let d = 0; ; d++) {
      try {
        const r = await fetch(`https://api.quran.com/api/v4/verses/by_key/${sure}:${a}?fields=text_uthmani`);
        if (!r.ok) throw new Error('HTTP ' + r.status);
        parca.push((await r.json()).verse.text_uthmani.trim());
        break;
      } catch (e) {
        if (d >= 3) throw e;
        await bekle(800 * (d + 1));
      }
    }
  }
  return parca.join(' ');
}

const temiz = (s) => (s || '').replace(/\s+/g, ' ').replace(/^[\"“”'‘’]+|[\"“”'‘’]+$/g, '').trim();

// OCR'in sik yaptigi hatalar (kitapta dogrusu yazili; anlam degistirilmez)
function ocrDuzelt(s) {
  return (s || '')
    .replace(/\((?:r\s*[.,]\s*a\.?|ra\.)\)/g, '(r.a.)')
    .replace(/\((?:[sş]\.?\s?a\s?[.,]?\s?[sş]\.?|sa\.s\.?|s\.as\.?)\)/g, '(s.a.s.)')
    .replace(/\((?:as\.|a\.s)\)/g, '(a.s.)')
    .replace(/Allah(?:hm|\]m|lm)\b/g, "Allah'ım")
    .replace(/Allah(?:hn|\]n|ln)\b/g, "Allah'ın")
    .replace(/Allah\?ı/g, "Allah'ı")
    .replace(/Rabbbimiz/g, 'Rabbimiz')
    .replace(/([A-ZÇĞİÖŞÜ][a-zçğıöşüâîû]+)hn(?![a-zçğıöşüâîû])/g, "$1'ın")
    .replace(/\bin[sş]anlarm(?![a-zçğıöşü])/g, 'insanların')
    .replace(/çahm satarak/g, 'çalım satarak').replace(/bekÇi/g, 'bekçi')
    .replace(/„»|„(?=\.)/g, '').replace(/„/g, ',').replace(/»/g, '”').replace(/•/g, '')
    // "O'na" kesme isareti OCR'da "Oh" okunur
    .replace(/(^|[\s("“'‘])Oh(a|u|un|dan|da)(?=[\s.,;:!?)"”'’]|$)/g, "$1O'n$2")
    // Proje kurali: mealde "tanri" degil "ilâh"
    .replace(/(^|[^a-zçğıöşüâîû])tanrı(?![a-zçğıöşüâîû])/g, '$1ilâh').replace(/(^|[^a-zçğıöşüâîû])Tanrı(?![a-zçğıöşüâîû])/g, '$1İlâh')
    .replace(/Hz\.(?=[A-ZÇĞİÖŞÜa-zi])/g, 'Hz. ')
    .replace(/Hz\. i(?=[a-zçğışöü])/g, 'Hz. İ')
    .replace(/[_*#]/g, '')
    .replace(/\s+/g, ' ')
    .trim();
}

// Arapca satirlardan sizan bozuk parcalar: metnin basinda, harf olmayan/ kisa kirik kelimeler
function bastakiCop(s) {
  const k = s.split(' ');
  let i = 0;
  while (i < k.length - 1 && !/^["“'‘(]?(?:[A-ZÇĞİÖŞÜÂÎÛ][a-zçğıöşüâîû'’]{1,}|Hz\.|\.{3}|[a-zçğıöşüâîû]{3,})/.test(k[i])) i++;
  return i > 0 && i <= 4 ? k.slice(i).join(' ') : s;
}

const buyukBas = (s) => s.replace(/^(["“'‘(]*)([a-zçğıöşüi])/, (_, a, b) => a + (b === 'i' ? 'İ' : b.toLocaleUpperCase('tr-TR')));

// Kaynakta Romen rakami OCR'da 1 olarak okunur: "I, 153" dogru, "11, 330" -> "II, 330"
const kaynakDuzelt = (s) => ocrDuzelt(s)
  .replace(/(^|[,;]\s*)(1{2,3})(?=\s*,)/g, (_, a, b) => a + 'I'.repeat(b.length))
  .replace(/,(?=\S)/g, ', ').replace(/;(?=\S)/g, '; ')
  .replace(/, [lI](?=\s*(?:;|$))/g, ', 1')
  // Bolum adindan sonra gelen ve cilt olmayan "II"/"III" de OCR'da 11/111'dir
  .replace(/, (I{2,3})(?=\s*(?:;|$))/g, (_, r) => `, ${'1'.repeat(r.length)}`).replace(/, l(?=,)/g, ', 1')
  .replace(/^[\s.;,]+|[\s.;,]+$/g, '');

// Basliklar: "ANA BABA HAKKI - 11" -> "Ana Baba Hakkı - II"
function baslikDuzelt(s) {
  const roma = { '1': 'I', '11': 'II', '111': 'III', 'İV': 'IV', 'İv': 'IV', 'iV': 'IV', 'V': 'V', 'İ': 'I', 'I': 'I' };
  let t = ocrDuzelt(s)
    .replace(/[-–]\s*(111|11|1|İV|İv|iV|V|İ|I)\s*$/, (_, r) => `- ${roma[r] || r}`)
    .replace(/\s(111|11)\s*$/, (_, r) => ` - ${roma[r]}`);
  const kelime = t.toLocaleLowerCase('tr-TR').split(' ');
  const ROMA = new Set(['i', 'ı', 'ii', 'ıı', 'iii', 'ııı', 'ıv', 'iv', 'v', 'vi', 'vı']);
  return kelime.map((w, i) => {
    if (ROMA.has(w) && i > 0) return w.replace(/[iı]/g, 'I').replace(/v/g, 'V');
    if (i > 0 && ['ve', 'ile', 'de', 'da'].includes(w)) return w;
    if (/^\((?:a\.s|c\.c|s\.a\.s)\.\)$/.test(w)) return w;
    return w.replace(/^(["“'‘(]*)(\S)/, (_, a, b) => a + b.toLocaleUpperCase('tr-TR'));
  }).join(' ').replace(/Hz\.(\S)/g, 'Hz. $1');
}

// Kitabin sayfa goruntusunden elle duzeltmeler (OCR'in okuyamadigi yerler)
const duzeltme = JSON.parse(fs.readFileSync(path.join(path.dirname(process.argv[2]), 'duzeltmeler.json'), 'utf8'));
for (const g of gunler) {
  for (const [alan, deger] of Object.entries(duzeltme[g.gun] || {})) {
    const [a, b] = alan.split('.');
    if (b) g[a][b] = deger; else g[a] = deger;
  }
  g.baslik = baslikDuzelt(g.baslik);
  for (const k of ['ayet', 'hadis', 'dua']) {
    g[k].metin = buyukBas(bastakiCop(ocrDuzelt(g[k].metin)));
    g[k].kaynak = kaynakDuzelt(g[k].kaynak);
  }
}

// Hadiste ravi zinciri yazilmaz; dogrudan hadis metni (kullanici istegi).
// Tek soz: "...soyle buyurdu: "X"" -> X. Konusmali hadis: yalniz bastaki ravi kismi silinir.
const SOZ = /(?:buyur[a-zçğıöşüâîû]*|dedi|derdi|demiştir|söyledi)\s*[:,.]?\s*["“'‘]([\s\S]+?)["”'’]\s*(?:buyur[a-zçğıöşüâîû]*|dedi|derdi)?\s*\.?\s*$/u;
const RAVI = /^[^"“]{0,200}?(?:rivayet edildiğine göre|rivayet edildiği üzere|aktarıldığına göre|rivayet olunduğuna göre|rivayete göre|rivayetine göre|nakledildiğine göre|naklettiğine göre|nakline göre|bildirdiğine göre|anlattığına göre|rivayet etmiştir|anlatıyor|anlatır|şöyle dedi|şöyle demiştir)\s*[:,;]?\s*/u;
const GIRIS = /^[^"“”«:]{0,250}?(?:Resûl|Peygamber|Nebî|Efendimiz)[^"“”«:]{0,120}?(?:buyur|nakle|işit|söyle|rivayet ed|seslen)[^"“”«:]{0,40}:\s*["“'‘«]?/u;
const ICSOZ = /(?:şöyle buyurduğunu işittim|şöyle buyur[a-zçğıöşüâîû]*|derken işit[a-zçğıöşüâîû]*|buyururken işit[a-zçğıöşüâîû]*|şöyle derdi|bana şöyle buyurdu)\s*:\s*["“'‘]/u;
function hadisSade(m) {
  const t = m.replace(/\s+/g, ' ').trim();
  const soz = t.match(SOZ);
  if (soz) {
    const ic = soz[1].trim();
    // Oncesinde baska konusma yoksa ve soz kendi icinde tirnak acmiyorsa: yalniz soz
    if (!/["“”]/.test(t.slice(0, soz.index)) && !/["“”]/.test(ic)) {
      return /[.!?…]$/.test(ic) ? ic : `${ic}.`;
    }
  }
  // "...Resulullah'in soyle buyurdugunu nakletmistir: "X"" gibi girisler: soz tek parcaysa yalniz soz
  const g = t.replace(/^["“]\s*/, '').match(GIRIS);
  if (g) {
    const ic = t.replace(/^["“]\s*/, '').slice(g[0].length)
      .replace(/\s*(?:buyur[a-zçğıöşüâîû]*|dedi|derdi)?\s*\.?\s*$/u, '').replace(/["”'’»]+\s*\.?$/, '').trim();
    if (ic.length > 15 && !/["“”«»]/.test(ic)) return /[.!?…]$/.test(ic) ? ic : `${ic}.`;
  }
  // Sahabi anlatisi icinde tek bir Peygamber sozu: "X diyor ki: "...soyle buyurdu: 'Y'"" -> Y
  const ici = t.match(ICSOZ);
  if (ici) {
    let ic = t.slice(ici.index + ici[0].length);
    for (let k = 0; k < 3; k++) {
      ic = ic.replace(/\s*(?:buyur[a-zçğıöşüâîû]*|dedi|derdi|demiştir)?\s*\.?\s*$/u, '').replace(/["”'’»]+\s*\.?$/, '').trim();
    }
    if (ic.length > 15 && !/["“”«»]/.test(ic)) return /[.!?…]$/.test(ic) ? ic : `${ic}.`;
  }
  // Konusmali hadis: yalniz bastaki ravi zinciri silinir
  return t.replace(RAVI, '').replace(RAVI, '').replace(/^[a-zçğıöşü]/, (c) => c.toLocaleUpperCase('tr-TR'));
}

(async () => {
  const ayetler = [];
  const hadisler = [];
  const dualar = [];
  const sorun = [];
  for (const g of gunler) {
    const tema = g.baslik;
    const ref = ayetRef(g.ayet.kaynak);
    if (!ref || !g.ayet.metin) {
      sorun.push(`${g.gun} ayet: ${g.ayet.kaynak}`);
    } else {
      const ad = SURE[ref.sure - 1];
      const no = ref.bas === ref.son ? `${ref.bas}` : `${ref.bas}-${ref.son}`;
      ayetler.push({
        gun: g.gun,
        anahtar: `${ref.sure}:${no}`,
        sure: ad,
        sureNo: ref.sure,
        ayetNo: ref.bas,
        tema,
        arapca: await arapca(ref),
        meal: buyukBas(temiz(g.ayet.metin)),
        kaynak: `${ad}, ${ref.sure}/${no}`,
        etiket: `${ad} Sûresi, ${no}. Ayet`,
        metinKaynagi: `${KAYNAK} · meal ve kaynak kitaptan, Arapça api.quran.com (Uthmani)`,
      });
    }
    if (g.hadis.metin && g.hadis.kaynak) {
      hadisler.push({
        gun: g.gun,
        tema,
        metin: hadisSade(g.hadis.metin),
        raviliMetin: g.hadis.metin.replace(/\s+/g, ' ').trim(),
        kaynak: g.hadis.kaynak,
        numara: `${g.gun}. gün`,
        sihhat: KAYNAK,
        metinKaynagi: KAYNAK,
      });
    } else sorun.push(`${g.gun} hadis`);
    if (g.dua.metin) {
      dualar.push({
        gun: g.gun,
        baslik: `${tema} Duası`,
        kategori: tema,
        arapca: '',
        okunus: '',
        anlam: buyukBas(temiz(g.dua.metin)),
        kaynak: g.dua.kaynak || KAYNAK,
        sihhat: KAYNAK,
        metinKaynagi: `${KAYNAK} (kitapta duanın yalnız Türkçesi var)`,
      });
    } else sorun.push(`${g.gun} dua`);
    process.stdout.write(`\r${g.gun}`);
  }
  const yaz = (ad, v) => fs.writeFileSync(path.join('assets/content', ad), JSON.stringify(v, null, 1) + '\n');
  yaz('gunluk_ayetler.json', ayetler);
  yaz('gunluk_hadisler.json', hadisler);
  // Gunun duasi artik Dua Hazinesi'nden (dua_hazinesi.json); kitabin dualari yazilmaz
  console.log(`\nayet ${ayetler.length} hadis ${hadisler.length} (kitap duasi ${dualar.length}, yazilmadi)`);
  if (sorun.length) console.log('SORUN', sorun.length, sorun.join(' | '));
})();
