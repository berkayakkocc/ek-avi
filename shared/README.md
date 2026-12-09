# shared/

C# ve Dart'ın ortak kullandığı iki dosya. Değişiklik kuralları kök `CLAUDE.md`'de ("Veri ve ortak vakalar").

## kelimeler.json

Kelime verisi. Kök nesne UTF-8'dir; üç alanın üçü de zorunludur ve boş olamaz. Alan adları büyük/küçük harfe duyarsız okunur (yükleyici öyle çalışır), dosyada küçük harf yazılır.

| Alan | Tip | Zorunlu | Anlamı |
|---|---|---|---|
| `roots` | `string[]` | evet | Kök kelimeler. Boş olmayan metinler. |
| `cards` | `string[]` | evet | Ek kartları. Boş olmayan metinler. |
| `words` | `object[]` | evet | Geçerli türetmeler. |
| `words[].word` | `string` | evet | Türetilen kelime; `root` + `affixes` birleşimine eşit. |
| `words[].root` | `string` | evet | Kök. `roots` içinde bulunur. |
| `words[].affixes` | `string[]` | evet | Sırayla eklenen kartlar; boş olamaz (mevcut veride 1–2 adet). Hepsi `cards` içinde bulunur. |

```json
{ "word": "gözlük", "root": "göz", "affixes": ["lük"] }
```

`app/assets/kelimeler.json` bu dosyanın byte-byte kopyasıdır.

## test-vakalari.json

Dile bağımsız test vakaları. Dart: `app/test/domain/services/ortak_vaka_test.dart`; C#: `api/KelimeOyunu.Domain.Tests/Services/OrtakVakaTestleri.cs`. Vakalardaki `kaynak` ve `aciklama` alanları her kayıtta vardır ve yalnızca insan içindir; testler `aciklama`'yı test adı olarak kullanır.

Kök alanlar: `_aciklama` (string, belge notu), `normalizasyon`, `denetlemeVeri`, `denetleme`, `puan`.

**`normalizasyon[]`** — `TurkceMetin.Normalize` girdi → çıktı (tr-TR).

| Alan | Tip | Zorunlu |
|---|---|---|
| `girdi` | `string` veya `null` | evet |
| `beklenen` | `string` | evet |
| `kaynak`, `aciklama` | `string` | evet |

```json
{ "girdi": "IŞIK", "beklenen": "ışık", "aciklama": "IŞIK, ışık'a normalize olur", "kaynak": "TurkceMetinTests.…" }
```

**`denetlemeVeri`** — `denetleme` vakalarının kullandığı küçük veri kümesi; `kelimeler.json` ile aynı şema (`roots`, `cards`, `words`).

**`denetleme[]`** — tek turda, `kok` ile başlayıp `oncekiGonderimler` sırayla gönderildikten sonra `ekler` gönderilir. Her gönderim 1 hamledir.

| Alan | Tip | Zorunlu | Anlamı |
|---|---|---|---|
| `kok` | `string` | evet | Tur kökü (büyük/küçük harf fark etmez). |
| `ekler` | `string[]` | evet | Son gönderimin kartları. |
| `oncekiGonderimler` | `string[][]` | evet | Önceki gönderimler (boş liste olabilir). |
| `beklenenDurum` | `"Gecerli"` \| `"Gecersiz"` \| `"ZatenBulundu"` | evet | Son gönderimin sonucu. |
| `beklenenPuan` | `int` | evet | Son gönderimin puanı. |
| `beklenenToplamSkor` | `int` | hayır | Verilmişse tur toplam skoru kontrol edilir. |
| `kaynak`, `aciklama` | `string` | evet | |

```json
{ "kok": "göz", "ekler": ["LÜK"], "oncekiGonderimler": [["lük"]],
  "beklenenDurum": "ZatenBulundu", "beklenenPuan": 0, "beklenenToplamSkor": 2 }
```

**`puan[]`** — `OyunKurallari.puanHesapla`: `ekSayisi` (int) → `beklenenPuan` (int); ikisi de zorunlu. Ek sayısı + 1.

```json
{ "ekSayisi": 0, "beklenenPuan": 1, "aciklama": "0 ek: 1 puan", "kaynak": "OyunKurallariTests.…" }
```
