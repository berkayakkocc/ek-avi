---
name: kelime-partisi
description: Ek Avı kelime listesine (shared/kelimeler.json) yeni bir kök partisi ekler: aday üretme, TDK sorgusu, kök başına 3 kelime, alt sınır testlerini yükseltme, reviewer, ayrı commit ve push. Kullanıcı "yeni parti", "kelime listesini büyüt", "N yeni kök ekle" dediğinde kullan. Tek bir kelimeyi düzeltmek veya silmek için kullanma.
---

# Kelime partisi ekleme

Bu süreç Parti 1–4'te (20 → 100 kök, 60 → 300 kelime) gerçekten izlenen adımlardır. Ayrıntılı plan: `docs/kelime-listesi-buyutme-plani.md`. Proje kuralları: kök `CLAUDE.md`.

## Ne zaman kullan
- Kullanıcı yeni bir kök/kelime partisi ekletmek istiyor.

## Ne zaman kullanma
- Tek kelime düzeltme/silme, şema değişikliği, yeni türetme ailesi (ör. `-ce`, `-ımsı`; plana göre ayrı karar). Kart eklemek plan Kararlar 2'ye göre serbesttir (`cı`, `cü`, `çu` dahil) ama kartı kullanan kelimelerle ve testle aynı partide gelmelidir; Parti 1–4'te kullanıcı kuralı gereği hiç kart eklenmedi, 17 kartla kalındı.

## Parti kuralları (Parti 1–4'te uygulananlar)
- Kök başına tam 3 kelime; her kelime 1 veya 2 ekli.
- Yeni kart yok; yalnızca mevcut 17 kart.
- Ünlü uyumuna uyan kökler. Yabancı/uyumsuz kök alınmaz. Parti 2'de `saat` (saatçi uyumsuz) ile `gazete`, `tiyatro`, `spor` adaylıktan çıkarıldı. Yerleşik Farsça/Arapça kökler (ör. şehir, renk, ateş, dert) tutuldu; bu ayrım kullanıcı kuralına göre benim kaynaksız yargımdı, belgelerde öyle yazıldı.
- TDK'da bulunamayan veya doğrulanamayan kelime veriye alınmaz; o kök atılıp başka kök seçilir (Parti 2–4). Parti 1'de bulunamayanlar (`savaşsız`) kullanıcıya gösterildi ve kararı kullanıcı verdi.
- Aynı ek örüntüsü art arda 5'ten fazla kökte tekrar etmesin.

## Adımlar

### 1. Aday üretme
- Kök seç: ek alan, gündelik, 1–3 heceli, yazımı değişmeyen isim kökleri. Mevcut köklerle (`shared/kelimeler.json` `roots`) çakışmasın.
- Her kök için 3–6 olası kelime yaz. Dosya: `tools/parti-N-adaylar.json`, biçim `{"kök": ["kelime", ...]}`.
- Kartlar yalnızca `lık lik luk lük lı li lu lü çı çi çü cu ci sız siz suz süz`. Bu yüzden kartlarda olmayan biçimler üretilemez: ör. `cı`, `cü`, `çu`. Sonuç: a/ı ünlülü kök yalnızca sert ünsüzle bitiyorsa `-çı` alır; o/u ünlülü kök yalnızca sert olmayan ünsüz/ünlüyle bitiyorsa `-cu` alır; ö/ü ünlülü kök yalnızca sert ünsüzle bitiyorsa `-çü` alır; e/i ünlülü kök `-ci`/`-çi` alır.
- Adayları doğrula: `python -I tools/aday_dogrula.py tools/parti-N-adaylar.json` (parametreler ve açıklama betiğin başında). Kelime kartlarla üretilebiliyor mu, en çok 2 ekli mi, mevcut kelime/kök değil mi denetler; sorun varsa `SORUN` satırı yazar ve çıkış kodu 1 olur. Eklenmiş bir partiyi yeniden denemek için `--veri` ile partiden önceki veriyi ver (`git show <commit>:shared/kelimeler.json` ile dışarı alınabilir). Tüm 1–3'lü birleşimleri görmek için: `python tools/kelime_uret.py adaylar <kök>...`.
- Bu adım yalnızca ses uyumunu denetler; kelimenin Türkçe'de var olduğunu denetlemez.

