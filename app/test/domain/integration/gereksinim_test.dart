import 'dart:math';

import 'package:ek_avi/domain/rules/oyun_kurallari.dart';
import 'package:ek_avi/domain/services/kelime_anahtari.dart';
import 'package:ek_avi/domain/services/kelime_denetleyici.dart';
import 'package:ek_avi/domain/services/kelime_turu.dart';
import 'package:ek_avi/domain/services/turkce_metin.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../test_helpers/veri_okuyucu.dart';

/// [kartlar] ile [uzunluk] uzunluğundaki tüm sıralı (tekrarlı) diziler.
Iterable<List<String>> _diziler(List<String> kartlar, int uzunluk) sync* {
  if (uzunluk == 0) {
    yield const [];
    return;
  }
  for (final onceki in _diziler(kartlar, uzunluk - 1)) {
    for (final kart in kartlar) {
      yield [...onceki, kart];
    }
  }
}

void main() {
  final veri = gercekVeri();
  final denetleyici = KelimeDenetleyici(veri);

  bool ayniKok(String a, String b) =>
      TurkceMetin.normalize(a) == TurkceMetin.normalize(b);

  test('verideki her kökün her kelimesi kabul edilir', () {
    final hatalar = [
      for (final kok in veri.roots)
        for (final kayit in veri.words)
          if (ayniKok(kayit.root, kok) &&
              !denetleyici.gecerliMi(kok, kayit.affixes))
            kayit.word,
    ];

    expect(hatalar, isEmpty);
  });

  test('1-3 kartlık birleşimlerden yalnızca listedekiler kabul edilir', () {
    final listedekiler = {
      for (final k in veri.words)
        KelimeAnahtari.olustur([k.root, ...k.affixes]),
    };
    final hatalar = <String>[];
    var sayac = 0;

    for (var uzunluk = 1; uzunluk <= OyunKurallari.enFazlaEkSayisi; uzunluk++) {
      for (final dizi in _diziler(veri.cards, uzunluk)) {
        for (final kok in veri.roots) {
          sayac++;
          final beklenen = listedekiler.contains(
            KelimeAnahtari.olustur([kok, ...dizi]),
          );
          if (denetleyici.gecerliMi(kok, dizi) != beklenen &&
              hatalar.length < 50) {
            hatalar.add('$kok + $dizi beklenen=$beklenen');
          }
        }
      }
    }

    final n = veri.cards.length;
    expect(sayac, veri.roots.length * (n + n * n + n * n * n));
    expect(hatalar, isEmpty);
  });

  test('4 kartlık her dizi reddedilir', () {
    final hatalar = [
      for (final kayit in veri.words)
        for (final kart in veri.cards)
          if (denetleyici.gecerliMi(kayit.root, [
            ...kayit.affixes,
            ...List.filled(4 - kayit.affixes.length, kart),
          ]))
            '${kayit.word} + $kart',
    ];

    expect(hatalar, isEmpty);
  });

  test('yeniTur hamle ve skoru sıfırlar, türetmesi olan kök seçer', () {
    final tur = KelimeTuru(veri, Random(3));

    for (var i = 0; i < 25; i++) {
      expect(veri.words.any((w) => ayniKok(w.root, tur.kok)), isTrue);
      expect(tur.kartlar, isNotEmpty);

      tur.gonder(['zzz']);
      tur.yeniTur();

      expect(tur.kalanHamle, OyunKurallari.hamleSiniri);
      expect(tur.toplamSkor, 0);
      expect(tur.turBittiMi, isFalse);
    }
  });
}
