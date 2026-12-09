# Parti 1 — kelime kontrol listesi (insan kontrolü gerekli)

**Durum:** TDK sorgusu yapıldı (2026-12-09, resmî olmayan `sozluk.gov.tr/gts` adresi, lisans/kullanım koşulu kontrol edilmedi). 60 yeni kelimeden 59'u madde olarak bulundu, 1'i (`savaşsız`) bulunamadı, doğrulanamayan yok. Kullanıcı kararı: `savaşsız` ve savaş kökü (`savaşçı`, `savaşçılık` dahil) veriden çıkarıldı; yedek listeden hiçbir kelime eklenmedi. Sonuç: 39 kök, 17 kart, 117 kelime (20 yeni kökün 19'u eklendi). Ham sonuçlar: `tools/tdk-sonuc.json`.

## Kaynak araması

Tek bir standart aramada TDK sözlük verisini açık lisansla sunan bir kaynak çıkmadı. Bulunan GitHub depolarından `tdk-py` kodu MIT, ancak bu lisans sözlük içeriğini kapsamaz; `TDK-Dataset` ve `turkce_kelimeler` için arama sonucunda lisans görünmedi, depodaki LICENSE dosyaları kontrol edilmedi. Sonuç: hiçbir kaynakla otomatik karşılaştırma yapılmadı. Uydurma doğrulama yok.

## Yöntem

`tools/kelime_uret.py` yalnızca **ses uyumunu** (ünlü uyumu, `ç/c`) ve kartlarla üretilebilirliği denetler; her kelime bu denetimden geçti. Kelimenin Türkçe'de var olup olmadığını denetlemez.

## Kelimeler

"TDK sonucu" sütunu sorgu çıktısıdır: `bulundu` = dönen maddelerden biri kelimeyle birebir aynı; `bulunamadı (madde başı değil)` = TDK "sonuç bulunamadı" döndü, bu kelimenin geçersiz olduğu anlamına gelmez (bazı `-sız`/`-lı` türevleri ayrı madde değildir). "Karar" sütunu kullanıcı kararıdır.

**Madde başı değil grubu:** `savaşsız` (kök: savaş). Kullanıcı kararıyla savaş kökü tümüyle çıkarıldı.

| Kök | Kelime | Ekler | TDK sonucu | Karar |
|---|---|---|---|---|
| tat | tatlı | lı | bulundu | bulundu |
| tat | tatsız | sız | bulundu | bulundu |
| tat | tatlılık | lı+lık | bulundu | bulundu |
| dil | dilsiz | siz | bulundu | bulundu |
| dil | dilci | ci | bulundu | bulundu |
| dil | dilcilik | ci+lik | bulundu | bulundu |
| güven | güvenli | li | bulundu | bulundu |
| güven | güvensiz | siz | bulundu | bulundu |
| güven | güvenlik | lik | bulundu | bulundu |
| huzur | huzurlu | lu | bulundu | bulundu |
| huzur | huzursuz | suz | bulundu | bulundu |
| huzur | huzursuzluk | suz+luk | bulundu | bulundu |
| korku | korkulu | lu | bulundu | bulundu |
| korku | korkusuz | suz | bulundu | bulundu |
| korku | korkusuzluk | suz+luk | bulundu | bulundu |
| sevgi | sevgili | li | bulundu | bulundu |
| sevgi | sevgisiz | siz | bulundu | bulundu |
| sevgi | sevgisizlik | siz+lik | bulundu | bulundu |
| akıl | akıllı | lı | bulundu | bulundu |
| akıl | akılsız | sız | bulundu | bulundu |
| akıl | akıllılık | lı+lık | bulundu | bulundu |
| emek | emekli | li | bulundu | bulundu |
| emek | emekçi | çi | bulundu | bulundu |
| emek | emeklilik | li+lik | bulundu | bulundu |
| yol | yolcu | cu | bulundu | bulundu |
| yol | yolculuk | cu+luk | bulundu | bulundu |
| yol | yolsuz | suz | bulundu | bulundu |
| bilgi | bilgili | li | bulundu | bulundu |
| bilgi | bilgisiz | siz | bulundu | bulundu |
| bilgi | bilgisizlik | siz+lik | bulundu | bulundu |
| anlam | anlamlı | lı | bulundu | bulundu |
| anlam | anlamsız | sız | bulundu | bulundu |
| anlam | anlamsızlık | sız+lık | bulundu | bulundu |
| önem | önemli | li | bulundu | bulundu |
| önem | önemsiz | siz | bulundu | bulundu |
| önem | önemsizlik | siz+lik | bulundu | bulundu |
| kural | kurallı | lı | bulundu | bulundu |
| kural | kuralsız | sız | bulundu | bulundu |
| kural | kuralsızlık | sız+lık | bulundu | bulundu |
| şans | şanslı | lı | bulundu | bulundu |
| şans | şanssız | sız | bulundu | bulundu |
| şans | şanssızlık | sız+lık | bulundu | bulundu |
| savaş | savaşsız | sız | bulunamadı (madde başı değil) | çıkarıldı |
| savaş | savaşçı | çı | bulundu | çıkarıldı |
| savaş | savaşçılık | çı+lık | bulundu | çıkarıldı |
| balık | balıklı | lı | bulundu | bulundu |
| balık | balıkçı | çı | bulundu | bulundu |
| balık | balıkçılık | çı+lık | bulundu | bulundu |
| ekmek | ekmeklik | lik | bulundu | bulundu |
| ekmek | ekmekçi | çi | bulundu | bulundu |
| ekmek | ekmekçilik | çi+lik | bulundu | bulundu |
| yetenek | yetenekli | li | bulundu | bulundu |
| yetenek | yeteneksiz | siz | bulundu | bulundu |
| yetenek | yeteneksizlik | siz+lik | bulundu | bulundu |
| ilgi | ilgili | li | bulundu | bulundu |
| ilgi | ilgisiz | siz | bulundu | bulundu |
| ilgi | ilgisizlik | siz+lik | bulundu | bulundu |
| süt | sütlü | lü | bulundu | bulundu |
| süt | sütçü | çü | bulundu | bulundu |
| süt | sütçülük | çü+lük | bulundu | bulundu |

## Listeye alınmayan ama geçerli olabilecek kelimeler

Oyun yalnızca listedeki kelimeleri kabul eder. Aşağıdakiler kontrol edildi (aday listesi kaynaksız tahmindi, sonuçlar TDK sorgusundandır); bunları eklemezsek oyuncu doğru kelimeyi yazıp "geçersiz" alır (planın "haksız ret" riski). Kök başına 3 kelime kuralı korunuyor (teknik zorunluluk değil, bkz. plan); bu kelimeler bu turda bilerek **eklenmedi**. `bulundu → yedek` olanlar sonradan eklenebilir; hiçbiri veriye eklenmedi.

| Kök | Aday kelime | TDK sonucu |
|---|---|---|
| tat | tatsızlık | tatsızlık: bulundu → **yedek** |
| dil | dilli, dilsizlik | dilli: bulundu → **yedek**; dilsizlik: bulundu → **yedek** |
| güven | güvensizlik | güvensizlik: bulundu → **yedek** |
| korku | korkuluk | korkuluk: bulundu → **yedek** |
| sevgi | sevgililik | sevgililik: bulundu → **yedek** |
| akıl | akılsızlık | akılsızlık: bulundu → **yedek** |
| emek | emekçilik | emekçilik: bulundu → **yedek** |
| yol | yolluk, yolsuzluk | yolluk: bulundu → **yedek**; yolsuzluk: bulundu → **yedek** |
| anlam | anlamlılık | anlamlılık: bulundu → **yedek** |
| önem | önemlilik | önemlilik: bulundu → **yedek** |
| balık | balıklık | balıklık: bulunamadı (madde başı değil) |
| ekmek | ekmeksiz | ekmeksiz: bulundu → **yedek** |
| süt | sütlük, sütsüz | sütlük: bulundu → **yedek**; sütsüz: bulundu → **yedek** |

## Bilinen sınırlar

- Bu partide yeni kart eklenmedi (17 kart yeterli oldu).
- Kelimelerin çoğu `lı/li/sız/lık` ailesinden; çeşitlilik için `ç/c` ailesi 7 kökte var (süt, dil, emek, yol, savaş, balık, ekmek).
- Anlamca yanıltıcı ya da yaygın olmayan kelime kalmış olabilir; insan kontrolü bunun için de gerekli.
