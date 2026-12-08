import 'package:flutter/services.dart';

import '../../application/ports/i_kelime_akis_saglayici.dart';

/// Kelime dosyasını uygulama paketindeki asset'ten okur.
final class UygulamaPaketiKelimeAkisSaglayici implements IKelimeAkisSaglayici {
  /// [paket] verilmezse [rootBundle] kullanılır.
  UygulamaPaketiKelimeAkisSaglayici([AssetBundle? paket])
    : _paket = paket ?? rootBundle;

  static const String _dosyaYolu = 'assets/kelimeler.json';

  final AssetBundle _paket;

  @override
  Future<Stream<List<int>>> akisAc() async {
    final veri = await _paket.load(_dosyaYolu);
    return Stream.value(
      veri.buffer.asUint8List(veri.offsetInBytes, veri.lengthInBytes),
    );
  }
}
