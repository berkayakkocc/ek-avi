# Ek Avı — Flutter + .NET API geçiş planı

**Durum:** Aşama 1–10 uygulandı. Web beta `web-beta` branch'inde sürüyor (aşağıda "Web beta"). Sıradaki: Aşama 11 (ayrı plan). Yedek: etiket `maui-v1`.

## Hedef yapı

```
app/        Flutter uygulaması (Windows + Android; web: yalnızca beta test kanalı)
api/        .NET: Domain, Application, Infrastructure, TestHelpers, Tests, + Api (sonraki faz)
shared/     kelimeler.json (tek veri kaynağı) + test-vakalari.json (ortak test vakaları)
docs/       MVP.md, tasarim.md, bu plan
```

MAUI projesi (`api/KelimeOyunu/`) Aşama 10'da kaldırıldı; geri dönüş için `maui-v1` etiketi var.

## Alınmış kararlar (plan bunlara uyar)

1. Çevrimdışı oyun: kelime denetimi ve tr-TR normalizasyonu Dart'ta da yazılır. API yalnızca günün kökü, skor tablosu ve kelime listesi güncellemelerini sağlar (sonraki faz).
2. Tek kaynak: kurallar ve kelimeler `shared/` altında. C# ve Dart testleri `shared/test-vakalari.json` içindeki aynı vakaları çalıştırır.
3. Flutter katmanları: `domain / application / infrastructure / presentation`. Soyutlar ayrı klasörde.
4. MVP.md'deki 7 karar ve tasarim.md aynen korunur.
5. State management: Provider + ChangeNotifier.
6. Flutter aşamaları için generic `flutter-developer` agent'ı kurulur. Aşama 4'ten önce ayrı adımda kurulur. `mobil-developer` yalnızca MAUI içindir.

## Kurallar (her aşama için geçerli)

