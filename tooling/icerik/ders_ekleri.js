// Risale derslerine konuya gore dogrulanmis Ayet + Hadis (gunluk_ayetler /
// gunluk_hadisler: ayni gunun ortak temasi, DIB 365 gun) ve Peygamberimiz /
// sahabe / peygamberler kissasi (kissalar_365) baglar. Metin uretilmez; yalniz
// mevcut dogrulanmis kayitlar secilir.
// Kullanim: node tooling/icerik/ders_ekleri.js  -> assets/content/ders_ekleri.json
const fs = require('fs');
const path = require('path');

const kok = path.join(__dirname, '..', '..');
const oku = (p) => JSON.parse(fs.readFileSync(path.join(kok, p), 'utf8'));
const dersler = oku('assets/content/risale_dersleri.json');
const ayetler = oku('assets/content/gunluk_ayetler.json');
const hadisler = oku('assets/content/gunluk_hadisler.json');
const kissalar = oku('assets/content/kissalar_365.json').filter((k) =>
  ['efendimiz', 'sahabe', 'peygamberler'].includes(k.kategori));

const sade = (s) => (s || '').toLocaleLowerCase('tr')
  .replace(/[âà]/g, 'a').replace(/[îì]/g, 'i').replace(/[ûù]/g, 'u')
  .replace(/[’'`‘]/g, '');

// Konu -> anahtar kelimeler (hadis temasi ve kissa basligi/etiketlerinde aranir).
const ANAHTAR = {
  ahlak: ['ahlak', 'iyilik', 'yumusak', 'gonul', 'hilm', 'nezaket', 'edep'],
  irkcilik: ['soy', 'kardeslik', 'insanin kiymeti', 'veda hutbe', 'irk'],
  zikir: ['anmak', 'zikir', 'tesbih', 'hamd'],
  istigfar: ['tevbe', 'tovbe', 'istigfar', '=af', 'affet'],
  sehadet: ['sehadet', 'gazi', 'cihad', 'uhud', 'bedir'],
  lisan: ['dil', 'konusma', 'soz', 'gibet', 'gıybet', 'yalan', 'iftira', 'lisan'],
  cesaret: ['cesaret', 'korkak', 'hakki savunmak', 'hakki tutup'],
  niyet: ['niyet', 'ihlas', 'gosteris', 'hasbi'],
  umit: ['umit', 'muje', 'musibet', 'hidayet', 'rahmet'],
  ictihad: ['fikih', 'istisare', 'ilim', 'bilgi'],
  zat: ['allah tasavvuru', 'allaha iman', 'allahin isimleri', 'tevhid'],
  siyaset: ['yonet', 'emanet', 'adalet', 'liderlik', 'kamu hakki'],
  nubuvvet: ['peygamber', 'vahiy', 'mucize', 'nubuvvet', 'resul'],
  zekat: ['zekat', 'sadaka', 'infak', 'hayra harca', 'vakif', 'comert'],
  oruc: ['oruc', 'ramazan', 'iftar', 'sahur', 'itikaf'],
  vesvese: ['vesvese', 'seytan', 'istiaze'],
  haset: ['haset', 'kiskan', 'bencil'],
  hastalik: ['hasta', 'sifa', 'musibet', 'sabir'],
  mubarekGunler: ['kadir', 'mubarek', 'arefe', 'bayram', 'isra', 'zilhicce', 'kandil'],
  peygamber: ['hz. peygamber', 'peygamber', 'sunnet', 'efendimiz', 'resul'],
  esma: ['isimleri', 'esma', 'allah tasavvuru'],
  iktisat: ['israf', 'iktisat', 'kanaat', 'helal kazanc', 'zenginlik', 'dilencilik', 'emek'],
  celal: ['azamet', 'huşu', 'husu', 'kibir', 'buyukluk'],
  kuran: ['kuran', 'vahiy', 'hidayet rehberi'],
  besmele: ['besmele'],
  kader: ['kader', 'kaza', 'tevekkul', 'hayir ve ser'],
  risaleNur: ['ilim', 'iman', 'faydali bilgi', 'kuran'],
  hizmet: ['hizmet', 'yardimlas', 'iyilik', 'hayirda yaris', 'irsad', 'davet'],
  ilimKudret: ['yaratilis', 'allah tasavvuru', 'tevhid'],
  ilim: ['ilim', 'bilgi', 'egitim', 'faydali'],
  tevhid: ['tevhid', 'sirk', 'allaha iman', 'kelime-i sehadet'],
  sidk: ['dogru', 'yalan', 'sadakat', 'vefa', 'ahde vefa'],
  sunnet: ['sunnet', 'hz. peygamber', 'bidat', 'itaat'],
  adaletHikmet: ['adalet', 'hikmet', 'zalim', 'hakki', 'kul hakki'],
  anneBaba: ['ana baba', 'anne', 'baba', 'yaslilik'],
  tefekkur: ['yaratilis', 'nimet', 'hikmet', 'tefekkur'],
  ibadet: ['ibadet', 'namaz', 'kul olmak', 'itaat', 'huşu', 'husu'],
  uhuvvet: ['kardeslik', 'dostluk', 'muslumanlarin birbir', 'barış', 'baris', 'arabuluculuk'],
  cennetCehennem: ['cennet', 'cehennem'],
  rahmet: ['merhamet', 'rahmet', 'sefkat', '=af', 'affet'],
  ihlas: ['ihlas', 'gosteris', 'hasbi', 'niyet'],
  iman: ['iman', 'kelime-i sehadet', 'tevhid'],
  takva: ['takva', 'helaller ve haramlar', 'helal lokma', 'kalb-i selim'],
  musibet: ['musibet', 'sabir', 'hastalik'],
  dua: ['dua', 'allahtan istemek', 'istiaze'],
  namaz: ['namaz', 'cemaat', 'mescid', 'abdest', 'ezan'],
  ene: ['kibir', 'buyukluk', 'gurur', 'bencil', 'nefis', 'tevazu', 'mutevazi'],
  aile: ['aile', 'karı-koca', 'kari-koca', 'cocuk', 'nikah', 'evlilik'],
  sukur: ['sukur', 'nimet', 'hamd', 'minnettar'],
  dunya: ['dunya', 'zenginlik', 'zuhd'],
  olum: ['olum', 'kabir', 'cenaze'],
  ahiret: ['ahiret', 'kiyamet', 'kabir', 'cennet'],
  genclik: ['genclik', 'genc', 'cocuk yetis'],
  adalet: ['adalet', 'zalim', 'hakki', 'kul hakki', 'mazlum'],
  marifet: ['allah tasavvuru', 'allaha iman', 'isimleri', 'ihsan'],
};

// Kelime basinda eslesme ('=' ile baslayan anahtar tam kelime olmali).
const eslesir = (metin, konu) => {
  const m = ' ' + sade(metin).replace(/[^a-z0-9çğıöşü. -]/g, ' ') + ' ';
  return (ANAHTAR[konu] || []).some((a) => {
    const tam = a.startsWith('=');
    const k = sade(tam ? a.slice(1) : a);
    return tam ? m.includes(' ' + k + ' ') : m.includes(' ' + k);
  });
};

// Gun indeksleri: hadis temasi konuyla eslesen gunler.
const gunler = (konu) => hadisler
  .map((h, i) => [h, i])
  .filter(([h]) => eslesir(h.tema, konu))
  .map(([, i]) => i);
// Kissa yalniz baslik ve etiketlerle eslesir (uzun metin yanlis eslesme yapar).
const kissaAday = (konu) => kissalar.filter((k) => eslesir(
  [k.baslik, (k.anahtarKelimeler || []).join(' ')].join(' '), konu));

const sayac = {};
const sec = (liste, anahtar) => {
  if (!liste.length) return null;
  const n = (sayac[anahtar] = (sayac[anahtar] ?? -1) + 1);
  return liste[n % liste.length];
};
// Kartta okunakli olsun: cok uzun hadis/ayetler sona birakilir.
const kisaOnce = (idx) => [...idx].sort((a, b) =>
  (hadisler[a].metin.length > 320) - (hadisler[b].metin.length > 320) || a - b);

const sonuc = {};
const istatistik = { ayetHadis: 0, ornek: 0 };
for (const d of dersler) {
  const konular = d.konular || [];
  let gun = null;
  for (const k of konular) {
    const g = kisaOnce(gunler(k));
    if (g.length) { gun = sec(g, 'h_' + k); break; }
  }
  if (gun == null) gun = sec(kisaOnce(gunler('iman')), 'h_iman');
  let kissa = null;
  for (const k of konular) {
    const aday = kissaAday(k);
    if (aday.length) { kissa = sec(aday, 'k_' + k); break; }
  }
  const a = ayetler[gun];
  const h = hadisler[gun];
  const ek = {
    tema: h.tema,
    ayet: { metin: a.meal, kaynak: a.etiket || a.kaynak },
    hadis: { metin: h.metin, kaynak: h.kaynak },
  };
  istatistik.ayetHadis++;
  if (kissa) {
    ek.ornek = {
      kissaId: kissa.id,
      kategori: kissa.kategori,
      baslik: kissa.baslik,
      ozet: kissa.onemliMesaj || kissa.giris,
    };
    istatistik.ornek++;
  }
  sonuc[d.id] = ek;
}
fs.writeFileSync(path.join(kok, 'assets/content/ders_ekleri.json'),
  JSON.stringify(sonuc, null, 1) + '\n');
console.log(`ders: ${dersler.length}, ayet+hadis: ${istatistik.ayetHadis}, ornek: ${istatistik.ornek}`);

// Konu ekleri: gunumuz insaninin durumu, cozum yollari, muvazeneler (55 konu).
const konuEkleri = {};
for (const f of fs.readdirSync(path.join(__dirname, 'konu_ekleri')).sort()) {
  Object.assign(konuEkleri,
    JSON.parse(fs.readFileSync(path.join(__dirname, 'konu_ekleri', f), 'utf8')));
}
const tumKonular = require('./konular.js').map((x) => x.id);
for (const [k, v] of Object.entries(konuEkleri)) {
  if (!v.durum || v.cozumler.length !== 3 || v.muvazeneler.length !== 3) {
    throw new Error('eksik konu eki: ' + k);
  }
}
{
  const eksik = tumKonular.filter((k) => !konuEkleri[k]);
  if (eksik.length) throw new Error('konu eki yok: ' + eksik.join(', '));
}
fs.writeFileSync(path.join(kok, 'assets/content/hakikat_konu_ekleri.json'),
  JSON.stringify(konuEkleri, null, 1) + '\n');
console.log(`konu ekleri: ${Object.keys(konuEkleri).length}`);
