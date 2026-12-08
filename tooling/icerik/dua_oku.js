// Dua okunuşu: dua_okunus.js'e Risale/Osmanlı imlasını hazırlayıp verir.
// Risale imlasındaki hemzesiz harekeli elif okunuşta hemzeli okunur.
const okunus = require('./dua_okunus');

const hazirla = (s) => s
  .replace(/ٓ/g, '')
  .replace(/ٰي(?=\s|$|[.،])/g, 'ٰى')
  .replace(/َي(?=\s|$|[.،])/g, 'َى')
  .replace(/اٰ/g, 'آ')
  .replace(/([ب-ي])ا([َُِ])/g, '$1$2ا')
  // Harf-i tarif "el-" hemzeli okunmaz: اَلذُّنُوبُ -> الذُّنُوبُ
  .replace(/(^|\s)اَ(?=ل(?![ً-ْ]))/g, '$1ا')
  .replace(/(^|\s|[ً-ْٰ])ا([َُ])(?!لل)/g, '$1أ$2')
  .replace(/(^|\s|[ً-ْٰ])اِ/g, '$1إِ')
  .replace(/اْ/g, 'ا');

module.exports = (ar) => {
  const o = okunus(hazirla(ar)).trim();
  return o.charAt(0).toLocaleUpperCase('tr-TR') + o.slice(1);
};
