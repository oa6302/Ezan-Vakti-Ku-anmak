// Elmalili Hamdi Yazir sadelestirilmis meali (fawazahmed0/quran-api: tur-elmallsadelesti1).
// Kullanim: const {meal, ilahYap} = require('./meal_elmalili.js')(jsonYolu)
// - meal('2:255') veya meal('14:24-25') -> metin
// - Allah icin ve ilahlik anlaminda gecen "tanri" kelimeleri "ilâh" yapilir (ifade birligi).
const fs = require('fs');
const ESLEME = {
  'tanrı': 'ilâh', 'Tanrı': 'İlâh', 'tanrısı': 'ilâhı', 'Tanrısı': 'İlâhı',
  'tanrısına': 'ilâhına', 'tanrıya': 'ilâha', 'Tanrıya': 'İlâha', 'tanrıyı': 'ilâhı',
  'tanrının': 'ilâhın', 'tanrıdır': 'ilâhtır', 'tanrıdan': 'ilâhtan',
  'tanrınız': 'ilâhınız', 'tanrınızın': 'ilâhınızın', 'tanrımız': 'ilâhımız',
  'tanrılar': 'ilâhlar', 'Tanrılar': 'İlâhlar', 'tanrıları': 'ilâhları',
  'tanrılardan': 'ilâhlardan', 'tanrılara': 'ilâhlara', 'tanrılarımız': 'ilâhlarımız',
  'tanrılarımızdan': 'ilâhlarımızdan', 'tanrılarımıza': 'ilâhlarımıza',
  'Tanrılarımıza': 'İlâhlarımıza', 'tanrılarımızı': 'ilâhlarımızı',
  'tanrılarınıza': 'ilâhlarınıza', 'tanrılarınızı': 'ilâhlarınızı',
  'Tanrınız': 'İlâhınız', 'Tanrıdır': 'İlâhtır',
};
function ilahYap(t) {
  return t.replace(/[Tt]anr[ıi][a-zçğıöşüâî]*/g, (w) => {
    const r = ESLEME[w.replace(/i$/, 'ı')] ?? ESLEME[w];
    if (!r) throw new Error('Esleme yok: ' + w);
    return r;
  });
}
module.exports = (yol) => {
  const q = JSON.parse(fs.readFileSync(yol, 'utf8')).quran;
  const m = new Map(q.map((x) => [x.chapter + ':' + x.verse, x.text]));
  const temiz = (s) => ilahYap(s.replace(/´/g, "'").replace(/\s+/g, ' ').trim());
  function meal(anahtar) {
    const [c, v] = anahtar.split(':');
    const [a, b] = v.split('-').map(Number);
    const parca = [];
    for (let i = a; i <= (b || a); i++) {
      const t = m.get(c + ':' + i);
      if (t == null) throw new Error('Ayet yok: ' + c + ':' + i);
      parca.push(t);
    }
    let s = temiz(parca.join(' '));
    if (!/[.!?»”"]$/.test(s)) s += '.';
    return s;
  }
  return { meal, ilahYap };
};
module.exports.ilahYap = ilahYap;
