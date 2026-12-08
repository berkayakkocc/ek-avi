import 'dart:math';

import 'package:ek_avi/domain/models/gonderim_durumu.dart';
import 'package:ek_avi/domain/models/gonderim_sonucu.dart';
import 'package:ek_avi/domain/models/kelime_kaydi.dart';
import 'package:ek_avi/domain/models/kelime_verisi.dart';
import 'package:ek_avi/domain/rules/oyun_kurallari.dart';
import 'package:ek_avi/domain/services/kelime_turu.dart';
import 'package:ek_avi/domain/services/turkce_metin.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../test_helpers/ornek_veri.dart';
import '../../test_helpers/veri_okuyucu.dart';

KelimeTuru _turOlustur([int tohum = 11]) =>
    KelimeTuru(OrnekVeri.dortKok(), Random(tohum));

KelimeTuru _gozIleBaslayanTur() {
  for (var tohum = 0; tohum < 100; tohum++) {
    final tur = _turOlustur(tohum);
    if (tur.kok == 'göz') {
      return tur;
    }
  }
  throw StateError('göz ile başlayan tohum bulunamadı.');
}

List<KelimeKaydi> _kokKayitlari(String kok) =>
    OrnekVeri.dortKok().words.where((k) => k.root == kok).toList();

GonderimSonucu _kokuTamamla(KelimeTuru tur) {
  late GonderimSonucu son;
  for (final kayit in _kokKayitlari(tur.kok)) {
    son = tur.gonder(kayit.affixes);
  }
  return son;
}

