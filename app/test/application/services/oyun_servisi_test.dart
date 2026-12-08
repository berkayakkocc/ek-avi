import 'dart:math';

import 'package:ek_avi/application/services/oyun_servisi.dart';
import 'package:ek_avi/domain/models/gonderim_durumu.dart';
import 'package:ek_avi/domain/rules/oyun_kurallari.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../test_helpers/ornek_veri.dart';
import '../../test_helpers/sahte_skor_deposu.dart';

(OyunServisi, SahteSkorDeposu) _olustur({int mevcutSkor = 0}) {
  final depo = SahteSkorDeposu(skor: mevcutSkor);
  final servis = OyunServisi(depo)..baslat(OrnekVeri.goz(), Random(7));
  return (servis, depo);
}

void _gecersizDoldur(OyunServisi servis, int adet) {
  for (var i = 0; i < adet; i++) {
    servis.gonder(['x']);
  }
}

void main() {
  test('tur sonu: skor yüksek skordan büyükse yazılır', () {
    final (servis, depo) = _olustur(mevcutSkor: 1);
    servis.gonder(['lük']);
    _gecersizDoldur(servis, 9);

    expect(depo.yazilanlar, [2]);
    expect(depo.okumaSayisi, greaterThan(0));
  });

  test('tur sonu: mevcut skor sıfırken yazılır', () {
    final (servis, depo) = _olustur();
    servis.gonder(['lük']);
    _gecersizDoldur(servis, 9);

    expect(servis.turBittiMi, isTrue);
    expect(depo.yazilanlar, [2]);
  });

  for (final mevcut in [2, 5, 10]) {
    test('tur sonu: skor $mevcut değerinden büyük değilse yazılmaz', () {
      final (servis, depo) = _olustur(mevcutSkor: mevcut);
      servis.gonder(['lük']);
      _gecersizDoldur(servis, 9);

      expect(depo.yazilanlar, isEmpty);
      expect(depo.skor, mevcut);
    });
  }

  test('tur sonu gelmeden yazılmaz', () {
    final (servis, depo) = _olustur();
    servis.gonder(['lük']);
    _gecersizDoldur(servis, 8);

    expect(servis.turBittiMi, isFalse);
    expect(depo.yazilanlar, isEmpty);
  });

  test('gonder sonucu ve tur durumunu iletir', () {
    final (servis, _) = _olustur();
    final sonuc = servis.gonder(['lük']);

    expect(sonuc.durum, GonderimDurumu.gecerli);
    expect(servis.toplamSkor, 2);
    expect(servis.kalanHamle, OyunKurallari.hamleSiniri - 1);
    expect(servis.kok, 'göz');
    expect(servis.kokBulunanSayisi, 1);
    expect(servis.kokToplamSayisi, 3);
    expect(servis.kartlar, contains('lük'));
    expect(servis.bulunmamisEkSayilari, isNotEmpty);
  });

  test('yeniTur skoru ve hamleyi sıfırlar', () {
    final (servis, _) = _olustur();
    servis.gonder(['lük']);
    servis.yeniTur();

    expect(servis.toplamSkor, 0);
    expect(servis.kalanHamle, OyunKurallari.hamleSiniri);
  });

  test('yuksekSkoriGetir deponun değerini döndürür', () {
    final (servis, _) = _olustur(mevcutSkor: 7);

    expect(servis.yuksekSkoriGetir(), 7);
  });

  test('başlatılmadan kullanılırsa StateError verir', () {
    final servis = OyunServisi(SahteSkorDeposu());

    expect(servis.baslatildi, isFalse);
    expect(() => servis.kok, throwsStateError);
    expect(() => servis.gonder(['lük']), throwsStateError);
  });

  test('baslat sonrası baslatildi true olur', () {
    final (servis, _) = _olustur();

    expect(servis.baslatildi, isTrue);
  });

  test('baslat rastgele verilmezse de çalışır', () {
    final servis = OyunServisi(SahteSkorDeposu())..baslat(OrnekVeri.goz());

    expect(servis.kok, 'göz');
  });

  // Null güvenliği derleme zamanında engeller; yalnız dinamik çağrı denenebilir.
  test('oluşturucu null depoyu reddeder', () {
    expect(
      () => Function.apply(OyunServisi.new, [null]),
      throwsA(isA<TypeError>()),
    );
  });

  test('baslat null veriyi reddeder', () {
    final servis = OyunServisi(SahteSkorDeposu());

    expect(
      () => Function.apply(servis.baslat, [null]),
      throwsA(isA<TypeError>()),
    );
    expect(servis.baslatildi, isFalse);
  });
}
