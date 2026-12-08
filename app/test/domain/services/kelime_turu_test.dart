import 'dart:math';

import 'package:ek_avi/domain/models/gonderim_durumu.dart';
import 'package:ek_avi/domain/models/kelime_kaydi.dart';
import 'package:ek_avi/domain/models/kelime_verisi.dart';
import 'package:ek_avi/domain/rules/oyun_kurallari.dart';
import 'package:ek_avi/domain/services/kelime_turu.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../test_helpers/ornek_veri.dart';

KelimeTuru _olustur() =>
    KelimeTuru(OrnekVeri.goz(const ['göz', 'bos'], 'çü'), Random(7));

void _hamleDoldur(KelimeTuru tur, int adet) {
  for (var i = 0; i < adet; i++) {
    tur.gonder(['x']);
  }
}

void main() {
  test('tur başında kök ve kart seti verilir', () {
    final tur = _olustur();

    expect(tur.kok, 'göz');
    expect(tur.kartlar, ['lük', 'cü', 'ler']);
    expect(tur.kalanHamle, OyunKurallari.hamleSiniri);
    expect(tur.toplamSkor, 0);
    expect(tur.gonder(['lük']).durum, GonderimDurumu.gecerli);
  });

  test('her gönderim 1 hamle; 10. hamlede tur biter', () {
    final tur = _olustur();

    for (var i = 1; i <= 9; i++) {
      tur.gonder(['x']);
      expect(tur.kalanHamle, 10 - i);
      expect(tur.turBittiMi, isFalse);
    }
    tur.gonder(['x']);

    expect(tur.turBittiMi, isTrue);
    expect(tur.kalanHamle, 0);
  });

  test('11. hamle StateError verir ve durum değişmez', () {
    final tur = _olustur();
    tur.gonder(['lük']);
    _hamleDoldur(tur, 9);
    final skor = tur.toplamSkor;

    expect(() => tur.gonder(['lük', 'cü']), throwsStateError);
    expect(tur.toplamSkor, skor);
    expect(tur.kalanHamle, 0);
  });

  test('tur bittiyse kartlar hiç okunmaz', () {
    final tur = _olustur();
    _hamleDoldur(tur, 10);
    var okundu = false;
    final tembel = ['lük'].map((k) {
      okundu = true;
      return k;
    });

    expect(() => tur.gonder(tembel), throwsStateError);
    expect(okundu, isFalse);
  });

  test('yeniTur sayaç ve skoru sıfırlar', () {
    final tur = _olustur();
    tur.gonder(['lük']);
    _hamleDoldur(tur, 9);

    tur.yeniTur();

    expect(tur.turBittiMi, isFalse);
    expect(tur.kalanHamle, 10);
    expect(tur.toplamSkor, 0);
    expect(tur.gonder(['lük']).durum, GonderimDurumu.gecerli);
  });

  test('null argümanlar TypeError, türetmesiz veri StateError', () {
    final dynamic yok = null;
    const koksuz = KelimeVerisi(['a'], ['b'], [
      KelimeKaydi('xy', 'x', ['y']),
    ]);

    expect(() => KelimeTuru(yok, Random(1)), throwsA(isA<TypeError>()));
    expect(() => KelimeTuru(OrnekVeri.goz(), yok), throwsA(isA<TypeError>()));
    expect(() => KelimeTuru(koksuz, Random(1)), throwsStateError);
    expect(() => _olustur().gonder(yok), throwsA(isA<TypeError>()));
  });

  test('türetmesi olmayan kök seçilmez', () {
    for (var tohum = 0; tohum < 20; tohum++) {
      final tur = KelimeTuru(
        OrnekVeri.goz(const ['göz', 'bos'], 'çü'),
        Random(tohum),
      );
      expect(tur.kok, 'göz');
    }
  });

  test('dönen listeler dışarıdan değiştirilemez', () {
    final tur = _olustur();

    expect(() => tur.kartlar.add('x'), throwsUnsupportedError);
    expect(() => tur.bulunanKelimeler.add('x'), throwsUnsupportedError);
    expect(() => tur.bulunmamisEkSayilari.add(1), throwsUnsupportedError);
  });

  test('bulunanKelimeler canlı görünümdür (C# ile aynı)', () {
    final tur = _olustur();
    final gorunum = tur.bulunanKelimeler;

    tur.gonder(['lük']);
    expect(gorunum, ['gözlük']);
    tur.yeniTur();
    expect(gorunum, isEmpty);
  });
}
