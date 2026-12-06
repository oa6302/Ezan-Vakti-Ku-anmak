// Icerige gore konu atamasi (konular.js). Agirlikli anahtar kelime puani x IDF;
// elle duzeltmeler konu_duzeltme.json'dan ({"ders_001":["tefekkur","tevhid"], "rv:12":[...]}).
// Yazar: risale_dersleri.konular, risale_vecizeleri.konular, gunluk_risale.konular,
// gunluk_vecizeler.hakikatKonulari. node tooling/icerik/konu_ata.js [--rapor]
const fs = require('fs');
const K = require('./konular');
const DUZ = fs.existsSync(__dirname + '/konu_duzeltme.json') ? require('./konu_duzeltme.json') : {};
const yol = f => 'assets/content/' + f + '.json';
const oku = f => JSON.parse(fs.readFileSync(yol(f), 'utf8'));
const yaz = (f, d) => fs.writeFileSync(yol(f), JSON.stringify(d, null, 1) + '\n');
const RX = K.map(k => new RegExp(k.desen, 'giu'));
const say = (s, i) => ((s || '').match(RX[i]) || []).length;

// Eski 15 konudan yeni konulara (yalniz metinde izi varsa; yoksa ilki)
const ESKI = {
  iman: ['iman'], tevhid: ['tevhid'], esma: ['esma'], kuran: ['kuran'],
  nubuvvet: ['nubuvvet', 'peygamber'], ahiret: ['ahiret'], kader: ['kader'],
  ruhKalpNefis: ['ene'], insanKainat: ['tefekkur'], ibadet: ['ibadet'],
  sukurSabir: ['sukur', 'kader'], ihlasUhuvvet: ['ihlas', 'uhuvvet'],
  genclikAhlak: ['genclik', 'ahlak'], musibet: ['hastalik', 'musibet'],
  tabiat: ['tefekkur', 'rahmet'],
};
const KAT = {
  iman: 'iman', kuran: 'kuran', ahiret: 'ahiret', nefis: 'ene', kainat: 'tefekkur',
  ibadet: 'ibadet', risaleler: 'risaleNur', 'İman': 'iman', 'Dünya ve Hayat': 'dunya',
  Ahiret: 'ahiret', Hakikat: 'tefekkur', "Kur'an": 'kuran', Marifet: 'marifet',
  'İbadet': 'ibadet', 'Şükür ve Sabır': 'sukur', 'Kalp ve Nefis': 'ene', Ahlak: 'ahlak',
  Vecize: 'ahlak', 'Bilim ve Akıl': 'ilim', 'İnsan': 'tefekkur',
};
const id2i = Object.fromEntries(K.map((k, i) => [k.id, i]));

// alanlar: [[metin, agirlik]]; df: konu basina belge sayisi; N: belge sayisi
function puanla(alanlar, df, N) {
  return K.map((_, i) => {
    let p = 0;
    for (const [m, w] of alanlar) p += Math.min(say(m, i), 3) * w;
    return p * Math.log(1 + N / (1 + df[i]));
  });
}
function sec(p, { enAz = 1, enCok = 3, oran = 0.45 } = {}) {
  const sira = p.map((v, i) => [v, i]).filter(x => x[0] > 0).sort((a, b) => b[0] - a[0]);
  if (!sira.length) return [];
  const ust = sira[0][0];
  return sira.filter((x, j) => j < enAz || (j < enCok && x[0] >= ust * oran)).map(x => K[x[1]].id);
}
function dfHesapla(belgeler) {
  return K.map((_, i) => belgeler.filter(b => say(b, i) > 0).length);
}

// ── Dersler
const dersler = oku('risale_dersleri');
// Eski 15 konulu etiketler bir kez saklanir; tekrar calistirmada ayni sonuc.
const ESKI_DOSYA = __dirname + '/konu_eski.json';
if (!fs.existsSync(ESKI_DOSYA)) fs.writeFileSync(ESKI_DOSYA, JSON.stringify(Object.fromEntries(dersler.map(d => [d.id, d.konular || []]))) + '\n');
const ESKI_K = require(ESKI_DOSYA);
const dersMetni = d => [d.baslik, (d.kavramlar || []).join(' '), d.giris, d.risalePerspektifi, d.hikmet, d.ders, d.kendimize, d.hayat, d.tefekkurSorusu].join(' ');
const dfD = dfHesapla(dersler.map(dersMetni));
const dersPuan = dersler.map(d => {
  const p = puanla([[d.baslik, 8], [(d.kavramlar || []).join(' · '), 4], [d.ders + ' ' + d.hikmet, 2],
    [d.giris + ' ' + d.risalePerspektifi + ' ' + d.kendimize + ' ' + d.hayat + ' ' + d.tefekkurSorusu, 1]], dfD, dersler.length);
  const eski = (ESKI_K[d.id] || []).filter(k => ESKI[k]);
  for (const e of eski) {
    const hedef = ESKI[e].filter(n => p[id2i[n]] > 0);
    for (const n of (hedef.length ? hedef : [ESKI[e][0]])) p[id2i[n]] += 6;
  }
  if (KAT[d.kategori]) p[id2i[KAT[d.kategori]]] += 2;
  return p;
});
dersler.forEach((d, j) => {
  // ders_366+ konulari yazilirken elle verilir (ders365/ders_derle.js)
  d.konular = DUZ[d.id] || (+d.id.slice(5) > 365 ? d.konular : sec(dersPuan[j]));
});
// Her konuda en az bir ders: bos konuya en yuksek puanli dersi ekle
for (const [i, k] of K.entries()) {
  if (dersler.some(d => d.konular.includes(k.id))) continue;
  let en = -1, ep = 0;
  dersler.forEach((d, j) => { if (dersPuan[j][i] > ep && !DUZ[d.id]) { ep = dersPuan[j][i]; en = j; } });
  if (en >= 0) dersler[en].konular.push(k.id);
}


