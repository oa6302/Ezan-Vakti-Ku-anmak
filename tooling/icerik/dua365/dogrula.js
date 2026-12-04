// index365 dua dosyasini dogrular: Kur'an (ayet metni) ve hadis (6 kitap Arapca nushasi).
const fs=require('fs');const D=require('./duas.json');
const H=/[ً-ٰٟۖ-ۭـ]/;
function norm(s){let o='',ix=[];for(let i=0;i<s.length;i++){let c=s[i];if(H.test(c))continue;
  if('أإآٱ'.includes(c))c='ا';else if(c==='ى')c='ي';else if(c==='ة')c='ه';else if(c==='ؤ')c='و';else if(c==='ئ')c='ي';else if(c==='ء')continue;
  if(!/[ء-ي]/.test(c))continue;o+=c;ix.push(i);}return {o,ix};}
// Kur'an
const Q=JSON.parse(fs.readFileSync('../kuranmeal/ara-quransimple.json','utf8')).quran;
const QN=Q.map(x=>({k:x.chapter+':'+x.verse,c:x.chapter,v:x.verse,n:norm(x.text).o}));
const qmap=new Map(QN.map(x=>[x.k,x.n]));
function ayetBul(n){ // tum Kur'an'da ardisik ayetlerde ara
  for(let i=0;i<QN.length;i++){let s='';for(let j=i;j<Math.min(i+4,QN.length)&&QN[j].c===QN[i].c;j++){s+=QN[j].n;if(s.includes(n))return QN[i].c+':'+QN[i].v+(j>i?'-'+QN[j].v:'');}}return null;}
// Hadis
const kitaplar=['bukhari','muslim','tirmidhi','abudawud','nasai','ibnmajah'];const ad={bukhari:'Buhârî',muslim:'Müslim',tirmidhi:'Tirmizî',abudawud:'Ebû Dâvûd',nasai:'Nesâî',ibnmajah:'İbn Mâce'};
const HD=[];for(const b of kitaplar)for(const h of JSON.parse(fs.readFileSync('../gunluk/ara-'+b+'.json','utf8')).hadiths){const raw=h.text.replace(/‏/g,'');const N=norm(raw);HD.push({b,no:h.hadithnumber,ano:h.arabicnumber,raw,N});}
function sinirTamam(h,bas,uz){const sonRaw=h.N.ix[bas+uz-1];const sonraki=h.N.ix[bas+uz];if(sonraki==null)return true;const ara=h.raw.slice(sonRaw+1,sonraki);return /["،,.؛:{}]/.test(ara)||/\s(قال|ثم|فإذا|فاذا|إلا|الا)\s/.test(' '+h.raw.slice(sonraki,sonraki+8));}
const sonuc=[];
for(const d of D){const n=norm(d.arabicText).o;const r={gun:d.dayNumber,id:d.id,tur:d.sourceType,baslik:d.title,ref:d.sourceReference,n};
 if(d.sourceType==='traditional_salawat'){r.karar='cikar:salavat';sonuc.push(r);continue;}
 if(/Geleneksel/i.test(d.sourceName+d.sourceReference)){r.karar='cikar:geleneksel';sonuc.push(r);continue;}
 if(n.length<8){r.karar='cikar:cok kisa';sonuc.push(r);continue;}
 if(d.sourceType==='quran'){const m=d.sourceReference.match(/(\d+)\s*[:\/]\s*(\d+)(?:\s*-\s*(\d+))?/);let ok=false;
   if(m){let s='';for(let v=+m[2];v<=(+m[3]||+m[2]);v++)s+=qmap.get(m[1]+':'+v)||'';ok=s.includes(n);if(ok)r.ayet=m[1]+':'+m[2]+(m[3]?'-'+m[3]:'');}
   if(!ok){const b=ayetBul(n);if(b){r.ayet=b;r.duzeltme='referans '+d.sourceReference+' -> '+b;ok=true;}}
   r.karar=ok?'al':'cikar:ayette yok';sonuc.push(r);continue;}
 // hadis
 const hits=[];for(const h of HD){const i=h.N.o.indexOf(n);if(i>=0)hits.push({b:h.b,no:h.no,ano:h.ano,tam:sinirTamam(h,i,n.length)});}
 r.hits=hits.slice(0,6);r.isim=d.sourceName;
 if(!hits.length)r.karar='cikar:hadislerde yok';else if(!hits.some(x=>x.tam))r.karar='cikar:yarim';else r.karar='al';
 sonuc.push(r);}
fs.writeFileSync('dogrulama.json',JSON.stringify(sonuc,null,1));
const c={};sonuc.forEach(x=>{const k=x.tur+' '+x.karar;c[k]=(c[k]||0)+1});console.log(c);
