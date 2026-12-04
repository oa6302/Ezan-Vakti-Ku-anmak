// Dua Hazinesi'nin bos koleksiyonlari (sahabe, alim, risale): tooling/icerik/dua_hazine_ek.json.
// Arapca kaynaktan AYNEN alinmistir (`dogrulama` alani: hadith-api nushasi ya da risale.online
// paragraf numarasi); anlam Arapca aslindan Turkceye aktarildi. Okunus kural tabanli
// (dua_okunus.js); Risale imlasindaki hemzesiz harekeli elif okunusta hemzeli okunur.
// node tooling/icerik/dua_hazine_ek.js assets/content/dua_hazinesi.json
const fs = require('fs');
const path = require('path');
const oku = require('./dua_oku');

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