// gunluk_vecizeler.konular kaynak sitenin konu adlarini tasir: birebir ad veya takma ad.
const nor = s => s.toLocaleLowerCase('tr').replace(/[’'`]/g, '').replace(/â/g, 'a').replace(/î/g, 'i').replace(/û/g, 'u').replace(/[^a-zçğıöşü0-9]+/g, ' ').trim();
const ADLAR = new Map(K.map(k => [nor(k.tr), [k.id]]));
const TAKMA = {
  'İmanın Ehemmiyeti': ['iman'], 'İman ve Âhiret': ['iman', 'ahiret'], 'Ahlak ve Kişisel Gelişim': ['ahlak'],
  'Allah’ı Tanımak ve Sevmek': ['marifet'], 'Marifetullah ve Esmaü’l-Hüsna': ['marifet', 'esma'], 'Nefis Terbiyesi': ['ene'],
  'Risale-i Nur’a Özgü Konular': ['risaleNur'], 'Maddi Hayat ve Dünyaya Bakış': ['dunya'], 'Ölüm ve Hakikati': ['olum'],
  'Namazın Ehemmiyeti': ['namaz'], 'Ahiret İnancı': ['ahiret'], 'İhlâs ve Rıza-yı İlâhî': ['ihlas'],
  'Allah’ın Rahmeti, Sanatı, Saltanatı': ['rahmet'], 'Tevekkül': ['kader'], 'Musibetlere Bakış': ['musibet'], 'Tevhid': ['tevhid'],
  'Risale-i Nur Talebeliği': ['risaleNur'], 'İman Hakikatleri': ['iman'], 'Gurur, Kibir, Kendini Beğenmek': ['ene'],
  'Doğruluk, Sıdk, Yalan': ['sidk'], 'Kulluk Bilinci': ['ibadet'], 'İhlas': ['ihlas'], 'Acz ve Fakr': ['ibadet'],
  'Dünya Sevgisi ve Mahiyeti': ['dunya'], 'Deprem ve Afetler': ['musibet'], 'İman Hizmetinde Usûl ve Esaslar': ['hizmet'],
  'Hizmet-i İmâniye': ['hizmet'], 'Ebedi Hayat': ['ahiret'], 'Şükrün Önemi': ['sukur'], 'Kudret-i İlahiye': ['ilimKudret'],
  'Ahiret Bilinci': ['ahiret'], 'Hazreti Muhammed (ASM), Manevi Şahsiyeti, Salavat': ['peygamber'],
  'Dünya ve Ahiret Dengesi': ['dunya', 'ahiret'], 'Ene, Enaniyet, Benlik': ['ene'], 'Ebediyet': ['ahiret'],
  'Teslimiyet': ['kader'], 'Risale-i Nur': ['risaleNur'], 'Yaratılış Delilleri': ['tefekkur'], 'Yaratılış Gayesi': ['ibadet'],
  'İnsan Fıtratı': ['tefekkur'],
};
for (const [a, v] of Object.entries(TAKMA)) if (!ADLAR.has(nor(a))) ADLAR.set(nor(a), v);
function kaynakKonulari(liste) {
  const birebir = [], takma = [];
  for (const c of liste || []) {
    const v = ADLAR.get(nor(c));
    if (!v) continue;
    (K.some(k => nor(k.tr) === nor(c)) ? birebir : takma).push(...v);
  }
  let l = [...new Set([...birebir, ...takma])];
  if (l.length > 1) l = l.filter(k => k !== 'iman').concat(l.includes('iman') ? ['iman'] : []);
  return l.slice(0, 3);
}

// ── Kisa metinler
function kisa(dosya, alan, metin, ek) {
  const v = oku(dosya);
  const df = dfHesapla(v.map(metin));
  v.forEach((x, j) => {
    const p = puanla([[metin(x), 1], ...(ek ? ek(x) : [])], df, v.length);
    let k = DUZ[`${dosya}:${j}`] || (dosya === 'gunluk_vecizeler' && kaynakKonulari(x.konular).length ? kaynakKonulari(x.konular) : sec(p, { enCok: 3, oran: 0.5 }));
    if (!k.length && KAT[x.kategori]) k = [KAT[x.kategori]];
    if (!k.length) k = ['tefekkur'];
    x[alan] = k;
  });
  return v;
}
const rv = kisa('risale_vecizeleri', 'konular', x => x.latin, x => [[x.bolum, 0.5]]);
const gr = kisa('gunluk_risale', 'konular', x => x.latin, x => [[x.baslik + ' ' + x.bolum, 0.5]]);
const gv = kisa('gunluk_vecizeler', 'hakikatKonulari', x => x.latin,
  x => [[x.baslik, 2], [(x.konular || []).join(' · '), 1.5]]);

const rapor = {};
for (const [ad, v, a] of [['ders', dersler, 'konular'], ['rv', rv, 'konular'], ['gr', gr, 'konular'], ['gv', gv, 'hakikatKonulari']])
  for (const x of v) for (const k of x[a]) (rapor[k] ??= {})[ad] = (rapor[k][ad] || 0) + 1;
if (process.argv.includes('--rapor')) {
  for (const k of K) console.log(k.id.padEnd(15), JSON.stringify(rapor[k.id] || {}));
  process.exit(0);
}
yaz('risale_dersleri', dersler); yaz('risale_vecizeleri', rv); yaz('gunluk_risale', gr); yaz('gunluk_vecizeler', gv);
for (const k of K) console.log(k.id.padEnd(15), JSON.stringify(rapor[k.id] || {}));
