# Ek Avı - Oyun Ekranı Tasarımı (MainPage)

**Hedef ekran:** 360 x 800 dp, Android. MainPage (oyun ekranı): kökten, en fazla 3 ek kartıyla kelime türet; 10 hamlelik tur.
Mevcut sorunlar: kök iki kez büyük yazılıyor (Kök + Önizleme), her şey tek uzun ScrollView içinde, alt kısım sıkışık, puan/hamle/ilerleme üç ayrı satır.

## Genel kararlar
- Kök yalnız bir kez büyük yazılır (bölüm 2). Gerekçe: tekrar yer harcar ve kafa karıştırır.
- Önizleme kökü içermez, yalnız seçilen kartları gösterir (`SecilenEkler`). Gerekçe: kök zaten ekranda.
- Normal durumda sayfa kaydırılmaz; yalnız bölüm 8 listesi kayar. İstisna: çok küçük ekranda (ya da büyütülmüş yazıda) sıkıştırmalar yetmezse oyun alanı kaydırılır. Tur sonu panelinin içeriği de sığmazsa panel içinde kayar. Gerekçe: oyun alanı mümkün oldukça kaymamalı, ama taşma da olmamalı.
- Sayfa kökü `Grid` (satırlar Auto ve Star), `Padding` 16 yatay, üst/alt güvenli alan kadar boşluk. FlexLayout kullanılmaz.
- Başlıklar ("Kök kelime", "Ek kartları (dokunarak ekle)", "Önizleme") kaldırılır. Gerekçe: görsel hiyerarşi yeterli, ~80 dp kazanılır.
- "Bu kökte bulunanlar" ile "Kalan kelimeler" tek blokta birleşir (bölüm 3): bulunanlar yeşil, kalanlar kesik "?". Gerekçe: aynı kökün tek bir listesi.

## Yerleşim (yukarıdan aşağıya)
Kullanılabilir yükseklik ~730 dp (durum çubuğu ve gezinme çubuğu hariç). Toplam hedef ~700 dp.

