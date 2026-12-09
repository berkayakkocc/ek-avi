# Ek Avı - Oyun Ekranı Tasarımı (MainPage)

**Hedef ekran:** 360 x 800 dp, Android. MainPage (oyun ekranı): kökten, en fazla 3 ek kartıyla kelime türet; 10 hamlelik tur.
Mevcut sorunlar: kök iki kez büyük yazılıyor (Kök + Önizleme), her şey tek uzun ScrollView içinde, alt kısım sıkışık, puan/hamle/ilerleme üç ayrı satır.

## Genel kararlar
- Kök yalnız bir kez büyük yazılır (bölüm 2). Gerekçe: tekrar yer harcar ve kafa karıştırır.
- Önizleme kökü içermez, yalnız seçilen kartları gösterir (`SecilenEkler`). Gerekçe: kök zaten ekranda.
- Normal durumda sayfa kaydırılmaz; yalnız bölüm 8 listesi kayar. İstisna: çok küçük ekranda (ya da büyütülmüş yazıda) sıkıştırmalar yetmezse oyun alanı kaydırılır. Tur sonu kartının içeriği de sığmazsa kart içinde kayar. Gerekçe: oyun alanı mümkün oldukça kaymamalı, ama taşma da olmamalı.
- Sayfa kökü `Grid` (satırlar Auto ve Star), `Padding` 16 yatay, üst/alt güvenli alan kadar boşluk. FlexLayout kullanılmaz.
- Başlıklar ("Kök kelime", "Ek kartları (dokunarak ekle)", "Önizleme") kaldırılır. Gerekçe: görsel hiyerarşi yeterli, ~80 dp kazanılır.
- "Bu kökte bulunanlar" ile "Kalan kelimeler" tek blokta birleşir (bölüm 3): bulunanlar yeşil, kalanlar kesik "?". Gerekçe: aynı kökün tek bir listesi.

## Yerleşim (yukarıdan aşağıya)
Kullanılabilir yükseklik ~730 dp (durum çubuğu ve gezinme çubuğu hariç). Bölüm 8 listesi artan yeri kullanır.

