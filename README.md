# Ek Avı

Kök kelimelere ek kartları ekleyerek yeni kelimeler türettiğin, çevrimdışı oynanan Türkçe kelime oyunu.

## Ekran görüntüleri
<table>
<tr>
<td width="33%" valign="top"><img src="docs/ekran-goruntuleri/readme/01-acilis.png" width="260" alt="Açılış ekranı"></td>
<td width="33%" valign="top"><img src="docs/ekran-goruntuleri/readme/02-gecerli-kelime.png" width="260" alt="Geçerli kelime bulunduktan sonraki ekran"></td>
<td width="33%" valign="top"><img src="docs/ekran-goruntuleri/readme/03-tur-sonu.png" width="260" alt="Tur sonu ekranı"></td>
</tr>
<tr>
<td align="center">Açılış: kök, gizli kelimelerin ek sayıları ve ek kartları</td>
<td align="center">Geçerli kelime: iki ekli "inançlılık", +3 puan</td>
<td align="center">Tur sonu: tur skoru ve en yüksek skor</td>
</tr>
</table>

## Nasıl oynanır
- Ekrandaki köke en fazla 3 ek kartı ekleyip kelimeyi gönderirsin.
- Her tur 10 hamledir ve her gönderim 1 hamle harcar.
- Geçerli ve yeni bir kelime, ek sayısı + 1 puan kazandırır. Geçersiz ve tekrar gönderim 0 puan verir, yine de hamle harcar.
- Bir kökün bütün kelimelerini bulunca yeni kök gelir.

## Özellikler
- Hedef platformlar Windows ve Android; ikisinde de internet gerektirmez. Web sürümü yalnızca beta testi içindir.
- 100 kök, 17 ek kartı, 300 kelime.
- En yüksek skor cihazda saklanır.

## Teknolojiler
- Flutter / Dart, Provider, shared_preferences
- C# / .NET 10: oyun kurallarının ve veri katmanının C# karşılığı (ileride yazılacak API için)

## Mimari
Clean Architecture: `domain`, `application`, `infrastructure`, `presentation`. Flutter uygulamasında bağımlılık yönü bir testle denetlenir.

## Gereksinimler
- Flutter 3.50.2 veya üstü (Dart 3.14.2 veya üstü)
- .NET 10 SDK (C# testleri için)
- Windows derlemesi için Visual Studio'nun "Desktop development with C++" bileşeni

## Testler
Dart ve C# testleri aynı ortak vaka dosyasını (`shared/test-vakalari.json`) çalıştırır; böylece harf dönüşümü, kelime denetimi ve puanlama için yazılan vakalarda iki dilin ayrışması yakalanır. Testler `flutter test` ve `dotnet test` ile çalışır:

```bash
cd app
flutter test
```

Depo kökünden:

```bash
dotnet test KelimeOyunu.sln
```

## Çözdüğüm bir sorun: Türkçe büyük/küçük harf
Türkçede `İ` küçülünce `i`, `I` küçülünce `ı` olur. Varsayılan dönüşüm bunu yanlış yapabildiği için kelime karşılaştırmasındaki bütün harf dönüşümlerini her iki dilde tek bir yerde (`TurkceMetin`) topladım.

## Çalıştırma
```bash
cd app
flutter run -d windows
```

## Sırada ne var
- ASP.NET Core API

---
Claude Code ile birlikte geliştirildi; tasarım kararları ve içerik bana ait.
