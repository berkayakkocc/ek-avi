# Kelime listesi büyütme planı (TASLAK)

**Durum:** Parti 1, 2 ve 3 tamamlandı (79 kök, 17 kart, 237 kelime). Kalan hedef: 79 kökten 100 köke (+21 kök, +63 kelime; Parti 4). Başlangıç hedefi: 100 kök, 300 kelime (bkz. Kararlar). Şema: `shared/README.md`.

## Mevcut durum (dosyadan okundu)

- Başlangıçta 20 kök, 60 kelime, 17 kart (Parti 1 sonrası 39 kök, 117 kelime; Parti 2 sonrası 59 kök, 177 kelime; Parti 3 sonrası 79 kök, 237 kelime). Her kökte tam 3 kelime vardı; kelimeler 1 veya 2 ekli (3 ekli kelime yok).
- Kartlar dört türetme ailesi: `lık/lik/luk/lük`, `lı/li/lu/lü`, `çı/çi/çü/cu/ci`, `sız/siz/suz/süz`. Eksik ünlü uyumu biçimleri: `cı`, `cü`, `çu`.
- Bir turda gösterilen kartlar, o kökün kelimelerindeki eklerin birleşimidir (`kelime_turu.dart`, `_kokSec`). Yani kart kümesini ayrı bir liste değil, kelimeler belirler.
- Listede olmayan 1–3 kartlık birleşim "geçersiz" sayılır. Oyuncu TDK'da var olan ama listede olmayan bir kelime kurarsa reddedilir.

Sonuç: 100 kök / 300 kelime, mevcut yoğunlukla (kök başına 3) aynıdır; +80 kök, +240 kelime gerekir.

## 1. Üretim yöntemi

1. **Kök seçimi:** Ek alan, gündelik, 1–3 heceli isim kökleri. Fiil kökü ve kökte sert/yumuşak ünsüz değişimi gerektirenler (`kitap`→`kitabı` gibi) alınmaz, çünkü kartlarda hal eki yok. Mevcut kökler tekrar edilmez.
2. **Aday üretimi (script):** Her kök için 17 kartın 1–3'lü tüm sıralı birleşimleri üretilir; yalnızca fonolojik olarak geçerli olanlar kalır: ünlü uyumu (son ünlüye göre `lı/li/lu/lü`), `ç/c` seçimi (sert ünsüzden sonra `ç`), ardışık aynı aileden kart yok. Çıktı: `kok, ekler[], kelime` aday listesi. Script `tools/` altında, `shared/` dışında durur.
3. **Eleme (insan + sözlük):** Adaylar TDK ile işaretlenir (bkz. 2). Yalnızca onaylananlar kayıt olur. Kök başına **3 kelime** (kural korunuyor; bkz. "Kök başına kelime sayısı").
4. **Eksik kartlar:** Yeni köklerin ihtiyacı varsa `cı`, `cü`, `çu` eklenir. Yeni bir türetme ailesi (ör. `-ce`, `-ımsı`) bu planın kapsamında değildir; ayrı karar.
5. **Yazım:** Kayıtlar mevcut sırayı (kök kök, kısadan uzuna) korur. `app/assets/kelimeler.json` kopyası `shared/` ile aynı commit'te güncellenir.

## 2. Doğrulama

