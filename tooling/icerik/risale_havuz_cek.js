// Ders alintilari icin ham havuz: secilen eserlerin TUM paragraflari, risale.online
// metninden AYNEN (Latince + Osmanlica; Arapca kisimlar Arap harfiyle kalir).
// Eleme yok; secim risale_havuz_sec.js ile yapilir. Cikti buyuktur, depoya girmez.
// node tooling/icerik/risale_havuz_cek.js <cikti.json> [eserId,eserId,...]
const fs = require('fs');
const API = 'https://risale.online/risale-api';
const ESERLER = {
  17: 'Sözler', 13: 'Mektûbât', 12: "Lem'alar", 18: "Şuâ'lar", 14: 'Mesnevî-i Nûriye',
  10: "İşârâtü'l-İ'câz", 1: 'Asâ-yı Mûsâ', 8: 'Gençlik Rehberi', 9: 'Hanımlar Rehberi',
  3: 'Beş Risâle', 22: 'Muhâkemât', 23: 'Nur’un İlk Kapısı',
};
const ADIM = 10;
const bekle = ms => new Promise(r => setTimeout(r, ms));
async function al(url) {
  for (let d = 0; d < 5; d++) {
    try {
      const r = await fetch(url, { headers: { 'User-Agent': 'icerik-dogrulama/1.0' } });
      if (!r.ok) throw new Error(r.status);
      return await r.json();
    } catch (e) { await bekle(2000 * (d + 1)); }
  }
  return null;
}
function duzle(dugum, ust = [], out = []) {
  for (const x of dugum || []) {
    const yol = [...ust, x.latince_baslik.trim()];
    out.push({ sayfa: x.sayfa, yol: yol.slice(0, 2).join(' · ') });
    duzle(x.alt_basliklar, yol, out);
  }
  return out;
}
function tokenlar(html) {
  const t = [];
  for (const m of html.matchAll(/<span class="kelime-grup ([^"]*)"([^>]*)>([^<]*)<\/span>/g)) {
    const lat = (m[2].match(/data-latince="([^"]*)"/) || [])[1];
    t.push({ sinif: m[1], osm: m[3], lat: lat ?? null });
  }
  return t;
}
const html = s => s.replace(/&quot;|&#34;/g, '"').replace(/&#39;/g, '’').replace(/&amp;/g, '&');
function birlestir(tok, alan) {
  let s = '';
  for (const t of tok) {
    const noktalama = t.lat === null && /^[.,!?؟،:;]+$/.test(t.osm);
    const v = alan === 'osm' ? t.osm : (t.lat ?? t.osm.replace(/،/g, ',').replace(/؟/g, '?'));
    s += (noktalama || !s ? '' : ' ') + html(v);
  }
  return s.replace(/\s+/g, ' ').trim();
}
(async () => {
  const [cikti, secim] = process.argv.slice(2);
  const ids = secim ? secim.split(',').map(Number) : Object.keys(ESERLER).map(Number);
  const eser = await al(`${API}/eserler`);
  const sayfaSayisi = Object.fromEntries((eser || []).map(e => [e.id, e.sayfa_sayisi]));
  const out = [];
  for (const id of ids) {
    const ad = ESERLER[id], son = sayfaSayisi[id];
    const fih = await al(`${API}/fihrist?eserid=${id}`);
    const bolumler = duzle(Array.isArray(fih) ? fih : []).sort((a, b) => a.sayfa - b.sayfa);
    const bolum = s => { let b = ''; for (const x of bolumler) { if (x.sayfa <= s) b = x.yol; else break; } return b; };
    for (let p = 1; p <= son; p += ADIM) {
      const j = await al(`${API}/paragraf?eserid=${id}&ilksayfa=${p}&sonsayfa=${Math.min(son, p + ADIM - 1)}&yazi=osmanlica`) || [];
      for (const par of j) {
        const tok = tokenlar(par.osmanlica_html || '');
        if (!tok.length) continue;
        const latin = birlestir(tok, 'lat');
        if (latin.length < 60) continue;
        out.push({ eser: ad, sayfa: par.sayfa, bolum: bolum(par.sayfa), latin, osmanlica: birlestir(tok, 'osm') });
      }
      process.stdout.write(`\r${ad} ${Math.min(son, p + ADIM - 1)}/${son} paragraf:${out.length}   `);
      await bekle(300);
    }
  }
  fs.writeFileSync(cikti, JSON.stringify(out));
  console.log('\nparagraf', out.length);
})();