### 2. TDK sorgusu
Komut (kökten):
```
PYTHONIOENCODING=utf-8 PYTHONUNBUFFERED=1 PYTHONDONTWRITEBYTECODE=1 python -I tools/tdk_sorgu.py tools/parti-N-adaylar.json tools/tdk-sonuc.json 1000 <HEDEF_KÖK>
```
Davranış (betikten):
- Adres: `https://sozluk.gov.tr/gts?ara=<kelime>` (resmî olmayan; kullanım koşulları kontrol edilmedi).
- İstekler arası 1,2 sn bekleme; istek zaman aşımı 20 sn.
- Zaman aşımı/ağ hatasında en çok 3 yeniden deneme, bekleme 3, 12, 27 sn. Hâlâ başarısızsa kayıt `doğrulanamadı` olur, tahmin yazılmaz.
- Sonuç: `bulundu` (dönen maddelerden biri kelimeyle birebir aynı), `bulunamadı` (`error` döndü veya birebir madde yok), `doğrulanamadı`.
- Her kelimeden sonra `tools/tdk-sonuc.json` yazılır; kayıtlı (doğrulanamadı olmayan) kelimeler tekrar sorgulanmaz. Grup adı dosya adından (`parti-N`) gelir.
- Erken durdurma: son argüman (HEDEF_KÖK) verilirse bir kök 3 `bulundu` kelimeye ulaşınca onun kalan adayları atlanır; HEDEF_KÖK kök tamamlanınca sorgu durur. Sonda istek sayısı, ortalama süre, zaman aşımı ve yeniden deneme sayısı yazdırılır.
- Yavaş olduğu için arka planda çalıştır (`run_in_background`) ve bitiş bildirimini bekle.
- Kök, 3 `bulundu` kelimeye ulaşamazsa atılır. Parti 3 ve 4'te ilk aday listesi 1 kök eksik kaldı (Parti 3: 19/20, Parti 4: 20/21); listeye yeni kökler ekleyip aynı komutu yeniden çalıştırdım (önceki sonuçlar önbellekte kalır).
- Madde adı birebir karşılaştırılır; ör. `denizli` için TDK yalnızca özel isim `Denizli` döndü, bu `bulunamadı` sayıldı.

### 3. Seçim ve ekleme
- Her kök için `bulundu` olan kelimelerden tam 3 tanesini seç. Dosya: `tools/parti-N-secim.json`, `{"kök": ["k1","k2","k3"]}`.
- Köklerin dosyadaki sırası eklenme sırasıdır. Aynı örüntü art arda gelmesin diye kökleri örüntülere göre serpiştirerek sırala.
- Seçilen her kelimenin `tdk-sonuc.json`'da `bulundu` olduğunu kontrol et.
- Ekle: `python -I tools/kelime_uret.py ekle tools/parti-N-secim.json`. Betik ses uyumunu ve kök/kelime çakışmasını doğrular (hata varsa yazmadan çıkar), `shared/kelimeler.json`'a ekler ve `app/assets/kelimeler.json`'a kopyalar. `app/assets/kelimeler.json` tek başına düzenlenmez.
- Veriyi dosyadan say: kök, kart, kelime sayısı; her kökte tam 3 kelime; tekrar eden kelime yok; her kelime 1–2 ekli. `cmp shared/kelimeler.json app/assets/kelimeler.json` aynı çıkmalı.

### 4. Alt sınırlar (ratchet)
- Dart `app/test/infrastructure/veri/kelime_deposu_test.dart` (test adı `gerçek dosya: en az K kök, 17 kart, W kelime` ve üç `greaterThanOrEqualTo`) ile C# `api/KelimeOyunu.Infrastructure.Tests/Veri/KelimeDeposuTests.cs` (metot adı `Yukle_GercekDosya_EnAzKKok17KartWKelime` ve `Assert.True(... >= ...)`) yeni gerçek sayıya yükseltilir; hiçbir zaman düşürülmez. Kural plan §3'te yazılı. Başka testlere dokunulmaz.
- Plan belgesi: `docs/kelime-listesi-buyutme-plani.md` içindeki "Durum" satırı, parti tablosu ve "Mevcut durum" satırındaki sayıları güncelle.