- Her aşama küçük, tek başına derlenip test edilebilir ve ayrı commit olur.
- Test-first: önce başarısız test, sonra en az kod, sonra temizlik.
- Kapsam hedefi %80 (C# ve Dart). Bitti sayılması için code-reviewer APPROVE şarttır (proje CLAUDE.md ve ~/.claude/CLAUDE.md).
- Commit yalnızca kullanıcı istediğinde atılır.

## Aşamalar

### Aşama 1 — C# projelerini `api/` altına taşı (uygulandı)
- **Amaç:** Domain, Application, Infrastructure, TestHelpers, üç test projesi ve MAUI projesi `api/` altına taşındı. `git mv` ile geçmiş korunur. İç klasör yapıları değişmedi.
- **Yapan:** backend-developer. senior-agent koordine eder.
- **Bitti kriteri:** `dotnet test` yeşil (96 test). MAUI Windows hedefi derleniyor ve açılıyor. Sln ve csproj yolları güncel.
- **Risk:** Veri dosyası yolu (`..\KelimeOyunu\Resources\Raw\kelimeler.json`) test csproj'larında bağlandı. Aşama 2'de bu bağlantı `shared/` yoluna geçer.
- **Flutter notu:** Yok, bu aşama yalnızca .NET.

### Aşama 2 — Kelime verisini `shared/` altına taşı
- **Amaç:** `Resources/Raw/kelimeler.json` → `shared/kelimeler.json`. Veri yükleyicilerinin ve test csproj bağlantılarının yolu güncellenir.
- **Yapan:** backend-developer.
- **Bitti kriteri:** `dotnet test` yeşil. Veri tutarlılık testleri (`root + affixes == word`, tekil kelimeler, geçerli kart ve kök referansları) yeni yoldan okur.
- **Risk:** MAUI'nin `Resources/Raw` paketlemesi bozulabilir. Geçici olarak MAUI bağlantısı (`MauiAsset`) yeni yola yönlendirilir.

### Aşama 3 — Ortak test vakaları (`shared/test-vakalari.json`)
- **Amaç:** Kurallara dayalı test vakalarını JSON'a taşımak: geçerli kelimeler, 4 kart reddi, tur kuralları (10 hamle, puan, "zaten bulundu", yüksek skor), tr-TR normalizasyonu (`İ==i`, `I==ı`, `i!=ı`).
- **Yapan:** backend-developer. C# testleri bu JSON'u okuyacak şekilde yeniden bağlanır.
- **Bitti kriteri:** Aynı JSON'daki vakalar C# testlerinde geçer. Vaka dosyası şeması `shared/README.md` içinde belgelenmiş.
- **Risk:** JSON şeması C# ile Dart'ta farklı okunabilir. Şema tek bir yerde (`shared/README.md`) tanımlanır.
- **Flutter notu:** Dart'ta `dart:io` ile bu JSON okunur. Testler `app/` içinden çalıştığı için göreli yol `../shared` olur.

### Aşama 4 — Flutter iskeleti (`app/`)
- **Amaç:** `flutter create` ile Windows ve Android hedefli proje. Katman klasörleri (`domain/`, `application/`, `infrastructure/`, `presentation/`). Boş bir ekran ve bir örnek test.
- **Yapan:** flutter-developer (generic). Aşama 4'ten önce kurulur.
- **Bitti kriteri:** `flutter test` ve `flutter build windows` çalışır. `flutter analyze` hatasız.
- **Risk:** Flutter sürümü değişirse paketler güncellenir. Asgari sürüm `pubspec.yaml` (`environment`) ile belirtilir.
- **Flutter notu:** `pubspec.yaml` paket bağımlılıklarını, `main()` ise giriş noktasını tanımlar. Widget her şeydir: arayüz ve düzen de widget'tır.
- **Not:** Android doğrulandı.

### Aşama 5 — Domain (Dart)
- **Amaç:** `TurkceMetin` (tr-TR normalizasyonu), `OyunKurallari` sabitleri (10 hamle, en fazla 3 ek, puan = ek + 1), `KelimeDenetleyici`, `KelimeTuru` modelleri.
- **Yapan:** flutter-developer, test-first.
- **Bitti kriteri:** Aşama 3'teki ortak vakalar Dart testinde geçer. Domain bağımlılıksız (yalnızca Dart SDK).
- **Risk:** Dart'ın `toLowerCase()` metodu tr-TR'ye göre çalışmaz. `İ` ve `I` dönüşümü açıkça yazılır: önce `İ→i`, `I→ı`, sonra küçük harf.
- **Flutter notu:** Dart'ta `String` ve `List` değişmezdir. Sabitler `const` ile tanımlanır.

### Aşama 6 — Application (tur durumu)
- **Amaç:** Tur kullanım senaryoları: kelime gönderme, kart ekleme (4. kart reddi), hamle sayacı, puan, tekrar kontrolü, kök tamamlanınca yeni kök.
- **Yapan:** flutter-developer, test-first.
- **Bitti kriteri:** Tur kuralları testleri geçer. Application yalnızca Domain'e bağlı. Soyut portlar `application/ports/` altında.
- **Risk:** Kök değişiminde hamle sayacının sıfırlanmaması kritik. Ayrı test yazılır.
- **Flutter notu:** Saf Dart sınıfları Flutter'a bağlı değildir, bu yüzden kolay test edilir.

### Aşama 7 — Infrastructure (Dart)
- **Amaç:** Kelime deposu (`shared/kelimeler.json` kopyasını okur) ve yüksek skor deposu (`shared_preferences` paketi).
- **Yapan:** flutter-developer, test-first.
- **Bitti kriteri:** Yüksek skor tur sonrası kalıcı. Yeniden açılışta son en yüksek skor okunur (MVP kabul kriteri 8).
- **Risk:** Flutter asset'leri `app/` dışından okunamaz. Çözüm: `app/assets/kelimeler.json` dosyası `shared/` ile byte-byte eşit olmalı. Bunu Dart testi kontrol eder. Kopyalama betiği gerekmez.
- **Not:** Yükleyicide `List.unmodifiable` kullan.
- **C#'tan bilinçli ayrılış:** `IEnYuksekSkorDeposu.yuksekSkoriKaydet` `Future<void>` döner ve `OyunServisi.gonder` async olup kaydı bekler. C# tarafında `Preferences.Set` senkron `void`'dir; `shared_preferences` yazması ise asenkrondur. Yazma hatası yutulmasın, çağırana ulaşsın diye `Future<void>` seçildi.
- **Flutter notu:** `Future` ve `async/await` ile dosya ve kalıcı depolama okunur.

### Aşama 8 — Presentation (ekranlar)
- **Amaç:** Tasarım (`docs/tasarim.md`) ve MVP kabul kriterlerine göre ekranlar. Türkçe metinler tek bir sınıfta. Renk ve yazı stilleri tek temada (`ThemeData`).
- **Yapan:** flutter-developer. ui-designer yalnızca tasarım değişirse çağrılır.
- **Bitti kriteri:** Widget testleri geçer. Gönder ve Temizle alt yarıda; tur sonu paneli üstte. Windows ve Android'de elle kabul testi.
- **Risk:** Telefonda kaydırmadan sığma. `Grid`, `Row`, `Column` kullanılır. MAUI'deki `FlexLayout` yasağı kalkar ama Android sorunu tekrarlanmaz diye not edilir.
- **Flutter notu:** `StatelessWidget` ve `StatefulWidget` farkı. State management olarak Provider + ChangeNotifier uygulanır (MAUI'deki ViewModel + `INotifyPropertyChanged` karşılığı).

### Aşama 9 — Kabul ve paralel doğrulama
- **Amaç:** MVP kabul kriterleri 1–8 Flutter sürümünde tek tek doğrulanır. Uçak modunda Windows ve Android'de tam tur oynanır.
- **Yapan:** Kullanıcı elle doğrular. flutter-developer kontrol listesini hazırlar.
- **Bitti kriteri:** Kabul kriterlerinin tamamı işaretli. Tüm testler yeşil.
- **Risk:** Windows ve Android'de davranış farkı (klavye, yazı tipi).
- **Kabul eşlemesi:** [asama-9-kabul.md](asama-9-kabul.md) (kriter 1–8, test dosyası:satır, boşluk notları).

### Aşama 10 — MAUI kaldırma
- **Amaç:** `api/KelimeOyunu/` altındaki MAUI projesi (`Views/`, `ViewModels/`, `Controls/`, `Platforms/`, `Resources/Styles/`, `Metinler/`, `Infrastructure/`) silinir. Sln'den çıkarılır.
- **Yapan:** backend-developer (dosya ve sln düzeni).
- **CLAUDE.md:** Proje kökündeki CLAUDE.md bu aşamada Flutter'a göre yeniden yazıldı. Kapsam için aşağıdaki "CLAUDE.md'de değişmesi gerekenler" bölümüne bakılır.
- **Bitti kriteri:** Aşama 9 bitti. `maui-v1` etiketi yedek olarak duruyor. `api/` ve `app/` derleniyor.
- **Risk:** Geri alma için yalnızca `maui-v1` etiketi var. Kaldırma ayrı commit olur.

### Web beta (v1 dışı, `web-beta` branch'i)
- **Amaç:** Oyunu tarayıcıda arkadaşlara denetletmek. v1 kapsamı değildir; yalnızca test kanalıdır (`docs/MVP.md` "Web: arkadaş beta test kanalı").
- **Yapılanlar:**
  - `app/web/` eklendi (`flutter create --platforms=web`), başlık ve açıklama "Ek Avı" yapıldı (commit `c814f41`).
  - Geniş ekranda içerik 480 dp'lik ortalanmış sütunda tutuldu; `Olculer.icerikEnFazlaGenislik`, `docs/tasarim.md` "Geniş ekran", `app/test/presentation/ana_ekran_genis_test.dart` (commit `4ff4c65`).
  - Skor satırına "Rekor" göstergesi eklendi (commit `448ecac`).
  - Kurallardan türetilen "Nasıl oynanır" bilgisi, skor çubuğunun yanındaki yardım düğmesiyle açılan diyaloğa taşındı (`docs/tasarim.md` "Nasıl oynanır"). Önceki "altta görünür, yer yoksa gizlenir" sürümü (commit `bc4b624`) kaldırıldı: küçük ekranda ve liste doldukça kayboluyordu.
- **Bitti kriteri:** `flutter analyze` 0 sorun, `flutter test` yeşil, `flutter build web` derleniyor, tarayıcıda elle kabul (`docs/asama-9-kabul.md` "Web"), code-reviewer APPROVE.
- **Açık işler:**
  - `app/web/manifest.json`'daki Flutter şablon rengi (`#0175C2`) ve ikonlar uygulamanın gerçek renk ve ikonlarıyla değişmeli.
  - Barındırma yeri seçilmedi (ücretsiz, özel depodan yayın; erişim koruması kararı).
  - `flutter test --platform chrome` desteklenmez: `dart:io` kullanan testler yalnızca VM'de koşar. Web için ayrı test stratejisi kararı verilmedi.
  - `web-beta`, `master`'a birleştirilmedi.
- **Risk:** Rekor tarayıcıya ve adrese bağlıdır; adres değişirse rekor sıfırlanır. İlk açılış internet ister.

### Aşama 11 — API (bu planın dışında, ayrı plan)
- **Amaç:** ASP.NET Core Api projesi: günün kökü, skor tablosu, kelime listesi güncellemesi.
- **Bitti kriteri:** Ayrı plan yazılır. Bu planın konusu değildir.

## CLAUDE.md'de değişmesi gerekenler (Aşama 10'da uygulandı; proje CLAUDE.md'si yazıldı, kullanıcı CLAUDE.md'si kapsam dışı)

Proje CLAUDE.md dosyası:
- **Proje ve Projeler:** MAUI'den Flutter + `api/` yapısına.
- **Kaynaklar:** Veri yolu `Resources/Raw/kelimeler.json` → `shared/kelimeler.json`. Ortak testler için `shared/test-vakalari.json` eklenir.
- **Alan modeli:** Değişmez.
- **Zorunlu testler:** Ortak vakaların C# ve Dart'ta aynı şekilde çalıştığı kuralı eklenir.
- **Mimari sınırlar:** MAUI maddeleri (FlexLayout, `Colors.xaml`, ViewModel renk anahtarı, `KelimeVerisiSaglayici`) Flutter karşılıklarına çevrilir. Proje yolları `api/` altına.
- **Komutlar:** `dotnet test` ve MAUI build yolları `api/` altına. `flutter test` ve `flutter build windows` eklenir. Android çalıştırma komutu MAUI'den çıkar.
- **Tek kaynak (DRY):** Renkler `Colors.xaml` yerine Flutter temasında, Türkçe metinler `Metinler/` yerine Dart metin sınıfında.

Kullanıcı CLAUDE.md (`~/.claude/CLAUDE.md`):
- MAUI ve mobil-developer agent'ına dair satırlar. Flutter aşamaları için flutter-developer akışı eklenir.
