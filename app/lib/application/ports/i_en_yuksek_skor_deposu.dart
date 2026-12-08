/// En yüksek skorun kalıcı deposu.
abstract interface class IEnYuksekSkorDeposu {
  int yuksekSkoriGetir();

  /// Yazma başarısız olursa dönen Future hatayla tamamlanır.
  Future<void> yuksekSkoriKaydet(int skor);
}
