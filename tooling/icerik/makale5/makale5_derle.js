// Vecize makaleleri: 5 kartlik bicim (rozet "0N / 05 • TEMA", baslik, iman nazari (mavi),
// gaflet nazari (kirmizi), Ayet + Hadis kaynak kutusu, ⚡ slogan).
// Yazim: parti_*.json -> [{ i: makale sirasi, p: vecize basi, k: [5 kart] }]
//   kart: [tema, baslik, maviBaslik, maviMetin, kirmiziBaslik, kirmiziMetin,
//          "sure:ayet", kesit ('' = ayetin tamami), hadisGunu, slogan]
// Ayet metni Diyanet mealinden (meal_diyanet.json), kesit mealde birebir aranir.
// Hadis metni ve kaynagi gunluk_hadisler.json'dan (DIB, Din Gorevlisi ile 365 Gun).
// node tooling/icerik/makale5/makale5_derle.js
const fs = require('fs');
const path = require('path');

const VARLIK = 'assets/content/vecize_makaleleri.json';
const meal = JSON.parse(fs.readFileSync(path.join(__dirname, 'meal_diyanet.json'), 'utf8'));
const hadisler = JSON.parse(fs.readFileSync('assets/content/gunluk_hadisler.json', 'utf8'));
const makaleler = JSON.parse(fs.readFileSync(VARLIK, 'utf8'));
const anahtarlar = Object.keys(makaleler);

// Birlestirilmis meal gruplari: ayni metin ardisik ayetlerde tekrar eder -> aralik
const ayet = (ref, kesit) => {
  // "s:a" veya kesit iki ayete yayiliyorsa "s:a-b"
  const [s, a, b] = ref.split(/[:-]/).map(Number);
  const sure = meal[s - 1];
  const liste = sure && sure.ayetler;
  if (!liste || !(a >= 1 && a <= liste.length)) throw new Error(`ayet yok: ${ref}`);
  const metin = liste[a - 1];
  let bas = a;
  let son = a;
  while (bas > 1 && liste[bas - 2] === metin) bas--;
  while (son < liste.length && liste[son] === metin) son++;
  if (kesit && !metin.includes(kesit)) throw new Error(`kesit mealde yok: ${ref} "${kesit}"`);
  if ((kesit || metin).length > 260) throw new Error(`ayet uzun, kesit ver: ${ref}`);
  return {
    metin: kesit || metin,
    // Kesit verilmisse kendi ayeti; tamami ise mealin birlestirdigi aralik
    kaynak: `${sure.ad}, ${s}/${b ? `${a}-${b}` : kesit || bas === son ? a : `${bas}-${son}`}`,
  };
};

const hadis = (gun) => {
  const h = hadisler.find((x) => x.gun === gun);
  if (!h) throw new Error(`hadis yok: ${gun}`);
  return { metin: h.metin, kaynak: h.kaynak };
};

const kart = (ikon, k, yer) => {
  if (k.length !== 10 || k.some((v, j) => j !== 7 && v === '')) throw new Error(`eksik alan: ${yer}`);
  const [tema, baslik, mb, mm, kb, km, ref, kesit, gun, slogan] = k;
  return {
    etiket: tema,
    ikon,
    baslik,
    kutular: [
      { tur: 'olumlu', baslik: mb, metin: mm },
      { tur: 'olumsuz', baslik: kb, metin: km },
    ],
    ayet: ayet(ref, kesit),
    hadis: hadis(gun),
    slogan,
  };
};

let adet = 0;
const dosyalar = fs.readdirSync(__dirname).filter((d) => /^parti_\d+\.json$/.test(d)).sort();
for (const d of dosyalar) {
  for (const m of JSON.parse(fs.readFileSync(path.join(__dirname, d), 'utf8'))) {
    // Sira kayarsa (sitede yeni/silinen vecize) vecize basindan bulunur.
    let anahtar = anahtarlar[m.i];
    if (!anahtar || !anahtar.startsWith(m.p)) anahtar = anahtarlar.find((a) => a.startsWith(m.p));
    if (!anahtar) {
      console.warn(`${d}: ${m.i} vecizesi artik yok, atlandi`);
      continue;
    }
    if (m.k.length !== 5) throw new Error(`${d}: ${m.i} 5 kart degil`);
    const ikon = makaleler[anahtar].ikon || 'kitap';
    makaleler[anahtar] = { ikon, kartlar: m.k.map((k, j) => kart(ikon, k, `${d} ${m.i}/${j + 1}`)) };
    adet++;
  }
}
fs.writeFileSync(VARLIK, JSON.stringify(makaleler) + '\n');
console.log(`5 kartlik makale: ${adet}/${anahtarlar.length}`);