### 5. Testler
```
cd app && flutter analyze      # No issues found!
cd app && flutter test         # Parti 1–4 sonunda +222 geçti
dotnet test KelimeOyunu.sln    # kökten; Infrastructure 13, Application 14, Domain 70 geçti
cmp shared/kelimeler.json app/assets/kelimeler.json
```
Gerçek çıktıyı göster. Kırmızı test varsa dur (aşağıya bak).

### 6. Kontrol belgesi
- `docs/kelime-parti-N-kontrol.md`: eklenen kökler/kelimeler ve TDK sonucu tablosu, bulunamayan adaylar, atılan kökler, TDK istatistiği, bilinen sınırlar.
- Belgeyi üret: `python -I tools/kontrol_belgesi.py N TOPLAM_KOK TOPLAM_KART TOPLAM_KELIME "TDK istatistiği metni"` (parametreler betiğin başında; `--cikti` verilmezse `docs/kelime-parti-N-kontrol.md` üzerine yazar). Betik aday dosyası, seçim dosyası, `tdk-sonuc.json` ve veriden üretir; Parti 3 ve 4 belgelerini birebir aynı üretti (deneme koşusuyla `diff` boş çıktı). Sınır: `kontrol_belgesi.py` belge metnine "17 kart" gömer; N=1 için `tools/parti-1-adaylar.json` olmadığından çalışmaz.
- Parti 2 belgesinde "bulundu ama 3 sınırı yüzünden eklenmeyen" yedek liste var; Parti 3 ve 4 belgelerinde yok (üretici betik bunu eklemiyor, `tools/kontrol_belgesi.py` de eklemiyor). Parti 1 belgesinde "bilerek eklenmedi" tablosu ve yedek işaretleri var, hiçbiri veriye eklenmedi.

### 7. Reviewer
- Commit'ten önce `code-reviewer` agent'ını çalışma ağacında çalıştır (git diff + yeni dosyalar). Raporda `Checks run:` satırı ve komut çıktıları istenir.
- CRITICAL veya HIGH bulgu yoksa ve karar APPROVE ise devam. Aksi hâlde dur ve bulguları kullanıcıya göster.

