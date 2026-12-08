// Gunun Vecizesi senkronu: risaletennur sitesindeki (Firestore "articles",
// status == published) vecizeleri ceker ve uygulama varliklarini yeniden uretir.
// Giris bilgisi gerekmez: site kurali yayimlanmis kayitlarin sorgulanmasina izin verir.
// node tooling/icerik/vecize_senkron.js            (proje kokunden)
// Sira: cek -> vecize_site_aktar -> makale5_derle -> vecize_bolum_ekle -> konu_ata
const fs = require('fs');
const os = require('os');
const path = require('path');
const { execFileSync } = require('child_process');

const PROJE = 'studio-6166519591-99889';
const URL = `https://firestore.googleapis.com/v1/projects/${PROJE}/databases/(default)/documents:runQuery`;
const SAYFA = 300;

// Firestore tipli degerini duz JSON'a cevirir.
function duz(v) {
  if (v == null) return null;
  if ('stringValue' in v) return v.stringValue;
  if ('integerValue' in v) return Number(v.integerValue);
  if ('doubleValue' in v) return v.doubleValue;
  if ('booleanValue' in v) return v.booleanValue;
  if ('timestampValue' in v) return Date.parse(v.timestampValue);
  if ('nullValue' in v) return null;
  if ('arrayValue' in v) return (v.arrayValue.values || []).map(duz);
  if ('mapValue' in v) {
    return Object.fromEntries(Object.entries(v.mapValue.fields || {}).map(([k, x]) => [k, duz(x)]));
  }
  return null;
}

async function cek() {
  const tum = [];
  let son = null;
  for (;;) {
    const q = {
      from: [{ collectionId: 'articles' }],
      where: { fieldFilter: { field: { fieldPath: 'status' }, op: 'EQUAL', value: { stringValue: 'published' } } },
      orderBy: [{ field: { fieldPath: '__name__' }, direction: 'ASCENDING' }],
      limit: SAYFA,
    };
    if (son) q.startAt = { values: [{ referenceValue: son }], before: false };
    const r = await fetch(URL, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ structuredQuery: q }),
    });
    if (!r.ok) throw new Error(`Firestore ${r.status}: ${(await r.text()).slice(0, 300)}`);
    const parca = (await r.json()).filter((x) => x.document);
    for (const { document: d } of parca) {
      tum.push({ ...duz({ mapValue: { fields: d.fields } }), id: d.name.split('/').pop() });
    }
    if (parca.length < SAYFA) break;
    son = parca[parca.length - 1].document.name;
  }
  return tum;
}

(async () => {
  const makaleler = await cek();
  if (makaleler.length < 100) throw new Error(`beklenmedik az kayit: ${makaleler.length}`);
  console.log('sitede yayimlanmis kayit:', makaleler.length);
  const dokum = path.join(os.tmpdir(), 'risaletennur_articles.json');
  fs.writeFileSync(dokum, JSON.stringify(makaleler));
  const calistir = (...a) => execFileSync(process.execPath, a, { stdio: 'inherit' });
  const vecizeler = 'assets/content/gunluk_vecizeler.json';
  calistir('tooling/icerik/vecize_site_aktar.js', dokum, vecizeler);
  calistir('tooling/icerik/makale5/makale5_derle.js');
  calistir('tooling/icerik/vecize_bolum_ekle.js', vecizeler);
  // konu_ata tum varliklari yeniden puanlar; senkron yalniz vecizeleri degistirir.
  const koru = ['risale_dersleri', 'risale_vecizeleri', 'gunluk_risale']
    .map((f) => `assets/content/${f}.json`);
  const yedek = koru.map((f) => fs.readFileSync(f));
  calistir('tooling/icerik/konu_ata.js');
  koru.forEach((f, i) => fs.writeFileSync(f, yedek[i]));
})().catch((e) => {
  console.error(e.message);
  process.exit(1);
});
