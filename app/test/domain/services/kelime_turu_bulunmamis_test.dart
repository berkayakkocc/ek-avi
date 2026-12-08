import 'dart:math';

import 'package:ek_avi/domain/models/kelime_kaydi.dart';
import 'package:ek_avi/domain/models/kelime_verisi.dart';
import 'package:ek_avi/domain/services/kelime_turu.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../test_helpers/ornek_veri.dart';

KelimeTuru _gozTuru() {
  for (var tohum = 0; tohum < 100; tohum++) {
    final tur = KelimeTuru(OrnekVeri.gozVeEl(), Random(tohum));
    if (tur.kok == 'göz') {
      return tur;
    }
  }
  throw StateError('göz ile başlayan tohum bulunamadı.');
}

void main() {
  test('başlangıçta tüm kelimeler bulunmamıştır, sıralı döner', () {
    expect(_gozTuru().bulunmamisEkSayilari, [1, 2, 3]);
  });

  test('ortadaki kelime bulununca iki eleman kalır', () {
    final tur = _gozTuru();

    tur.gonder(['lük', 'cü']);

    expect(tur.bulunmamisEkSayilari, [1, 3]);
  });

  test('geçersiz ve tekrar gönderim listeyi değiştirmez', () {
    final tur = _gozTuru();

    tur.gonder(['lük']);
    expect(tur.bulunmamisEkSayilari, [2, 3]);
    tur.gonder(['lük']);
    // Başka kökün (el) kartı bu kökte ilerleme sayılmaz.
    tur.gonder(['ci']);
    expect(tur.bulunmamisEkSayilari, [2, 3]);
    tur.gonder(['lük', 'cü']);
    expect(tur.bulunmamisEkSayilari, [3]);
  });

  test('yeni kökte yeni köke göre hesaplanır', () {
    final tur = _gozTuru();

    tur.gonder(['lük']);
    tur.gonder(['lük', 'cü']);
    final sonuc = tur.gonder(['lük', 'cü', 'ler']);

    expect(sonuc.kokDegisti, isTrue);
    expect(tur.kok, 'el');
    expect(tur.bulunmamisEkSayilari, [1]);
  });

  test('tüm kökler tamamlanınca boş liste döner', () {
    final tur = KelimeTuru(OrnekVeri.tekKelime(), Random(1));

    tur.gonder(['lük']);

    expect(tur.tumKoklerTamamlandi, isTrue);
    expect(tur.bulunmamisEkSayilari, isEmpty);
  });

  test('eki olmayan kelime 0 ek sayısı olarak döner', () {
    const veri = KelimeVerisi(['göz'], ['lük'], [
      KelimeKaydi('göz', 'göz', []),
      KelimeKaydi('gözlük', 'göz', ['lük']),
    ]);

    expect(KelimeTuru(veri, Random(1)).bulunmamisEkSayilari, [0, 1]);
  });

  test('yeniTur listeyi yeniden hesaplar', () {
    final tur = _gozTuru();
    tur.gonder(['lük']);

    tur.yeniTur();

    expect(tur.bulunmamisEkSayilari, tur.kok == 'göz' ? [1, 2, 3] : [1]);
  });
}
