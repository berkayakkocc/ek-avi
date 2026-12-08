import 'dart:async';

import 'package:ek_avi/application/ports/i_kelime_verisi_saglayici.dart';
import 'package:ek_avi/domain/models/kelime_verisi.dart';

/// Verilen veriyi dönen sahte sağlayıcı; istenirse bekletir ya da hata verir.
final class SahteVeriSaglayici implements IKelimeVerisiSaglayici {
  SahteVeriSaglayici(this.veri);

  final KelimeVerisi veri;
  int yuklemeSayisi = 0;

  /// Doluysa yükleme, tamamlanana kadar bekler.
  Completer<void>? yuklemeEngeli;

  /// Doluysa yükleme bu hatayla biter.
  Exception? yuklemeHatasi;

  @override
  Future<KelimeVerisi> yukle() async {
    yuklemeSayisi++;
    await yuklemeEngeli?.future;
    final hata = yuklemeHatasi;
    if (hata != null) {
      throw hata;
    }
    return veri;
  }
}
