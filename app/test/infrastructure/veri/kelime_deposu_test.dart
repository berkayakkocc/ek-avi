import 'dart:convert';
import 'dart:io';

import 'package:ek_avi/domain/models/kelime_verisi.dart';
import 'package:ek_avi/domain/models/kelime_verisi_hatasi.dart';
import 'package:ek_avi/infrastructure/veri/kelime_deposu.dart';
import 'package:flutter_test/flutter_test.dart';

Stream<List<int>> _akis(String json) => Stream.value(utf8.encode(json));

/// Geçerli bir dosya; [degisen] alanları üzerine yazılır.
String _dosya([Map<String, Object?> degisen = const {}]) => jsonEncode({
  'roots': ['a'],
  'cards': ['b'],
  'words': [
    {
      'word': 'ab',
      'root': 'a',
      'affixes': ['b'],
    },
  ],
  ...degisen,
});

String _kayitli(Map<String, Object?> degisen) => _dosya({
  'words': [
    {
      'word': 'ab',
      'root': 'a',
      'affixes': ['b'],
      ...degisen,
    },
  ],
});

Future<void> _hataBekle(Stream<List<int>> akis) =>
    expectLater(KelimeDeposu.yukle(akis), throwsA(isA<KelimeVerisiHatasi>()));

void main() {
  // C# KelimeDeposuTests karşılıkları (1 + 1 + 8 vaka).
  test('gerçek dosya: en az 100 kök, 17 kart, 300 kelime', () async {
    final veri = await KelimeDeposu.yukle(
      File('assets/kelimeler.json').openRead(),
    );

    expect(veri.roots.length, greaterThanOrEqualTo(100));
    expect(veri.cards.length, greaterThanOrEqualTo(17));
    expect(veri.words.length, greaterThanOrEqualTo(300));
    expect(
      veri.words.any(
        (k) =>
            k.word == 'gözlükçü' &&
            k.root == 'göz' &&
            k.affixes.join('|') == 'lük|çü',
      ),
      isTrue,
    );
  });

  // C# ArgumentNullException karşılığı: null güvenliği derleme zamanında
  // engeller; dinamik çağrıda TypeError verir.
  test('null akış reddedilir', () {
    expect(
      () => Function.apply(KelimeDeposu.yukle, [null]),
      throwsA(isA<TypeError>()),
    );
  });

  for (final json in [
    '',
    '{ bozuk json',
    'null',
    '[]',
    '{"roots":["a"],"cards":["b"]}',
    '{"roots":[],"cards":["b"],"words":[]}',
    '{"roots":["a"],"cards":["b"],"words":[{"word":"ab","root":"a"}]}',
    '{"roots":["a"],"cards":["b"],"words":[{"word":"","root":"a","affixes":["b"]}]}',
  ]) {
    test('bozuk veya eksik JSON KelimeVerisiHatasi verir: $json', () async {
      await _hataBekle(_akis(json));
    });
  }

  // Dart'a özgü ek durumlar.
  final yanlisTipler = <String, String>{
    'kök nesne yerine sayı': '5',
    'roots dize': _dosya({'roots': 'a'}),
    'roots öğesi sayı': _dosya({
      'roots': [1],
    }),
    'roots öğesi null': _dosya({
      'roots': [null],
    }),
    'roots öğesi boşluk': _dosya({
      'roots': ['  '],
    }),
    'cards nesne': _dosya({'cards': <String, Object>{}}),
    'cards boş': _dosya({'cards': <String>[]}),
    'words dize': _dosya({'words': 'ab'}),
    'words boş': _dosya({'words': <Object>[]}),
    'words öğesi sayı': _dosya({
      'words': [1],
    }),
    'words öğesi null': _dosya({
      'words': [null],
    }),
    'word sayı': _kayitli({'word': 1}),
    'root boşluk': _kayitli({'root': ' '}),
    'root liste': _kayitli({
      'root': ['a'],
    }),
    'affixes dize': _kayitli({'affixes': 'b'}),
    'affixes boş': _kayitli({'affixes': <String>[]}),
    'affixes öğesi sayı': _kayitli({
      'affixes': [1],
    }),
    'affixes öğesi boş': _kayitli({
      'affixes': [''],
    }),
  };
  for (final MapEntry(key: ad, value: json) in yanlisTipler.entries) {
    test('geçersiz içerik TypeError sızdırmaz: $ad', () async {
      await _hataBekle(_akis(json));
    });
  }

  test('geçersiz UTF-8 KelimeVerisiHatasi olur', () async {
    await _hataBekle(Stream.value([0xFF, 0xFE, 0x00]));
  });

  test('JSON hatasında asıl hata saklanır', () async {
    await expectLater(
      KelimeDeposu.yukle(_akis('{')),
      throwsA(
        isA<KelimeVerisiHatasi>().having(
          (h) => h.icHata,
          'icHata',
          isA<FormatException>(),
        ),
      ),
    );
  });

  test('akış okuma hatası sarmalanmadan iletilir', () async {
    const hata = FileSystemException('okunamadı');

    await expectLater(
      KelimeDeposu.yukle(Stream.error(hata)),
      throwsA(same(hata)),
    );
  });

  test('anahtarlar büyük/küçük harfe duyarsız okunur', () async {
    final veri = await KelimeDeposu.yukle(
      _akis(
        '{"ROOTS":["a"],"Cards":["b"],'
        '"Words":[{"Word":"ab","ROOT":"a","AFFIXES":["b"]}]}',
      ),
    );

    expect(veri.roots, ['a']);
    expect(veri.cards, ['b']);
    expect(veri.words.single.word, 'ab');
    expect(veri.words.single.root, 'a');
    expect(veri.words.single.affixes, ['b']);
  });

  test('harf farkıyla yinelenen anahtarda sonuncusu geçerlidir', () async {
    final veri = await KelimeDeposu.yukle(
      _akis(_dosya().replaceFirst('{', '{"ROOTS":["eski"],')),
    );

    expect(veri.roots, ['a']);
  });

  test('parçalı akış, BOM ve fazladan alanlar kabul edilir', () async {
    final baytlar = [
      0xEF,
      0xBB,
      0xBF,
      ...utf8.encode(
        _dosya({
          'surum': 2,
          'roots': ['göz'],
        }),
      ),
    ];

    // Her bayt ayrı parça: çok baytlı harfler bölünür.
    final veri = await KelimeDeposu.yukle(
      Stream.fromIterable([
        for (final bayt in baytlar) [bayt],
      ]),
    );

    expect(veri.roots, ['göz']);
  });

  test('tüm listeler değiştirilemez', () async {
    final KelimeVerisi veri = await KelimeDeposu.yukle(_akis(_dosya()));

    expect(() => veri.roots.add('x'), throwsUnsupportedError);
    expect(() => veri.cards.add('x'), throwsUnsupportedError);
    expect(() => veri.words.clear(), throwsUnsupportedError);
    expect(() => veri.words.single.affixes.add('x'), throwsUnsupportedError);
  });
}
