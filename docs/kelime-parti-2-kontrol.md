# Parti 2 — kelime kontrol listesi

**Durum:** 20 kök, 60 kelime eklendi (`tools/parti-2-secim.json`); hepsi TDK sorgusunda madde olarak bulundu (`tools/tdk-sonuc.json`). Toplam: 59 kök, 17 kart, 177 kelime. Yeni kart eklenmedi..

## Yöntem

- Aday kelimeler `tools/kelime_uret.py` ile ses uyumu ve mevcut 17 kartla üretilebilirlik açısından doğrulandı (127 aday, 31 kök; `tools/parti-2-adaylar.json`).
- Her aday `tools/tdk_sorgu.py` ile `sozluk.gov.tr/gts` adresinden sorgulandı (resmî olmayan adres, kullanım koşulu kontrol edilmedi). "Bulundu" = dönen maddelerden biri kelimeyle birebir aynı.
- Erken durdurma: 20 kök 3 doğrulanmış kelimeye ulaşınca kalan adaylar sorgulanmadı. Bulunamayan ya da doğrulanamayan kelime veriye alınmadı.
- Yabancı kök kararı (benim bilgimden, kaynaksız): yakın zamanda alınmış ya da ünlü uyumuna uymayan `saat`, `gazete`, `tiyatro`, `spor` adaylıktan çıkarıldı. Eski ve yerleşmiş Arapça/Farsça kökler (sanat, kalem, şehir, zeytin, renk, sebze, sınır) kaldı; bu ayrım kesin değil, sizin kararınız.

## Eklenen 20 kök ve kelimeler

| Kök | Kelime | Ekler | TDK sonucu |
|---|---|---|---|
| oyun | oyuncu | cu | bulundu (oyuncu) |
| oyun | oyunculuk | cu+luk | bulundu (oyunculuk) |
| oyun | oyunluk | luk | bulundu (oyunluk) |
| çift | çiftçi | çi | bulundu (çiftçi) |
| çift | çiftçilik | çi+lik | bulundu (çiftçilik) |
| çift | çiftlik | lik | bulundu (çiftlik) |
| demir | demirci | ci | bulundu (demirci) |
| demir | demircilik | ci+lik | bulundu (demircilik) |
| demir | demirli | li | bulundu (demirli) |
| sanat | sanatçı | çı | bulundu (sanatçı) |
| sanat | sanatçılık | çı+lık | bulundu (sanatçılık) |
| sanat | sanatsız | sız | bulundu (sanatsız) |
| gemi | gemici | ci | bulundu (gemici) |
| gemi | gemicilik | ci+lik | bulundu (gemicilik) |
| gemi | gemilik | lik | bulundu (gemilik) |
| sebze | sebzeci | ci | bulundu (sebzeci) |
| sebze | sebzecilik | ci+lik | bulundu (sebzecilik) |
| sebze | sebzelik | lik | bulundu (sebzelik) |
| kalem | kalemli | li | bulundu (kalemli) |
| kalem | kalemsiz | siz | bulundu (kalemsiz) |
| kalem | kalemlik | lik | bulundu (kalemlik) |
| bilim | bilimci | ci | bulundu (bilimci) |
| bilim | bilimcilik | ci+lik | bulundu (bilimcilik) |
| bilim | bilimsiz | siz | bulundu (bilimsiz) |
| toprak | toprakçı | çı | bulundu (toprakçı) |
| toprak | toprakçılık | çı+lık | bulundu (toprakçılık) |
| toprak | topraklı | lı | bulundu (topraklı) |
| şehir | şehirci | ci | bulundu (şehirci) |
| şehir | şehircilik | ci+lik | bulundu (şehircilik) |
| şehir | şehirli | li | bulundu (şehirli) |
| zeytin | zeytinli | li | bulundu (zeytinli) |
| zeytin | zeytinsiz | siz | bulundu (zeytinsiz) |
| zeytin | zeytincilik | ci+lik | bulundu (zeytincilik) |
| köy | köylü | lü | bulundu (köylü) |
| köy | köylülük | lü+lük | bulundu (köylülük) |
| köy | köylük | lük | bulundu (köylük) |
| sınır | sınırlı | lı | bulundu (sınırlı) |
| sınır | sınırsız | sız | bulundu (sınırsız) |
| sınır | sınırsızlık | sız+lık | bulundu (sınırsızlık) |
| renk | renkli | li | bulundu (renkli) |
| renk | renksiz | siz | bulundu (renksiz) |
| renk | renksizlik | siz+lik | bulundu (renksizlik) |
| ses | sesli | li | bulundu (sesli) |
| ses | sessiz | siz | bulundu (sessiz) |
| ses | sessizlik | siz+lik | bulundu (sessizlik) |
| ayak | ayaklı | lı | bulundu (ayaklı) |
| ayak | ayaksız | sız | bulundu (ayaksız) |
| ayak | ayaklık | lık | bulundu (ayaklık) |
| mum | mumcu | cu | bulundu (mumcu) |
| mum | mumlu | lu | bulundu (mumlu) |
| mum | mumculuk | cu+luk | bulundu (mumculuk) |
| kürk | kürkçü | çü | bulundu (kürkçü) |
| kürk | kürklü | lü | bulundu (kürklü) |
| kürk | kürkçülük | çü+lük | bulundu (kürkçülük) |
| gümüş | gümüşçü | çü | bulundu (gümüşçü) |
| gümüş | gümüşlü | lü | bulundu (gümüşlü) |
| gümüş | gümüşsüz | süz | bulundu (gümüşsüz) |
| yağmur | yağmurlu | lu | bulundu (yağmurlu) |
| yağmur | yağmursuz | suz | bulundu (yağmursuz) |
| yağmur | yağmurluk | luk | bulundu (yağmurluk) |

