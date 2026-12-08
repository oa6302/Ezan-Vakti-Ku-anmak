// Harekeli Arapca -> Turkce okunus (kural tabanli). module.exports = okunus(arapca)
const F='َ',K='ِ',D='ُ',S='ْ',SH='ّ',TF='ً',TK='ٍ',TD='ٌ',DA='ٰ';
const AP="'";
const kalin=new Set('صضطظقغخحعر');
const inceI=new Set('صضطظقغخ');
const kalinSonra=new Set('صضطظقغخحع');
const harf={ب:'b',ت:'t',ث:'s',ج:'c',ح:'h',خ:'h',د:'d',ذ:'z',ر:'r',ز:'z',س:'s',ش:'ş',ص:'s',ض:'d',ط:'t',ظ:'z',ع:'‘',غ:'ğ',ف:'f',ق:'k',ك:'k',ل:'l',م:'m',ن:'n',ه:'h',و:'v',ي:'y',ى:'y',ء:AP,أ:AP,إ:AP,ؤ:AP,ئ:AP,ة:'t'};
const gunes=new Set('تثدذرزسشصضطظلن');
const isH=c=>/[ً-ٰٓ]/.test(c);
const sesliVar=m=>/[َُِ]/.test(m);
function parcala(w){const out=[];for(const c of w){ if(isH(c)&&out.length) out[out.length-1].m+=c; else out.push({c,m:''}); } return out;}
function sesli(m,kom,kI){ if(m.includes(F)) return kom?'a':'e'; if(m.includes(K)) return kI?'ı':'i'; if(m.includes(D)) return kom?'u':'ü'; return ''; }
const soz={'اله':'ilâh','إله':'ilâh','هذا':'hâzâ','هذه':'hâzihi','ذلك':'zâlike','لكن':'lâkin','الرحمن':'rahmân','السموات':'semâvât','سموات':'semâvât','محمد':'Muhammed','الهي':'ilâhî','إلهي':'ilâhî','ابراهيم':'İbrâhîm','إبراهيم':'İbrâhîm'};
const sabit=new Set(['هذا','هذه','ذلك','لكن','الهي','إلهي']);
function sonSesli(m,son,kom){ if(son) return ''; if(m.includes(F)) return kom?'a':'e'; if(m.includes(K)) return 'i'; if(m.includes(D)) return kom?'u':'ü'; if(m.includes(TD)) return 'ün'; if(m.includes(TK)) return 'in'; if(m.includes(TF)) return 'en'; return ''; }
function govde(p,i0,son){
  let o='';
  for(let i=i0;i<p.length;i++){
    const {c,m}=p[i]; const nx=p[i+1]; const pr=p[i-1];
    if(c==='ا'){
      if(m && pr && !sesliVar(pr.m)){ if(m.includes(SH)) o+=o.slice(-1); o+='â'; continue; }
      if(!m && nx && (nx.m.includes(S)||!nx.m)) continue;
      if(pr && pr.m.includes(TF)) continue;
      if(pr && pr.m.includes(F)){ o=o.replace(/[ae]$/,'â'); continue; }
      if(pr && pr.c==='و' && i===p.length-1) continue;
      continue;
    }
    if(c==='آ'){ o+=((i===0||i===i0)?'â':AP+'â'); continue; }
    if(c==='ى' && !m){ o=o.replace(/[ae]$/,'â'); continue; }
    if(c==='و' && !m && pr && pr.m.includes(D)){ o=o.replace(/[uü]$/,'û'); continue; }
    if((c==='ي'||c==='ى') && !m && pr && pr.m.includes(K)){ o=o.replace(/[iı]$/,'î'); continue; }
    let h=harf[c]; if(h===undefined) continue;
    if(c==='ة' && son && i===p.length-1){ o+='h'; continue; }
    if((i===0||i===i0) && (c==='ع'||'أإءؤئ'.includes(c))) h='';
    if(c==='ء' && pr && pr.c==='ا') h='';
    if(m.includes(SH)) h=h+h;
    o+=h;
    const kom=kalin.has(c)||(!!nx&&kalinSonra.has(nx.c)&&!sesliVar(nx.m));
    if(m.includes(DA)){ o+='â'; continue; }
    if(m.includes(TF)){ o+= son?'â':(kom?'an':'en'); continue; }
    if(m.includes(TK)){ o+= son?'':'in'; continue; }
    if(m.includes(TD)){ o+= son?'':(kom?'un':'ün'); continue; }
    const v=sesli(m,kom,inceI.has(c));
    if(son && i===p.length-1) continue;
    o+=v;
  }
  return o;
}
function kelime(w, ilk, son){
  let p=parcala(w); const sk=p.map(x=>x.c).join('');
  if(sk==='اللهم') return 'Allâhümme';
  // on ek: va/fa/bi/ka/li
  let on='';
  if(('وفبك'.includes(p[0].c)||(p[0].c==='ل'&&p[1]&&'أإ'.includes(p[1].c))) && p[0].m && p.length>2){
    const kalan=p.slice(1).map(x=>x.c).join('');
    // فَالِقَ / كَالِيَ: lam harekeli ise harf-i tarif değil, kökün parçasıdır
    if((kalan.startsWith('ال')&&!(p[2]&&sesliVar(p[2].m)))||kalan.startsWith('الله')||soz[kalan]||/^[أإآ]/.test(kalan)){ on=harf[p[0].c]+sesli(p[0].m,false,false); p=p.slice(1); ilk=false; }
  }
  const sk1=p.map(x=>x.c).join('');
  const sonH=(p[p.length-1].c==='ا'&&!p[p.length-1].m&&p.length>1)?p[p.length-2].m:p[p.length-1].m;
  // Lafzatullah
  if(sk1==='الله'||sk1==='لله'){ const v=son?'':(sonH.includes(D)?'u':sonH.includes(K)?'i':sonH.includes(F)?'a':''); return on+(sk1==='لله'?'lillâh':(on||!ilk?AP+'llâh':'Allâh'))+v; }
  const skd=sk1.replace(/ا$/,'');
  if(soz[sk1]||soz[skd]){ const key=soz[sk1]?sk1:skd; let r=soz[key];
    if(key.startsWith('ال')){ const lh=key[2]; const art=(gunes.has(lh)?harf[lh]:'l')+'-'; r=(on?on+AP:(ilk?'e':AP))+art+r; return r+sonSesli(sonH,son,false); }
    return on+(on?' ':'')+r+(sabit.has(key)?'':sonSesli(sonH,son,false)); }
  // harfi tarif
  if(sk1.startsWith('ال') && p.length>2 && !p[0].m && !sesliVar(p[1].m)){
    const n=p[2]; const sun=gunes.has(n.c)&&n.m.includes(SH);
    if(sun) p[2]={c:n.c,m:n.m.replace(SH,'')};
    const art=(sun?harf[n.c]:'l')+'-';
    const bas=(on? on+AP : (ilk?'e':AP));
    return bas+art+govde(p,2,son);
  }
  if('أإ'.includes(p[0].c) && p[0].m.includes(S) && !ilk) return on+AP+govde(p,1,son);
  // vasl hemzesi
  if(p[0].c==='ا' && !p[0].m){
    if(ilk && !on){ const n=p[1]; return ((n&&inceI.has(n.c))?'ı':'i')+govde(p,1,son); }
    return on+AP+govde(p,1,son);
  }
  return on+govde(p,0,son);
}
module.exports=function okunus(ar){
  const temiz=ar.replace(/[‏"«»{}()*\-–ـ]/g,' ').replace(/\s+/g,' ').trim();
  const cumleler=temiz.split(/\s*[.،,؛:]\s*/).filter(Boolean);
  const sonuc=cumleler.map(cm=>{const ws=cm.split(' ');return ws.map((w,j)=>kelime(w,j===0,j===ws.length-1)).join(' ').replace(/(en|an|in|ın|ün|un) '/g,"$1i'").replace(/ '/g,"'");});
  return sonuc.join(', ').replace(/Bismi'llâh/g,'Bismillâh').replace(/bismi'llâh/g,'bismillâh').replace(/illâ'llâh/g,'illallâh').replace(/(^| )l'/g,'$1li').replace(/^./,x=>x.toLocaleUpperCase('tr'));
};
