// risaletennur sitesinde (Firestore "articles") birebir ayni vecize kopyalarini siler.
// 3 tam kopya (Turkce, Osmanlica, baslik, makale ayni) ve Turkce + Osmanlicasi ayni
// 4 kopya silinir; her grupta asil kayit kalir. Silmeden once kopya yedeklenir ve yeniden karsilastirilir.
//
// Kurulum (bir kez):  npm install firebase-admin
// Deneme (silmez):    node vecize_tekrar_sil.js <servis-hesabi.json>
// Silme:              node vecize_tekrar_sil.js <servis-hesabi.json> --sil
//
// Servis hesabi dosyasi: Firebase Console > Proje ayarlari > Hizmet hesaplari >
// "Yeni ozel anahtar olustur". Bu dosyayi kimseyle paylasmayin, depoya eklemeyin.
const fs = require('fs');
const path = require('path');
const admin = require('firebase-admin');

// [silinecek kopya, kalacak asil, karsilastirilacak alanlar]
const TAM = ['prompt', 'ottomanContent', 'title', 'content'];
// Turkce ve Osmanlica metni ayni, basligi/makalesi farkli kopyalar (kullanici istegiyle)
const METIN = ['prompt', 'ottomanContent'];
const KOPYALAR = [
  ['HudizDUwdCu0EKBd93LG', 'pLQnK0n0Mny8F5n8f2UX', TAM],
  ['V0Cz1n9TMQqQ7kWEFZ5s', 's2KjKx7fE04JvZDUgnYd', TAM],
  ['xmJYHrY8Hn3dKhDJAyyR', 's2KjKx7fE04JvZDUgnYd', TAM],
  ['1IGUIMSL8wob9XoP38M1', 'LWLM7gFVoJtj2FZKHqsc', METIN],
  ['kBdwSjEEMSOQIV3FOvse', 'CWcNWRYPs2JnbvF1i7Jj', METIN],
  ['vuE7lhMUfpzIemvCTudV', 'MyL4lgyenJEbgbyBbw4j', METIN],
  ['fvSDOWhT28CB3GVky24c', 'PxqrnL2ez9mr4JqgSDuz', METIN],
];

const [, , anahtar, bayrak] = process.argv;
if (!anahtar) {
  console.error('Kullanim: node vecize_tekrar_sil.js <servis-hesabi.json> [--sil]');
  process.exit(1);
}
const sil = bayrak === '--sil';
admin.initializeApp({ credential: admin.credential.cert(require(path.resolve(anahtar))) });
const db = admin.firestore();
const temiz = (s) => (s || '').replace(/\s+/g, ' ').trim();
const ayni = (a, b, alanlar) => alanlar.every((k) => temiz(a[k]) === temiz(b[k]));

(async () => {
  const yedek = {};
  for (const [kopyaId, asilId, alanlar] of KOPYALAR) {
    const [kopya, asil] = await Promise.all([
      db.collection('articles').doc(kopyaId).get(),
      db.collection('articles').doc(asilId).get(),
    ]);
    if (!kopya.exists) { console.log('ATLA (zaten yok):', kopyaId); continue; }
    if (!asil.exists) { console.log('ATLA (asil kayit yok, silinmedi):', kopyaId); continue; }
    if (!ayni(kopya.data(), asil.data(), alanlar)) { console.log('ATLA (artik ayni degil):', kopyaId); continue; }
    yedek[kopyaId] = kopya.data();
    console.log(sil ? 'SILINIYOR:' : 'SILINECEK:', kopyaId, '| kalan:', asilId, '|', temiz(kopya.data().title).slice(0, 60));
  }
  const dosya = `vecize_yedek_${Date.now()}.json`;
  fs.writeFileSync(dosya, JSON.stringify(yedek, null, 1));
  console.log('Yedek:', dosya);
  if (!sil) { console.log('Deneme modu: hicbir sey silinmedi. Silmek icin sonuna --sil ekleyin.'); return; }
  for (const id of Object.keys(yedek)) await db.collection('articles').doc(id).delete();
  console.log('Silinen:', Object.keys(yedek).length);
})().catch((e) => { console.error(e.message); process.exit(1); });
