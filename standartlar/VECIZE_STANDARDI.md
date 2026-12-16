# Günün Vecizesi Standardı (kısa kart)
Vecize: `lib/data/vecize_havuzu.dart` (değişmez) · Detay: `assets/content/vecize_detaylari.json` · Denetim: `test/vecize_uyum_raporu_test.dart`, `test/icerik_hazinesi_kalite_test.dart`

## Kart (korunur)
Kırmızı başlık · beyaz kart · Osmanlıca üstte, aynı metnin Latin harfli yazılışı altta · lacivert alan · imza yalnız "Bediüzzaman Said Nursî" · tek indirme/paylaşma. Kaynak bilgisi kartta değil detayda.

## En önemli kural
Latin metin = Osmanlıcanın **harf aktarımı**: aynı kelimeler, aynı sıra; tercüme, sadeleştirme, eş anlamlı yok. Osmanlıca doğrulanamıyorsa tahminî Osmanlıca yazılmaz.
`osmanlicaLatinUyumsuzluklari()` kelime sayısı + ilk harf eşleşmesiyle uyumsuzluğu bulur (sezgisel; insan kontrolünün yerine geçmez). Detayı olan vecize **birebir uyumlu olmak zorundadır** (test düşer).

## Detay sayfası (karta dokununca)
1 Asıl metin · 2 Latin yazılış · 3 `kaynakEser` (eser, bölüm; sayfa yok) · 💎 `hakikat` · 🔍 `risalePerspektifi` · 🌱 `hayattanOrnekler` · 🌌 `kainattanDeliller` · 💡 `imaniKazanim` · 🪞 `muhasebe[]` · ✅ `tatbik[]` · 🤲 `dua` · ⭐ `temelDers` · 📝 `degerlendirme[]`. Eşleşme `latin` alanıyla (havuzdaki metinle birebir).

## Ölçü
Gövde 2.800–3.200 karakter (hakikat…temel ders).

## Mevcut kayıtlar (silinmez)
110 vecizenin 57'sinde Osmanlıca-Latin uyumsuzluğu var → `standartlar/vecize_uyum_raporu.txt`. Ayrıca kaynak alanı eser/bölüm içermiyor; bazı sözler Bediüzzaman'a ait değil (ör. "Dua, ibadetin ruhudur" hadis manasıdır). Bunlar eserle karşılaştırılıp düzeltilmeden detay sayfası yazılmaz.
Vecize kimliği artık metinden türetilir (`_kararliHash`); önceden her açılışta değişiyor, favoriler kayboluyordu.

Örnek: "İman hem nurdur hem kuvvettir." → Sözler, 23. Söz, 1. Mebhas, 5. Nokta.

