// Gunun Vecizesi: kullanicinin kendi sitesindeki (risaletennur) vecizelerin tamami.
// Girdi: Firestore "articles" koleksiyonunun JSON dokumu (status=published ve prompt dolu olanlar vecize).
// node tooling/icerik/vecize_site_aktar.js <articles.json> assets/content/gunluk_vecizeler.json
const fs = require('fs');
const path = require('path');
const [, , girdi, cikti] = process.argv;

const temiz = (s) => (s || '').replace(/\s+/g, ' ').trim()
  .replace(/^["“”']+|["“”']+$/g, '').trim();

// Eser adlari tek yaziliş; yazar ve kulliyat adi eser sayilmaz.
const ESER = [
  [/s[öo]zler/i, 'Sözler'], [/mektubat/i, 'Mektûbât'], [/lem.?alar|lema\b/i, "Lem'alar"],
  [/[şs]ualar|[şs]ua\b/i, 'Şuâlar'], [/mesnev[iî]/i, 'Mesnevî-i Nûriye'],
  [/[iİ][şs]ar[aâ]t/i, "İşârâtü'l-İ'câz"], [/m[üu]nazarat/i, 'Münâzarât'],
  [/muh[aâ]kem[aâ]t/i, 'Muhâkemât'], [/asa-?yı m[uû]sa/i, 'Asâ-yı Mûsâ'],
  [/l[aâ]hika/i, 'Lâhikalar'], [/[şs]ualar/i, 'Şuâlar'], [/sikke/i, 'Sikke-i Tasdîk-i Gaybî'],
];
function eserBolum(kaynak) {
  let k = (kaynak || '').replace(/[()]/g, ' ')
    .replace(/Bedi[üu]zzama[nm] Said Nurs[iî]/gi, '')
    .replace(/Risale-?\s?i Nur( K[üu]ll[iü]yat[ıi])?/gi, '')
    .split(/[,\-–]/).map((x) => x.trim()).filter(Boolean);
  for (let i = 0; i < k.length; i++) {
    const e = ESER.find(([r]) => r.test(k[i]));
    if (e) return { eser: e[1], bolum: k.slice(i + 1).join(' · ') };
  }
  return { eser: '', bolum: '' };
}

// Sitedeki kategoriler (ilk eslesen); eski adlar geriye uyum icin.
const KAT = [
  ['İMAN ESASLARI', 'İman Esasları'], ['ALLAH’I TANIMAK', 'Allah’ı Tanımak'],
  ['İBADET VE KULLUK', 'İbadet ve Kulluk'], ['AHLAK VE NEFİS', 'Ahlak ve Nefis'],
  ['HAYAT VE TOPLUM', 'Hayat ve Toplum'], ['İLİM VE HİZMET', 'İlim ve Hizmet'],
  ['İMAN', 'İman'], ['İNSAN', 'İnsan'], ['KÂİNAT', 'Kâinat'], ['TARİH', 'Tarih'], ['BİLİM & AKIL', 'Bilim ve Akıl'],
];
const kategori = (a) => (KAT.find(([k]) => (a.categories || []).includes(k)) || [, 'Vecize'])[1];

module.exports = { temiz, eserBolum, kategori };
if (require.main === module) {
const tum = JSON.parse(fs.readFileSync(girdi, 'utf8'))
  .filter((a) => a.status === 'published' && (a.prompt || '').trim())
  .sort((x, y) => Number(x.createdAt || 0) - Number(y.createdAt || 0));

const gor = new Set();
const liste = [];
for (const a of tum) {
  const latin = temiz(a.prompt);
  const osmanlica = temiz(a.ottomanContent);
  if (!latin || !osmanlica || gor.has(latin)) continue;
  gor.add(latin);
  const { eser, bolum } = eserBolum(a.source);
  liste.push({
    gun: liste.length + 1,
    latin,
    osmanlica,
    eser,
    bolum,
    baslik: temiz(a.title),
    kategori: kategori(a),
    konular: (a.topics || []).slice(0, 5),
    kaynak: eser ? `Bedîüzzaman Said Nursî, ${eser}` : 'Bedîüzzaman Said Nursî',
    metinKaynagi: 'risaletennur (kullanıcının sitesi) · Vecize Kartları',
    siteId: a.id,
    // Sitede eklenme ani (ms); uygulama o gun bunu gunun vecizesi yapar.
    ...(typeof a.createdAt === 'number' ? { eklenme: a.createdAt } : {}),
  });
}
fs.writeFileSync(cikti, JSON.stringify(liste, null, 1) + '\n');
console.log('vecize', liste.length, 'eserli', liste.filter((v) => v.eser).length);

// Makale kartlari: her vecizenin kendi makalesinden (vecize_makale.js), Latin metinle eslesir.
// Yeni eklenen vecize de bu adimla elle islem gerekmeden kartlarini alir.
const { vecizeMakalesi } = require('./vecize_makale.js');
const kayit = Object.fromEntries(tum.map((a) => [a.id, a]));
const makaleler = {};
for (const v of liste) makaleler[v.latin] = vecizeMakalesi(kayit[v.siteId].content, v);
const makaleYolu = path.join(path.dirname(cikti), 'vecize_makaleleri.json');
fs.writeFileSync(makaleYolu, JSON.stringify(makaleler) + '\n');
const kartSay = Object.values(makaleler).reduce((t, m) => t + m.kartlar.length, 0);
console.log('makale', Object.keys(makaleler).length, 'kart', kartSay,
  'kartsiz', Object.values(makaleler).filter((m) => !m.kartlar.length).length);
}
