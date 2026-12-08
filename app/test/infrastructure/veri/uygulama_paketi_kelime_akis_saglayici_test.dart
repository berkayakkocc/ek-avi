import 'dart:io';

import 'package:ek_avi/application/ports/i_kelime_akis_saglayici.dart';
import 'package:ek_avi/infrastructure/veri/uygulama_paketi_kelime_akis_saglayici.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// İstenen anahtarı kaydeder; verilen baytların ortasından bir görünüm döner.
final class _SahtePaket extends CachingAssetBundle {
  String? istenen;

  @override
  Future<ByteData> load(String key) async {
    istenen = key;
    final tampon = Uint8List.fromList([9, 9, 1, 2, 3, 9]);
    return ByteData.sublistView(tampon, 2, 5);
  }
}

Future<List<int>> _oku(IKelimeAkisSaglayici saglayici) async {
  final akis = await saglayici.akisAc();
  return [await for (final parca in akis) ...parca];
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('kayıtlı asset, dosyayla byte-byte aynı okunur', () async {
    final baytlar = await _oku(UygulamaPaketiKelimeAkisSaglayici());

    expect(baytlar, File('assets/kelimeler.json').readAsBytesSync());
  });

  test('yalnızca asset görünümünün baytlarını verir', () async {
    final paket = _SahtePaket();

    final baytlar = await _oku(UygulamaPaketiKelimeAkisSaglayici(paket));

    expect(baytlar, [1, 2, 3]);
    expect(paket.istenen, 'assets/kelimeler.json');
  });
}
