// Icerik metinlerinde bariz yazim/mantik izleri: tekrar kelime, bozuk karakter, dengesiz tirnak/parantez, kesik cumle.
const fs=require('fs');
const kural=[
 ['tekrar', /\b([A-Za-zÇĞİÖŞÜçğıöşüâîû]{3,})\s+\1\b/i],
 ['bozuk', /[�Ã]|Ä±|Ã§|\?\?|AIlah|Aııah/],
 ['bosluk', / {2,}| [,.;:!?](?!\.)/],
 ['buyukharf', /[.!?] [a-zçğıöşü]/],
 ['meta', /Tekrar:|numara ile|bk\.\s*\d|NOT:|\.\.\.\./],
];
const denge=(s,a,b)=>(s.split(a).length-1)!==(s.split(b).length-1);
function tara(ad,kayit,alanlar){const out=[];
 for(const x of kayit){for(const f of alanlar){let v=x[f];if(v==null)continue;if(Array.isArray(v))v=v.join(' | ');if(typeof v!=='string')continue;
  for(const [k,r] of kural){const m=v.match(r);if(m)out.push(`${ad} ${x.id||x.gun} ${f} [${k}] …${v.slice(Math.max(0,m.index-30),m.index+40)}…`)}
  if(denge(v,'(',')'))out.push(`${ad} ${x.id||x.gun} ${f} [parantez]`);
  if(denge(v,'“','”'))out.push(`${ad} ${x.id||x.gun} ${f} [tirnak“”]`);
  if((v.match(/"/g)||[]).length%2)out.push(`${ad} ${x.id||x.gun} ${f} [tirnak"]`);
 }}return out;}
const k=JSON.parse(fs.readFileSync('assets/content/kissalar_365.json','utf8'));
const h=JSON.parse(fs.readFileSync('assets/content/gunluk_hadisler.json','utf8'));
const g=JSON.parse(fs.readFileSync('assets/content/gunluk_dualar.json','utf8'));
const dh=JSON.parse(fs.readFileSync('assets/content/dua_hazinesi.json','utf8'));
const dhL=Array.isArray(dh)?dh:(dh.dualar||Object.values(dh).find(Array.isArray));
let r=[...tara('kissa',k,['baslik','giris','anlatim','hikmet','dersler','bugun','sorgula','dua','onemliMesaj']),
 ...tara('hadis',h,['metin']),...tara('gdua',g,['anlam','okunus','kaynak']),...tara('hazine',dhL||[],['anlam','okunus','baslik'])];
console.log(r.length);console.log(r.join('\n'));