void main() {
  test('kök tamamlanınca yeni kök seçilir ve kokDegisti döner', () {
    final tur = _turOlustur();
    final ilkKok = tur.kok;

    final son = _kokuTamamla(tur);

    expect(tur.kok, isNot(ilkKok));
    expect(son.kokDegisti, isTrue);
    expect(son.durum, GonderimDurumu.gecerli);
    expect(tur.kartlar, isNotEmpty);
    expect(tur.kokToplamSayisi, _kokKayitlari(tur.kok).length);
  });

  test('kök değişince hamle sayacı sıfırlanmaz, skor korunur', () {
    final tur = _turOlustur();
    final kayitlar = _kokKayitlari(tur.kok);

    _kokuTamamla(tur);

    expect(tur.kalanHamle, OyunKurallari.hamleSiniri - kayitlar.length);
    expect(
      tur.toplamSkor,
      kayitlar.fold<int>(
        0,
        (t, k) => t + OyunKurallari.puanHesapla(k.affixes.length),
      ),
    );
    expect(tur.turBittiMi, isFalse);
  });

  test('yeni kök turda daha önce çıkmamış köklerden seçilir', () {
    final tur = _turOlustur(5);
    final kullanilanlar = [tur.kok];

    for (var gecis = 0; gecis < 3; gecis++) {
      _kokuTamamla(tur);
      if (tur.tumKoklerTamamlandi) {
        break;
      }
      expect(kullanilanlar, isNot(contains(tur.kok)));
      kullanilanlar.add(tur.kok);
    }

    expect(kullanilanlar.toSet(), hasLength(4));
  });

  test('bulunan kelimeler sırayla tutulur, ilerleme yeni kökte sıfırlanır', () {
    final tur = _gozIleBaslayanTur();
    final kayitlar = _kokKayitlari(tur.kok);
    expect(tur.bulunanKelimeler, isEmpty);
    expect(tur.kokBulunanSayisi, 0);

    tur.gonder(kayitlar.first.affixes);

    expect(tur.bulunanKelimeler, [kayitlar.first.word]);
    expect(tur.kokBulunanSayisi, 1);
    expect(tur.kokToplamSayisi, kayitlar.length);

    for (final kayit in kayitlar.skip(1)) {
      tur.gonder(kayit.affixes);
    }

    expect(tur.bulunanKelimeler, kayitlar.map((k) => k.word).toList());
    expect(tur.kokBulunanSayisi, 0);
  });

  test('kök yarım kalırsa değişmez', () {
    final tur = KelimeTuru(OrnekVeri.goz(), Random(1));

    tur.gonder(['lük']);
    final sonuc = tur.gonder(['lük', 'cü']);

    expect(tur.kokBulunanSayisi, 2);
    expect(tur.kokToplamSayisi, 3);
    expect(sonuc.kokDegisti, isFalse);
    expect(tur.tumKoklerTamamlandi, isFalse);
  });

  test('kök değiştirmeyen gönderimlerde bayrak false', () {
    final tur = _gozIleBaslayanTur();

    expect(tur.gonder(['x']).kokDegisti, isFalse);
    final gecerli = tur.gonder(_kokKayitlari(tur.kok).first.affixes);
    expect(gecerli.durum, GonderimDurumu.gecerli);
    expect(gecerli.kokDegisti, isFalse);
    expect(tur.gonder(['lük', 'cü', 'ler', 'lar']).kokDegisti, isFalse);
  });

  test('kök değişince eski kökün kelimesi geçersiz olur', () {
    final tur = _turOlustur();
    final ilkKayitlar = _kokKayitlari(tur.kok);
    _kokuTamamla(tur);

    final sonuc = tur.gonder(ilkKayitlar.first.affixes);

    expect(sonuc.kokDegisti, isFalse);
    expect(sonuc.durum, GonderimDurumu.gecersiz);
  });

  test('yeni kök yoksa son kök tamamlanmış kalır ve tur sürer', () {
    final tur = KelimeTuru(OrnekVeri.tekKelime(), Random(1));

    final sonuc = tur.gonder(['lük']);

    expect(sonuc.kokDegisti, isFalse);
    expect(tur.tumKoklerTamamlandi, isTrue);
    expect(tur.kok, 'göz');
    expect(tur.kokBulunanSayisi, 1);
    expect(tur.kokToplamSayisi, 1);
    expect(tur.turBittiMi, isFalse);
    expect(tur.gonder(['lük']).durum, GonderimDurumu.zatenBulundu);

    tur.yeniTur();
    expect(tur.tumKoklerTamamlandi, isFalse);
  });

  test('yeniTur kök geçiş durumunu sıfırlar', () {
    final tur = _turOlustur();
    _kokuTamamla(tur);

    tur.yeniTur();

    expect(tur.bulunanKelimeler, isEmpty);
    expect(tur.kokBulunanSayisi, 0);
    expect(tur.tumKoklerTamamlandi, isFalse);
    expect(tur.kalanHamle, OyunKurallari.hamleSiniri);
  });

  test('aynı kökün farklı yazımları tek kök sayılır', () {
    const veri = KelimeVerisi(['IŞIK', 'ışık'], ['lı'], [
      KelimeKaydi('ışıklı', 'Işık', ['lı']),
    ]);
    final tur = KelimeTuru(veri, Random(1));

    final sonuc = tur.gonder(['LI']);

    expect(sonuc.durum, GonderimDurumu.gecerli);
    expect(sonuc.kokDegisti, isFalse);
    expect(tur.tumKoklerTamamlandi, isTrue);
    expect(tur.bulunanKelimeler, ['ışıklı']);
  });

  test('gerçek veri: 10 hamlede tüm kökler tamamlanamaz', () {
    final veri = gercekVeri();
    expect(veri.words.length, greaterThan(OyunKurallari.hamleSiniri));
    expect(veri.roots.length, greaterThan(1));

    final tur = KelimeTuru(veri, Random(3));
    final gorulen = {tur.kok};
    while (!tur.turBittiMi) {
      final kayit = veri.words.firstWhere(
        (k) =>
            TurkceMetin.normalize(k.root) == TurkceMetin.normalize(tur.kok) &&
            !tur.bulunanKelimeler.contains(k.word),
      );
      tur.gonder(kayit.affixes);
      gorulen.add(tur.kok);
    }

    expect(tur.tumKoklerTamamlandi, isFalse);
    expect(gorulen.length, lessThan(veri.roots.length));
    expect(tur.bulunanKelimeler, hasLength(OyunKurallari.hamleSiniri));
  });
}
