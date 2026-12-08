import 'package:ek_avi/application/ports/i_en_yuksek_skor_deposu.dart';
import 'package:ek_avi/infrastructure/skor/preferences_yuksek_skor_deposu.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:shared_preferences_platform_interface/types.dart';

/// Yazması her zaman başarısız olan bellek deposu.
base class _YazamayanDepo extends InMemorySharedPreferencesAsync {
  _YazamayanDepo(super.data) : super.withData();

  final hata = Exception('yazılamadı');

  @override
  Future<bool> setInt(
    String key,
    int value,
    SharedPreferencesOptions options,
  ) => Future.error(hata);
}

/// İlk yazması başarısız olan, sonrasında önbellek yenilemesi de yapılamayan
/// bellek deposu.
base class _BirKezBozulanDepo extends InMemorySharedPreferencesAsync {
  _BirKezBozulanDepo(super.data) : super.withData();

  final hata = Exception('yazılamadı');
  bool _bozuldu = false;

  @override
  Future<bool> setInt(String key, int value, SharedPreferencesOptions options) {
    if (_bozuldu) return super.setInt(key, value, options);
    _bozuldu = true;
    return Future.error(hata);
  }

  @override
  Future<Map<String, Object>> getPreferences(
    GetPreferencesParameters parameters,
    SharedPreferencesOptions options,
  ) => _bozuldu
      ? Future.error(Exception('yenilenemedi'))
      : super.getPreferences(parameters, options);
}

InMemorySharedPreferencesAsync _kur([Map<String, Object> veri = const {}]) {
  final platform = InMemorySharedPreferencesAsync.withData(veri);
  SharedPreferencesAsyncPlatform.instance = platform;
  return platform;
}

Future<Map<String, Object>> _tumu(SharedPreferencesAsyncPlatform platform) =>
    platform.getPreferences(
      const GetPreferencesParameters(filter: PreferencesFilters()),
      const SharedPreferencesOptions(),
    );

void main() {
  test('kayıt yoksa 0 döner', () async {
    _kur();
    final IEnYuksekSkorDeposu depo =
        await PreferencesYuksekSkorDeposu.olustur();

    expect(depo.yuksekSkoriGetir(), 0);
  });

  test('"yuksek_skor" anahtarındaki kayıt okunur', () async {
    _kur({'yuksek_skor': 12});
    final depo = await PreferencesYuksekSkorDeposu.olustur();

    expect(depo.yuksekSkoriGetir(), 12);
  });

  test('kaydedilen skor yeniden açılışta okunur', () async {
    final platform = _kur();
    final depo = await PreferencesYuksekSkorDeposu.olustur();

    await depo.yuksekSkoriKaydet(25);

    expect(depo.yuksekSkoriGetir(), 25);
    expect(await _tumu(platform), {'yuksek_skor': 25});
    final yeniden = await PreferencesYuksekSkorDeposu.olustur();
    expect(yeniden.yuksekSkoriGetir(), 25);
  });

  test('yazma hatası iletilir ve okunan skor eski kalır', () async {
    final platform = _YazamayanDepo({'yuksek_skor': 4});
    SharedPreferencesAsyncPlatform.instance = platform;
    final depo = await PreferencesYuksekSkorDeposu.olustur();

    await expectLater(depo.yuksekSkoriKaydet(9), throwsA(same(platform.hata)));

    expect(depo.yuksekSkoriGetir(), 4);
  });

  test('yazma ve yenileme birlikte hata verirse eski rekor korunur', () async {
    final platform = _BirKezBozulanDepo({'yuksek_skor': 10});
    SharedPreferencesAsyncPlatform.instance = platform;
    final depo = await PreferencesYuksekSkorDeposu.olustur();

    await expectLater(depo.yuksekSkoriKaydet(20), throwsA(same(platform.hata)));
    final okunan = depo.yuksekSkoriGetir();
    // OyunServisi akışı: yalnızca okunan rekordan yüksek skor kaydedilir.
    if (5 > depo.yuksekSkoriGetir()) await depo.yuksekSkoriKaydet(5);
    final kalici = await platform.getInt(
      'yuksek_skor',
      const SharedPreferencesOptions(),
    );

    expect((okunan: okunan, kalici: kalici), (okunan: 10, kalici: 10));
  });

  test('rekordan düşük ya da eşit skor kalıcı depoya yazılmaz', () async {
    final platform = _YazamayanDepo({'yuksek_skor': 10});
    SharedPreferencesAsyncPlatform.instance = platform;
    final depo = await PreferencesYuksekSkorDeposu.olustur();

    // Yazma denenseydi bu depo hata verirdi.
    await expectLater(depo.yuksekSkoriKaydet(7), completes);
    await expectLater(depo.yuksekSkoriKaydet(10), completes);

    expect(depo.yuksekSkoriGetir(), 10);
  });

  test('eşzamanlı yazmalarda okunan rekor gerilemez', () async {
    _kur();
    final depo = await PreferencesYuksekSkorDeposu.olustur();

    await Future.wait([depo.yuksekSkoriKaydet(20), depo.yuksekSkoriKaydet(15)]);

    expect(depo.yuksekSkoriGetir(), 20);
  });
}
