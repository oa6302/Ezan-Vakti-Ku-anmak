// Dua Hazinesi'nin bos koleksiyonlari (sahabe, alim, risale): tooling/icerik/dua_hazine_ek.json.
// Arapca kaynaktan AYNEN alinmistir (`dogrulama` alani: hadith-api nushasi ya da risale.online
// paragraf numarasi); anlam Arapca aslindan Turkceye aktarildi. Okunus kural tabanli
// (dua_okunus.js); Risale imlasindaki hemzesiz harekeli elif okunusta hemzeli okunur.
// node tooling/icerik/dua_hazine_ek.js assets/content/dua_hazinesi.json
const fs = require('fs');
const path = require('path');
const okunus = require('./dua_okunus');

const hazirla = (s) => s
  .replace(/\u0653/g, '')
  .replace(/ٰي(?=\s|$|[.،])/g, 'ٰى')
  .replace(/َي(?=\s|$|[.،])/g, 'َى')
  .replace(/اٰ/g, 'آ')
  .replace(/([\u0628-\u064A])ا([\u064E\u0650\u064F])/g, '$1$2ا')
  // Harf-i tarif "el-" hemzeli okunmaz: اَلذُّنُوبُ -> الذُّنُوبُ
  .replace(/(^|\s)اَ(?=ل(?![ً-ْ]))/g, '$1ا')
  .replace(/(^|\s|[\u064B-\u0652\u0670])ا([\u064E\u064F])(?!لل)/g, '$1أ$2')
  .replace(/(^|\s|[\u064B-\u0652\u0670])ا\u0650/g, '$1إ\u0650')
  .replace(/اْ/g, 'ا');
const oku = (ar) => {
  const o = okunus(hazirla(ar)).trim();
  return o.charAt(0).toLocaleUpperCase('tr-TR') + o.slice(1);
};

const yol = process.argv[2];
const ek = JSON.parse(fs.readFileSync(path.join(__dirname, 'dua_hazine_ek.json'), 'utf8'));
const hazine = JSON.parse(fs.readFileSync(yol, 'utf8'));
const idler = new Set(ek.map((d) => d.id));
const tut = hazine.filter((d) => !idler.has(d.id));
const yeni = ek.map(({ dogrulama, ...d }) => {
  const parcalar = (d.parcalar || [{ arapca: d.arapca, anlam: d.anlam }])
    .map((p) => ({ arapca: p.arapca, okunus: oku(p.arapca), anlam: p.anlam }));
  return {
    ...d,
    okunus: parcalar.map((p) => p.okunus).join(' '),
    hadisNo: d.hadisNo || '',
    parcalar,
  };
});
fs.writeFileSync(yol, JSON.stringify([...tut, ...yeni], null, 1) + '\n');
const say = {};
[...tut, ...yeni].forEach((d) => { say[d.koleksiyon] = (say[d.koleksiyon] || 0) + 1; });
console.log('ek', yeni.length, say);
