# Hadis ve dua çevirisi (2026-11-29)
- `d_*.json`: Günlük hadislerin (Buhârî) Arapça aslından yeni Türkçe çevirisi; `no` varsa kayıt o Buhârî numarasıyla değiştirildi (fıkhî ayrıntı, tekrar, bağlamsız parça). Sonraki dosya öncekini ezer (`d_900` Nevevî tekrarlarını giderir).
- `uygula_h.js <klasör> <gunluk_hadisler.json>`: Orijinal listeye uygular; numaranın ara-bukhari'de varlığını, kitap adını ve tekrar olmadığını doğrular. Klasörde `gunluk_hadisler.orijinal.json` ve `hadis_veri/ara-bukhari.json` (fawazahmed0/hadith-api) bulunmalı.
- `dua_anlam.json`: 175 hadis duasının Arapçasından yeni anlamı (gün numarasına göre, tekrar elemeden önceki numaralar).
- `lint.js`: Kıssa, hadis ve dua metinlerinde tekrar kelime, bozuk karakter, tırnak/parantez dengesi taraması.
