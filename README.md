# Ek Avı

Kök kelimelere ek kartları ekleyerek yeni kelimeler türettiğin, çevrimdışı oynanan Türkçe kelime oyunu.

## Ekran görüntüleri
<img src="docs/ekran-goruntuleri/readme/01-acilis.png" width="480" alt="Açılış ekranı">

*Açılış: kök kelime, bulunacak kelimeler ve ek kartları.*

<img src="docs/ekran-goruntuleri/readme/02-gecerli-kelime.png" width="480" alt="Geçerli kelime bulunduktan sonraki ekran">

*Geçerli kelime: iki ekli "inançlılık" 3 puan kazandırır.*

<img src="docs/ekran-goruntuleri/readme/03-tur-sonu.png" width="480" alt="Tur sonu ekranı">

*Tur sonu: tur skoru ve en yüksek skor.*

## Nasıl oynanır
- Ekrandaki köke en fazla 3 ek kartı ekleyip kelimeyi gönderirsin.
- Her tur 10 hamledir. Puan = ek sayısı + 1.
- Bir kökün bütün kelimelerini bulunca yeni kök gelir.

## Özellikler
- Windows ve Android'de internet gerektirmez.
- 100 kök, 17 ek kartı, 300 kelime.
- En yüksek skor cihazda saklanır.
- Hedef platformlar: Windows ve Android. Web sürümü yalnızca beta testi içindir.

## Teknolojiler
- Flutter / Dart, Provider, shared_preferences
- C# / .NET 10: oyun kurallarının ve veri katmanının C# karşılığı (ileride yazılacak API için)

## Mimari
Clean Architecture: `domain`, `application`, `infrastructure`, `presentation`. Flutter uygulamasında bağımlılık yönü bir testle denetlenir.

## Testler
Dart ve C# testleri aynı ortak vaka dosyasını (`shared/test-vakalari.json`) çalıştırır; böylece harf dönüşümü, kelime denetimi ve puanlama kurallarının iki dilde ayrışması yakalanır. Son çalıştırmada 253 Flutter ve 97 C# testi geçti.

```bash
cd app && flutter test
```

Depo kökünden:

```bash
dotnet test KelimeOyunu.sln
```

## Çözdüğüm bir sorun: Türkçe büyük/küçük harf
Türkçede `İ` küçülünce `i`, `I` küçülünce `ı` olur. Varsayılan dönüşüm bunu yanlış yapabildiği için kelime karşılaştırmasındaki bütün harf dönüşümleri her iki dilde tek bir yerde (`TurkceMetin`) toplandı.

## Çalıştırma
```bash
cd app
flutter run -d windows
```

## Sırada ne var
- ASP.NET Core API
