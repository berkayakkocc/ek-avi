import '../../application/ports/i_en_yuksek_skor_deposu.dart';

/// Kalıcı depo açılamadığında kullanılan yedek: rekor yalnızca bu oturumda
/// tutulur, kayıtlı veriye dokunulmaz.
final class BellekYuksekSkorDeposu implements IEnYuksekSkorDeposu {
  int _enYuksekSkor = 0;

  @override
  int yuksekSkoriGetir() => _enYuksekSkor;

  @override
  Future<void> yuksekSkoriKaydet(int skor) async {
    if (skor > _enYuksekSkor) _enYuksekSkor = skor;
  }
}
