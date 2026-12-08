// Diyanet meali (api.quran.com ceviri 77) -> meal_diyanet.json (makale kartlarinin ayet kaynagi).
// Indirme: https://api.quran.com/api/v4/quran/translations/77 ve /api/v4/chapters?language=tr
// node tooling/icerik/makale5/meal_hazirla.js d77.json sure.json
const fs = require('fs');
const path = require('path');

// "tanrı" -> "ilâh" (ekler ses uyumuyla): tanrısı->ilâhı, tanrına->ilâhına, tanrıdır->ilâhtır
const ilahYap = (t) => t.replace(/(T|t)anrı([a-zçğıöşü]*)/g, (_, b, ek) => {
  if (ek.startsWith('ça')) ek = 'e' + ek.slice(2).replace(/a/g, 'e'); // tanrıçalara -> ilâhelere
  else if (ek.startsWith('nın')) ek = ek.slice(1); // tanrının -> ilâhın
  else if (/^[ys]/.test(ek)) ek = ek.slice(1);
  else if (ek.startsWith('d')) ek = 't' + ek.slice(1);
  else if (/^[nm]/.test(ek)) ek = 'ı' + ek;
  return (b === 'T' ? 'İ' : 'i') + 'lâh' + ek;
});

const [, , mealYol, sureYol] = process.argv;
const ceviri = JSON.parse(fs.readFileSync(mealYol, 'utf8')).translations;
const sureler = JSON.parse(fs.readFileSync(sureYol, 'utf8')).chapters;
if (ceviri.length !== 6236 || sureler.length !== 114) throw new Error('eksik veri');
let i = 0;
const cikti = sureler.map((s) => ({
  ad: s.translated_name.name,
  ayetler: Array.from({ length: s.verses_count }, () =>
    ilahYap(ceviri[i++].text.replace(/&quot;/g, '"').replace(/\s+/g, ' ').trim())),
}));
fs.writeFileSync(path.join(__dirname, 'meal_diyanet.json'), JSON.stringify(cikti) + '\n');
console.log('sure', cikti.length, 'ayet', i);
