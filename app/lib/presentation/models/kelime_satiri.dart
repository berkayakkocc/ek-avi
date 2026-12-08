import 'dart:math';

import '../metinler/ui_metinleri.dart';
import 'bulunan_kelime_kaydi.dart';
import 'ek_kutusu.dart';

/// Kelime listesindeki tek bir satır: kök kutusu, ek kutuları ve durum bilgisi.
final class KelimeSatiri {
  KelimeSatiri._(
    this.kok,
    List<EkKutusu> ekKutulari, {
    required this.bulundu,
    this.kelime = '',
    this.yeniBulundu = false,
  }) : ekKutulari = List.unmodifiable(ekKutulari);

  /// Yalnızca ek sayısını gösterir; kelime ve ekler açığa çıkmaz.
  factory KelimeSatiri.bulunmamis(String kok, int ekSayisi) => KelimeSatiri._(
    kok,
    List.filled(max(ekSayisi, 0), const EkKutusu(UiMetinleri.bosEk, false)),
    bulundu: false,
  );

  factory KelimeSatiri.bulunmus(
    BulunanKelimeKaydi kayit, {
    required bool yeniBulundu,
  }) => KelimeSatiri._(
    kayit.kok,
    [for (final ek in kayit.ekler) EkKutusu(ek, true)],
    bulundu: true,
    kelime: kayit.kelime,
    yeniBulundu: yeniBulundu,
  );

  final String kok;
  final List<EkKutusu> ekKutulari;
  final bool bulundu;
  final String kelime;

  /// Satır bu gönderimde yeni bulunduysa true; görünüm animasyon için kullanır.
  final bool yeniBulundu;

  bool get bulunmadi => !bulundu;

  /// Bulunmuş satırın "✓ kelime" metni.
  String get bulunduMetni => UiMetinleri.bulunduSatiri(kelime);

  /// Bulunmamış satırdaki "(2 ekli)" açıklaması.
  String get ekSayisiMetni => UiMetinleri.ekSayisi(ekKutulari.length);
}
