// Gunun Ayeti: uygulamadaki Kur'an-i Kerim kutuphanesiyle ayni kaynak.
// api.quran.com Uthmani Arapca + meal (ceviri 77; kutuphane: QuranApiService).
// "tanri" kelimeleri ilâh yapilir (meal_elmalili.js ilahYap).
// Kart etiketi: ayetin adi (meshur ise) + "Sure Suresi, N. Ayet".
// node tooling/icerik/ayet_kutuphane.js assets/content/gunluk_ayetler.json
const fs = require('fs');
const { ilahYap } = require('./meal_elmalili.js');

// Yalniz yaygin olarak bilinen adlar; digerlerinde tema gosterilir.
const AD = {
  '2:255': 'Âyetü\'l-Kürsî',
  '2:285': 'Âmene\'r-Resûlü',
  '2:286': 'Âmene\'r-Resûlü',
  '24:35': 'Nûr Âyeti',
  '33:56': 'Salavât Âyeti',
  '2:156': 'İstircâ Âyeti',
};

const bekle = (ms) => new Promise((r) => setTimeout(r, ms));
const temizle = (s) => s
  .replace(/<sup[^>]*>.*?<\/sup>/g, '').replace(/<[^>]+>/g, '')
  .replace(/&quot;/g, '"').replace(/&#39;/g, "'").replace(/&amp;/g, '&')
  .replace(/\s+/g, ' ').trim();

async function cek(key) {
  for (let deneme = 0; deneme < 4; deneme++) {
    try {
      const r = await fetch(`https://api.quran.com/api/v4/verses/by_key/${key}?translations=77&fields=text_uthmani`);
      if (!r.ok) throw new Error('HTTP ' + r.status);
      const v = (await r.json()).verse;
      const t = v.translations.find((x) => x.resource_id === 77);
      if (!t) throw new Error('meal yok');
      return { arapca: v.text_uthmani.trim(), meal: ilahYap(temizle(t.text)) };
    } catch (e) { await bekle(800 * (deneme + 1)); }
  }
  throw new Error('cekilemedi ' + key);
}

(async () => {
  const yol = process.argv[2];
  const liste = JSON.parse(fs.readFileSync(yol, 'utf8'));
  for (let i = 0; i < liste.length; i += 6) {
    await Promise.all(liste.slice(i, i + 6).map(async (a) => {
      const v = await cek(a.anahtar);
      a.arapca = v.arapca;
      a.meal = v.meal;
      a.etiket = `${a.sure} Sûresi, ${a.ayetNo}. Ayet`;
      if (AD[a.anahtar]) a.ad = AD[a.anahtar]; else delete a.ad;
      a.metinKaynagi = 'Kur\'an-ı Kerim kütüphanesi: api.quran.com (Uthmani) · meal: ceviri 77 (Diyanet İşleri), "tanrı" → "ilâh"';
    }));
    process.stdout.write(`\r${Math.min(i + 6, liste.length)}/${liste.length}`);
  }
  console.log();
  fs.writeFileSync(yol, JSON.stringify(liste, null, 1) + '\n');
})();
