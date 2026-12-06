// Konu icin alinti adaylari: ham havuzdaki (risale.online, aynen) paragraflardan
// konu deseniyle eslesen, henuz hicbir derste alintilanmamis cumleler.
// node tooling/icerik/ders365/aday.js <ham_havuz.json> <konuId> [adet=12] [ekDesen]
const fs = require('fs');
const path = require('path');
const K = require('../konular');
const [hamYol, konu, adet = 12, ek] = process.argv.slice(2);
const k = K.find(x => x.id === konu);
if (!k) throw new Error('konu yok: ' + konu);
const rx = new RegExp(ek || k.desen, 'iu');
const ham = JSON.parse(fs.readFileSync(hamYol, 'utf8'));
const dersler = JSON.parse(fs.readFileSync(path.join(__dirname, '../../../assets/content/risale_dersleri.json'), 'utf8'));
const kullanilan = dersler.flatMap(d => [...d.risalePerspektifi.matchAll(/“([^”]+)”/g)].map(m => m[1]));
// Lahika/ozel mektup, mudafaa ve yabanci feylesof nakilleri disarida
const YASAK = /(kardeşlerim|kardeşim|üstâd|said|talebe|şâkird|mahkeme|hapis|zindan|müdâfaa|ecnebî feylesof|efendi)/i;
const KOTU_BAS = /^(ve|fakat|lâkin|çünki|çünkü|demek|hem|belki|madem|mâdem|meselâ|hattâ|yani|sonra|şimdi|bu|şu|o|onun|bunun|ondan|bundan|zîrâ|ise|eğer|amma|ama)\s/i;
const ARAP = /[؀-ۿ]/;
const say = {};
const out = [];
for (const p of ham) {
  if (/fihrist|hâşiye|lâhika|müdâfaa/i.test(p.bolum)) continue;
  for (const c of p.latin.match(/[^.!?]+[.!?]+/g) || []) {
    const s = c.trim();
    if (s.length < 60 || s.length > 330 || ARAP.test(s) || !rx.test(s)) continue;
    if (YASAK.test(s) || KOTU_BAS.test(s) || !/^[A-ZÇĞİÖŞÜÂÎÛ“"]/.test(s)) continue;
    if (kullanilan.some(u => u.includes(s) || s.includes(u))) continue;
    const anahtar = p.eser + p.bolum;
    if ((say[anahtar] = (say[anahtar] || 0) + 1) > 2) continue;
    out.push(`[${p.eser} · ${p.bolum.slice(0, 50)}] ${s}`);
  }
}
console.log(`${k.tr}: ${out.length} aday`);
console.log(out.slice(0, +adet).join('\n'));
