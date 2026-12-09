/// Arayüzde kullanıcıya gösterilen tüm metinlerin tek kaynağı.
abstract final class UiMetinleri {
  static const String uygulamaAdi = 'Ek Avı';

  static const String islemHatasi =
      'İşlem sırasında bir hata oluştu. Lütfen tekrar dene.';
  static const String veriYuklenemedi =
      'Kelime verisi yüklenemedi. Lütfen uygulamayı yeniden başlatın.';
  static const String oyunaBasla = 'Kartlara dokunarak kelimeyi oluştur.';
  static const String yeniOyunBasladi = 'Yeni oyun başladı.';
  static const String zatenBulundu = 'Bu kelimeyi zaten buldun.';
  static const String gecersizKelime = 'Geçersiz kelime.';

  static const String bosEk = '?';

  static const String turBitti = 'Tur bitti!';
  static const String gonder = 'Gönder';
  static const String temizle = 'Temizle';
  static const String yeniOyun = 'Yeni oyun';
  static const String nasilOynanirBasligi = 'Nasıl oynanır';
  static const String kapat = 'Kapat';
  static const String rekorKaydedilemeyecek =
      'Rekor bu oturumda kaydedilemeyecek.';

  static String puan(int puan) => 'Puan $puan';

  static String kalan(int hamle) => 'Kalan $hamle';

  static String rekor(int skor) => 'Rekor $skor';

  static String turSkoru(int skor) => 'Tur skoru: $skor';

  static String yuksekSkor(int skor) => 'En yüksek skor: $skor';

  static const String maddeIsareti = '•';

  /// "Nasıl oynanır" kuralları, her kural ayrı madde. Sayılar `OyunKurallari`'ndan
  /// gelir; metin onlarla birlikte değişir. Her gönderimin 1 hamle düşürdüğü,
  /// 4. kartın hamle düşürmediği ve puanın ek sayısı + 1 olduğu davranışı ayrı
  /// testler sınar.
  static List<String> nasilOynanirMaddeleri({
    required int enFazlaEk,
    required int hamleSiniri,
    required int enFazlaEkPuani,
  }) => [
    'Bir kelimeye en fazla $enFazlaEk ek kartı eklenebilir.',
    'Tur $hamleSiniri hamledir.',
    "$gonder'e her basış 1 hamle düşer: doğru, geçersiz ya da tekrar fark "
        'etmez.',
    '${enFazlaEk + 1}. kart eklenemez ve hamle düşmez.',
    'Puan = ek sayısı + 1 ($enFazlaEk ekli kelime $enFazlaEkPuani puan).',
    'Geçersiz ve tekrar gönderim 0 puan verir.',
  ];

  static String gecerliKelime(int puan) => 'Geçerli kelime! +$puan puan.';

  static String yeniKokEkli(String sonucMetni, String kok) =>
      '$sonucMetni Yeni kök: $kok';

  static String enFazlaEk(int sinir) => 'En fazla $sinir ek seçebilirsin.';

  static String kokIlerlemesi(int bulunan, int toplam) =>
      'Kök $bulunan/$toplam';

  static String secimSayaci(int secilen, int sinir) => '$secilen/$sinir';

  static String bulunanlarBasligi(bool acik, int sayi) =>
      '${acik ? '▼' : '▶'} Bu turda bulunanlar ($sayi)';

  static String bulunduSatiri(String kelime) => '✓ $kelime';

  static String ekSayisi(int sayi) => '($sayi ekli)';
}
