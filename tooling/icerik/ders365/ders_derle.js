// Yeni Hakikat dersleri (ders_366+): parti_NN.json kisa yazimindan risale_dersleri.json'a.
// Dogrulama: ayet alintilari Diyanet mealinde, hadis alintilari gunluk_hadisler'de,
// Risale alintilari dogrulanmis havuzda (risale_vecizeleri, gunluk_risale,
// risale_alinti_havuzu veya risale.online ham havuzu) AYNEN; govde 2800-3200; dua hazineden.
// Ham havuzdan alintilanan paragraflar risale_alinti_havuzu.json'a (konulariyla) eklenir.
// node tooling/icerik/ders365/ders_derle.js <ham_havuz.json> [parti_NN.json ...]
//
// Parti kaydi: {id, konular, kat, b, g, a, r, k, h, ke, hy, d, t, du, kv, ky, s:[[soru,[secenek],dogruIdx]], dy:[[ifade,bool]]}
const fs = require('fs');
const path = require('path');
const KOK = path.join(__dirname, '../../..');
const yol = f => path.join(KOK, 'assets/content', f + '.json');
const oku = f => JSON.parse(fs.readFileSync(yol(f), 'utf8'));
const yaz = (f, d) => fs.writeFileSync(yol(f), JSON.stringify(d, null, 1) + '\n');
const KONU = new Set(require('../konular').map(k => k.id));
const KAT = new Set(['iman', 'kuran', 'ahiret', 'nefis', 'kainat', 'ibadet', 'risaleler']);
const meal = require('../makale5/meal_diyanet.json');
const hadis = oku('gunluk_hadisler').map(h => h.metin + ' ' + (h.raviliMetin || ''));
const dualar = Object.fromEntries(oku('dua_hazinesi').map(d => [d.id.replace(/^dua_/, ''), d]));

const [hamYol, ...partiler] = process.argv.slice(2);
const ham = JSON.parse(fs.readFileSync(hamYol, 'utf8'));
const ALINTI = 'risale_alinti_havuzu';
const havuz = fs.existsSync(yol(ALINTI)) ? oku(ALINTI) : [];
const dogrulanmis = [...oku('risale_vecizeleri'), ...oku('gunluk_risale'), ...havuz].map(x => x.latin);

const tirnak = s => [...(s || '').matchAll(/“([^”]+)”/g)].map(m => m[1]);
const nor = s => s.replace(/[‘’]/g, '"').replace(/\s+/g, ' ');
function ayetMetni(ky) {
  const out = [];
  for (const k of ky) {
    const m = k.match(/(\d+)\/(\d+)(?:-(\d+))?$/);
    if (!m || k.includes('Said Nursî')) continue;
    const s = meal[+m[1] - 1];
    for (let a = +m[2]; a <= +(m[3] || m[2]); a++) out.push(s.ayetler[a - 1]);
  }
  return nor(out.join(' '));
}

const dersler = oku('risale_dersleri');
const hatalar = [];
let yeni = 0;
for (const p of partiler) {
  for (const x of JSON.parse(fs.readFileSync(p, 'utf8'))) {
    const h = m => hatalar.push(`${x.id}: ${m}`);
    const du = dualar[x.du];
    if (!du) h('dua yok ' + x.du);
    for (const k of x.konular) if (!KONU.has(k)) h('konu ' + k);
    if (!KAT.has(x.kat)) h('kategori ' + x.kat);
    const am = ayetMetni(x.ky);
    for (const q of tirnak(x.a)) {
      const n = nor(q);
      if (!am.includes(n) && !hadis.some(t => nor(t).includes(n))) h('ayet/hadis alintisi yok: ' + q.slice(0, 70));
    }
    for (const q of tirnak(x.r)) {
      const tekrar = dersler.find(y => y.id !== x.id && tirnak(y.risalePerspektifi).some(u => u.includes(q) || q.includes(u)));
      if (tekrar) h('alinti ' + tekrar.id + ' dersinde kullanilmis: ' + q.slice(0, 50));
      if (dogrulanmis.some(t => t.includes(q))) continue;
      const par = ham.find(t => t.latin.includes(q));
      if (!par) { h('risale alintisi yok: ' + q.slice(0, 70)); continue; }
      if (!havuz.some(t => t.latin === par.latin)) {
        havuz.push({ eser: par.eser, bolum: par.bolum, latin: par.latin, osmanlica: par.osmanlica, konular: x.konular });
        dogrulanmis.push(par.latin);
      }
    }
    if (!tirnak(x.r).length) h('risale alintisi yok (tirnak)');
    if (!x.ky.some(k => k.includes('Said Nursî'))) h('kaynakta Said Nursî yok');
    if (!x.t.trim().endsWith('?')) h('tefekkur sorusu ? ile bitmeli');
    if ((x.s || []).length + (x.dy || []).length < 3) h('sinav < 3');
    for (const s of x.s || []) if (!(s[2] >= 0 && s[2] < s[1].length)) h('sinav dogru indeksi');
    const d = {
      id: x.id, kategori: x.kat, baslik: x.b, giris: x.g, aciklama: x.a, risalePerspektifi: x.r,
      kainattanDelil: x.k, hikmet: x.h, kendimize: x.ke, hayat: x.hy, ders: x.d, tefekkurSorusu: x.t,
      dua: du ? { arapca: du.arapca, okunus: du.okunus, anlam: du.anlam, kaynak: du.kaynak } : {},
      konular: x.konular, kavramlar: x.kv, kaynaklar: x.ky,
      sinav: (x.s || []).map(([soru, secenekler, dogru]) => ({ soru, secenekler, dogru })),
      dogruYanlis: (x.dy || []).map(([ifade, dogru]) => ({ ifade, dogru })),
    };
    const govde = [d.giris, d.aciklama, d.risalePerspektifi, d.kainattanDelil, d.hikmet, d.kendimize, d.hayat, d.ders, d.tefekkurSorusu].join('\n').length;
    if (govde < 2800 || govde > 3200) h('govde ' + govde);
    const i = dersler.findIndex(y => y.id === x.id);
    if (i >= 0) dersler[i] = d; else { dersler.push(d); yeni++; }
  }
}
if (hatalar.length) { console.log(hatalar.join('\n')); process.exit(1); }
dersler.sort((a, b) => a.id.localeCompare(b.id));
yaz('risale_dersleri', dersler);
yaz(ALINTI, havuz);
console.log(`ders: ${dersler.length} (yeni ${yeni}), alinti havuzu: ${havuz.length}`);
