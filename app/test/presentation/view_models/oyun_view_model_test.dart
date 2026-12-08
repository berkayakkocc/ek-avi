import 'dart:async';

import 'package:ek_avi/application/services/oyun_servisi.dart';
import 'package:ek_avi/domain/models/kelime_verisi.dart';
import 'package:ek_avi/domain/rules/oyun_kurallari.dart';
import 'package:ek_avi/presentation/metinler/ui_metinleri.dart';
import 'package:ek_avi/presentation/models/ek_kutusu.dart';
import 'package:ek_avi/presentation/models/kart_ogesi.dart';
import 'package:ek_avi/presentation/models/mesaj_rengi.dart';
import 'package:ek_avi/presentation/view_models/oyun_view_model.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../test_helpers/ornek_veri.dart';
import '../../test_helpers/sahte_skor_deposu.dart';
import '../../test_helpers/sahte_veri_saglayici.dart';
import '../../test_helpers/sifir_rastgele.dart';

typedef _Kurulum = ({
  OyunViewModel vm,
  SahteSkorDeposu depo,
  SahteVeriSaglayici saglayici,
  List<Object> hatalar,
});

_Kurulum _kur({KelimeVerisi? veri, int rekor = 0}) {
  final depo = SahteSkorDeposu(skor: rekor);
  final saglayici = SahteVeriSaglayici(veri ?? OrnekVeri.goz());
  final hatalar = <Object>[];
  final vm = OyunViewModel(
    saglayici,
    OyunServisi(depo),
    rastgele: SifirRastgele(),
    hataGunlugu: (hata, _) => hatalar.add(hata),
  );
  return (vm: vm, depo: depo, saglayici: saglayici, hatalar: hatalar);
}

Future<_Kurulum> _baslatilmis({KelimeVerisi? veri, int rekor = 0}) async {
  final kurulum = _kur(veri: veri, rekor: rekor);
  await kurulum.vm.baslat();
  return kurulum;
}

Future<void> _gonder(OyunViewModel vm, List<String> ekler) {
  ekler.forEach(vm.kartSec);
  return vm.gonder();
}

/// Geçersiz gönderimlerle kalan hamleyi [kalan] değerine indirir.
Future<void> _hamleTuket(OyunViewModel vm, {int kalan = 0}) async {
  while (vm.kalanHamle > kalan) {
    await _gonder(vm, ['cü']);
  }
}