## Eklenmeyenler

TDK'da madde olarak bulunamayan adaylar (veriye alınmadı; "madde başı değil" olabilir, geçersiz olduğu anlamına gelmez):

| Kök | Aday | Sonuç |
|---|---|---|
| oyun | oyunlu | bulunamadı |
| oyun | oyunsuz | bulunamadı |
| çift | çiftli | bulunamadı |
| çift | çiftsiz | bulunamadı |
| demir | demirlik | bulunamadı |
| gemi | gemili | bulunamadı |
| gemi | gemisiz | bulunamadı |
| temiz | temizci | bulunamadı |
| temiz | temizcilik | bulunamadı |
| temiz | temizli | bulunamadı |
| temiz | temizsiz | bulunamadı |
| kalem | kalemci | bulunamadı |
| kalem | kalemcilik | bulunamadı |
| bilim | bilimli | bulunamadı |
| toprak | topraklık | bulunamadı |
| şehir | şehirsiz | bulunamadı |
| köy | köysüz | bulunamadı |
| sınır | sınırlık | bulunamadı |
| süs | süslük | bulunamadı |
| hayat | hayatlı | bulunamadı |
| hayat | hayatsız | bulunamadı |
| kuyu | kuyulu | bulunamadı |
| kuyu | kuyusuz | bulunamadı |
| mum | mumsuz | bulunamadı |
| kağıt | kağıtçı | bulunamadı (dönen: kâğıtçı) |
| kağıt | kağıtlı | bulunamadı (dönen: kâğıtlı) |
| kağıt | kağıtsız | bulunamadı |
| kağıt | kağıtçılık | bulunamadı (dönen: kâğıtçılık) |
| kürk | kürksüz | bulunamadı |
| deniz | denizli | bulunamadı (dönen: Denizli) |
| deniz | denizsiz | bulunamadı |

Bulunan ama 3 kelime sınırı nedeniyle eklenmeyen adaylar (yedek): demirsiz (demir), sanatlı (sanat), sanatlık (sanat), sebzeli (sebze), sebzesiz (sebze), temizlik (temiz), bilimsizlik (bilim), topraksız (toprak), şehirlilik (şehir), zeytinlik (zeytin), sınırlılık (sınır), renklilik (renk), seslilik (ses), süslü (süs), süssüz (süs), kuyucu (kuyu), kuyuculuk (kuyu), denizci (deniz), denizcilik (deniz).

Hiç sorgulanmayan adaylar (erken durdurma): 17 kelime; kökler: bulut, ışık, gölge, duman, uyku.

## Bilinen sınırlar

- "Bulundu" anlam ya da kullanım doğruluğunu denetlemez; yaygın olmayan kelime kalmış olabilir.
- Kök başına tam 3 kelime kuralı korundu; kökte geçerli başka türevler yedek listede kalabilir ("haksız ret" riski).