## Gunluk vecize (2026-11-27)
- `assets/content/gunluk_vecizeler.json`: 117 vecize; Osmanlica ve Latince risale.online kelime kelime hizali metinden ayni cumle. Uretim: `tooling/icerik/vecize_cikar.js` -> `vecize_sec.js` + elle secim `vecize_secim.json`.
- Eski 110 sadelestirilmis vecize `vecize_havuzu.dart`ta korunur, gunluk havuzda kullanilmaz.
- 2026-11-27: Ek eserlerden 50 vecize (Mesnevî, İşârât, Muhâkemât, Lâhikalardan bilinen kısa vecizeler); toplam 167.
- 2026-11-27: Birlesik aday listesinden siki puan + elle secim 40 vecize (vecize_secim.json ek3); toplam 207. Daha fazlasi bağlama muhtaç/zamirli oldugu icin alinmadi; gunluk dongu 207 ile doner.
- 2026-11-27: vecize5 listesinden elle seçilen 39 vecize (vecize_secim.json ek5); toplam 246.
- 2026-11-27: Uzun cümle taraması (vecize_cikar MIN_KELIME/MAX_KELIME/MAX_UZ) ile 32 vecize (ek6); toplam 278.
- 2026-11-27: 'Evet,' ile başlayan cümlelere izin veren tarama (EVET_SERBEST, vecize_adaylar4) ile elle seçilen 38 (ek7) + gevşek uzunluk/tek kavram ile 49 (ek8) vecize; toplam 365. Metin aynen (Osmanlıca + Latince aynı cümle), bölüm başlığı fihristten.
- 2026-12-02: Günlük vecize havuzu kullanıcının kendi sitesindeki (risaletennur, Vecize Kartları) yayımlanmış vecizelerin tamamıyla değiştirildi: 414 kayıt, birebir aynı 47 tekrar çıktı → 367 vecize (`tooling/icerik/vecize_site_aktar.js`). Latin = sitedeki `prompt`, Osmanlıca = `ottomanContent`; metin aynen. Eser adı yalnız kaynakta varsa yazılır (84 kayıt), yoksa imza tek başına. Eski 365 kelime kelime doğrulanmış vecize `risale_vecizeleri.json` adıyla Hakikat ve alıntı denetimi için korunur.
- 2026-12-02: Vecize kartına EZBERLE eklendi; Latin metin noktalama yerlerinden (uzunsa 6'şar kelime) parçalanır, dua ezberiyle aynı aralıklı tekrar sistemi kullanılır.
- 2026-12-02: Vecize makale kartları. Her vecizenin kartları sitedeki kendi makalesinden çıkarılır, metin üretilmez (`tooling/icerik/vecize_makale.js`, çıktı `assets/content/vecize_makaleleri.json`). "REELS KART" biçimi (28) birebir: rozet, başlık, iman/gaflet kutusu, ayet + kaynak, ⚡ slogan. Diğer makaleler (339): her başlık bir kart, paragraflar kutu, ayet referanslı alıntı ayet kutusu; yarıda kesilen son cümle atılır. İkon kartın emojisinden/lucide ikonundan, yoksa kategoriden. Sayfalar: vecize kartı → makale kartları → "Birlikte tefekkür edelim" (paylaş, diğer vecizeler). Yeni vecize: `vecize_site_aktar.js` çalışınca kartları da elle işlem olmadan üretilir.
- 2026-12-03: Siteden yeniden aktarım: 371 vecize (4 yeni). Yeni `.card` makale biçimi birebir okunur. Makalesi sitede boş olan vecize kartsız kalır, kart uydurulmaz. Site kuralı gereği yalnız `status == published` sorgulanır.
- 2026-12-05: Makaleler 5 kartlık biçime yeniden yazılıyor (kullanıcı isteği; site metni yerine özgün içerik). Her kart: rozet "0N / 05 • TEMA", başlık, mavi iman nazarı (kalın başlık + metin), kırmızı gaflet nazarı, kaynak kutusu (Âyet + Hadis), ⚡ slogan. Âyet yalnız Diyanet mealinden (`tooling/icerik/makale5/meal_diyanet.json`, "tanrı" → ilâh), kesit mealde birebir geçmeli; kaynak "Sure, s/a". Hadis yalnız `gunluk_hadisler.json`'dan (DİB, Din Görevlisi ile 365 Gün), metin ve kaynak aynen. Yazım `tooling/icerik/makale5/parti_*.json`, derleme `makale5_derle.js`; denetim `test/vecize_kartlari_test.dart`. Görünüm serif (gömülü Amiri Latin).
- 2026-12-09: Site senkronu otomatik. Uygulama açılışta Firestore'dan (`status == published`) yeni vecizeleri çeker, havuza ekler ve saklar (`lib/app/vecize_site_servisi.dart`). Sitede **o gün eklenen** en yeni vecize o günün vecizesidir (`eklenme`). Varlıklar ve makale kartları her gün `.github/workflows/vecize_senkron.yml` ile (`tooling/icerik/vecize_senkron.js`) güncellenir; elle: `node tooling/icerik/vecize_senkron.js`. Site kategorileri: İman Esasları, Allah’ı Tanımak, İbadet ve Kulluk, Ahlak ve Nefis, Hayat ve Toplum, İlim ve Hizmet. 379 vecize.
- 2026-12-09: Canlı senkronla gelen vecizelerin makale kartları da otomatik: Dart karşılığı `lib/data/vecize_makale_ayikla.dart`, Node `vecize_makale.js` + `vecize_site_aktar.js` ile birebir aynı (426 makalede eşit; `test/vecize_makale_ayikla_test.dart`, örnekler `test/veri/`, üretim `tooling/icerik/vecize_makale_ornek.js`). Birini değiştiren diğerini de değiştirir. Sitede makale güncellenirse (`updatedAt`) kartlar yeniden çıkarılır.
- 2026-12-16: Yeni kart şablonu. Görünüm: yıldızlı sıra + tema, kırmızı başlık, lacivert/gül iki nazar yan yana (170 karakterden uzunsa alt alta), altın çizgili âyet ve hadis, lacivert slogan; metinler aynen (büyük harfe çevrilmez). Site için boş şablon: `standartlar/vecize_kart_sablonu.html`. Site ve uygulama kartı sınıf adlarından tanır: `card`, `number`, `h2`, `section blue|red|source`, `footer`; isteğe bağlı `ozet`, `temsil`, `soru`. Sınıf adı değişirse tasarım düşer.
- 2026-12-16: Ayıklayıcı (Node + Dart) kaynak kutusundaki her alıntıyı kendi kaynağıyla ayırır: ilk âyet `ayet`, kalanı `ek` (`ayet|hadis|soz`). Risale alıntısı artık âyet sayılmaz. `<article class="card">` ve `<section class="section …">` biçimleri de okunur.
