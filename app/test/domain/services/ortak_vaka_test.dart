// shared/test-vakalari.json vakalarını Dart Domain'e karşı çalıştırır.
import 'dart:math';

import 'package:ek_avi/domain/models/gonderim_durumu.dart';
import 'package:ek_avi/domain/models/kelime_verisi.dart';
import 'package:ek_avi/domain/rules/oyun_kurallari.dart';
import 'package:ek_avi/domain/services/kelime_denetleyici.dart';
import 'package:ek_avi/domain/services/kelime_turu.dart';
import 'package:ek_avi/domain/services/turkce_metin.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../test_helpers/veri_okuyucu.dart';

const _durumlar = {
  'Gecerli': GonderimDurumu.gecerli,
  'Gecersiz': GonderimDurumu.gecersiz,
  'ZatenBulundu': GonderimDurumu.zatenBulundu,
};

List<String> _metinler(Object? liste) => List<String>.from(liste! as List);

void _denetlemeVakasiniCalistir(Map<String, dynamic> vaka, KelimeVerisi veri) {
  final kokGirdisi = vaka['kok'] as String;
  final ekler = _metinler(vaka['ekler']);
  final oncekiler = (vaka['oncekiGonderimler'] as List).map(_metinler).toList();
  final beklenenDurum = _durumlar[vaka['beklenenDurum']]!;
  final beklenenPuan = vaka['beklenenPuan'] as int;
  final normKok = TurkceMetin.normalize(kokGirdisi);
  final eslesenler = veri.roots.where(
    (r) => TurkceMetin.normalize(r) == normKok,
  );

  if (oncekiler.isEmpty) {
    expect(
      KelimeDenetleyici(veri).gecerliMi(kokGirdisi, ekler),
      beklenenDurum == GonderimDurumu.gecerli,
      reason: 'denetleyici',
    );
  }

  if (eslesenler.isEmpty) {
    expect(beklenenDurum, GonderimDurumu.gecersiz);
    expect(beklenenPuan, 0);
    return;
  }

  final turVerisi = KelimeVerisi(
    [eslesenler.first],
    veri.cards,
    veri.words.where((w) => TurkceMetin.normalize(w.root) == normKok).toList(),
  );
  final tur = KelimeTuru(turVerisi, Random(7));
  for (final onceki in oncekiler) {
    tur.gonder(onceki);
  }

  final sonuc = tur.gonder(ekler);

  expect(sonuc.durum, beklenenDurum, reason: 'durum');
  expect(sonuc.puan, beklenenPuan, reason: 'puan');
  expect(
    tur.kalanHamle,
    OyunKurallari.hamleSiniri - oncekiler.length - 1,
    reason: 'hamle',
  );
  final toplam = vaka['beklenenToplamSkor'] as int?;
  if (toplam != null) {
    expect(tur.toplamSkor, toplam, reason: 'toplam skor');
  }
}

void main() {
  final normalizasyon = vakaListesi('normalizasyon');
  final denetleme = vakaListesi('denetleme');
  final puan = vakaListesi('puan');

  test('vaka sayıları: 11 + 17 + 4 = 32', () {
    expect(normalizasyon, hasLength(11));
    expect(denetleme, hasLength(17));
    expect(puan, hasLength(4));
  });

  group('normalizasyon', () {
    for (final (i, vaka) in normalizasyon.indexed) {
      test('#$i ${vaka['aciklama']}', () {
        expect(
          TurkceMetin.normalize(vaka['girdi'] as String?),
          vaka['beklenen'],
        );
      });
    }
  });

  group('denetleme', () {
    final veri = kelimeVerisiCoz(
      ortakVakalar()['denetlemeVeri'] as Map<String, dynamic>,
    );
    for (final (i, vaka) in denetleme.indexed) {
      test('#$i ${vaka['aciklama']}', () {
        _denetlemeVakasiniCalistir(vaka, veri);
      });
    }
  });

  group('puan', () {
    for (final (i, vaka) in puan.indexed) {
      test('#$i ${vaka['aciklama']}', () {
        expect(
          OyunKurallari.puanHesapla(vaka['ekSayisi'] as int),
          vaka['beklenenPuan'],
        );
      });
    }
  });
}