| # | Bölüm | Yükseklik | Kontroller ve içerik |
|---|-------|-----------|----------------------|
| 1 | Skor satırı | 48 | 4 eşit sütun: "Puan 12", "Kalan 7", "Kök 2/3", "Rekor 25" (`ToplamSkor`, `KalanHamle`, `KokIlerlemesi`, `YuksekSkor`). "Kalan N" kalan hamle sayısıdır (10 hamlelik turda N/10 yazılmaz). "Rekor" kayıtlı en yüksek skordur; tur sürerken değişmez, tur sonunda yeni skor rekoru geçtiyse güncellenir. Her hücrede metin sığmazsa küçülür (taşmaz), hücre içi yatay boşluk 4 dp. Çubuğun sağında 8 dp boşlukla, çubukla aynı yükseklikte "Nasıl oynanır" düğmesi durur (aşağıda); 4 sütun kalan genişliği paylaşır. Sütunlar ortalı, 16 sp, `Metin` rengi, arka plan `Surface` renginde `Border` (RoundRectangle 12). Kalan 3 ve altına inince metin `Warn` renginde. |
| 2 | Kök kutusu | en az 72 | `Border` (RoundRectangle 16), `Primary` dolgu, ortada `Label` `Kok` 32 sp Bold beyaz. Tüm genişlik. Kökün tek büyük yazıldığı yer. Büyütülmüş yazıda kutu uzar; sığmayan uzun kök küçülür. |
| 3 | Bu kökün kelimeleri | Auto, 3 x 44 + 2 x 4 = 140 | `VerticalStackLayout` (Spacing 4). Önce `BulunanKelimeler`, sonra `KalanKelimeYerTutuculari`. Satır = ek kutuları + yanında "(N ekli)" ya da bulundu metni. Satıra sığmayan uzun kelime kesilmez, satır bütün olarak küçülür. Bu bölümde satırdaki kök kutusu gizlenir (kök bölüm 2'de görünüyor); ek kutuları soldan başlar. |
| 4 | Mesaj | en az 24 | Tek `Label`, `Mesaj`, 14 sp. Normal yazı boyutunda tek satır, sığmazsa sonu "…" ile kısalır. Sistem yazısı büyütülmüşse alt satıra sarılır ve satır uzar (kısalmaz). Renk sonuca göre: geçerli kelime yeşil (`Bulundu`), geçersiz ve zaten bulundu kırmızı (`Warn`); varsayılan `Metin`. Boşken de yer ayırır. |
| 5 | Önizleme (seçilen kartlar) | 56 | `HorizontalStackLayout` Spacing 8, 3 sabit yuva (`Border` 56 x 48) ve sağda "2/3" sayacı (12 sp). Dolu yuva seçilen kartı gösterir, boş yuva kesik gri çerçeve. Kök tekrar yazılmaz. 3 yuva sınırı görünür kılar. |
| 6 | Ek kartları | Auto, tek satır 52 | 4 eşit sütun, satır sayısı kart sayısına göre (4 karta kadar 1 satır = 52; 5-8 kartta 2 satır, 2 x 52 + 8 = 112), kart ve satır arası 8. Her kart `Button` (yükseklik 52, köşe 12, 18 sp SemiBold). Mevcut kelime verisinde bir kökte 2-4 kart vardır, yani tek satır görünür. 3 kart seçilince tüm kartlar pasif (`KartEklenebilirMi` false). |
| 7 | Gönder / Temizle | 52 | `Grid` 2 sütun (Star 2 ve Star 1), Spacing 12. Gönder: `Primary` dolgu, Temizle: kenarlıklı ikincil. HeightRequest 52. Alt yarıda, başparmak erişiminde. |
| 8 | Bu turda bulunanlar | kalan yerin tamamı (liste en az 1 satır) | Başlık 12 sp: "▼ Bu turda bulunanlar (N)" (açık) ya da "▶ Bu turda bulunanlar (N)" (kapalı); sayı her zaman yazılır. Altında `OncekiKoklerinKelimeleri` listesi; satır = kelime kutusu yüksekliği (32 dp, büyütülmüş yazıda uzar), satır arası 4 dp. Liste yüksekliği kalan yere sığan tam satır sayısı kadardır (n x satır + (n - 1) x 4), kelime azsa kelime sayısı kadar; yarım satır görünmez. Sığmayan satırlar kaydırılır ve kaydırma satır sınırında durur. Bir satırlık yer de yoksa liste gizlenir, başlık "▶" ile kapalı görünür ve dokunuşa tepki vermez (kullanıcının açık/kapalı tercihi değişmez; yer açılınca liste geri gelir). Başlangıçta açık; yer varken başlığa dokunarak daraltılır ve genişletilir. Bu satırlarda kök kutusu görünür (farklı kökler). Liste boşsa bölüm gizlenir. |
| 9 | Tur sonu paneli | Üst katman, kart içeriği kadar | `TurBitti` iken güvenli alanın tamamına (kenar boşlukları ve bilgi satırı dahil) yarı saydam koyu perde (`Perde`) serilir; oyun arkada görünür. Ortada, kenarlardan en az 16 dp içeride, 240-320 dp genişliğinde (dar ekranda ekrana sığacak kadar) ve içeriği kadar yüksek kart: `Surface` zemin, `Primary` çerçeve, köşe 16, iç boşluk 24; "Tur bitti!" 22 sp Bold, tur skoru, en yüksek skor, "Yeni oyun" düğmesi en az 52 dp. İçerik sığmazsa kart içinde kayar. Oyun alanı pasif: alttaki kart ve düğmeler dokunuş almaz, ekran okuyucuya kapalıdır. |

Dikey bütçe (tek satır kart): bölümler 48 + 72 + 140 + 24 + 56 + 52 + 52 + 7 boşluk x 8 + kenar 8 (üst) + 16 (alt) = 524 dp. Bölüm 8 en az 24 başlık + 4 + 32 = 60 dp, toplam en az 584 dp. Artan yer listeye gider: 728 dp yükseklikte listeye 176 dp kalır (tam 5 satır). Kartlar iki satır olursa 60 dp daha gerekir.

**Veri yüklenemezse:** oyun bölümleri çizilmez; hata mesajı ekranın ortasında, ortalı ve gerektiği kadar çok satırlı görünür (kısaltılmaz).

**Nasıl oynanır (yardım düğmesi):** Skor çubuğunun hemen sağında, çubukla aynı yükseklikte (48 dp, `Olculer.yardimDugmesiBoyutu`) kare bir düğme; `Surface` zemin, köşe 12, içinde 24 dp yardım simgesi (`Metin` rengi). Simge metin değil, çünkü boş ek kutuları "?" metnini kullanır. Basınca bir diyalog açılır: başlık "Nasıl oynanır", gövde her kuralı ayrı madde ("•") olarak gösteren altı satır, altta "Kapat" düğmesi. Diyalog en çok `Olculer.icerikEnFazlaGenislik` (480 dp, içerik sütunuyla aynı) genişliğindedir ve geniş ekranda ortada açılır; en az 280 dp (`Olculer.diyalogEnAzGenislik`). Maddeler `UiMetinleri.nasilOynanirMaddeleri`'ndedir ve sayıları (en fazla ek, hamle sınırı, en fazla ek puanı) `OyunKurallari`'ndan alır. Maddeler sırasıyla: kelimeye en fazla 3 ek; tur 10 hamle; Gönder'e her basış 1 hamle düşer (doğru, geçersiz ya da tekrar); 4. kart eklenemez ve hamle düşmez; puan = ek sayısı + 1; geçersiz ve tekrar 0 puan. Hepsi koddaki davranışla birebirdir (bu iddiaların her biri `ana_ekran_nasil_oynanir_test.dart`'ta davranışla sınanır). Düğme oyun alanında yükseklik kullanmaz (skor çubuğuyla aynı satır), bu yüzden her ekran boyunda erişilebilir ve bulunanlar listesinin yerini yemez. Diyalog içeriği sığmazsa kendi içinde kayar; Kapat her zaman görünür.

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
| Perde | #000000, %60 opaklık | Tur sonu panelinin arkası |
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
1. Bölüm 8 listesi kalan yere sığan tam satır sayısına iner (en az 1 satır).
2. Bu kökün kelime satırları 44 dp'den 40 dp'ye, önizleme alanı 56 dp'den 48 dp'ye birlikte iner.
3. Bölüm 8 listesine yine bir satır (32 dp) kalmıyorsa liste gizlenir ve yalnız kapalı başlık kalır.
4. Bölüm araları 8 dp'den 4 dp'ye iner.
5. Hâlâ sığmıyorsa (çok küçük ekran) oyun alanı kaydırılır.

