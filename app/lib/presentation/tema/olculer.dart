/// Boşluk, boyut ve köşe değerleri (docs/tasarim.md), dp cinsinden.
abstract final class Olculer {
  static const double bosluk4 = 4;
  static const double bosluk6 = 6;
  static const double bosluk8 = 8;
  static const double bosluk12 = 12;
  static const double bosluk16 = 16;
  static const double panelIcBosluk = 24;

  static const double skorYuksekligi = 48;

  /// Skor çubuğunun yanındaki yardım düğmesi; çubukla aynı yükseklik, kare.
  static const double yardimDugmesiBoyutu = skorYuksekligi;
  static const double yardimSimgeBoyutu = 24;
  static const double kokYuksekligi = 72;
  static const double kelimeSatiriYuksekligi = 44;
  static const double kelimeSatiriDarYukseklik = 40;
  static const double mesajYuksekligi = 24;
  static const double onizlemeYuksekligi = 56;
  static const double onizlemeDarYukseklik = 48;
  static const double yuvaGenisligi = 56;
  static const double yuvaYuksekligi = 48;
  static const double dugmeYuksekligi = 52;
  static const double bulunanBaslikYuksekligi = 24;

  static const double kutuYuksekligi = 32;
  static const double kutuEnAzGenislik = 36;

  static const double kutuKose = 8;
  static const double dugmeKose = 12;
  static const double buyukKose = 16;

  /// Ana ekran içeriğinin (kenar boşlukları dahil) azami genişliği; geniş
  /// pencerede içerik bu genişlikte ortalanır. Telefonda etkisizdir.
  static const double icerikEnFazlaGenislik = 480;

  /// "Nasıl oynanır" diyaloğunun en az genişliği (Material varsayılanı); en
  /// fazlası [icerikEnFazlaGenislik].
  static const double diyalogEnAzGenislik = 280;

  static const double panelEnAzGenislik = 240;
  static const double panelEnFazlaGenislik = 320;

  static const double cerceveKalinligi = 2;
  static const double kesikUzunlugu = 6;
  static const double kesikAraligi = 4;

  static const double pasifOpaklik = 0.4;
  static const double basiliOlcek = 0.96;
}
