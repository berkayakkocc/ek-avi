import 'dart:convert';

import 'package:ek_avi/application/ports/i_kelime_akis_saglayici.dart';
import 'package:ek_avi/application/ports/i_kelime_verisi_saglayici.dart';
import 'package:ek_avi/domain/models/kelime_verisi_hatasi.dart';
import 'package:ek_avi/infrastructure/veri/kelime_verisi_saglayici.dart';
import 'package:flutter_test/flutter_test.dart';

final class _SahteAkisSaglayici implements IKelimeAkisSaglayici {
  _SahteAkisSaglayici(this._ac);

  final Stream<List<int>> Function() _ac;

  @override
  Future<Stream<List<int>>> akisAc() async => _ac();
}

KelimeVerisiSaglayici _saglayici(Stream<List<int>> Function() ac) =>
    KelimeVerisiSaglayici(_SahteAkisSaglayici(ac));

void main() {
  test('akışı açıp kelime verisini çözer', () async {
    final IKelimeVerisiSaglayici saglayici = _saglayici(
      () => Stream.value(
        utf8.encode(
          '{"roots":["a"],"cards":["b"],'
          '"words":[{"word":"ab","root":"a","affixes":["b"]}]}',
        ),
      ),
    );

    final veri = await saglayici.yukle();

    expect(veri.words.single.word, 'ab');
  });

  test('bozuk veri KelimeVerisiHatasi olur', () async {
    final saglayici = _saglayici(() => Stream.value(utf8.encode('{')));

    await expectLater(saglayici.yukle(), throwsA(isA<KelimeVerisiHatasi>()));
  });

  test('akış açma hatası çağırana ulaşır', () async {
    final hata = Exception('açılamadı');
    final saglayici = _saglayici(() => throw hata);

    await expectLater(saglayici.yukle(), throwsA(same(hata)));
  });
}
