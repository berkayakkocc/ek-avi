# Parti 4 — kelime kontrol listesi

**Durum:** 21 kök, 63 kelime eklendi (`tools/parti-4-secim.json`); hepsi TDK sorgusunda madde olarak bulundu (`tools/tdk-sonuc.json`). Toplam: 100 kök, 17 kart, 300 kelime. Yeni kart eklenmedi.

## Yöntem

- Aday kelimeler `tools/kelime_uret.py` ile ses uyumu ve mevcut 17 kartla üretilebilirlik açısından doğrulandı (114 aday, 40 kök; `tools/parti-4-adaylar.json`).
- Her aday `tools/tdk_sorgu.py` ile `sozluk.gov.tr/gts` adresinden sorgulandı (resmî olmayan adres, kullanım koşulu kontrol edilmedi). "Bulundu" = dönen maddelerden biri kelimeyle birebir aynı.
- Erken durdurma kullanıldı. Bulunamayan ya da doğrulanamayan kelime veriye alınmadı; 3 doğrulanmış kelimeye ulaşamayan kök atıldı.
- TDK sorgu istatistiği: iki çalıştırmada toplam 104 istek, 4 zaman aşımı, 4 yeniden deneme, ortalama istek süresi yaklaşık 2,4 sn; doğrulanamayan kelime yok. Hedef 100 kök / 300 kelime bu partiyle tamamlandı.
- Kök kökeni (bilgimden, kaynaksız): Farsça/Arapça kökenli yerleşik kökler kalabilir (ör. `ateş`, `dert`, `pas`); yakın zamanda alınmış ya da ünlü uyumuna uymayan kökler adaylığa alınmadı.
- Kökler, aynı ek örüntüsü üst üste gelmeyecek biçimde sıralanarak eklendi.

## Eklenen 21 kök ve kelimeler

| Kök | Kelime | Ekler | TDK sonucu |
|---|---|---|---|
| kalıp | kalıpçı | çı | bulundu (kalıpçı) |
| kalıp | kalıplı | lı | bulundu (kalıplı) |
| kalıp | kalıpsız | sız | bulundu (kalıpsız) |
| değer | değerli | li | bulundu (değerli) |
| değer | değersiz | siz | bulundu (değersiz) |
| değer | değerlilik | li+lik | bulundu (değerlilik) |
| uyum | uyumlu | lu | bulundu (uyumlu) |
| uyum | uyumsuz | suz | bulundu (uyumsuz) |
| uyum | uyumsuzluk | suz+luk | bulundu (uyumsuzluk) |
| peynir | peynirci | ci | bulundu (peynirci) |
| peynir | peynirli | li | bulundu (peynirli) |
| peynir | peynirsiz | siz | bulundu (peynirsiz) |
| düzen | düzenli | li | bulundu (düzenli) |
| düzen | düzensiz | siz | bulundu (düzensiz) |
| düzen | düzenlilik | li+lik | bulundu (düzenlilik) |
| başarı | başarılı | lı | bulundu (başarılı) |
| başarı | başarısız | sız | bulundu (başarısız) |
| başarı | başarısızlık | sız+lık | bulundu (başarısızlık) |
| sepet | sepetçi | çi | bulundu (sepetçi) |
| sepet | sepetli | li | bulundu (sepetli) |
| sepet | sepetsiz | siz | bulundu (sepetsiz) |
| bilinç | bilinçli | li | bulundu (bilinçli) |
| bilinç | bilinçsiz | siz | bulundu (bilinçsiz) |
| bilinç | bilinçlilik | li+lik | bulundu (bilinçlilik) |
| saygı | saygılı | lı | bulundu (saygılı) |
| saygı | saygısız | sız | bulundu (saygısız) |
| saygı | saygısızlık | sız+lık | bulundu (saygısızlık) |
| boru | borucu | cu | bulundu (borucu) |
| boru | borulu | lu | bulundu (borulu) |
| boru | borusuz | suz | bulundu (borusuz) |
| inanç | inançlı | lı | bulundu (inançlı) |
| inanç | inançsız | sız | bulundu (inançsız) |
| inanç | inançlılık | lı+lık | bulundu (inançlılık) |
| anlayış | anlayışlı | lı | bulundu (anlayışlı) |
| anlayış | anlayışsız | sız | bulundu (anlayışsız) |
| anlayış | anlayışsızlık | sız+lık | bulundu (anlayışsızlık) |
| yemek | yemekçi | çi | bulundu (yemekçi) |
| yemek | yemekli | li | bulundu (yemekli) |
| yemek | yemeksiz | siz | bulundu (yemeksiz) |
| yarar | yararlı | lı | bulundu (yararlı) |
| yarar | yararsız | sız | bulundu (yararsız) |
| yarar | yararlılık | lı+lık | bulundu (yararlılık) |
| deneyim | deneyimli | li | bulundu (deneyimli) |
| deneyim | deneyimsiz | siz | bulundu (deneyimsiz) |
| deneyim | deneyimsizlik | siz+lik | bulundu (deneyimsizlik) |
| tuzak | tuzaklı | lı | bulundu (tuzaklı) |
| tuzak | tuzaksız | sız | bulundu (tuzaksız) |
| tuzak | tuzakçı | çı | bulundu (tuzakçı) |
| özen | özenli | li | bulundu (özenli) |
| özen | özensiz | siz | bulundu (özensiz) |
| özen | özenlilik | li+lik | bulundu (özenlilik) |
| duygu | duygulu | lu | bulundu (duygulu) |
| duygu | duygusuz | suz | bulundu (duygusuz) |
| duygu | duygusuzluk | suz+luk | bulundu (duygusuzluk) |
| izin | izinli | li | bulundu (izinli) |
| izin | izinsiz | siz | bulundu (izinsiz) |
| izin | izinlilik | li+lik | bulundu (izinlilik) |
| görev | görevli | li | bulundu (görevli) |
| görev | görevsiz | siz | bulundu (görevsiz) |
| görev | görevlilik | li+lik | bulundu (görevlilik) |
| ün | ünlü | lü | bulundu (ünlü) |
| ün | ünsüz | süz | bulundu (ünsüz) |
| ün | ünlülük | lü+lük | bulundu (ünlülük) |

## Eklenmeyenler

TDK'da madde olarak bulunamayan adaylar (veriye alınmadı; "madde başı değil" olabilir, geçersiz olduğu anlamına gelmez):

| Kök | Aday | Sonuç |
|---|---|---|
| kutu | kutusuz | bulunamadı |
| deri | derisiz | bulunamadı |
| iğne | iğnesiz | bulunamadı |
| inat | inatlı | bulunamadı |
| doku | dokucu | bulunamadı |
| yaprak | yaprakçı | bulunamadı |
| börek | börekli | bulunamadı |
| çaba | çabalı | bulunamadı |
| kıvanç | kıvançsız | bulunamadı |
| ödül | ödüllü | bulunamadı |
| ödül | ödülsüz | bulunamadı |

3 doğrulanmış kelimeye ulaşamadığı için atılan kökler: kutu, deri, iğne, sorun, inat, doku, yaprak, börek, yetki, tutku, gelir, benek, çaba, kıvanç, ödül.

Hiç sorgulanmayan kökler (erken durdurma): düşünce, tutum, istek, ilişki.

## Bilinen sınırlar

- "Bulundu" anlam ya da kullanım doğruluğunu denetlemez.
- Kök başına tam 3 kelime kuralı korundu; kökte geçerli başka türevler yedek kalabilir ("haksız ret" riski).
