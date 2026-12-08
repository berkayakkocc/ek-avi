import 'dart:io';

import 'package:ek_avi/domain/models/kelime_verisi.dart';
import 'package:ek_avi/domain/rules/oyun_kurallari.dart';
import 'package:ek_avi/domain/services/turkce_metin.dart';
import 'package:ek_avi/infrastructure/veri/kelime_deposu.dart';
import 'package:flutter_test/flutter_test.dart';

/// C# VeriTutarliligiTestleri karşılıkları.
Future<KelimeVerisi> _yukle() =>
    KelimeDeposu.yukle(File('assets/kelimeler.json').openRead());

void main() {
  test('her kayıt tutarlıdır', () async {
    final veri = await _yukle();
    final kokler = veri.roots.map(TurkceMetin.normalize).toSet();
    final kartlar = veri.cards.map(TurkceMetin.normalize).toSet();
    final hatalar = <String>[];

    for (final k in veri.words) {
      if (!kokler.contains(TurkceMetin.normalize(k.root))) {
        hatalar.add("${k.word}: kök '${k.root}' roots içinde yok");
      }
      for (final ek in k.affixes) {
        if (!kartlar.contains(TurkceMetin.normalize(ek))) {
          hatalar.add("${k.word}: ek '$ek' cards içinde yok");
        }
      }
      if (k.affixes.isEmpty ||
          k.affixes.length > OyunKurallari.enFazlaEkSayisi) {
        hatalar.add('${k.word}: ek sayısı ${k.affixes.length}');
      }
      final birlesim = k.root + k.affixes.join();
      if (TurkceMetin.normalize(birlesim) != TurkceMetin.normalize(k.word)) {
        hatalar.add("${k.word}: kök+ekler='$birlesim' kelimeye eşit değil");
      }
    }

    expect(hatalar, isEmpty);
  });

  test('kelimeler tekildir', () async {
    final veri = await _yukle();
    final gorulenler = <String>{};
    final tekrarlar = [
      for (final k in veri.words)
        if (!gorulenler.add(TurkceMetin.normalize(k.word))) k.word,
    ];

    expect(tekrarlar, isEmpty);
  });

  test('her kökün en az bir türetmesi vardır', () async {
    final veri = await _yukle();
    final turetilenKokler = {
      for (final k in veri.words) TurkceMetin.normalize(k.root),
    };
    final eksik = [
      for (final kok in veri.roots)
        if (!turetilenKokler.contains(TurkceMetin.normalize(kok))) kok,
    ];

    expect(eksik, isEmpty);
  });
}
