// d_*.json duzeltmelerini gunluk_hadisler.json'a uygular; numara ve kitap Arapca baskidan dogrulanir.
const fs=require('fs');const S=process.argv[2], yol=process.argv[3];
const d=JSON.parse(fs.readFileSync(S+'/hadis_veri/ara-bukhari.json','utf8'));
const var_=new Set(d.hadiths.filter(h=>h.text.trim()).map(h=>h.hadithnumber));
const sec=d.metadata.section_details;
const kitapNo=n=>{for(const k in sec){const s=sec[k];if(n>=s.hadithnumber_first&&n<=s.hadithnumber_last)return +k}};
const KITAP={2:['Îmân','İman'],3:['İlim','İlim'],8:['Salât','Namaz'],9:['Mevâkîtü\'s-Salât','Namaz'],10:['Ezân','Namaz'],19:['Teheccüd','Namaz'],23:['Cenâiz','Ölüm ve Ahiret'],24:['Zekât','Zekât ve İnfak'],30:['Savm','Oruç'],34:['Büyû\'','Ahlak ve Adab'],41:['Müzâraa','Ahlak ve Adab'],46:['Mezâlim','Ahlak ve Adab'],56:['Cihâd','Ahlak ve Adab'],59:['Bed\'ü\'l-Halk','İman'],60:['Ehâdîsü\'l-Enbiyâ','Peygamberimiz'],61:['Menâkıb','Peygamberimiz'],62:['Fezâilü Ashâbi\'n-Nebî','Sahabe'],66:['Fezâilü\'l-Kur\'ân','İlim'],33:['İ\'tikâf','Peygamberimiz'],40:['Vekâle','Ahlak ve Adab'],20:['Fazlu\'s-Salât fî Mescidi Mekke ve\'l-Medîne','Namaz'],37:['İcâre','Peygamberimiz'],77:['Libâs','Ahlak ve Adab'],96:['İ\'tisâm','İman'],65:['Tefsîr','İman'],4:['Vudû\'','Namaz'],11:['Cum\'a','Namaz'],25:['Hac','İbadet'],26:['Umre','İbadet'],32:['Fazlu Leyleti\'l-Kadr','Oruç'],38:['Havâle','Ahlak ve Adab'],43:['İstikrâz','Ahlak ve Adab'],49:['Itk','Ahlak ve Adab'],51:['Hibe','Ahlak ve Adab'],52:['Şehâdât','Ahlak ve Adab'],53:['Sulh','Ahlak ve Adab'],54:['Şurût','İman'],67:['Nikâh','Aile'],70:['Et\'ime','Ahlak ve Adab'],76:['Tıb','Kader ve Tevekkül'],91:['Ta\'bîr','İman'],92:['Fiten','Ölüm ve Ahiret'],93:['Ahkâm','Ahlak ve Adab'],68:['Talâk','Ahlak ve Adab'],69:['Nafakât','Ahlak ve Adab'],75:['Merdâ','Kader ve Tevekkül'],78:['Edeb','Ahlak ve Adab'],79:['İsti\'zân','Ahlak ve Adab'],80:['Daavât','Dua ve Zikir'],81:['Rikâk','Kalbi Yumuşatan Hadisler'],82:['Kader','Kader ve Tevekkül'],83:['Eymân','Ahlak ve Adab'],88:['İstitâbe','Ahlak ve Adab'],97:['Tevhîd','İman']};
const L=JSON.parse(fs.readFileSync(S+'/gunluk_hadisler.orijinal.json','utf8'));
let n=0;
for(const f of fs.readdirSync(S).filter(f=>/^d_\d+\.json$/.test(f))){
  const D=JSON.parse(fs.readFileSync(S+'/'+f,'utf8'));
  for(const [g,v] of Object.entries(D)){
    const x=L[+g-1]; if(!x.numara.startsWith('Buhârî'))throw new Error('Buhari degil '+g);
    if(v.no){ if(!var_.has(v.no))throw new Error('yok '+v.no); const k=KITAP[kitapNo(v.no)]; if(!k)throw new Error('kitap? '+v.no+' '+kitapNo(v.no));
      x.numara='Buhârî '+v.no; x.kaynak='Buhârî, '+k[0]; x.tema=k[1]; }
    x.metin=v.metin; x.metinKaynagi='Sahîh-i Buhârî Arapça aslından Türkçeye aktarıldı (Arapça: fawazahmed0/hadith-api ara-bukhari)'; n++;
  }
}
const say={};L.forEach(x=>say[x.numara]=(say[x.numara]||0)+1);
const tek=Object.entries(say).filter(([k,c])=>c>1); if(tek.length)throw new Error('tekrar '+JSON.stringify(tek));
fs.writeFileSync(yol,JSON.stringify(L,null,1)+'\n');console.log('uygulandi',n);
