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

  test(
    'shared_preferences ve rootBundle yalnızca infrastructure içindedir',
    () {
      final yasak = RegExp(r'package:shared_preferences|\brootBundle\b');
      final dosyalar = _dartDosyalari('lib');

      expect(dosyalar, isNotEmpty);
      for (final dosya in dosyalar) {
        if (!dosya.uri.path.startsWith('lib/infrastructure/')) {
          expect(
            yasak.hasMatch(dosya.readAsStringSync()),
            isFalse,
            reason: dosya.path,
          );
        }
      }
    },
  );

  test('infrastructure katmanını yalnızca main.dart görür', () {
    final yonerge = RegExp(r'''(import|export)\s+['"][^;]*infrastructure/''');
    final dosyalar = [
      for (final dosya in _dartDosyalari('lib'))
        if (!dosya.uri.path.startsWith('lib/infrastructure/') &&
            dosya.uri.path != 'lib/main.dart')
          dosya,
    ];

    expect(
      dosyalar.map((d) => d.uri.path),
      contains('lib/presentation/view_models/oyun_view_model.dart'),
    );
    for (final dosya in dosyalar) {
      expect(
        yonerge.hasMatch(dosya.readAsStringSync()),
        isFalse,
        reason: dosya.path,
      );
    }
  });

  test('infrastructure presentation katmanına bağlanmaz', () {
    final dosyalar = _dartDosyalari('lib/infrastructure');

    expect(dosyalar, isNotEmpty);
    for (final dosya in dosyalar) {
      expect(
        dosya.readAsStringSync(),
        isNot(
          matches(RegExp(r'''(import|export)\s+['"][^'"]*presentation/''')),
        ),
        reason: dosya.path,
      );
    }
  });
}

List<File> _dartDosyalari(String klasor) =>
    Directory(klasor)
        .listSync(recursive: true)
        .whereType<File>()
        .where((d) => d.path.endsWith('.dart'))
        .toList();

/// [katman] altındaki her yönerge ya `dart:` (dart:ui hariç) ya da
/// [izinliKlasorler] içine çözülen göreli bir yol olmalıdır.
void _bagimliliklariDenetle(String katman, List<String> izinliKlasorler) {
  final izinliKokler = [
    for (final klasor in izinliKlasorler)
      Directory(klasor).absolute.uri.toString(),
  ];
  final dosyalar = _dartDosyalari(katman);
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
