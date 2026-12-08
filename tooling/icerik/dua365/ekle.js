// Secilen index365 dualarini dogrulanmis bicimde gunluk_dualar.json'a ekler.
const fs=require('fs');const P='C:/Users/Dell/Desktop/Ezan_Vakti_Kusanmak/';
const D=require('./duas.json');const S=require('./dogrulama.json');
const E=require(P+'tooling/icerik/meal_elmalili.js')('../elmalili.json');
const SURE=eval(fs.readFileSync(P+'tooling/icerik/ayet_cek.js','utf8').match(/const SURE = (\[[^\]]*\])/)[1]);
const KURAN=[355,16,13,12,26,6,353,20,2,50,64,25,15,1,3,179,66,136,19,30,22,56,61,48,29,23,52,134,125,261,10,59];
const HADIS=[41,155,37,86,255,90,91,110,117,169,287,93,108,298];
const BASLIK={255:"Tesbih, Tahmîd, Tehlîl ve Tekbîr",136:"Hz. İsa'nın Duası",52:"Hz. Meryem'in Sığınma Duası"};
const KAT={41:'Salavat',155:'Sığınma',37:'Yolculuk',86:'Hamd ve Şükür',255:'Tesbih',35:'Hamd ve Şükür',90:'Mescid',91:'Mescid',110:'Bağışlanma',117:'Tevekkül',191:'Korunma',169:'Tesbih',287:'Yağmur',93:'Yeni Elbise',108:'Ahiret',240:'Sabah',298:'Bağışlanma'};
const H=/[\u064B-\u065F\u0670\u06D6-\u06ED\u0640]/;
function norm(s){let o='',ix=[];for(let i=0;i<s.length;i++){let c=s[i];if(H.test(c))continue;if('أإآٱ'.includes(c))c='ا';else if(c==='ى')c='ي';else if(c==='ة')c='ه';else if(c==='ؤ')c='و';else if(c==='ئ')c='ي';else if(c==='ء')continue;if(!/[\u0621-\u064A]/.test(c))continue;o+=c;ix.push(i);}return {o,ix};}
const ed={};const kitap=b=>ed[b]||(ed[b]=new Map(JSON.parse(fs.readFileSync('../gunluk/ara-'+b+'.json','utf8')).hadiths.map(h=>[h.hadithnumber,h])));
const ad={bukhari:'Buhârî',muslim:'Müslim',tirmidhi:'Tirmizî',abudawud:'Ebû Dâvûd',nasai:'Nesâî',ibnmajah:'İbn Mâce'};
const sira=['bukhari','muslim','abudawud','tirmidhi','nasai','ibnmajah'];
const G=JSON.parse(fs.readFileSync(P+'assets/content/gunluk_dualar.json','utf8'));
const yeni=[];const aralik=k=>{const m=k.match(/(\d+)\/(\d+)(?:-(\d+))?\s*$/);return m?[+m[1],+m[2],+(m[3]||m[2])]:null};const mevAr=G.filter(x=>x.sihhat==="Kur'an-ı Kerîm").map(x=>aralik(x.kaynak)).filter(Boolean);const cakisir=(c,a,b)=>mevAr.some(([c2,a2,b2])=>c===c2&&a<=b2&&a2<=b);const atlanan=[];
for(const g of KURAN){const d=D.find(x=>x.dayNumber===g);const s=S.find(x=>x.gun===g);const [c,r]=s.ayet.split(':');{const [a,b]=r.split('-').map(Number);if(cakisir(+c,a,b||a)){atlanan.push(g+' '+s.ayet);continue;}}
 yeni.push({baslik:BASLIK[g]||d.title,kategori:"Kur'an Duası",arapca:d.arabicText.trim(),okunus:d.transliteration.trim(),anlam:E.meal(s.ayet),kaynak:`${SURE[c-1]}, ${c}/${r}`,sihhat:"Kur'an-ı Kerîm",
  metinKaynagi:"Arapça ve okunuş: index365 dua dosyası (Kur'an metniyle karşılaştırıldı); anlam: Elmalılı Hamdi Yazır meali (sadeleştirilmiş)"});}
for(const g of HADIS){const d=D.find(x=>x.dayNumber===g);const s=S.find(x=>x.gun===g);
 const n=norm(d.arabicText).o;
 // tam sinirli ilk kaynak, kitap onceligine gore
 const elle=[93,108,240,298].includes(g);const hits=s.hits.filter(h=>h.tam||elle).sort((a,b)=>sira.indexOf(a.b)-sira.indexOf(b.b));if(!hits.length)throw g;
 const h=hits[0];const hd=kitap(h.b).get(h.no);const raw=hd.text.replace(/\u200f/g,'');const N=norm(raw);const i=N.o.indexOf(n);
 const arapca=raw.slice(N.ix[i],N.ix[i+n.length-1]+1).replace(/[\s،,]+$/,'');
 // harekeyi kaybetmemek icin son harfin isaretlerini ekle
 let son=N.ix[i+n.length-1]+1;let ek='';while(son<raw.length&&H.test(raw[son]))ek+=raw[son++];
 const numara=h.b==='muslim'?String(h.ano).split('.')[0]:String(h.no);
 const gr=(hd.grades||[])[0];const sihhat=h.b==='bukhari'?'Sahih (Buhârî)':h.b==='muslim'?'Sahih (Müslim)':gr?`${gr.grade} (${gr.name})`:'Sahih';
 yeni.push({baslik:BASLIK[g]||d.title,kategori:KAT[g]||'Peygamberimizin',arapca:(arapca+ek).replace(/[*{}]/g,' ').replace(/s+/g,' ').trim(),okunus:d.transliteration.trim(),anlam:d.meaning.trim(),kaynak:`${ad[h.b]}, ${numara}`,sihhat,
  metinKaynagi:`fawazahmed0/hadith-api (Arapça: ara-${h.b} ${h.no}); okunuş ve anlam: index365 dua dosyası`});}
// anlam tekilligi
const anlamlar=new Set(G.map(x=>x.anlam));for(const y of yeni){if(anlamlar.has(y.anlam))throw new Error('ayni anlam '+y.baslik);anlamlar.add(y.anlam);}
const son=G.concat(yeni.map((y,i)=>({gun:G.length+i+1,...y})));
fs.writeFileSync('yeni_kayitlar.json',JSON.stringify(yeni,null,1));
fs.writeFileSync(P+'assets/content/gunluk_dualar.json',JSON.stringify(son,null,1)+'\n');
console.log('ayet cakismasi ile atlanan',atlanan);console.log('eklenen',yeni.length,'toplam',son.length);
for(const y of yeni.slice(32))console.log(y.kaynak,'|',y.sihhat,'|',y.arapca.slice(0,60));
