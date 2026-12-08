import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('domain yalnızca Dart SDK ve kendi dosyalarını import eder', () {
    final kok = Directory('lib/domain').absolute.uri;
    final dosyalar = Directory('lib/domain')
        .listSync(recursive: true)
        .whereType<File>()
        .where((d) => d.path.endsWith('.dart'))
        .toList();
    // Direktifin tamamı alınır; koşullu import'taki ikinci hedef de denetlenir.
    final yonerge = RegExp(
      r'''^\s*(?:import|export|part(?:\s+of)?)\s+['"][^;]*;''',
      multiLine: true,
    );
    final tirnakli = RegExp(r'''['"]([^'"]+)['"]''');

    expect(dosyalar, isNotEmpty);
    for (final dosya in dosyalar) {
      final dosyaUri = dosya.absolute.uri;
      for (final direktif in yonerge.allMatches(dosya.readAsStringSync())) {
        for (final eslesme in tirnakli.allMatches(direktif.group(0)!)) {
          final hedef = eslesme.group(1)!;
          expect(
            hedef.startsWith('dart:') || !hedef.contains(':'),
            isTrue,
            reason: '${dosya.path}: $hedef',
          );
          expect(hedef, isNot('dart:ui'), reason: dosya.path);
          if (!hedef.startsWith('dart:')) {
            // Dosya yolu değil URI çözülür; Windows'taki "\" ayrımı karışmaz.
            expect(
              dosyaUri.resolve(hedef).toString(),
              startsWith(kok.toString()),
              reason: '${dosya.path}: $hedef lib/domain dışına çıkıyor',
            );
          }
        }
      }
    }
  });
}
