/// Oyun sabitlerinin tek kaynağı.
abstract final class OyunKurallari {
  static const int hamleSiniri = 10;

  static const int enFazlaEkSayisi = 3;

  /// Puan = ek sayısı + 1.
  static int puanHesapla(int ekSayisi) => ekSayisi + 1;
}
