# Ek Avı — proje kuralları

Bu dosya proje kökünden okunur. Genel geliştirme akışı kullanıcının `~/.claude/CLAUDE.md` dosyasında; burada yalnızca bu projeye özel kurallar var.

## Proje

- Ek Avı: .NET MAUI ile yazılmış Türkçe kelime oyunu. Oyuncu bir kök kelimeye ek kartı ekleyerek kelime türetir.
- Projeler: `KelimeOyunu` (MAUI uygulaması; sunum ve composition root), `KelimeOyunu.Domain`, `KelimeOyunu.Application`, `KelimeOyunu.Infrastructure` ve her birinin `.Tests` projesi (xUnit).
- Hedef platformlar: Windows ve Android.

## Kaynaklar

- Gereksinimler ve kararlar: `docs/MVP.md`
- Ekran tasarımı (renk, yazı boyutu, boşluk, bileşen durumları, yerleşim): `docs/tasarim.md`
- Bu değerler yalnızca o dosyalarda tutulur; burada kopyalanmaz.

## Alan modeli

- Bir turda bir kök ve o köke ait ek kartları verilir. Oyuncu kartları sırayla ekleyip kelime gönderir.
- Bir kelimede en fazla 3 ek kartı. 4 kart içeren gönderim geçersiz sayılır ve 1 hamle düşer.
- Her gönderim 1 hamledir; tur 10 hamlede biter. Puan = ek sayısı + 1.
- Aynı kelime bir turda ikinci kez gönderilirse "zaten bulundu" olur ve 0 puan verir.
- Bir kökün listedeki tüm geçerli kelimeleri bulununca aynı turda yeni kök gelir; hamle sayacı sıfırlanmaz.
- Veri dosyası: `Resources/Raw/kelimeler.json`. Anahtarlar: `roots`, `cards`, `words` (her kelimede `word`, `root`, `affixes`). Her kökte en az 1 geçerli türetme bulunur; kelime sayısı kökten köke değişebilir.
- Başlıca tipler: `KelimeDeposu.Yukle`, `KelimeDenetleyici.GecerliMi`, `KelimeTuru`, `IEnYuksekSkorDeposu`.
- Türkçe metin karşılaştırması `TurkceMetin.Normalize` ile ve `tr-TR` kültürüyle yapılır: `İ` = `i`, `I` = `ı`; `i` ≠ `ı`, `İ` ≠ `ı`, `I` ≠ `i`, `İ` ≠ `I`.

## Zorunlu testler

- Listedeki geçerli kelimeler kabul edilir; listede olmayan 1–3 kartlık birleşimler reddedilir.
- Veri tutarlılığı: `root + affixes == word`, kelimeler tekil, kart ve kök referansları geçerli.
- 4 kart reddi, tur kuralları (10 hamle, puan, zaten bulundu, yüksek skor), tr-TR normalizasyonu.
- Testler uygulama kodunu değiştirmez. Bir hata bulunursa test kırmızı kalır ve raporlanır.

## Mimari sınırlar

- Katmanlar: `KelimeOyunu.Domain` (hiçbir projeye referans vermez), `KelimeOyunu.Application` (yalnızca Domain'e), `KelimeOyunu.Infrastructure` (saf net10.0, yalnızca Domain'e), `KelimeOyunu` (MAUI kökü; composition root, hepsine referans verebilir). Her katmanın `.Tests` projesi vardır.
- UI bağımlılığı yalnızca `KelimeOyunu` projesindedir. MAUI'ye bağlı altyapı (Preferences, uygulama paketi akışı, `KelimeVerisiSaglayici`) kökteki `Infrastructure/` klasöründedir.
- Arayüzde `FlexLayout` kullanılmaz; Android'de çöküyor. `Grid`, `HorizontalStackLayout` ve `VerticalStackLayout` kullanılır.
- Mesaj rengi ViewModel'de seçilir ve XAML'e bağlanır; ViewModel rengi hex olarak değil, `Colors.xaml` anahtarıyla (ör. `Bulundu`, `Warn`, `Metin`) okur. Renk, mesaj metni atandıktan sonra ayarlanır; çünkü `Mesaj` ataması rengi varsayılana sıfırlar.

## Komutlar

- Tüm testler: `dotnet test KelimeOyunu.sln` (ya da tek proje: `dotnet test KelimeOyunu.Domain.Tests/KelimeOyunu.Domain.Tests.csproj`; aynı şekilde Application ve Infrastructure)
- Windows derlemesi: `dotnet build KelimeOyunu.csproj -f net10.0-windows10.0.19041.0`
- Android çalıştırma: `dotnet build KelimeOyunu.csproj -t:Run -f net10.0-android` (`ANDROID_HOME` kullanıcı ortamında tanımlı; emülatörün açık olması gerekir)

## Tasarım ilkeleri

- Kök ekranda tek yerde, büyük yazılır; önizleme kökü tekrar etmez.
- Puan, kalan hamle ve kök ilerlemesi tek satırda okunur.
- Gönder ve Temizle alt yarıda durur; telefonda kaydırmadan sığar.
- Tur sonu paneli üst katmanda gösterilir.
- Ayrıntılar ve değerler: `docs/tasarim.md`.

## Tek kaynak (DRY)

- Oyun sabitleri (hamle sınırı, en fazla ek sayısı, puan formülü) Domain'de `OyunKurallari` sınıfında tanımlanır; başka yerde sayı olarak yazılmaz.
- Türkçe metin işlemleri yalnızca `TurkceMetin` üzerinden yapılır.
- Renkler yalnızca `Resources/Styles/Colors.xaml` içinde tanımlanır. C# kodunda hex değeri yazılmaz; kaynak anahtarıyla erişilir.
- Görsel stiller `Resources/Styles/Styles.xaml` içinde tanımlanır.
- Tekrar eden UI parçaları `Controls/` içinde tek yerde tutulur.
- Kullanıcıya gösterilen mesaj metinleri tek bir metinler sınıfında tutulur.
- Testlerde ortak veri `TestHelpers/` klasöründe bulunur.
- Yeni kod yazmadan önce mevcut bir karşılığı olup olmadığına bakılır.
