// Cevşenü'l-Kebîr: 100 bölüm -> Dua Hazinesi (cevsen_001…100).
// Metin: Hayrat Neşriyat baskısı (kuran.hayrat.com.tr/cevsen-oku -> kulliyat.risale.online/Cevsen,
// sayfa görüntüleri 001-039). Baskı yalnız resim olarak yayımlandığından ibareler sayfa
// görüntüsünden elle aktarıldı (hayrat_metin.txt); satır sırası baskıdaki gibi sağdan sola,
// satır satır. Başlık satırı: "#bölüm nakarat" (ya = "sübhâneke yâ lâ ilâhe", x/e/n = hallisnâ /
// ecirnâ / neccinâ). Sonda hatime duası (hayrat_hatime.txt). Anlam Arapça aslından aktarıldı (hayrat_anlam.txt, ibare ibare).
// node tooling/icerik/cevsen/cevsen_hazine.js assets/content/dua_hazinesi.json
const fs = require('fs');
const path = require('path');
const dua_oku = require('../dua_oku');

// Ön ekin (ve/fe/bi) ardından sesliyle başlayan kelime ayrı yazılır: "ve ebkâ", "bi-esmâike"
const oku = (ar) => dua_oku(ar)
  .replace(/(^|\s)([VvFf]e)(?=[aeıiouüâîû])/g, '$1$2 ')
  .replace(/(^|\s)([Bb]i)(?=[aeıiouüâîû])/g, '$1$2-')
  .replace(/esmâ'ike/g, 'esmâike')
  .replace(/'dtırârî/g, "'ztırârî")
  .replace(/mudtarrîn/g, 'muztarrîn')
  .replace(/ illâ hüv$/, ' illâ hû')
  .replace(/halkık/g, 'halkik')
  .replace("veli'esâtîzinâ se‘îdi'n-nûrsî ve ahmede husrav", "ve li-esâtîzinâ Saîdi'n-Nursî ve Ahmed Hüsrev")
  .replace("rasâ'ili'n-nûri", "Resâili'n-Nûri");

const bolumle = (dosya) => {
  const b = {};
  let no = null;
  for (const satir of fs.readFileSync(path.join(__dirname, dosya), 'utf8').split(/\r?\n/)) {
    const s = satir.trim();
    if (!s) continue;
    const m = s.match(/^#(\d+)(?:\s+(\S+))?$/);
    if (m) {
      no = Number(m[1]);
      b[no] = { nakarat: m[2], satir: [] };
    } else {
      b[no].satir.push(s);
    }
  }
  return b;
};

const SON = {
  x: ['خَلِّصْنَا مِنَ النَّارِ', 'Bizi ateşten kurtar!'],
  e: ['اَجِرْنَا مِنَ النَّارِ', 'Bizi ateşten koru!'],
  n: ['نَجِّنَا مِنَ النَّارِ', 'Bizi ateşten kurtuluşa erdir!'],
};
const nakarat = (kod) => {
  const ya = kod.startsWith('ya-');
  const [ar, tr] = SON[kod.slice(-1)];
  return {
    arapca: `سُبْحَانَكَ ${ya ? 'يَا ' : ''}لَا اِلٰهَ اِلَّا اَنْتَ الْاَمَانُ الْاَمَانُ ${ar}`,
    anlam: (ya
      ? 'Sen her türlü noksandan münezzehsin, ey Kendisinden başka ilâh olmayan! '
      : 'Sen her türlü noksandan münezzehsin, Senden başka ilâh yoktur. ') + `Emân, emân! ${tr}`,
  };
};

const metin = bolumle('hayrat_metin.txt');
const anlam = bolumle('hayrat_anlam.txt');
const kayitlar = [];
const kayit = (id, baslik, kaynak, parcalar) => ({
  id,
  koleksiyon: 'cevsen',
  sinif: 'tartismali',
  baslik,
  arapca: parcalar.map((p) => p.arapca).join(' '),
  okunus: parcalar.map((p) => p.okunus).join(' '),
  anlam: parcalar.map((p) => p.anlam).join(' '),
  kaynak,
  hadisNo: '',
  sihhat: '',
  aciklama: '',
  parcalar,
});
for (let no = 1; no <= 100; no++) {
  const m = metin[no];
  const a = anlam[no];
  if (!m || !a || m.satir.length !== a.satir.length || !SON[m.nakarat.slice(-1)]) {
    throw new Error(`bölüm ${no}: metin/anlam uyuşmuyor`);
  }
  const parcalar = [
    ...m.satir.map((ar, i) => ({ arapca: ar, anlam: a.satir[i] })),
    nakarat(m.nakarat),
  ].map((p) => ({ arapca: p.arapca, okunus: oku(p.arapca), anlam: p.anlam }));
  kayitlar.push(kayit(`cevsen_${String(no).padStart(3, '0')}`, `${no}. Bölüm`,
    `Cevşenü'l-Kebîr, ${no}. bölüm (Hayrat Neşriyat baskısı)`, parcalar));
}

// Hatime duası (baskı s. 39-41): her satır "arapça | anlam"
const hatime = fs.readFileSync(path.join(__dirname, 'hayrat_hatime.txt'), 'utf8')
  .split(/\r?\n/).filter((s) => s.trim())
  .map((s) => s.split(' | '))
  .map(([ar, tr]) => ({ arapca: ar.trim(), okunus: oku(ar.trim()), anlam: tr.trim() }));
kayitlar.push(kayit('cevsen_hatime', 'Hatime Duası',
  "Cevşenü'l-Kebîr, hatime duası (Hayrat Neşriyat baskısı)", hatime));

const yol = process.argv[2];
const hazine = JSON.parse(fs.readFileSync(yol, 'utf8')).filter((d) => d.koleksiyon !== 'cevsen');
fs.writeFileSync(yol, JSON.stringify([...hazine, ...kayitlar], null, 1) + '\n');
console.log('cevsen', kayitlar.length, 'ibare', kayitlar.reduce((t, k) => t + k.parcalar.length, 0));
