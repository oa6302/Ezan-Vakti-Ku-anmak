# Günlük içerik üreticileri
- Ayet (365): `node ayet_cek.js ../../assets/content/gunluk_ayetler.json` — liste `ayet_listesi.js`, metin api.quran.com (Uthmani + Diyanet meali, çeviri 77).
- Hadis (365): `sh hadis_indir.sh && node hadis_sec.js ../../assets/content/gunluk_hadisler.json` — Nevevî Kırk Hadis + Buhârî seçili kitaplar; numara kaynaktan.
İndirilen `*.json` dosyaları git'e girmez.
- `kuran_dualari.js`: Kur'an dualarını `dua_hazinesi.json`a ekler (`node kuran_dualari.js ../../assets/content/dua_hazinesi.json`).
- `vecize_cikar.js` / `vecize_sec.js` / `vecize_secim.json`: risale.online asil eserlerinden dogrulanmis vecize.
- `dua_hazine_dagit.js` / `dua_hazine_ek.js` + `dua_hazine_ek.json`: Dua Hazinesi koleksiyonlari (hadis dualari dagitimi; sahabe, alim, Risale munacatlari).
- `cevsen/cevsen_hazine.js` + `hayrat_metin.txt` / `hayrat_anlam.txt`: Cevsenu'l-Kebir 100 bolum (Hayrat baskisi, sayfa goruntusunden aktarildi); okunus `dua_oku.js` ile.
- `dua_hadis_sec.js`: hadis dualari + Kur'an dualari -> `gunluk_dualar.json`.
- `risale_pasaj_cikar.js` / `risale_pasaj_sec.js`: gunluk Risale pasajlari (aynen, fihrist bolumuyle) -> `gunluk_risale.json`.
- `ayet_kutuphane.js`: Gunun Ayeti Arapca + meal kutuphane kaynagindan (api.quran.com Uthmani + ceviri 77), tanri -> ilah; etiket: ayet adi + sure + ayet no.
- `makale5/`: vecize makaleleri 5 kartlık biçim. `meal_hazirla.js` (Diyanet meali -> meal_diyanet.json), `parti_*.json` (yazılan kartlar), `makale5_derle.js` (âyet/hadis doğrulayıp vecize_makaleleri.json'a yazar).
- `ders365/`: Risale dersleri 366-730. `parti_*.json` (yazilan dersler), `ders_derle.js <havuz_ham.json> parti_*.json` (govde 2800-3200, birebir ve tekrarsiz Risale alintisi, ayet Diyanet mealinde aynen, konu anahtarlari) -> `risale_dersleri.json` + `risale_alinti_havuzu.json`.

## Ders ekleri
`node tooling/icerik/ders_ekleri.js` → `assets/content/ders_ekleri.json` (ders başına âyet, hadis, örnek kıssa) ve `assets/content/hakikat_konu_ekleri.json` (`konu_ekleri/parti_*.json` birleşimi; 55 konu zorunlu).

## Vecize senkronu
`node tooling/icerik/vecize_senkron.js`: risaletennur sitesinden yayımlanmış vecizeleri çeker → `vecize_site_aktar.js` → `makale5/makale5_derle.js` → `vecize_bolum_ekle.js` → `konu_ata.js` (yalnız vecize konuları; ders dosyaları korunur). GitHub Actions her gün çalıştırır.
