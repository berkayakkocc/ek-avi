# Ek Avı — proje kuralları

Ek Avı: çevrimdışı oynanan Türkçe kelime oyunu (Windows + Android; web yalnızca arkadaş beta test kanalı, v1 kapsamı değil). Oyuncu bir kök kelimeye ek kartları ekleyerek kelime türetir. Yedek: MAUI sürümü `maui-v1` etiketinde.

## Klasörler
- `app/`: Flutter uygulaması. Katmanlar `lib/domain`, `lib/application`, `lib/infrastructure`, `lib/presentation`; state Provider + ChangeNotifier. Testler `app/test/` altında. `app/web/`: web hedefinin dosyaları (`index.html`, `manifest.json`, ikonlar).
- `api/`: C# `KelimeOyunu.Domain`, `.Application`, `.Infrastructure`, `.TestHelpers` ve `.Tests` projeleri. ASP.NET API Aşama 11'de, ayrı planla.
- `shared/`: tek kaynak. `kelimeler.json` (kelime verisi), `test-vakalari.json` (ortak test vakaları).
- `docs/`: `MVP.md` (gereksinimler, kararlar), `tasarim.md` (renk, ölçü, yerleşim), `flutter-gecis-plani.md` (aşamalar ve durum).

## Komutlar
- `cd app && flutter analyze` → 0 sorun
- `cd app && flutter test` (testler `../shared` okuduğu için `app/` içinden çalışır)
- Kökten: `dotnet test KelimeOyunu.sln`
- Windows derlemesi: `cd app && flutter build windows`
- Web derlemesi: `cd app && flutter build web` (çıktı `app/build/web`)

## Katman yönü
- Dart: `domain` yalnızca Dart SDK'yı import eder (`dart:ui` ve `package:flutter` yok); `application` → `domain`; `infrastructure` → `application`/`domain`, `presentation`'a bağlanmaz; `presentation` `infrastructure`'ı import etmez, onu yalnızca `main.dart` (composition root) görür; `shared_preferences` ve `rootBundle` yalnızca `infrastructure`'da. `app/test/domain/bagimlilik_test.dart` bunu denetler.
- C#: `Domain` hiçbir projeye referans vermez; `Application` ve `Infrastructure` yalnızca `Domain`'e referans verir.

## Tek kaynak
- Oyun sabitleri (hamle sınırı, en fazla ek, puan formülü) yalnızca `OyunKurallari`'nda.
- Büyük/küçük harf dönüşümü yalnızca `TurkceMetin` içinde. Tek istisna: `app/lib/infrastructure/veri/kelime_deposu.dart`'taki JSON anahtar karşılaştırması.
- Renkler yalnızca `app/lib/presentation/tema/renkler.dart`'ta; başka yerde `Color(0x...)` yok.
- Kullanıcıya görünen metinler yalnızca `app/lib/presentation/metinler/ui_metinleri.dart`'ta. Tek istisna: `app/web/index.html` ve `app/web/manifest.json`'daki başlık, ad ve açıklama metinleri (Dart'tan okunamaz; değişirse üçü elle eşit tutulur).
- Değerler `docs/tasarim.md` ve bu dosyalarda durur; kopyalanmaz.

## Veri ve ortak vakalar
- Kelime listesi `shared/kelimeler.json`'da değişir. `app/assets/kelimeler.json` onun byte-byte kopyası olmalı (`kelime_dosyasi_esitligi_test.dart` kontrol eder).
- Ortak vakalar `shared/test-vakalari.json`'da. Dart `ortak_vaka_test.dart` ve C# `OrtakVakaTestleri` aynı dosyayı çalıştırır; vaka eklenince ikisi de geçmeli.

## Alan modeli (ayrıntı: `docs/MVP.md`)
- Bir kelimede en fazla 3 ek kartı; 4 kartlık gönderim geçersizdir ve 1 hamle düşer.
- Her gönderim 1 hamledir, tur 10 hamlede biter. Puan = ek sayısı + 1.
- Aynı kelime ikinci kez gönderilirse "zaten bulundu" olur, 0 puan.
- Kökün tüm kelimeleri bulununca aynı turda yeni kök gelir; hamle sayacı sıfırlanmaz.
- Karşılaştırma `tr-TR`: `İ`=`i`, `I`=`ı`; `i`≠`ı`, `İ`≠`ı`, `I`≠`i`, `İ`≠`I`.

## Çalışma akışı
- Test-first. Testler uygulamaya uydurulmak için değiştirilmez; hata bulunursa test kırmızı kalır ve raporlanır.
- Commit yalnızca kullanıcı isteyince atılır.
- İş, code-reviewer APPROVE vermeden bitmiş sayılmaz.

## "Bitti" kuralı
- İş bitince `docs/flutter-gecis-plani.md`'deki durum satırı ve gerekiyorsa bu dosya güncellenir.
- Kanıt olmadan "bitti" denmez: çalıştırılan komutun çıktısı (test sayısı, analyze sonucu) gösterilir. Komut çalıştırılamadıysa bu açıkça söylenir.

## Yapılmayacaklar
- `app/assets/kelimeler.json`'u tek başına düzenleme (önce `shared/`).
- Provider dışında state paketi (Riverpod, BLoC) ekleme.
- Kullanıcıya sormadan yeni paket ekleme.
- Testi geçirmek için testi değiştirme veya atlama.
- `maui-v1` etiketine dokunma.