### 8. Commit ve push
- Dosyaları tek tek `git add` ile ekle (başka oturumun takip edilmeyen dosyası, ör. `docs/asama-9-kabul.md`, commit'e girmedi).
- Parti başına tek commit. Mesaj: `Kelime listesi parti N: X yeni kok, TDK kontrollu`, X gerçekten eklenen kök sayısı (Parti 1'de `savaş` çıkarıldığı için 19 yazıldı).
- Commit mesajının sonuna oturumun verdiği `Co-Authored-By: ...` atıf satırı eklenir.
- `git push origin master`. Commit/push yalnızca kullanıcı istediğinde veya komutta açıkça yetkilendirdiğinde yapılır: Parti 1'de commit "hepsi yeşilse" diye, push ise sonraki komutta "reviewer APPROVE verirse" diye yetkilendirildi; Parti 2'de commit önce kullanıcı onayına sunuldu; Parti 3 ve 4'te kullanıcı tek komutta "reviewer APPROVE ise commit at ve push et" dedi.
- Sonda `git status` ve `git log -1 --stat` göster.

## Tuzaklar (yaşananlar)
- **Kök ekleme regex'i:** `kelime_uret.py ekle` kök satırı uzayınca "roots bloğu bulunamadı" ile çıktı (Parti 2). Düzeltme: `r'("[^"\]]+")\n  \],\n  "cards"'`. Hata yazmadan çıktığı için veri bozulmadı.
- **TDK aralıklı takılır:** bazı istekler 20 sn askıda kalıp zaman aşımına düştü; diğerleri 0,4 sn'de döndü. Ortalama istek süresi partilere göre yaklaşık 1,9–6,9 sn ölçüldü (Parti 2 yeniden başlatma 6,88; Parti 3 5,8 ve 4,0; Parti 4 1,9 ve 13,0). Zaman aşımları `doğrulanamadı` yerine yeniden denemeyle çözüldü; hiçbir partide kalıcı `doğrulanamadı` kalmadı.
- **Hız sınırı:** ilk (kaydı tutulmayan) sorgu betiğim 0,3 sn bekliyordu; kullanıcı kuralı 1 istek/sn. 5 kelimelik deneme göstermeden ilerlemişti. Betiği durdurup 1,2 sn'lik sürümle yeniden başladım. Önce 5 kelimeyle dene, sonucu göster, sonra kalanı sorgula.
- **Çalışan sorguya erken durdurma eklemek:** süreci yeniden başlatmak gerekti. Önce `tools/tdk-sonuc.json` yedeklendi, sürecin durduğu ve dosyanın geçerli JSON olduğu doğrulandı; kayıtlı sonuçlar tekrar sorgulanmadı.
- **Gizli ölçüm yok:** ilk sürüm istek süresi/zaman aşımı/yeniden deneme sayısını kaydetmiyordu; sonradan sayaç eklendi. Rakamlar ancak o sürümden sonraki çalıştırmalar için var.
- **ç/c çeşitliliği:** Parti 1'de lı/li/sız/lık baskındı. Parti 2'de ç/c ailesi kökler öne alındı (20 kökün 13'ünde ç/c). Parti 4'te aday havuzum yine li/siz/lik ağırlıklı kaldı: reviewer 21 kökte 3 desen, ç/c yalnızca 6 kökte, son 5 kökte (özen, duygu, izin, görev, ün) çı/cı yok dedi (LOW, eşik aşılmadı). Bir sonraki partide ç/c ve çı+lık ağırlıklı kökler öne alınmalı.
- **Yedek liste:** TDK'da bulunan ama 3 sınırı yüzünden eklenmeyen kelimeler yedek sayıldı; Parti 1'de 15 yedek, Parti 2'de 19 yedek belgelendi, hiçbiri veriye eklenmedi. Parti 3–4'te belgelenmedi (yukarıya bak).
- **"Bulunamadı" ≠ geçersiz:** TDK bazı `-lı/-sız` türevlerini maddelemez. Parti 1'de bu kelimeler "madde başı değil" grubunda kullanıcıya gösterildi. Parti 2–4'te kuralın sonucu: bulunamayan kelime veriye girmez.
- **Konsol kodlaması:** Windows konsolunda Türkçe karakterler bozuk görünür (`PYTHONIOENCODING=utf-8` ayarla); JSON dosyaları UTF-8'dir ve doğru yazılır.
- **`__pycache__`:** `kelime_uret.py` import edilince `tools/__pycache__` oluştu ve elle silindi; `PYTHONDONTWRITEBYTECODE=1` ile önlenir.
- **Çıktı satır sonu:** `sed -i` sonrası `git` "LF will be replaced by CRLF" uyarısı verir; zararsız, commit'i etkilemedi.
- **Test adı:** C# test metodu adı sayıları içerir (`EnAz79Kok...`); sayılar değişince `sed` ile adı da yeniden adlandırmak gerekir.

## Dur ve kullanıcıya yaz
- Bir test kırmızıysa (kırmızı kalır, test geçirmek için değiştirilmez).
- Reviewer CRITICAL veya HIGH bulgu verirse.
- TDK sorgusu yaygın biçimde başarısız olursa (yarıdan fazlası `doğrulanamadı`).
- Hedef kök sayısına yetecek kadar geçerli kök bulunamazsa.
- Bulunmayan kelimeleri çıkarmadan önce kullanıcı onayı isteniyorsa (Parti 1'de istendi).
- Beklenmedik, takip edilmeyen bir dosya görürsen dokunma ve commit'e ekleme; kullanıcıya bildir.