void main() {
  group('başlatma', () {
    test('başlatılmadan önce oyun pasiftir ve eylemler yok sayılır', () async {
      final (:vm, depo: _, saglayici: _, :hatalar) = _kur();

      vm.kartSec('lük');
      vm.temizle();
      await vm.gonder();
      vm.yeniOyun();

      expect(vm.hazir, isFalse);
      expect(vm.oyunAktifMi, isFalse);
      expect(vm.kartEklenebilirMi, isFalse);
      expect(vm.gonderilebilirMi, isFalse);
      expect(vm.temizlenebilirMi, isFalse);
      expect(vm.yeniOyunBaslatilabilirMi, isFalse);
      expect(vm.kalanHamleUyari, isFalse);
      expect(vm.secilenEkler, isEmpty);
      expect(vm.mesaj, isEmpty);
      expect(vm.mesajRengi, MesajRengi.metin);
      expect(hatalar, isEmpty);
    });

    test('veri yüklenince tur durumu dolar', () async {
      final (:vm, depo: _, saglayici: _, hatalar: _) = await _baslatilmis(
        rekor: 8,
      );

      expect(vm.hazir, isTrue);
      expect(vm.oyunAktifMi, isTrue);
      expect(vm.kok, 'göz');
      expect(vm.onizleme, 'göz');
      expect(vm.kartlar, ['lük', 'cü', 'ler']);
      expect(vm.toplamSkor, 0);
      expect(vm.kalanHamle, OyunKurallari.hamleSiniri);
      expect(vm.yuksekSkor, 8);
      expect(vm.turBitti, isFalse);
      expect(vm.puanMetni, UiMetinleri.puan(0));
      expect(vm.kalanMetni, UiMetinleri.kalan(OyunKurallari.hamleSiniri));
      expect(vm.kokIlerlemesi, UiMetinleri.kokIlerlemesi(0, 3));
      expect(vm.mesaj, UiMetinleri.oyunaBasla);
      expect(vm.mesajRengi, MesajRengi.metin);
      expect(vm.yeniOyunBaslatilabilirMi, isTrue);
    });

    test('kartlar dört sütunlu ızgara konumlarıyla verilir', () async {
      final (:vm, depo: _, saglayici: _, hatalar: _) = await _baslatilmis();

      expect(vm.kartOgeleri, const [
        KartOgesi('lük', 0, 0),
        KartOgesi('cü', 0, 1),
        KartOgesi('ler', 0, 2),
      ]);
    });

    test('yükleme sürerken ve bittikten sonra yeniden yüklenmez', () async {
      final (:vm, depo: _, :saglayici, hatalar: _) = _kur();
      saglayici.yuklemeEngeli = Completer<void>();

      final ilk = vm.baslat();
      await vm.baslat();
      saglayici.yuklemeEngeli!.complete();
      await ilk;
      await vm.baslat();

      expect(saglayici.yuklemeSayisi, 1);
    });

    test('yükleme hatası mesaj gösterir ve yeniden denenebilir', () async {
      final (:vm, depo: _, :saglayici, :hatalar) = _kur();
      saglayici.yuklemeHatasi = Exception('okunamadı');

      await vm.baslat();

      expect(vm.hazir, isFalse);
      expect(vm.mesaj, UiMetinleri.veriYuklenemedi);
      expect(vm.mesajRengi, MesajRengi.metin);
      expect(hatalar, [saglayici.yuklemeHatasi]);

      saglayici.yuklemeHatasi = null;
      await vm.baslat();
      expect(vm.hazir, isTrue);
    });

    test('yükleme bitmeden atılan ViewModel hata vermez', () async {
      final (:vm, depo: _, :saglayici, :hatalar) = _kur();
      saglayici.yuklemeEngeli = Completer<void>();
      final yukleme = vm.baslat();

      vm.dispose();
      saglayici.yuklemeEngeli!.complete();

      await expectLater(yukleme, completes);
      expect(hatalar, isEmpty);
    });
  });

  group('kart seçme ve temizleme', () {
    test('seçim önizlemeyi, yuvaları ve sayacı günceller', () async {
      final (:vm, depo: _, saglayici: _, hatalar: _) = await _baslatilmis();
      var bildirim = 0;
      vm.addListener(() => bildirim++);

      vm.kartSec('lük');

      expect(bildirim, 1);
      expect(vm.secilenEkler, ['lük']);
      expect(vm.onizleme, 'gözlük');
      expect(vm.secimSayaci, UiMetinleri.secimSayaci(1, 3));
      expect(vm.yuvalar, const [
        EkKutusu('lük', true),
        EkKutusu('', false),
        EkKutusu('', false),
      ]);
      expect(vm.gonderilebilirMi, isTrue);
      expect(vm.temizlenebilirMi, isTrue);
    });

    test('boş kart yok sayılır', () async {
      final (:vm, depo: _, saglayici: _, hatalar: _) = await _baslatilmis();

      vm.kartSec('');

      expect(vm.secilenEkler, isEmpty);
    });

    test('4. kart eklenmez, uyarı verir ve hamle düşmez', () async {
      final (:vm, depo: _, saglayici: _, hatalar: _) = await _baslatilmis();
      ['lük', 'cü', 'ler'].forEach(vm.kartSec);
      expect(vm.kartEklenebilirMi, isFalse);

      vm.kartSec('lük');

      expect(vm.secilenEkler, ['lük', 'cü', 'ler']);
      expect(vm.secilenEkler.length, OyunKurallari.enFazlaEkSayisi);
      expect(vm.mesaj, UiMetinleri.enFazlaEk(OyunKurallari.enFazlaEkSayisi));
      expect(vm.mesajRengi, MesajRengi.metin);
      expect(vm.kalanHamle, OyunKurallari.hamleSiniri);
    });

    test('temizle seçimi boşaltır, hamle düşürmez', () async {
      final (:vm, depo: _, saglayici: _, hatalar: _) = await _baslatilmis();
      vm.kartSec('lük');

      vm.temizle();

      expect(vm.secilenEkler, isEmpty);
      expect(vm.onizleme, 'göz');
      expect(vm.kalanHamle, OyunKurallari.hamleSiniri);
      expect(vm.gonderilebilirMi, isFalse);
      expect(vm.temizlenebilirMi, isFalse);
    });

    test('seçilen ekler dışarıdan değiştirilemez', () async {
      final (:vm, depo: _, saglayici: _, hatalar: _) = await _baslatilmis();

      expect(() => vm.secilenEkler.add('lük'), throwsUnsupportedError);
    });
  });

  group('gönderim ve mesaj rengi', () {
    test('geçerli kelime puan verir ve bulundu rengindedir', () async {
      final (:vm, depo: _, saglayici: _, hatalar: _) = await _baslatilmis();

      await _gonder(vm, ['lük']);

      expect(vm.mesaj, UiMetinleri.gecerliKelime(2));
      expect(vm.mesajRengi, MesajRengi.bulundu);
      expect(vm.toplamSkor, 2);
      expect(vm.kalanHamle, OyunKurallari.hamleSiniri - 1);
      expect(vm.secilenEkler, isEmpty);
      expect(vm.bulunanKelimeler.single.kelime, 'gözlük');
      expect(vm.bulunanKelimeler.single.yeniBulundu, isTrue);
      expect(vm.kokIlerlemesi, UiMetinleri.kokIlerlemesi(1, 3));
    });

    test('geçersiz kelime uyarı rengindedir', () async {
      final (:vm, depo: _, saglayici: _, hatalar: _) = await _baslatilmis();

      await _gonder(vm, ['cü']);

      expect(vm.mesaj, UiMetinleri.gecersizKelime);
      expect(vm.mesajRengi, MesajRengi.warn);
      expect(vm.bulunanKelimeler, isEmpty);
      expect(vm.kalanHamle, OyunKurallari.hamleSiniri - 1);
    });

    test('zaten bulundu 0 puan verir ve satırı yinelemez', () async {
      final (:vm, depo: _, saglayici: _, hatalar: _) = await _baslatilmis();
      await _gonder(vm, ['lük']);

      await _gonder(vm, ['lük']);

      expect(vm.mesaj, UiMetinleri.zatenBulundu);
      expect(vm.mesajRengi, MesajRengi.warn);
      expect(vm.toplamSkor, 2);
      expect(vm.bulunanKelimeler.single.yeniBulundu, isFalse);
      expect(vm.kalanHamle, OyunKurallari.hamleSiniri - 2);
    });

    test('sonraki mesaj ataması rengi varsayılana döndürür', () async {
      final (:vm, depo: _, saglayici: _, hatalar: _) = await _baslatilmis();
      await _gonder(vm, ['lük']);

      vm.yeniOyun();

      expect(vm.mesajRengi, MesajRengi.metin);
    });

    test('seçim yokken gönderim hamle düşürmez', () async {
      final (:vm, depo: _, saglayici: _, hatalar: _) = await _baslatilmis();

      await vm.gonder();

      expect(vm.kalanHamle, OyunKurallari.hamleSiniri);
    });

    test('kalan hamle 3 ve altında uyarı verir', () async {
      final (:vm, depo: _, saglayici: _, hatalar: _) = await _baslatilmis();

      await _hamleTuket(vm, kalan: 4);
      expect(vm.kalanHamleUyari, isFalse);

      await _hamleTuket(vm, kalan: 3);
      expect(vm.kalanHamleUyari, isTrue);
      expect(vm.kalanMetni, UiMetinleri.kalan(3));
    });
  });

  group('yer tutucular', () {
    test('bulunmamış kelimeler yalnızca "?" kutularıyla gösterilir', () async {
      final (:vm, depo: _, saglayici: _, hatalar: _) = await _baslatilmis();

      final satirlar = vm.kalanKelimeYerTutuculari;

      expect(satirlar.map((s) => s.ekKutulari.length), [1, 2, 3]);
      for (final satir in satirlar) {
        expect(satir.kok, 'göz');
        expect(satir.bulunmadi, isTrue);
        expect(satir.kelime, isEmpty);
        expect(
          satir.ekKutulari,
          everyElement(const EkKutusu(UiMetinleri.bosEk, false)),
        );
      }
    });

    test('bulunan kelimenin yer tutucusu kalkar', () async {
      final (:vm, depo: _, saglayici: _, hatalar: _) = await _baslatilmis();

      await _gonder(vm, ['lük', 'cü']);

      expect(vm.kalanKelimeYerTutuculari.map((s) => s.ekKutulari.length), [
        1,
        3,
      ]);
    });
  });

  group('kök geçişi', () {
    Future<OyunViewModel> kokuTamamla() async {
      final (:vm, depo: _, saglayici: _, hatalar: _) = await _baslatilmis(
        veri: OrnekVeri.gozVeEl(),
      );
      await _gonder(vm, ['lük']);
      await _gonder(vm, ['lük', 'cü']);
      await _gonder(vm, ['lük', 'cü', 'ler']);
      return vm;
    }

    test('kök tamamlanınca yeni kök gelir, hamle sayacı sürer', () async {
      final vm = await kokuTamamla();

      expect(vm.kok, 'el');
      expect(vm.onizleme, 'el');
      expect(vm.kartlar, ['ci']);
      expect(vm.kalanHamle, OyunKurallari.hamleSiniri - 3);
      expect(
        vm.mesaj,
        UiMetinleri.yeniKokEkli(UiMetinleri.gecerliKelime(4), 'el'),
      );
      expect(vm.mesajRengi, MesajRengi.bulundu);
      expect(vm.kokIlerlemesi, UiMetinleri.kokIlerlemesi(0, 1));
      expect(vm.kalanKelimeYerTutuculari.single.kok, 'el');
    });

    test('önceki kökün kelimeleri ayrı bölüme taşınır', () async {
      final vm = await kokuTamamla();

      expect(vm.bulunanKelimeler, isEmpty);
      expect(vm.oncekiKoklerinKelimeleri.map((s) => s.kelime), [
        'gözlük',
        'gözlükcü',
        'gözlükcüler',
      ]);
      expect(vm.bulunanlarVar, isTrue);

      await _gonder(vm, ['ci']);
      expect(vm.bulunanKelimeler.single.kelime, 'elci');
      expect(vm.oncekiKoklerinKelimeleri.length, 3);
    });

    test('bulunanlar başlığı açılıp kapanır', () async {
      final vm = await kokuTamamla();
      expect(vm.bulunanlarAcikMi, isTrue);
      expect(vm.bulunanlarBasligi, UiMetinleri.bulunanlarBasligi(true, 3));

      vm.bulunanlariDegistir();

      expect(vm.bulunanlarAcikMi, isFalse);
      expect(vm.bulunanlarBasligi, UiMetinleri.bulunanlarBasligi(false, 3));
    });
  });

  group('tur sonu ve yeni tur', () {
    test('10. hamlede tur biter, rekor kaydedilir', () async {
      final (:vm, :depo, saglayici: _, hatalar: _) = await _baslatilmis();
      await _gonder(vm, ['lük']);

      await _hamleTuket(vm);

      expect(vm.turBitti, isTrue);
      expect(vm.oyunAktifMi, isFalse);
      expect(vm.kalanHamle, 0);
      expect(vm.yuksekSkor, 2);
      expect(depo.yazilanlar, [2]);

      vm.kartSec('lük');
      await vm.gonder();
      expect(vm.secilenEkler, isEmpty);
      expect(vm.kartEklenebilirMi, isFalse);
      expect(vm.yeniOyunBaslatilabilirMi, isTrue);
    });

    test('yeni tur skoru, hamleyi ve listeleri sıfırlar', () async {
      final (:vm, depo: _, saglayici: _, hatalar: _) = await _baslatilmis(
        veri: OrnekVeri.gozVeEl(),
      );
      await _gonder(vm, ['lük']);
      await _gonder(vm, ['lük', 'cü']);
      await _gonder(vm, ['lük', 'cü', 'ler']);
      await _gonder(vm, ['ci']);
      await _hamleTuket(vm);
      final rekor = vm.yuksekSkor;

      vm.yeniOyun();

      expect(vm.turBitti, isFalse);
      expect(vm.kok, 'göz');
      expect(vm.toplamSkor, 0);
      expect(vm.kalanHamle, OyunKurallari.hamleSiniri);
      expect(vm.yuksekSkor, rekor);
      expect(vm.bulunanKelimeler, isEmpty);
      expect(vm.oncekiKoklerinKelimeleri, isEmpty);
      expect(vm.bulunanlarVar, isFalse);
      expect(vm.kalanKelimeYerTutuculari.length, 3);
      expect(vm.mesaj, UiMetinleri.yeniOyunBasladi);
    });

    test('yeni tur seçimi de temizler', () async {
      final (:vm, depo: _, saglayici: _, hatalar: _) = await _baslatilmis();
      vm.kartSec('lük');

      vm.yeniOyun();

      expect(vm.secilenEkler, isEmpty);
    });
  });

  group('gönderim hata yolu', () {
    test('skor yazılamazsa durum yenilenir ve hata mesajı çıkar', () async {
      final (:vm, :depo, saglayici: _, :hatalar) = await _baslatilmis();
      await _hamleTuket(vm, kalan: 1);
      depo.yazmaHatasi = Exception('yazılamadı');

      await expectLater(_gonder(vm, ['lük']), completes);

      expect(vm.mesaj, UiMetinleri.islemHatasi);
      expect(vm.mesajRengi, MesajRengi.metin);
      expect(vm.turBitti, isTrue);
      expect(vm.kalanHamle, 0);
      expect(vm.toplamSkor, 2);
      expect(vm.yuksekSkor, 0);
      expect(vm.secilenEkler, isEmpty);
      expect(vm.bulunanKelimeler.single.kelime, 'gözlük');
      expect(hatalar, [depo.yazmaHatasi]);
      expect(vm.yeniOyunBaslatilabilirMi, isTrue);
    });

    test('kök değiştiren gönderimde hata olsa da listeler ayrılır', () async {
      final (:vm, :depo, saglayici: _, hatalar: _) = await _baslatilmis(
        veri: OrnekVeri.gozVeEl(),
      );
      await _gonder(vm, ['lük']);
      await _gonder(vm, ['lük', 'cü']);
      await _hamleTuket(vm, kalan: 1);
      depo.yazmaHatasi = Exception('yazılamadı');

      await _gonder(vm, ['lük', 'cü', 'ler']);

      expect(vm.kok, 'el');
      expect(vm.bulunanKelimeler, isEmpty);
      expect(vm.oncekiKoklerinKelimeleri.length, 3);
    });

    test('yazma sürerken yeni eylem kabul edilmez', () async {
      final (:vm, :depo, saglayici: _, hatalar: _) = await _baslatilmis();
      await _gonder(vm, ['lük']);
      await _hamleTuket(vm, kalan: 1);
      depo.yazmaEngeli = Completer<void>();

      final gonderim = _gonder(vm, ['cü']);
      expect(vm.gonderilebilirMi, isFalse);
      expect(vm.temizlenebilirMi, isFalse);
      expect(vm.kartEklenebilirMi, isFalse);
      expect(vm.yeniOyunBaslatilabilirMi, isFalse);
      await vm.gonder();
      vm.temizle();
      vm.kartSec('ler');
      vm.yeniOyun();
      expect(vm.secilenEkler, ['cü']);

      depo.yazmaEngeli!.complete();
      await gonderim;
      expect(vm.turBitti, isTrue);
      expect(vm.mesaj, UiMetinleri.gecersizKelime);
      expect(vm.yeniOyunBaslatilabilirMi, isTrue);
      expect(depo.yazilanlar, [2]);
    });
  });
}
