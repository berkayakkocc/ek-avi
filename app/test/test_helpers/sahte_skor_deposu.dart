import 'dart:async';

import 'package:ek_avi/application/ports/i_en_yuksek_skor_deposu.dart';

/// Bellekte tutan sahte skor deposu; okuma ve yazmaları kaydeder.
final class SahteSkorDeposu implements IEnYuksekSkorDeposu {
  SahteSkorDeposu({this.skor = 0});

  int skor;
  int okumaSayisi = 0;
  final List<int> yazilanlar = [];

  /// Doluysa yazma, tamamlanana kadar bekler.
  Completer<void>? yazmaEngeli;

  /// Doluysa yazma bu hatayla biter; [skor] değişmez.
  Exception? yazmaHatasi;

  @override
  int yuksekSkoriGetir() {
    okumaSayisi++;
    return skor;
  }

  @override
  Future<void> yuksekSkoriKaydet(int skor) async {
    yazilanlar.add(skor);
    await yazmaEngeli?.future;
    final hata = yazmaHatasi;
    if (hata != null) {
      throw hata;
    }
    this.skor = skor;
  }
}
