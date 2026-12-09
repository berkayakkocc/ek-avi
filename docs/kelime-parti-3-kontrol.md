# Parti 3 — kelime kontrol listesi

**Durum:** 20 kök, 60 kelime eklendi (`tools/parti-3-secim.json`); hepsi TDK sorgusunda madde olarak bulundu (`tools/tdk-sonuc.json`). Toplam: 79 kök, 17 kart, 237 kelime. Yeni kart eklenmedi.

## Yöntem

- Aday kelimeler `tools/kelime_uret.py` ile ses uyumu ve mevcut 17 kartla üretilebilirlik açısından doğrulandı (125 aday, 39 kök; `tools/parti-3-adaylar.json`).
- Her aday `tools/tdk_sorgu.py` ile `sozluk.gov.tr/gts` adresinden sorgulandı (resmî olmayan adres, kullanım koşulu kontrol edilmedi). "Bulundu" = dönen maddelerden biri kelimeyle birebir aynı.
- Erken durdurma kullanıldı. Bulunamayan ya da doğrulanamayan kelime veriye alınmadı; 3 doğrulanmış kelimeye ulaşamayan kök atıldı.
- TDK sorgu istatistiği: iki çalıştırmada toplam 131 istek, 20 zaman aşımı, 20 yeniden deneme, ortalama istek süresi yaklaşık 5,5 sn (112 istek/19 zaman aşımı/5,8 sn + 19 istek/1 zaman aşımı/4,0 sn); doğrulanamayan kelime yok.
- Kök kökeni (bilgimden, kaynaksız): Farsça/Arapça kökenli yerleşik kökler kalabilir (ör. `ateş`, `dert`, `pas`); yakın zamanda alınmış ya da ünlü uyumuna uymayan kökler adaylığa alınmadı.
- Kökler, aynı ek örüntüsü üst üste gelmeyecek biçimde sıralanarak eklendi.

## Eklenen 20 kök ve kelimeler

| Kök | Kelime | Ekler | TDK sonucu |
|---|---|---|---|
| taş | taşçı | çı | bulundu (taşçı) |
| taş | taşlı | lı | bulundu (taşlı) |
| taş | taşsız | sız | bulundu (taşsız) |
| borç | borçlu | lu | bulundu (borçlu) |
| borç | borçsuz | suz | bulundu (borçsuz) |
| borç | borçluluk | lu+luk | bulundu (borçluluk) |
| çamur | çamurlu | lu | bulundu (çamurlu) |
| çamur | çamursuz | suz | bulundu (çamursuz) |
| çamur | çamurluk | luk | bulundu (çamurluk) |
| çöp | çöpçü | çü | bulundu (çöpçü) |
| çöp | çöplü | lü | bulundu (çöplü) |
| çöp | çöpsüz | süz | bulundu (çöpsüz) |
| yürek | yürekli | li | bulundu (yürekli) |
| yürek | yüreksiz | siz | bulundu (yüreksiz) |
| yürek | yüreklilik | li+lik | bulundu (yüreklilik) |
| yağ | yağlı | lı | bulundu (yağlı) |
| yağ | yağsız | sız | bulundu (yağsız) |
| yağ | yağlık | lık | bulundu (yağlık) |
| diş | dişçi | çi | bulundu (dişçi) |
| diş | dişli | li | bulundu (dişli) |
| diş | dişsiz | siz | bulundu (dişsiz) |
| sevinç | sevinçli | li | bulundu (sevinçli) |
| sevinç | sevinçsiz | siz | bulundu (sevinçsiz) |
| sevinç | sevinçlilik | li+lik | bulundu (sevinçlilik) |
| ışık | ışıklı | lı | bulundu (ışıklı) |
| ışık | ışıksız | sız | bulundu (ışıksız) |
| ışık | ışıklık | lık | bulundu (ışıklık) |
| bıçak | bıçakçı | çı | bulundu (bıçakçı) |
| bıçak | bıçaklı | lı | bulundu (bıçaklı) |
| bıçak | bıçaksız | sız | bulundu (bıçaksız) |
| dert | dertli | li | bulundu (dertli) |
| dert | dertsiz | siz | bulundu (dertsiz) |
| dert | dertlilik | li+lik | bulundu (dertlilik) |
| gölge | gölgeli | li | bulundu (gölgeli) |
| gölge | gölgesiz | siz | bulundu (gölgesiz) |
| gölge | gölgelik | lik | bulundu (gölgelik) |
| odun | oduncu | cu | bulundu (oduncu) |
| odun | odunlu | lu | bulundu (odunlu) |
| odun | odunsuz | suz | bulundu (odunsuz) |
| yer | yerli | li | bulundu (yerli) |
| yer | yersiz | siz | bulundu (yersiz) |
| yer | yerlilik | li+lik | bulundu (yerlilik) |
| acı | acılı | lı | bulundu (acılı) |
| acı | acısız | sız | bulundu (acısız) |
| acı | acılık | lık | bulundu (acılık) |
| ateş | ateşçi | çi | bulundu (ateşçi) |
| ateş | ateşli | li | bulundu (ateşli) |
| ateş | ateşsiz | siz | bulundu (ateşsiz) |
| pas | paslı | lı | bulundu (paslı) |
| pas | passız | sız | bulundu (passız) |
| pas | paslılık | lı+lık | bulundu (paslılık) |
| kaygı | kaygılı | lı | bulundu (kaygılı) |
| kaygı | kaygısız | sız | bulundu (kaygısız) |
| kaygı | kaygısızlık | sız+lık | bulundu (kaygısızlık) |
| kum | kumlu | lu | bulundu (kumlu) |
| kum | kumluk | luk | bulundu (kumluk) |
| kum | kumcu | cu | bulundu (kumcu) |
| uyku | uykulu | lu | bulundu (uykulu) |
| uyku | uykusuz | suz | bulundu (uykusuz) |
| uyku | uykucu | cu | bulundu (uykucu) |

## Eklenmeyenler

TDK'da madde olarak bulunamayan adaylar (veriye alınmadı; "madde başı değil" olabilir, geçersiz olduğu anlamına gelmez):

| Kök | Aday | Sonuç |
|---|---|---|
| kayık | kayıklı | bulunamadı |
| kayık | kayıksız | bulunamadı |
| yaş | yaşsız | bulunamadı |
| tüy | tüylük | bulunamadı |
| tel | tellik | bulunamadı |
| gül | gülsüz | bulunamadı |
| çam | çamlı | bulunamadı |
| çam | çamsız | bulunamadı |
| bulut | bulutluk | bulunamadı |
| duman | dumanlık | bulunamadı |
| toz | tozsuz | bulunamadı |
| kış | kışlı | bulunamadı |
| kış | kışsız | bulunamadı |
| yaz | yazlı | bulunamadı |
| yaz | yazsız | bulunamadı |
| dağ | dağsız | bulunamadı |
| orman | ormanlı | bulunamadı |
| kaş | kaşlık | bulunamadı |
| saç | saçlık | bulunamadı |
| sakal | sakallık | bulunamadı |

3 doğrulanmış kelimeye ulaşamadığı için atılan kökler: kayık, yaş, tüy, tel, gül, çam, bulut, duman, öfke, toz, kış, yaz, dağ, orman, kaş, saç, sakal.

Hiç sorgulanmayan kökler (erken durdurma): bel, kuyruk.

## Bilinen sınırlar

- "Bulundu" anlam ya da kullanım doğruluğunu denetlemez.
- Kök başına tam 3 kelime kuralı korundu; kökte geçerli başka türevler yedek kalabilir ("haksız ret" riski).
