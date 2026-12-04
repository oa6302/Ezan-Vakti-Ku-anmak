// risaletennur sitesinde (Firestore "articles") tekrar eden vecize kopyalarini siler.
// 3 tam kopya (Turkce, Osmanlica, baslik, makale ayni) ve Turkce + Osmanlicasi ayni
// 4 kopya ve yalniz Turkcesi ayni 40 kopya silinir (47); her grupta asil kayit
// (begenisi en cok, esitse en eski) kalir. Silmeden once kopya yedeklenir ve yeniden karsilastirilir.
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
// Yalniz Turkce metni ayni, Osmanlicasi/makalesi farkli kopyalar (kullanici istegiyle)
const TURKCE = ['prompt'];
const KOPYALAR = [
  ['HudizDUwdCu0EKBd93LG', 'pLQnK0n0Mny8F5n8f2UX', TAM],
  ['V0Cz1n9TMQqQ7kWEFZ5s', 's2KjKx7fE04JvZDUgnYd', TAM],
  ['xmJYHrY8Hn3dKhDJAyyR', 's2KjKx7fE04JvZDUgnYd', TAM],
  ['1IGUIMSL8wob9XoP38M1', 'LWLM7gFVoJtj2FZKHqsc', METIN],
  ['kBdwSjEEMSOQIV3FOvse', 'CWcNWRYPs2JnbvF1i7Jj', METIN],
  ['vuE7lhMUfpzIemvCTudV', 'MyL4lgyenJEbgbyBbw4j', METIN],
  ['fvSDOWhT28CB3GVky24c', 'PxqrnL2ez9mr4JqgSDuz', METIN],
  ['0dlSGKoF58SeOovAgLk7', 'l1SkJle68Qhm5MhsrMj7', TURKCE],
  ['ZxYDUldtHlMo4eEY94iv', 'HSAfXnjBftD8BDMSFyDd', TURKCE],
  ['0jMOgVgaFZh0HzHNWSzY', 'HSAfXnjBftD8BDMSFyDd', TURKCE],
  ['9IerbP8PIuKfsY4MZssE', '0oIylj2B36fz7IImUMLH', TURKCE],
  ['oAMB22qkJlMpVmBj15c0', '4CgkJLArD8IVG6UUMHFY', TURKCE],
  ['Hn6I3dmPjr8jGKTTQwSB', 'BuRnt6VXrArOA5zZKhex', TURKCE],
  ['Xgng3iY2p1fpXjK1rhvw', 'BuRnt6VXrArOA5zZKhex', TURKCE],
  ['4MBELm61QsLoexBmUpR2', 'BuRnt6VXrArOA5zZKhex', TURKCE],
  ['52MkeuE70kkkG5tPipKh', 'XV7wCs5bMbEdmpF7vRWi', TURKCE],
  ['QCNiRCOdFPphNVw7crIS', '6jWrjGHWFMypKqLtZTLm', TURKCE],
  ['7VEAQn8SaEt30Pro0yqF', 'v1FNIHXCd2ZEKJ3k14Ej', TURKCE],
  ['b9M04QgAPUbkDbGdWTcp', 'zE4n8DXPxO9VjJ6d149U', TURKCE],
  ['7ytcpDEGmSh4IBE5AJTh', 'zE4n8DXPxO9VjJ6d149U', TURKCE],
  ['9ScNlXgyqsYS1M92pqM3', 'CWcNWRYPs2JnbvF1i7Jj', TURKCE],
  ['njEBZF7XdhZM3uZ2zpvi', 'ABNhviu6aDdK5ZB3LOX6', TURKCE],
  ['BcQGemZWTyUBqPF0CbIJ', 'w6qgVFc6Hq8MlS2T7Rza', TURKCE],
  ['ESq7mswjIz7pl6MMtalO', 'w6qgVFc6Hq8MlS2T7Rza', TURKCE],
  ['CFxizwDma6DpYy4DnsPk', 'MGydIrCgWH5lTB4PgjR0', TURKCE],
  ['CQnZN7McgbEzybPsXoAL', 'ioiZdh2gSbsMeFgqZpQl', TURKCE],
  ['mMsF2iDkIxBNrmkixbiC', 'DXWDRnbDvZu8SsQZkOEV', TURKCE],
  ['hzXdewannJNuOVcJAmaj', 'DXWDRnbDvZu8SsQZkOEV', TURKCE],
  ['qI1GiZs1np4aP383E3xL', 'FcpncWmrzNR0VGLy5I7H', TURKCE],
  ['oI5NGovmGb26r2C8aQTy', 'FcpncWmrzNR0VGLy5I7H', TURKCE],
  ['dOJKeyBphp4AASXT5mUY', 'GghE0Up0ZlFghdG4VKNQ', TURKCE],
  ['L3QK1pz6mLFgo2Tr2e9x', 'JL7b1vu7xEY7Ez4lWWAD', TURKCE],
  ['Kp66WvJLoE0sBSXpgTJh', 'gc6pHQBMM2PkXHFEuUTD', TURKCE],
  ['LB0JLhG7ceRzzKpHILX2', 'PWCuCiiMw32QndI5hEFo', TURKCE],
  ['W6kO8PTRqIAMw3b3Gmik', 'cqgimaHMNQR7c6mT38ns', TURKCE],
  ['MYXgRSbnCaF4SXvitejR', 'cqgimaHMNQR7c6mT38ns', TURKCE],
  ['N3Fnn5hI4K4HhNrMFqBz', 'ZjXkUJ05lo3AZG80BhRG', TURKCE],
  ['gxUs00kVjD3gC5vWnPJ1', 'PEaRA39II8e5JIzHpInt', TURKCE],
  ['OUr1HdtLcInQmRTA7JWv', 'PEaRA39II8e5JIzHpInt', TURKCE],
  ['RKgD2nUw6WwzhTkkzMZQ', 'tFOBkgVo4qzkhLw4jDbt', TURKCE],
  ['XHv7IPuX2lcXTIZeQfe0', 'uVEzXQidhD8tmMAdqNwW', TURKCE],
  ['pR4ZKBmhqklXPFQr6ILS', 'XPCSpVUpEcD6ddxdqY3e', TURKCE],
  ['YLY4zhXCt8ajkhfHZUhk', 'uTB0MlEHPqlORNFomcCL', TURKCE],
  ['bWjJzxN8Gsqug4vXsPOB', 'sS413OFMLdLwXQBNWNWJ', TURKCE],
  ['lxjOepORdwLM4U3GODce', 'dG60I3dE9UamLKNHCmIe', TURKCE],
  ['nIOKjAod3zcc2ZbX9h1p', 'hIKguzUMlLJges6awq61', TURKCE],
  ['uDGgTvKBBnmnAmIAbEiP', 'q6bVC6kLYuFTwOg5Bm8l', TURKCE],
];

const [, , anahtar, bayrak] = process.argv;
if (!anahtar) {
  console.error('Kullanim: node vecize_tekrar_sil.js <servis-hesabi.json> [--sil]');
  process.exit(1);
}
const sil = bayrak === '--sil';
admin.initializeApp({ credential: admin.credential.cert(require(path.resolve(anahtar))) });
const db = admin.firestore();
// Bosluk ve metni saran tirnaklar karsilastirmada yok sayilir (uygulamaya aktarimla ayni)
const temiz = (s) => (s || '').replace(/\s+/g, ' ').trim()
  .replace(/^["“”']+|["“”']+$/g, '').trim();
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
