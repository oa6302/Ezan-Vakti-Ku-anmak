// Dart karsiligi (lib/data/vecize_makale_ayikla.dart) icin karsilastirma verisi.
// node tooling/icerik/vecize_makale_ornek.js <articles.json> <cikti.json> [--tum]
// Varsayilan: her bicimden kucuk ornekler (test/veri/). --tum: hepsi (yerel denetim).
const fs = require('fs');
const { vecizeMakalesi } = require('./vecize_makale.js');
const { temiz, eserBolum, kategori } = require('./vecize_site_aktar.js');

const [, , girdi, cikti, tum] = process.argv;
const kayitlar = JSON.parse(fs.readFileSync(girdi, 'utf8'))
  .filter((a) => a.status === 'published' && (a.prompt || '').trim());
const bicim = (h) => (/REELS KART/i.test(h) ? 'reels'
  : /<div class="card">/i.test(h) && /class="number"/.test(h) ? 'kart' : 'genel');
let secim = kayitlar;
if (!tum) {
  const kucuk = [...kayitlar].sort((x, y) => (x.content || '').length - (y.content || '').length);
  secim = ['reels', 'kart', 'genel'].flatMap((b) => kucuk.filter((a) => bicim(a.content || '') === b).slice(0, 3));
  secim.push({ ...kayitlar[0], content: '' });
}
const ornekler = secim.map((a) => {
  const v = { baslik: temiz(a.title), kategori: kategori(a) };
  return {
    html: a.content || '',
    title: a.title || '',
    source: a.source || '',
    categories: a.categories || [],
    beklenen: { ...v, ...eserBolum(a.source), makale: vecizeMakalesi(a.content, v) },
  };
});
fs.writeFileSync(cikti, JSON.stringify(ornekler) + '\n');
console.log('ornek', ornekler.length, Object.entries(ornekler.reduce((m, o) => ((m[bicim(o.html)] = (m[bicim(o.html)] || 0) + 1), m), {})));
