// konular.js -> Dart enum (hakikat.dart), konuAdi (hakikat_ortak.dart), arb adlari.
// node tooling/icerik/konu_uret.js && flutter gen-l10n
const fs = require('fs');
const K = require('./konular');
const ad = id => 'hkKonu' + id[0].toUpperCase() + id.slice(1);

function degistir(dosya, bas, son, yeni) {
  const s = fs.readFileSync(dosya, 'utf8');
  const i = s.indexOf(bas), j = s.indexOf(son, i);
  if (i < 0 || j < 0) throw new Error('isaret yok: ' + dosya);
  fs.writeFileSync(dosya, s.slice(0, i + bas.length) + yeni + s.slice(j));
}

degistir('lib/data/hakikat.dart', '// KONULAR-BAS (tooling/icerik/konu_uret.js)\n', '  // KONULAR-SON',
  K.map(k => `  ${k.id}(Icons.${k.ikon},\n      r'${k.desen}'),\n`).join('').replace(/,\n$/, ';\n'));

degistir('lib/features/hazine/hakikat/hakikat_ortak.dart', '=> switch (k) {\n', '    };',
  K.map(k => `      HakikatKonusu.${k.id} => t.${ad(k.id)},\n`).join(''));

for (const dil of ['tr', 'en', 'ar']) {
  const f = `lib/l10n/app_${dil}.arb`;
  const j = JSON.parse(fs.readFileSync(f, 'utf8'));
  const out = {};
  for (const [a, v] of Object.entries(j)) {
    if (/^@?hkKonu[A-Z]/.test(a) && !['hkKonular', 'hkKonuBos'].includes(a)) continue; // eski konu adlari
    out[a] = v;
    if (a === 'hkKonuBos') for (const k of K) out[ad(k.id)] = k[dil];
  }
  fs.writeFileSync(f, JSON.stringify(out, null, 2) + '\n');
}
console.log(K.length + ' konu uretildi');
