import 'package:ek_avi/application/ports/i_en_yuksek_skor_deposu.dart';

/// Bellekte tutan sahte skor deposu; okuma ve yazmaları kaydeder.
final class SahteSkorDeposu implements IEnYuksekSkorDeposu {
  SahteSkorDeposu({this.skor = 0});

  int skor;
  int okumaSayisi = 0;
  final List<int> yazilanlar = [];

  @override
  int yuksekSkoriGetir() {
    okumaSayisi++;
    return skor;
  }

  @override
  void yuksekSkoriKaydet(int skor) {
    yazilanlar.add(skor);
    this.skor = skor;
  }
}