| # | Bölüm | Yükseklik | Kontroller ve içerik |
|---|-------|-----------|----------------------|
| 1 | Skor satırı | 48 | `Grid` 3 eşit `Star` sütun: "Puan 12", "Kalan 7", "Kök 2/3" (`ToplamSkor`, `KalanHamle`, `KokIlerlemesi`). "Kalan N" kalan hamle sayısıdır (10 hamlelik turda N/10 yazılmaz). Sütunlar ortalı, 16 sp, `Metin` rengi, arka plan `Surface` renginde `Border` (RoundRectangle 12). Kalan 3 ve altına inince metin `Warn` renginde. |
| 2 | Kök kutusu | en az 72 | `Border` (RoundRectangle 16), `Primary` dolgu, ortada `Label` `Kok` 32 sp Bold beyaz. Tüm genişlik. Kökün tek büyük yazıldığı yer. Büyütülmüş yazıda kutu uzar; sığmayan uzun kök küçülür. |
| 3 | Bu kökün kelimeleri | Auto, ~3 x 44 = 132 | `VerticalStackLayout` (Spacing 4). Önce `BulunanKelimeler`, sonra `KalanKelimeYerTutuculari`. Satır = ek kutuları + yanında "(N ekli)" ya da bulundu metni. Satıra sığmayan uzun kelime kesilmez, satır bütün olarak küçülür. Bu bölümde satırdaki kök kutusu gizlenir (kök bölüm 2'de görünüyor); ek kutuları soldan başlar. |
| 4 | Mesaj | en az 24 | Tek `Label`, `Mesaj`, 14 sp. Normal yazı boyutunda tek satır, sığmazsa sonu "…" ile kısalır. Sistem yazısı büyütülmüşse alt satıra sarılır ve satır uzar (kısalmaz). Renk sonuca göre: geçerli kelime yeşil (`Bulundu`), geçersiz ve zaten bulundu kırmızı (`Warn`); varsayılan `Metin`. Boşken de yer ayırır. |
| 5 | Önizleme (seçilen kartlar) | 56 | `HorizontalStackLayout` Spacing 8, 3 sabit yuva (`Border` 56 x 48) ve sağda "2/3" sayacı (12 sp). Dolu yuva seçilen kartı gösterir, boş yuva kesik gri çerçeve. Kök tekrar yazılmaz. 3 yuva sınırı görünür kılar. |
| 6 | Ek kartları | Auto, 2 x 52 + 8 = 112 | `Grid` 4 sütun `Star`, 2 satır `Auto`, Spacing 8. Her kart `Button` (HeightRequest 52, CornerRadius 12, 18 sp SemiBold; `FontFamily` OpenSansSemibold). `BindableLayout` ile `Kartlar`. 3 kart seçilince tüm kartlar pasif (`KartEklenebilirMi` false). |
| 7 | Gönder / Temizle | 52 | `Grid` 2 sütun (Star 2 ve Star 1), Spacing 12. Gönder: `Primary` dolgu, Temizle: kenarlıklı ikincil. HeightRequest 52. Alt yarıda, başparmak erişiminde. |
| 8 | Bu turda bulunanlar | kalan yer (liste 32-80) | Başlık 12 sp: "▼ Bu turda bulunanlar (N)" (açık) ya da "▶ Bu turda bulunanlar (N)" (kapalı); sayı her zaman yazılır. Altında `OncekiKoklerinKelimeleri` listesi: 80 dp, yer azsa 32 dp'ye kadar küçülür. 32 dp yer de yoksa liste gizlenir, başlık "▶" ile kapalı görünür ve dokunuşa tepki vermez (kullanıcının açık/kapalı tercihi değişmez; yer açılınca liste geri gelir). Başlangıçta açık; yer varken başlığa dokunarak daraltılır ve genişletilir. Bu satırlarda kök kutusu görünür (farklı kökler). Liste boşsa bölüm gizlenir. |
| 9 | Tur sonu paneli | Üst katman | `TurBitti` iken tüm oyun alanının üzerine `Border` panel: "Tur bitti!" 22 sp Bold, tur skoru, en yüksek skor, "Yeni oyun" `Button` en az 52 dp. Oyun alanı pasif: alttaki kart ve düğmeler dokunuş almaz. |

Dikey bütçe: 24 (üst) + 48 + 72 + 132 + 24 + 56 + 112 + 52 + bölüm 8 (24 başlık + 4 + liste 32-80 = 60-108) + 16 (alt) = 596-644 dp içerik + 7 boşluk x 8 dp = 652-700 dp.

**Veri yüklenemezse:** oyun bölümleri çizilmez; hata mesajı ekranın ortasında, ortalı ve gerektiği kadar çok satırlı görünür (kısaltılmaz).

**Bilgi satırı:** rekor kalıcı olarak kaydedilemeyecekse ekranın en üstünde 12 sp tek satır bilgi görünür; sığmazsa küçülür.

## Renkler
| Ad | Hex | Kullanım |
|----|-----|----------|
| Primary | mevcut `Primary` (koyu mor) | Kök kutusu, Gönder, kök kutuları |
| KartMor | #E4DDF7 | Ek kartı dolgusu |
| KartYazi | #2B2140 | Ek kartı metni |
| Bulundu | #2E9E4F | Bulunan kelime kutusu; geçerli kelime mesajı |
| BosCerceve | #9E9E9E | Kesik çizgili boş kutu ve yuva |
| BosYazi | #616161 | "?" ve "(N ekli)" |
| Surface | #F3F1F8 | Skor satırı zemini |
| Zemin | #FAFAFA | Sayfa arka planı |
| Metin | #1A1A1A | Ana metin |
| Warn | #C62828 | Az kalan hamle (3 ve altı); geçersiz ve zaten bulundu mesajı |
| Pasif | #9E9E9E, %40 opaklık | Pasif kart ve düğme |

Not: boş kutuda mevcut mor kesik çizgi (`Primary`) gri yapılır. Gerekçe: mor yalnız seçilebilir/etkin öğeleri belirtsin. `StrokeDashArray` zaten kodda kullanılıyor, destekleniyor.

## Yazı boyutları
| Rol | sp | Ağırlık |
|-----|----|---------|
| Skor satırı | 16 | Medium (Bold değil) |
| Kök | 32 | Bold |
| Ek kartı | 18 | SemiBold |
| Önizleme yuvası | 18 | SemiBold |
| Kelime kutusu | 16 | Bold |
| Bulundu metni | 14 | Bold |
| "(N ekli)", sayaç | 12 | Regular |
| Mesaj | 14 | Regular |
| Tur sonu başlığı | 22 | Bold |

Yazı tipi OpenSans; Regular (400), Medium (500), SemiBold (600) ve Bold (700) dosyaları uygulamaya gömülüdür (lisans: `app/assets/fonts/OFL.txt`).

**Sistem yazı boyutu:** büyütülmüş yazıda (2.0 ölçeğine kadar test edilir) hiçbir metin kırpılmaz. Kök kutusu, mesaj satırı, kelime kutuları ve satırları, bulunanlar başlığı ve listesi yazıyla birlikte uzar. Sabit boyutlu yerlerde (skor satırı, ek kartı, önizleme yuvası, Gönder/Temizle, bilgi satırı) metin sığmazsa küçülür. Bu ölçekte oyun alanı kaydırılabilir.

## Boşluklar
| dp | Kullanım |
|----|----------|
| 4 | Kelime satırları arası, kutu içi dikey |
| 8 | Kartlar arası, bölümler arası (yer yetmezse 4'e iner), yuvalar arası |
| 12 | Gönder/Temizle arası, kutu iç boşluğu |
| 16 | Sayfa yan kenar boşluğu, alt boşluk |

## Bileşen durumları
| Bileşen | Durum | Görünüm |
|---------|-------|---------|
| Ek kartı | normal | KartMor dolgu, KartYazi metin |
| Ek kartı | basılı | Dolgu bir ton koyu (#CFC3EE), hafif küçülme (Scale 0.96) |
| Ek kartı | seçili | Önizleme yuvasında görünür; kartın kendisi soluklaşmaz, normal görünümde kalır |
| Ek kartı | pasif | #9E9E9E, %40 opaklık; 3 kart seçilince hepsi |
| Önizleme yuvası | boş | Kesik gri çerçeve, şeffaf |
| Önizleme yuvası | dolu | KartMor dolgu, ek metni |
| Kelime kutusu | bulunmadı | Beyaz zemin, kesik BosCerceve, gri "?" ve yanında "(N ekli)" |
| Kelime kutusu | bulundu / yeni bulundu | Bulundu dolgu, beyaz metin; animasyonu geliştirici ekler |
| Gönder | normal | Primary dolgu, beyaz metin |
| Gönder | pasif | Kart seçilmediğinde ya da tur bittiğinde; %40 opaklık |
| Temizle | normal / pasif | Kenarlıklı; seçim yoksa pasif |
| Gönder / Temizle | basılı | Dolgu bir ton koyu |
| Skor satırı kalan hamle | uyarı | Kalan 3 ve altı: Warn metin rengi |
| Mesaj | geçerli / geçersiz | Geçerli: yeşil (Bulundu); geçersiz ve zaten bulundu: kırmızı (Warn) |

## Öncelik sırası (yer azalırsa)
Skor satırı, kök kutusu, ek kartları ve Gönder/Temizle küçültülmez. Mesaj satırı ve yardımcı metinler kaldırılmaz. Sırasıyla:
1. Bölüm 8 listesi kalan yere göre 80 dp'den 32 dp'ye kadar küçülür.
2. Bu kökün kelime satırları 44 dp'den 40 dp'ye, önizleme alanı 56 dp'den 48 dp'ye birlikte iner.
3. Bölüm 8 listesine yine 32 dp kalmıyorsa liste gizlenir ve yalnız kapalı başlık kalır.
4. Bölüm araları 8 dp'den 4 dp'ye iner.
5. Hâlâ sığmıyorsa (çok küçük ekran) oyun alanı kaydırılır.

## Kararlar
1. **Ek kartı sayısı:** Bir köke düşen en fazla kart sayısı 4'tür (`bahçe`: li, siz, ci, lik). Eşik 8'in altında; ek kartı ızgarası 4 sütunlu ve tek satır olarak kalır (2 satır x 4 sütun, en fazla 8 kart).
2. **Tur sonu paneli:** Üst katmanda. Oyun alanının üzerine `Border` panel olarak çıkar; ayrı sayfa değildir.
3. **"Bu turda bulunanlar":** Açık başlar. Listeye yer varken başlığa dokunarak daraltılabilir ve genişletilebilir; yer yoksa kapalı görünür ve açılmaz. Liste boşsa bölüm gizlenir.