## Geniş ekran
- **Azami genişlik:** Ana ekran içeriği (üst bilgi çubuğu, oyun alanı ve kenar boşlukları dahil) en çok 480 dp genişliğindedir ve pencerede yatayda ortalanır. Değer kodda `Olculer.icerikEnFazlaGenislik`'tir (`presentation/tema/olculer.dart`).
- **Neden:** Tasarım 360 x 800 dp telefon içindir. Web tarayıcısında ve masaüstü penceresinde içerik tüm genişliğe yayılınca kök kutusu, Gönder düğmesi ve bilgi çubuğu aşırı genişliyor, kartlar ve boş yuvalar sola yapışık kalıyordu.
- **Telefon:** 480 dp ve altında sınır etkisizdir; yerleşim değişmez.
- **Yükseklik:** Yerleşim yüksekliğe göre hesaplanır ("Öncelik sırası"); genişlik sınırı bu hesabı etkilemez.
- **Tur sonu paneli:** Sütunun dışındadır. Perde tüm gövdeyi örter, kart 240–320 dp aralığında ortada kalır (değişmedi).

## Kararlar
1. **Ek kartı sayısı:** Mevcut veride bir köke düşen en fazla kart sayısı 4'tür (`bahçe`: li, siz, ci, lik); ızgara 4 sütunlu olduğu için tek satır görünür. Yerleşim 8 karta kadar 2 satırı destekler.
2. **Tur sonu paneli:** Üst katmanda, perde üzerinde ortalanmış kart; tüm ekranı kaplamaz ve ayrı sayfa değildir.
3. **"Bu turda bulunanlar":** Açık başlar. Listeye yer varken başlığa dokunarak daraltılabilir ve genişletilebilir; yer yoksa kapalı görünür ve açılmaz. Liste boşsa bölüm gizlenir.
