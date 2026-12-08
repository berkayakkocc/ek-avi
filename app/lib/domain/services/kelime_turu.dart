import 'dart:collection';
import 'dart:math';

import '../models/gonderim_durumu.dart';
import '../models/gonderim_sonucu.dart';
import '../models/kelime_verisi.dart';
import '../rules/oyun_kurallari.dart';
import 'kelime_anahtari.dart';
import 'kelime_denetleyici.dart';
import 'turkce_metin.dart';

/// Bir turun durumu: kök, kartlar, hamle sayacı, skor ve bulunan kelimeler.
final class KelimeTuru {
  /// Geçerli türetmesi olan kök yoksa [StateError] fırlatır.
  KelimeTuru(KelimeVerisi veri, Random rastgele)
    : _veri = veri,
      _rastgele = rastgele,
      _denetleyici = KelimeDenetleyici(veri) {
    yeniTur();
  }

  final KelimeVerisi _veri;
  final Random _rastgele;
  final KelimeDenetleyici _denetleyici;
  final Set<String> _bulunanlar = {};
  final List<String> _bulunanKelimeler = [];
  final Set<String> _kullanilanKoklar = {};
  final Map<String, String> _kokKelimeleri = {};
  String _kok = '';
  List<String> _kartlar = const [];
  int _kalanHamle = 0;
  int _toplamSkor = 0;
  bool _tumKoklerTamamlandi = false;

  String get kok => _kok;

  List<String> get kartlar => _kartlar;

  int get kalanHamle => _kalanHamle;

  int get toplamSkor => _toplamSkor;

  bool get turBittiMi => _kalanHamle <= 0;

  /// Tur boyunca (tüm köklerde) bulunan kelimeler, bulunma sırasıyla.
  late final List<String> bulunanKelimeler = UnmodifiableListView(
    _bulunanKelimeler,
  );

  /// Mevcut kökte bulunan kelime sayısı.
  int get kokBulunanSayisi => _bulunanlar.length;

  /// Mevcut kökün listedeki toplam geçerli kelime sayısı.
  int get kokToplamSayisi => _kokKelimeleri.length;

  /// Mevcut kökün henüz bulunmamış kelimelerinin ek sayıları, küçükten büyüğe
  /// sıralı. Kelimelerin kendisi ve ek dizileri açığa çıkarılmaz.
  List<int> get bulunmamisEkSayilari {
    final sayilar = [
      for (final anahtar in _kokKelimeleri.keys)
        if (!_bulunanlar.contains(anahtar)) KelimeAnahtari.ekSayisi(anahtar),
    ]..sort();
    return List.unmodifiable(sayilar);
  }

  /// Yeni kök gerekip de turda kullanılmamış kök kalmadıysa true olur. Bu
  /// durumda kök değişmez, tamamlanmış olarak kalır (bulunan kelimeler tekrar
  /// zatenBulundu döner) ve tur kalan hamlelerle sürer.
  bool get tumKoklerTamamlandi => _tumKoklerTamamlandi;

  /// Yeni bir kök ve ona ait kart setiyle turu baştan başlatır.
  /// Hiçbir kökün geçerli türetmesi yoksa [StateError] fırlatır.
  void yeniTur() {
    _kullanilanKoklar.clear();
    _bulunanKelimeler.clear();
    _tumKoklerTamamlandi = false;
    _toplamSkor = 0;
    _kalanHamle = OyunKurallari.hamleSiniri;
    if (!_kokSec()) {
      throw StateError('Geçerli türetmesi olan kök bulunamadı.');
    }
  }

  /// Seçilen ek kartlarıyla türetilen kelimeyi gönderir. Her giriş 1 hamle
  /// sayılır; fazla kart içeren giriş de hamle düşürür ve geçersizdir.
  /// Tur bitmişse [StateError] fırlatır.
  GonderimSonucu gonder(Iterable<String> kartlar) {
    if (turBittiMi) {
      throw StateError('Tur bitti; yeni hamle kabul edilmez.');
    }

    final sonuc = _degerlendir(kartlar.toList());
    _kalanHamle--;
    return sonuc;
  }

  /// Turda kullanılmamış, geçerli türetmesi olan bir kök seçer; yoksa false.
  bool _kokSec() {
    final adaylar = _veri.roots
        .where((kok) => !_kullanilanKoklar.contains(TurkceMetin.normalize(kok)))
        .where((kok) => _veri.words.any((kayit) => _ayniKok(kayit.root, kok)))
        .toList();
    if (adaylar.isEmpty) {
      return false;
    }

    _kok = adaylar[_rastgele.nextInt(adaylar.length)];
    _kullanilanKoklar.add(TurkceMetin.normalize(_kok));
    final kokKayitlari = _veri.words
        .where((kayit) => _ayniKok(kayit.root, _kok))
        .toList();
    // Küme ekleme sırasını korur: kartlar ilk görülme sırasıyla dizilir.
    _kartlar = List.unmodifiable({
      for (final kayit in kokKayitlari) ...kayit.affixes,
    });
    _kokKelimeleri.clear();
    for (final kayit in kokKayitlari) {
      _kokKelimeleri.putIfAbsent(
        KelimeAnahtari.olustur(kayit.affixes),
        () => kayit.word,
      );
    }

    _bulunanlar.clear();
    return true;
  }

  GonderimSonucu _degerlendir(List<String> ekler) {
    if (!_denetleyici.gecerliMi(_kok, ekler)) {
      return const GonderimSonucu(GonderimDurumu.gecersiz, 0);
    }

    final anahtar = KelimeAnahtari.olustur(ekler);
    if (!_bulunanlar.add(anahtar)) {
      return const GonderimSonucu(GonderimDurumu.zatenBulundu, 0);
    }

    final puan = OyunKurallari.puanHesapla(ekler.length);
    _toplamSkor += puan;
    _bulunanKelimeler.add(_kokKelimeleri[anahtar] ?? _kok + ekler.join());
    final kokDegisti =
        _bulunanlar.length >= _kokKelimeleri.length && _yeniKokeGec();
    return GonderimSonucu(GonderimDurumu.gecerli, puan, kokDegisti: kokDegisti);
  }

  bool _yeniKokeGec() {
    if (_kokSec()) {
      return true;
    }

    _tumKoklerTamamlandi = true;
    return false;
  }

  static bool _ayniKok(String a, String b) =>
      TurkceMetin.normalize(a) == TurkceMetin.normalize(b);
}
