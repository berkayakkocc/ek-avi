import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('domain yalnızca Dart SDK ve kendi dosyalarını import eder', () {
    _bagimliliklariDenetle('lib/domain', const ['lib/domain']);
  });

  test('application yalnızca Dart SDK, domain ve kendisini import eder', () {
    _bagimliliklariDenetle('lib/application', const [
      'lib/application',
      'lib/domain',
    ]);
  });
}

/// [katman] altındaki her yönerge ya `dart:` (dart:ui hariç) ya da
/// [izinliKlasorler] içine çözülen göreli bir yol olmalıdır.
void _bagimliliklariDenetle(String katman, List<String> izinliKlasorler) {
  final izinliKokler = [
    for (final klasor in izinliKlasorler)
      Directory(klasor).absolute.uri.toString(),
  ];
  final dosyalar = Directory(katman)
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
          final cozulen = dosyaUri.resolve(hedef).toString();
          expect(
            izinliKokler.any(cozulen.startsWith),
            isTrue,
            reason: '${dosya.path}: $hedef izinli katmanların dışına çıkıyor',
          );
        }
      }
    }
  }
}
