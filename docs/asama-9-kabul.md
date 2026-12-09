# Aşama 9 — Kabul kriterleri eşlemesi

Kaynak: `docs/MVP.md` "Kabul Kriterleri" 1–8. Bu belge her kriteri karşılayan testi ve boşlukları gösterir.

- **Yol kuralı:** Test yolları `app/test/` altındadır. Ortak vakalar `shared/test-vakalari.json` içindedir; Dart `ortak_vaka_test.dart` ve C# `OrtakVakaTestleri` aynı dosyayı çalıştırır.
- **Satır numaraları:** 9 Aralık 2026'da çalışma dizinindeki dosyalar okunarak yeniden kontrol edildi, hepsi güncel. Commit atılmadı, kontrol commit anına değil o günkü çalışma durumuna göredir. Test ekleyen ya da silen bir değişiklikten sonra satırlar yeniden kontrol edilmelidir.
- **Kapsam:** Tablo testlerin var olduğunu ve neyi sınadığını gösterir. Çalıştırma sonuçları aşağıdaki "Çalıştırma kanıtı" bölümündedir.

## Eşleme tablosu

| # | Kriter | Test (dosya:satır, ad) | Boşluk / not |
|---|---|---|---|
| 1 | Uçak modunda Windows ve Android'de açılır, bir tur baştan sona oynanır | Otomatik test yok. Kısmi: `main_test.dart:85` "composition root ViewModel'i sağlar ve başlatır"; `main_test.dart:52` "okunamayan depoyla uygulama açılır ve hata loglanır" | **Gerçek cihazda elle doğrulandı (kullanıcı beyanı, 9 Aralık 2026).** Testler widget testi olarak koşar, cihazda ve çevrimdışı koşmaz. Ana `AndroidManifest.xml`'de INTERNET izni yok. |
| 2 | Listedeki her geçerli kök+ek kabul, listede olmayan reddedilir, puan değişmez | `domain/integration/gereksinim_test.dart:32` "verideki her kökün her kelimesi kabul edilir"; `:44` "1-3 kartlık birleşimlerden yalnızca listedekiler kabul edilir". Ortak vaka: `shared/test-vakalari.json:30` (kitap+lük ret), `:32` ve `:37` (geçersiz gönderim 0 puan). `presentation/view_models/oyun_view_model_test.dart:232` "geçersiz kelime uyarı rengindedir" | Tüm kombinasyonlar gerçek veriyle taranır (`gereksinim_test.dart:52-70`). Boşluk yok. |
| 3 | Büyük/küçük harf ve Türkçe karakter; "IŞIK"/"ışık"; i/İ ve ı/I karışmaz | `domain/services/ortak_vaka_test.dart:85` normalizasyon grubu; vakalar `shared/test-vakalari.json:4-10` (IŞIK→ışık, ISIK→ısık, İ=i, I=ı, i≠ı); denetleme vakaları `:34` (IŞIK+LI kabul) ve `:35` (İŞİK+Lİ ret). `domain/services/turkce_metin_test.dart:47` "tam Türkçe alfabe". `domain/services/kelime_turu_kok_gecisi_test.dart:168` "aynı kökün farklı yazımları tek kök sayılır" | Boşluk yok. |
| 4 | Aynı kelime ikinci kez: ek puan yok, "zaten bulundu" uyarısı | Ortak vaka `shared/test-vakalari.json:38` ve `:39` (ZatenBulundu, 0 puan, skor değişmez). `domain/services/kelime_turu_kok_gecisi_test.dart:139` "yeni kök yoksa son kök tamamlanmış kalır ve tur sürer" (`:150` zatenBulundu). `presentation/view_models/oyun_view_model_test.dart:243` "zaten bulundu 0 puan verir ve satırı yinelemez". `presentation/ana_ekran_test.dart:200` "gönderim sonrası mesaj rengi sonuca göre değişir" (`:211` zatenBulundu rengi) | Uyarı metni ViewModel'de ve ekranda sınanır. Boşluk yok. |
| 5 | Tur sonunda skor görünür; "Yeni oyun" yeni kök ve kart seti verir; her kökün en az bir türetmesi var | `presentation/ana_ekran_test.dart:233` "tur bitince panel üstte çıkar ve yeni oyun başlatır". `presentation/view_models/oyun_view_model_test.dart:371` "10. hamlede tur biter, rekor kaydedilir"; `:390` "yeni tur skoru, hamleyi ve listeleri sıfırlar". `domain/integration/gereksinim_test.dart:86` "yeniTur hamle ve skoru sıfırlar, türetmesi olan kök seçer". `domain/services/kelime_turu_test.dart:95` "türetmesi olmayan kök seçilmez". `infrastructure/veri/veri_tutarliligi_test.dart:53` "her kökün en az bir türetmesi vardır" | **Aynı kökün art arda gelmeyeceğini kanıtlayan test yok, kabul kriterini bozmaz, v1 sonrası.** `yeniTur` kökü yeniden rastgele seçer. "Turda daha önce çıkmamış kök" kuralı yalnızca tur içi kök geçişinde sınanır (`kelime_turu_kok_gecisi_test.dart:70`). |
| 6 | Bir kelimeye 3'ten fazla ek eklenemez; 4. kart seçimi reddedilir | `presentation/ana_ekran_test.dart:184` "4. kart eklenemez: tüm kartlar pasifleşir". `presentation/view_models/oyun_view_model_test.dart:182` "4. kart eklenmez, uyarı verir ve hamle düşmez". `domain/integration/gereksinim_test.dart:72` "4 kartlık her dizi reddedilir". Ortak vaka `shared/test-vakalari.json:33`, `:40`, `:41` | Arayüz ve alan kuralı birlikte kapsanır. Boşluk yok. |
| 7 | Tur 10. hamleden sonra biter; hamle sayacı her tur 10'dan başlar | `domain/services/kelime_turu_test.dart:32` "her gönderim 1 hamle; 10. hamlede tur biter"; `:46` "11. hamle StateError verir ve durum değişmez"; `:70` "yeniTur sayaç ve skoru sıfırlar". `domain/integration/gereksinim_test.dart:86`. `presentation/view_models/oyun_view_model_test.dart:371` ve `:390`. Kök geçişinde sayaç sürer: `domain/services/kelime_turu_kok_gecisi_test.dart:53` "kök değişince hamle sayacı sıfırlanmaz, skor korunur" | Boşluk yok. |
| 8 | En yüksek skor Preferences ile saklanır; yeniden açılışta görünür | `infrastructure/skor/preferences_yuksek_skor_deposu_test.dart:74` "kaydedilen skor yeniden açılışta okunur"; `:67` anahtar okuma; `:113` "rekordan düşük ya da eşit skor kalıcı depoya yazılmaz". `application/services/oyun_servisi_test.dart:28` "tur sonu: skor yüksek skordan büyükse yazılır". `presentation/view_models/oyun_view_model_test.dart:371` | **Gerçek cihazda elle doğrulandı (kullanıcı beyanı, 9 Aralık 2026).** Testteki "yeniden açılış", `shared_preferences` sahte deposuyla simüle edilir, gerçek cihaz yeniden başlatması değildir. |