| Denetim | Nasıl | Otomatik mi |
|---|---|---|
| `root + affixes == word`, tekil `word`, kök/kart referansları | Yeni test (Dart `test/veri/`, C# `Infrastructure.Tests/Veri`). **Bu kontrollerin mevcut testlerde olduğunu doğrulamadım**; yoksa ilk iş eklenir. | Evet |
| Her kökte en az 1 kelime | Aynı test | Evet |
| `kelime_dosyasi_esitligi_test.dart` | Mevcut | Evet |
| Türkçe doğruluğu (TDK) | Script, her `word` için TDK sözlüğüne bakar ve bulunmayanları `tools/tdk-rapor.txt` dosyasına yazar. Resmi, belgeli bir TDK API'si olduğunu doğrulamadım; kullanım koşulları ve erişim yolu uygulamadan önce kontrol edilir. Olmazsa elle denetim listesi (CSV) üretilir. | Kısmen |
| TDK'da olmayan ama geçerli türev | TDK çoğu `-lı/-sız/-cı` türevini maddelemez. Bu yüzden "TDK'da yok" otomatik ret değil, **insan incelemesi** işaretidir. Son karar kullanıcıda. | Hayır |
| tr-TR harf denetimi | Test: `word` ve ekler yalnızca `[a-zçğıöşü]` içerir (küçük harf), `İ`/`I` yok; her kayıt `TurkceMetin.normalize(x) == x`. | Evet |
| Ortak vakalar | `denetlemeVeri` ayrı küçük küme olduğu için etkilenmez; yine de iki taraf çalıştırılır. | Evet |

## 3. Parti planı

Her parti: 20 kök (~60 kelime) → script adayları → TDK/insan eleme → `shared/` ve `app/assets/` güncelle → testler.

| Parti | Toplam kök | Toplam kelime (yaklaşık) |
|---|---|---|
| Başlangıç | 20 | 60 |
| 1 (tamamlandı; planlanan 20 kökün 19'u, `savaş` kullanıcı kararıyla çıkarıldı) | 39 | 117 |
| 2 (tamamlandı) | 59 | 177 |
| 3 (tamamlandı) | 79 | 237 |
| 4 (kalan, +21 kök) | 100 | 300 |

Her partinin geçiş kriteri: `cd app && flutter analyze` 0 sorun, `flutter test` yeşil, kökten `dotnet test KelimeOyunu.sln` yeşil, çıktılar gösterilir. Parti ayrı commit olur; bir parti kırmızıysa sonraki başlamaz.

Alt sınır kuralı: her parti sonunda `kelime_deposu_test.dart` ve `KelimeDeposuTests.cs` içindeki alt sınırlar (kök, kart, kelime) o commit'teki gerçek sayıya yükseltilir; hiçbir zaman düşürülmez. Sınırlar veri ile aynı commit'te güncellenir.

## 4. Riskler

- **Eksik liste = haksız ret:** Kök başına geçerli türevler eksik bırakılırsa oyuncu doğru kelimeyi yazıp reddedilir. Önlem: aday üretimi 1–3'lü tüm birleşimleri kapsar, elenenler rapora yazılır.
- **Denge:** Kök başına 1 kelime çok kolay, çok fazla kelime 10 hamlede bitmez. Kural: 3. Aynı kökte yalnızca tek aile (hep `sız`) olmasın; çeşitlilik kontrolü rapora girer.
- **Kart tekrarı:** Kart kümesi kelimelerden türediği için bir kökte çok fazla farklı ek, ekranda 8'den fazla kart yaratabilir. Mevcut UI testi sekiz kartı iki satırda gösteriyor; üst sınırı koyup ekranda doğrulamak gerekir.
- **Aynı yüzey, farklı ek dizisi:** İki farklı kart dizisi aynı kelimeyi üretebilir (ör. `lık+çı` ve başka yol). `word` tekilliği testi bunu yakalar; anahtar (`KelimeAnahtari`) ek dizisine göre çalıştığı için tekilliği ek dizisi düzeyinde de denetle.
- **Eş sesli/yanıltıcı türevler:** Anlamı bozulan (ör. başka bir kökle çakışan) kelimeler insan incelemesinde elenir.
- **tr-TR:** Büyük `I`/`İ` ile yazılmış kayıt, dosya UTF-8 olmaması veya Windows'ta BOM/CRLF. Test `utf8` baytlarını doğrudan okur; yukarıdaki harf kümesi testi bunu yakalar.
- **Köklerin tükenmesi:** 100 kök ve 10 hamlelik tur: kökler turda tekrar etmez, 100 kökün tamamını tüketmek pratikte olmaz; risk düşük.

## Kök başına kelime sayısı

Karar: kök başına **3 kelime** kuralı korunuyor. Bu bir teknik zorunluluk değil, veri düzenidir; 3'ten fazlasına geçmek teknik olarak mümkün. Koddan ve testlerden okunanlar:
- Kök başına kelime sayısı koda gömülü değil: `KelimeTuru.kokToplamSayisi` (`kelime_turu.dart:54`) o kökün kayıtlarından hesaplanır. Seçim yalnızca "o köke ait en az bir kayıt" ister (`_kokSec`).
- Testlerdeki "3" sayıları kendi örnek verilerini (`OrnekVeri`) sayar; ayrıca 1 kelimelik kökü doğrulayan test var (`kelime_turu_kok_gecisi_test.dart`, `kokToplamSayisi, 1`).
- `docs/MVP.md` yalnızca "her kök için en az bir geçerli türetme" ister.
- Sınır: Turda gösterilen kartlar kökün kelimelerindeki eklerin birleşimidir. Çok kelimeli kökte kart sayısı artar; arayüz testi 8 karta kadar iki satırı doğruluyor (`ana_ekran_test.dart`, "sekiz kart iki satıra dizilir"). 8'den fazla kartta ekrana sığma doğrulanmadı. **Kök başına 3'ten fazla kelimeye geçmeden önce** 8'den fazla kart için bir arayüz testi yazılmalı; şimdilik yazılmadı.

## Kararlar

1. **Hedef:** 100 kök / 300 kelime başlangıç hedefidir; kesin üst sınır değildir.
2. **Yeni kartlar:** Eklemek serbest (`cı`, `cü`, `çu` dahil). Her kart ekleme, onu kullanan kelimelerle ve testle aynı partide gelir.
3. **TDK kaynağı:** Lisansı ve biçimi doğrulanmış bir kelime listesi aranır. Bulunamazsa insan örneklemesi yapılır (parti başına örnek kelime listesi kullanıcıya gösterilir). Doğrulanmamış bir kaynak otomatik ret veya kabul için kullanılmaz.

## Açık sorular

1. **İleride tüm TDK kelimelerini kabul etmek:** Oyun şimdi yalnızca listedeki türevleri kabul ediyor. Seçenek: köke ek kuralıyla üretilen tüm TDK'da geçerli kelimeleri kabul etmek. Bu, "haksız ret" riskini kaldırır ama kök başına kelime sayısını (ve tur/ilerleme mantığını, `docs/MVP.md` kuralları) değiştirir, sözlük verisini oyuna taşır ve lisans sorusunu büyütür. Şimdi karar verilmedi.
