// Dua Hazinesi koleksiyonlari: dogrulanmis hadis dualari (Arapca + okunus + anlam,
// gunluk_dualar.json Parti 8 ve anlam duzeltmesi) konusuna gore koleksiyonlara dagitilir.
// Kur'an dualari zaten hazinede (dua_k001-k110); tekrar eklenmez. Yeni metin uretilmez.
// node tooling/icerik/dua_hazine_dagit.js tooling/icerik/dua365/dogrulanmis_hadis_dualari_2026-12-04.json assets/content/dua_hazinesi.json
const fs = require('fs');
const [, , kaynakYol, hazineYol] = process.argv;

const KOLEKSIYON = {
  salavat: ['Salavat'],
  zikir: ['Tesbih', 'Tevhid Zikri', 'Hamd ve Şükür', 'Meclis Kefâreti', "Seyyidü'l-İstiğfâr", 'İsm-i Âzam ile'],
  gunluk: ['Sabah', 'Akşam', 'Uyku', 'Yatarken', 'Yatarken ve Uyanırken', 'Yolculuk', 'Yolculuğa Çıkana',
    'Ev', 'Ev Sahibine', 'Yeni Elbise', 'Süt İçerken', 'Helâya Girerken', 'Abdest', 'Mescid', 'Hilâl',
    'Oruç', 'Kadir Gecesi', 'Telbiye', 'Yağmur', 'Yağmur ve Rüzgâr', 'Namaz', 'İmam ve Müezzin',
    'Cenaze', 'Kabir', 'Vefat Edenler', 'Çocuk', 'Rahmân Sûresi Okunurken', 'Ümmet İçin Bereket'],
  ihtiyac: ['Şifa', 'Sıkıntı', 'Musibet', 'Sabır', 'Rızık', 'Helal Rızık', 'Âfiyet', 'Korunma', 'Tevekkül', 'Sığınma'],
};
// Herkesin bildigi namaz ve ibadet dualari "Mesur Dualar"a; sahabinin kendi sozu "Sahabe"ye
// (kaynak = hadis numarasi; metin degismez, yalniz koleksiyon ve baslik).
const TASI = {
  'Ebû Dâvûd, 776': { koleksiyon: 'meshur', baslik: 'Sübhâneke' },
  'Buhârî, 6230': { koleksiyon: 'meshur', baslik: 'Ettehiyyâtü (Teşehhüd)' },
  'Tirmizî, 464': { koleksiyon: 'meshur', baslik: "Vitir Kunutu (Hz. Hasan'a öğretilen)" },
  'Tirmizî, 3393': { koleksiyon: 'meshur', baslik: "Seyyidü'l-İstiğfâr" },
  'Ebû Dâvûd, 1512': { koleksiyon: 'meshur', baslik: "Allâhümme Ente's-Selâm" },
  'Buhârî, 614': { koleksiyon: 'meshur', baslik: 'Ezan Duası (Vesîle Duası)' },
  'Ebû Dâvûd, 1519': { koleksiyon: 'meshur', baslik: 'Rabbenâ Âtinâ' },
  'Tirmizî, 3513': { koleksiyon: 'meshur', baslik: 'Kadir Gecesi Duası' },
  'İbn Mâce, 3074': { koleksiyon: 'meshur', baslik: 'Telbiye' },
  'Ebû Dâvûd, 2599': { koleksiyon: 'meshur', baslik: 'Binek ve Yolculuk Duası' },
  'Ebû Dâvûd, 773': { koleksiyon: 'sahabe', sinif: 'sahabe', baslik: "Rifâa b. Râfi'in Hamdi" },
};
const koleksiyonu = (kategori) =>
  Object.entries(KOLEKSIYON).find(([, l]) => l.includes(kategori))?.[0] ?? 'peygamber';

const harf = (s) => (s || '').replace(/[^ء-ي]/g, '');
const hazine = JSON.parse(fs.readFileSync(hazineYol, 'utf8'));
const tut = hazine.filter((d) => !/^dua_[hsar]\d/.test(String(d.id)));
const var_ = new Set(tut.map((d) => harf(d.arapca)).filter(Boolean));

const yeni = [];
for (const d of JSON.parse(fs.readFileSync(kaynakYol, 'utf8'))) {
  if (/quran\.com|index365/.test(d.metinKaynagi || '') && !/hadith-api/.test(d.metinKaynagi || '')) continue;
  if (!d.arapca || var_.has(harf(d.arapca))) continue;
  var_.add(harf(d.arapca));
  yeni.push({
    id: `dua_h${String(yeni.length + 1).padStart(3, '0')}`,
    koleksiyon: TASI[d.kaynak]?.koleksiyon ?? koleksiyonu(d.kategori),
    sinif: TASI[d.kaynak]?.sinif ?? (/sahih/i.test(d.sihhat || '') ? 'sahihHadis' : 'hadis'),
    baslik: TASI[d.kaynak]?.baslik ?? d.baslik,
    arapca: d.arapca,
    okunus: d.okunus,
    anlam: d.anlam,
    kaynak: d.kaynak,
    // Kaynak "Kitap, hadis no" bicimindedir (hadith-api numarasi)
    hadisNo: d.kaynak,
    sihhat: d.sihhat || '',
    aciklama: '',
    // Ezber: dua tek parca (okunus kelime kelime hizalanmadigi icin bolunmez)
    parcalar: [{ arapca: d.arapca, okunus: d.okunus, anlam: d.anlam }],
  });
}
fs.writeFileSync(hazineYol, JSON.stringify([...tut, ...yeni], null, 1) + '\n');
const say = {};
[...tut, ...yeni].forEach((d) => { say[d.koleksiyon] = (say[d.koleksiyon] || 0) + 1; });
console.log('eklenen', yeni.length, say);
