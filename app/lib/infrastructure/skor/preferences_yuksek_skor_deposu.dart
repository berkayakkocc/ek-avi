import 'package:shared_preferences/shared_preferences.dart';

import '../../application/ports/i_en_yuksek_skor_deposu.dart';

/// En yüksek skoru `shared_preferences` ile saklar.
final class PreferencesYuksekSkorDeposu implements IEnYuksekSkorDeposu {
  PreferencesYuksekSkorDeposu._(this._tercihler, this._enYuksekSkor);

  static const String _anahtar = 'yuksek_skor';

  final SharedPreferencesWithCache _tercihler;

  /// Kalıcı depoya yazıldığı bilinen en yüksek skor. Paket önbelleği yazmadan
  /// önce güncellendiği için okumalar oradan değil, bu alandan yapılır.
  int _enYuksekSkor;

  /// Kayıtlı değeri bir kez yükler; okuma bundan sonra senkrondur.
  static Future<PreferencesYuksekSkorDeposu> olustur() async {
    final tercihler = await SharedPreferencesWithCache.create(
      cacheOptions: const SharedPreferencesWithCacheOptions(
        allowList: {_anahtar},
      ),
    );
    return PreferencesYuksekSkorDeposu._(
      tercihler,
      tercihler.getInt(_anahtar) ?? 0,
    );
  }

  @override
  int yuksekSkoriGetir() => _enYuksekSkor;

  @override
  Future<void> yuksekSkoriKaydet(int skor) async {
    if (skor <= _enYuksekSkor) return;
    await _tercihler.setInt(_anahtar, skor);
    // Eşzamanlı yazmalarda geç biten düşük skor rekoru geriletmez.
    if (skor > _enYuksekSkor) _enYuksekSkor = skor;
  }
}
