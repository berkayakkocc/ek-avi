import 'package:ek_avi/presentation/metinler/ui_metinleri.dart';
import 'package:ek_avi/presentation/models/bulunan_kelime_kaydi.dart';
import 'package:ek_avi/presentation/models/ek_kutusu.dart';
import 'package:ek_avi/presentation/models/kart_ogesi.dart';
import 'package:ek_avi/presentation/models/kelime_satiri.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('bulunan kayıt kelimeyi kök ve eklerden kurar', () {
    const kayit = BulunanKelimeKaydi('göz', ['lük', 'cü']);

    expect(kayit.kelime, 'gözlükcü');
  });

  test('bulunmuş satır dolu kutular ve işaretli metin verir', () {
    final satir = KelimeSatiri.bulunmus(
      const BulunanKelimeKaydi('göz', ['lük']),
      yeniBulundu: true,
    );

    expect(satir.bulundu, isTrue);
    expect(satir.bulunmadi, isFalse);
    expect(satir.yeniBulundu, isTrue);
    expect(satir.ekKutulari, const [EkKutusu('lük', true)]);
    expect(satir.bulunduMetni, UiMetinleri.bulunduSatiri('gözlük'));
  });

  test('bulunmamış satır ek sayısını açıklar; negatif sayı boş kalır', () {
    expect(
      KelimeSatiri.bulunmamis('göz', 2).ekSayisiMetni,
      UiMetinleri.ekSayisi(2),
    );
    expect(KelimeSatiri.bulunmamis('göz', -1).ekKutulari, isEmpty);
  });

  test('kutu ve kart değer olarak eşittir', () {
    // const olmayan örnekler: kimlik değil değer eşitliği sınanır.
    final ek = ['lük'].first;

    expect(EkKutusu(ek, true), EkKutusu(ek, true));
    expect(EkKutusu(ek, true).hashCode, EkKutusu(ek, true).hashCode);
    expect(EkKutusu(ek, true).bos, isFalse);
    expect(KartOgesi(ek, 0, 1), KartOgesi(ek, 0, 1));
    expect(KartOgesi(ek, 0, 1).hashCode, KartOgesi(ek, 0, 1).hashCode);
    expect(KartOgesi(ek, 0, 1), isNot(KartOgesi(ek, 1, 1)));
  });
}
