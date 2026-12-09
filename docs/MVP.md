# Ek Avı — MVP Gereksinimleri

**Amaç:** Oyuncunun bir kök kelimeye ek kartları ekleyerek geçerli Türkçe kelime türettiği, çevrimdışı ve tek oyunculu bir MVP'yi Windows ve Android'de çalıştırmak.

## Gereksinimler

1. Her turda bir kök kelime ve sınırlı sayıda ek kartı gösterilir. Oyuncu kartları sırayla seçip kökün sonuna ekler. Bir kelimeye en fazla 3 ek kartı eklenebilir.
2. Türetilen kelime, elle hazırlanmış yerel listeye (kök + ek + geçerli kelime) göre denetlenir. Morfoloji motoru kullanılmaz.
3. Geçerli kelime puan getirir. Geçersiz kelime puan getirmez ve oyuncuya bildirilir. Aynı kelime bir turda yalnızca bir kez sayılır.
4. Tur hamle sınırlıdır: tur başına 10 hamle. Tur bitince toplam skor ve "yeni oyun" seçeneği gösterilir.
5. Tüm veri uygulamayla birlikte paketlenir. İnternet ve hesap gerekmez.
6. Tek kod tabanıyla (Flutter) Windows ve Android'de çalışır. Arayüz Türkçedir ve Türkçe karakterleri (ç, ğ, ı, ö, ş, ü, İ) doğru işler.
7. Kelime listesi koddan ayrı bir veri dosyasında tutulur ve kod değişmeden genişletilebilir.

## Kabul Kriterleri (testle doğrulanabilir)

1. Uçak modunda, Windows ve Android'de uygulama açılır, bir tur baştan sona hatasız oynanır.
2. Listedeki her geçerli kök+ek birleşimi kabul edilir. Listede olmayan birleşim reddedilir ve puan değişmez.
3. Büyük/küçük harf ve Türkçe karakter testleri geçer. Örneğin "IŞIK" ve "ışık" doğru normalleştirilir; "i/İ" ve "ı/I" karışmaz.
4. Aynı kelime ikinci kez girilirse ek puan verilmez ve "zaten bulundu" uyarısı çıkar.
5. Tur sonunda skor görünür. "Yeni oyun" yeni bir kök ve kart seti ile başlar. Her kök için listede en az bir geçerli türetme bulunur.
6. Bir kelimeye 3'ten fazla ek kartı eklenemez; dördüncü kart seçimi reddedilir.
7. Tur, 10. hamleden sonra biter. Hamle sayacı her tur yeniden 10'dan başlar.
8. En yüksek skor cihazda Preferences ile saklanır. Uygulama yeniden açıldığında son en yüksek skor görünür.

## Kararlar

1. **Tur türü:** Hamle sınırlı. Tur başına 10 hamle. Bir hamle, oyuncunun bir kelime gönderme denemesidir (geçerli ya da geçersiz).
2. **Ek zinciri:** Bir kelimede en fazla 3 ek kartı kullanılabilir.
3. **En yüksek skor:** Cihazda Preferences ile saklanır. Yalnızca en yüksek skor saklanır; tur geçmişi tutulmaz.
4. **Puan formülü:** Puan = ek sayısı + 1.
5. 3'ten fazla ek içeren gönderim geçersiz sayılır ve 1 hamle düşer. Arayüz 4. kartın eklenmesini engellemelidir.
6. Bir kökün listedeki tüm geçerli kelimeleri bulununca aynı tur içinde yeni bir kök ve onun ek kartları gelir; tur yine toplam 10 hamle sürer. Yeni kök, o turda daha önce çıkmamış köklerden seçilir. Ekranda bulunan kelimeler listesi ve mevcut kökün ilerlemesi (ör. 2/3) gösterilir.
7. Mevcut kökün henüz bulunmamış her kelimesi için ekranda kelimeyi ele vermeyen bir yer tutucu gösterilir: kök + ek sayısı kadar '?' (ör. 'umut + ? + ?') ve '2 ekli' bilgisi. Kelime bulununca yer tutucu bulunan kelimeye dönüşür.

## Varsayımlar

- Başlangıç listesi yaklaşık 20–50 kök ve 10–20 ek içerir. Hazırlığı ürün sahibi yapar.
- Skor, kelime uzunluğu ya da kullanılan ek sayısına göre basit bir formülle hesaplanır.
- Yalnızca en yüksek skor kalıcı saklanır. Ses, reklam, çevrimiçi sıralama ve iOS yoktur.
- Ünlü uyumu ve ünsüz yumuşaması uygulanmaz. Yalnızca listedeki biçimler geçerlidir.

## Web: arkadaş beta test kanalı

Web (tarayıcı) sürümü v1 kapsamında değildir. Aynı Flutter kod tabanından (`flutter build web`) üretilir ve yalnızca arkadaşlarla deneme (beta) için bir test kanalıdır. v1'in hedefi Windows ve Android olarak kalır.

- **İlk açılış internet ister.** Uygulama dosyaları ve kelime listesi ilk açılışta sunucudan iner. Bu yüzden gereksinim 5'teki "İnternet ve hesap gerekmez" cümlesi ve kabul kriteri 1'deki "uçak modunda" koşulu web için **geçerli değildir**.
- **Rekor tarayıcıya ve adrese bağlıdır.** En yüksek skor tarayıcının kendi depolamasında tutulur. Başka tarayıcıda, başka cihazda veya başka bir adreste rekor sıfırdan başlar. Cihazlar arası rekor yoktur.
- **Geniş ekran:** İçerik, pencere ne kadar geniş olursa olsun ortalanmış tek bir sütunda kalır (`docs/tasarim.md` "Geniş ekran").
- Diğer tüm gereksinimler ve kabul kriterleri (kelime denetimi, hamle ve puan kuralları, Türkçe karakterler) web için de aynen geçerlidir.

## Kapsam Dışı

Gerçek morfoloji motoru, çok oyunculu mod, çevrimiçi özellikler, hesap sistemi, iOS/macOS, mağaza yayını ve monetizasyon.
