import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test(
    'assets/kelimeler.json, shared/kelimeler.json ile byte-byte aynı',
    () async {
      final kaynak = File('../shared/kelimeler.json');
      final kopya = File('assets/kelimeler.json');

      if (!await kaynak.exists()) {
        fail('Kaynak dosya yok: ${kaynak.absolute.path}');
      }
      if (!await kopya.exists()) {
        fail('Kopya dosya yok: ${kopya.absolute.path}');
      }

      expect(
        await kopya.readAsBytes(),
        orderedEquals(await kaynak.readAsBytes()),
      );
    },
  );
}
