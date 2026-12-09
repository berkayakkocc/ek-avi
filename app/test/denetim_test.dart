import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Color(0x yalnızca tema/renkler.dart içinde geçer', () {
    final dosyalar = _dartDosyalari('lib');
    final ihlaller = [
      for (final dosya in dosyalar)
        if (dosya.uri.path != 'lib/presentation/tema/renkler.dart' &&
            RegExp(r'Color\(\s*0x').hasMatch(dosya.readAsStringSync()))
          dosya.path,
    ];

    expect(dosyalar.map((d) => d.uri.path), contains('lib/main.dart'));
    expect(ihlaller, isEmpty);
  });

  test(
    'toLowerCase/toUpperCase yalnızca turkce_metin ve kelime_deposu içinde',
    () {
      const izinli = {
        'lib/domain/services/turkce_metin.dart',
        'lib/infrastructure/veri/kelime_deposu.dart',
      };
      final dosyalar = _dartDosyalari('lib');
      final ihlaller = [
        for (final dosya in dosyalar)
          if (!izinli.contains(dosya.uri.path) &&
              RegExp(r'\.(toLowerCase|toUpperCase)\s*\(')
                  .hasMatch(dosya.readAsStringSync()))
            dosya.path,
      ];

      expect(dosyalar.map((d) => d.uri.path), containsAll(izinli));
      expect(ihlaller, isEmpty);
    },
  );
}

List<File> _dartDosyalari(String klasor) =>
    Directory(klasor)
        .listSync(recursive: true)
        .whereType<File>()
        .where((d) => d.path.endsWith('.dart'))
        .toList();