## Özet

- **Tamamen otomatik karşılanan:** 2, 3, 4, 6, 7.
- **Otomatik, notla:** 5 (aynı kök notu, v1 sonrası).
- **Yalnızca elle (kullanıcı beyanı):** 1.
- **Otomatik + gerçek cihazda elle (kullanıcı beyanı):** 8.

## Web (arkadaş beta test kanalı)

Web v1 kapsamında değildir (`docs/MVP.md` "Web: arkadaş beta test kanalı"). Kriter 1'deki "uçak modunda" koşulu web için geçerli değildir; ilk açılış internet ister.

| Konu | Kanıt | Boşluk / not |
|---|---|---|
| Rekor F5'ten sonra korunuyor, "Yeni oyun"da sıfırlanmıyor | **Tarayıcıda elle doğrulandı (kullanıcı beyanı, 9 Aralık 2026).** | Otomatik web testi yok. Testlerdeki "yeniden açılış" sahte `shared_preferences` deposuyla simüle edilir, gerçek tarayıcı yenilemesi değildir. |
| Gizli pencerede çalışıyor | **Tarayıcıda elle doğrulandı (kullanıcı beyanı, 9 Aralık 2026).** | Otomatik test yok. |
| Geniş ekranda 480 dp'lik ortalanmış sütun | **Tarayıcıda elle doğrulandı (kullanıcı beyanı, 9 Aralık 2026).** Ayrıca `presentation/ana_ekran_genis_test.dart` (1200 dp'de içerik 480 dp'yi aşmaz ve ortalanır; 360 dp'de değişmez; tur sonu paneli 240–320 dp). | Test VM'de ölçü doğrular, görünümü değil. |

## Çalıştırma kanıtı (9 Aralık 2026)

- `cd app && flutter analyze` → "No issues found!"
- `cd app && flutter test` → "+222: All tests passed!"
- `dotnet test KelimeOyunu.sln` → Domain 70, Application 14, Infrastructure 13; hepsi başarılı, 0 başarısız (toplam 97).
- `cd app && flutter build windows` → `build\windows\x64\runner\Release\ek_avi.exe` derlendi. Sürüm bilgisi: ProductName "Ek Avı", CompanyName "Berkaycan Akkoç".

- `web-beta` branch'i, commit `4ff4c65` (geniş ekran düzeltmesi) sonrası: `flutter analyze` → "No issues found!"; `flutter test` → "+225: All tests passed!"; `dotnet test KelimeOyunu.sln` → 13 + 14 + 70, hepsi başarılı; `flutter build web` → `√ Built build\web`.

## Henüz yapılmayanlar

- Elle kabulün (kriter 1 ve 8) hangi cihazlarda yapıldığı kayıtlı değil, yalnızca kullanıcı beyanı var.
- Web elle kabulünün hangi tarayıcı ve sürümlerde yapıldığı kayıtlı değil, yalnızca kullanıcı beyanı var.
