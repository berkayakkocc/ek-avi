import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('domain yalnızca Dart SDK ve kendi dosyalarını import eder', () {
    final dosyalar = Directory('lib/domain')
        .listSync(recursive: true)
        .whereType<File>()
        .where((d) => d.path.endsWith('.dart'))
        .toList();
    final yonerge = RegExp(
      r'''^\s*(?:import|export)\s+['"]([^'"]+)['"]''',
      multiLine: true,
    );

    expect(dosyalar, isNotEmpty);
    for (final dosya in dosyalar) {
      for (final eslesme in yonerge.allMatches(dosya.readAsStringSync())) {
        final hedef = eslesme.group(1)!;
        expect(
          hedef.startsWith('dart:') || !hedef.contains(':'),
          isTrue,
          reason: '${dosya.path}: $hedef',
        );
        expect(hedef, isNot('dart:ui'), reason: dosya.path);
      }
    }
  });
}
