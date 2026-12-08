import 'package:ek_avi/domain/models/kelime_kaydi.dart';
import 'package:ek_avi/domain/models/kelime_verisi.dart';
import 'package:ek_avi/domain/services/kelime_denetleyici.dart';
import 'package:flutter_test/flutter_test.dart';

const _veri = KelimeVerisi(['göz', 'ışık', 'kitap'], ['lük', 'çü', 'lı'], [
  KelimeKaydi('gözlük', 'göz', ['lük']),
  KelimeKaydi('gözlükçü', 'göz', ['lük', 'çü']),
  KelimeKaydi('ışıklı', 'ışık', ['lı']),
]);

void main() {
  final denetleyici = KelimeDenetleyici(_veri);

  test('boş kök reddedilir', () {
    for (final kok in [null, '', '  ']) {
      expect(denetleyici.gecerliMi(kok, ['lük']), isFalse);
    }
  });

  test('null ve boş ek listesi reddedilir', () {
    expect(denetleyici.gecerliMi('göz', null), isFalse);
    expect(denetleyici.gecerliMi('göz', []), isFalse);
  });

  test('eklerde null veya boş eleman reddedilir', () {
    expect(denetleyici.gecerliMi('göz', [null]), isFalse);
    expect(denetleyici.gecerliMi('göz', ['']), isFalse);
    expect(denetleyici.gecerliMi('göz', ['lük', ' ']), isFalse);
  });

  test('null veri TypeError fırlatır (C#: ArgumentNullException)', () {
    final dynamic yok = null;
    expect(() => KelimeDenetleyici(yok), throwsA(isA<TypeError>()));
  });
}
