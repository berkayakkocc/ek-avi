import 'dart:math';

import '../../domain/models/gonderim_sonucu.dart';
import '../../domain/models/kelime_verisi.dart';
import '../../domain/services/kelime_turu.dart';
import '../ports/i_en_yuksek_skor_deposu.dart';

/// KelimeTuru'nü yönetir; tur bitince yüksek skoru port üzerinden kaydeder.
final class OyunServisi {
  OyunServisi(this._skorDeposu);

  final IEnYuksekSkorDeposu _skorDeposu;
  KelimeTuru? _tur;

  bool get baslatildi => _tur != null;

  String get kok => _aktifTur.kok;

  List<String> get kartlar => _aktifTur.kartlar;

  int get kalanHamle => _aktifTur.kalanHamle;

  int get toplamSkor => _aktifTur.toplamSkor;

  bool get turBittiMi => _aktifTur.turBittiMi;

  int get kokBulunanSayisi => _aktifTur.kokBulunanSayisi;

  int get kokToplamSayisi => _aktifTur.kokToplamSayisi;

  List<int> get bulunmamisEkSayilari => _aktifTur.bulunmamisEkSayilari;

  KelimeTuru get _aktifTur =>
      _tur ?? (throw StateError('Oyun başlatılmadı. Önce baslat çağrılmalı.'));

  void baslat(KelimeVerisi veri, [Random? rastgele]) {
    _tur = KelimeTuru(veri, rastgele ?? Random());
  }

  /// Tur durumu ilk `await`'ten önce güncellenir. Skor yazma hatası da
  /// başlatılmama / tur bitti hataları da dönen Future ile iletilir.
  Future<GonderimSonucu> gonder(Iterable<String> kartlar) async {
    final sonuc = _aktifTur.gonder(kartlar);
    await _turBittiyseSkoruKaydet();
    return sonuc;
  }

  void yeniTur() => _aktifTur.yeniTur();

  int yuksekSkoriGetir() => _skorDeposu.yuksekSkoriGetir();

  Future<void> _turBittiyseSkoruKaydet() async {
    if (turBittiMi && toplamSkor > _skorDeposu.yuksekSkoriGetir()) {
      await _skorDeposu.yuksekSkoriKaydet(toplamSkor);
    }
  }
}
