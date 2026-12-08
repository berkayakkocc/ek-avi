import 'package:shared_preferences/shared_preferences.dart';

import '../../application/ports/i_en_yuksek_skor_deposu.dart';

/// En yüksek skoru `shared_preferences` ile saklar.
final class PreferencesYuksekSkorDeposu implements IEnYuksekSkorDeposu {
  PreferencesYuksekSkorDeposu._(this._tercihler);

  static const String _anahtar = 'yuksek_skor';

  final SharedPreferencesWithCache _tercihler;

  /// Kayıtlı değeri önbelleğe yükler; okuma bundan sonra senkrondur.
  static Future<PreferencesYuksekSkorDeposu> olustur() async =>
      PreferencesYuksekSkorDeposu._(
        await SharedPreferencesWithCache.create(
          cacheOptions: const SharedPreferencesWithCacheOptions(
            allowList: {_anahtar},
          ),
        ),
      );

  @override
  int yuksekSkoriGetir() => _tercihler.getInt(_anahtar) ?? 0;

  @override
  Future<void> yuksekSkoriKaydet(int skor) async {
    try {
      await _tercihler.setInt(_anahtar, skor);
    } catch (_) {
      // Paket önbelleği yazmadan önce günceller; kalıcı değere geri dönülür.
      // Yenileme de başarısız olursa asıl yazma hatası korunur.
      await _tercihler.reloadCache().onError((_, _) {});
      rethrow;
    }
  }
}
