import 'package:ek_avi/application/services/oyun_servisi.dart';
import 'package:ek_avi/domain/models/kelime_verisi.dart';
import 'package:ek_avi/domain/rules/oyun_kurallari.dart';
import 'package:ek_avi/presentation/ana_ekran.dart';
import 'package:ek_avi/presentation/metinler/ui_metinleri.dart';
import 'package:ek_avi/presentation/tema/olculer.dart';
import 'package:ek_avi/presentation/tema/renkler.dart';
import 'package:ek_avi/presentation/tema/uygulama_temasi.dart';
import 'package:ek_avi/presentation/view_models/oyun_view_model.dart';
import 'package:ek_avi/presentation/widgets/bulunanlar_bolumu.dart';
import 'package:ek_avi/presentation/widgets/eylem_dugmeleri.dart';
import 'package:ek_avi/presentation/widgets/kelime_satiri_gorunumu.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../test_helpers/ornek_veri.dart';
import '../test_helpers/sahte_skor_deposu.dart';
import '../test_helpers/sahte_veri_saglayici.dart';
import '../test_helpers/sifir_rastgele.dart';

Future<OyunViewModel> _ac(
  WidgetTester tester, {
  KelimeVerisi? veri,
  Size boyut = const Size(360, 800),
  double yaziOlcegi = 1,
  FakeViewPadding bosluk = FakeViewPadding.zero,
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = boyut;
  tester.view.padding = bosluk;
  addTearDown(tester.view.reset);
  tester.platformDispatcher.textScaleFactorTestValue = yaziOlcegi;
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

  final vm = OyunViewModel(
    SahteVeriSaglayici(veri ?? OrnekVeri.goz()),
    OyunServisi(SahteSkorDeposu(skor: 4)),
    rastgele: SifirRastgele(),
    hataGunlugu: (_, _) {},
  );
  addTearDown(vm.dispose);
  await vm.baslat();
  await tester.pumpWidget(
    ChangeNotifierProvider<OyunViewModel>.value(
      value: vm,
      child: MaterialApp(theme: UygulamaTemasi.tema, home: const AnaEkran()),
    ),
  );
  return vm;
}

Future<void> _gonder(WidgetTester tester, OyunViewModel vm, List<String> ekler) async {
  ekler.forEach(vm.kartSec);
  await vm.gonder();
  await tester.pump();
}

Finder _bilgi(OyunViewModel vm) => find.text(vm.nasilOynanirMetni);

void main() {
  group('metin kuraldan türetilir', () {
    testWidgets('sayılar OyunKurallari ile aynıdır', (tester) async {
      final vm = await _ac(tester);
      final metin = vm.nasilOynanirMetni;
      final enFazla = OyunKurallari.enFazlaEkSayisi;

      expect(metin, contains('en fazla $enFazla ek kartı'));
      expect(metin, contains('Tur ${OyunKurallari.hamleSiniri} hamledir'));
      expect(metin, contains('${enFazla + 1}. kart eklenemez, hamle düşmez'));
      expect(
        metin,
        contains(
          '$enFazla ekli kelime ${OyunKurallari.puanHesapla(enFazla)} puan',
        ),
      );
      expect(metin, contains(UiMetinleri.gonder));
    });

    test('puan formülü ek sayısı + 1 olarak ifade edilebilir', () {
      for (var ek = 1; ek <= OyunKurallari.enFazlaEkSayisi; ek++) {
        expect(OyunKurallari.puanHesapla(ek), ek + 1);
      }
    });
  });

  group('metindeki her iddia gerçek davranışla örtüşür', () {
    testWidgets('doğru, geçersiz ve tekrar gönderim 1 hamle düşer', (
      tester,
    ) async {
      final vm = await _ac(tester);
      expect(vm.kalanHamle, OyunKurallari.hamleSiniri);

      await _gonder(tester, vm, ['lük']); // doğru
      expect(vm.kalanHamle, OyunKurallari.hamleSiniri - 1);

      await _gonder(tester, vm, ['x']); // geçersiz
      expect(vm.kalanHamle, OyunKurallari.hamleSiniri - 2);

      await _gonder(tester, vm, ['lük']); // tekrar
      expect(vm.kalanHamle, OyunKurallari.hamleSiniri - 3);
    });

    testWidgets('4. kart eklenemez ve hamle düşmez', (tester) async {
      final vm = await _ac(tester);
      final hamle = vm.kalanHamle;

      for (final ek in ['lük', 'cü', 'ler', 'x']) {
        vm.kartSec(ek);
      }

      expect(vm.secilenEkler, hasLength(OyunKurallari.enFazlaEkSayisi));
      expect(vm.secilenEkler, isNot(contains('x')));
      expect(vm.kalanHamle, hamle);
    });

    testWidgets('puan ek sayısı + 1; geçersiz ve tekrar 0 puan', (
      tester,
    ) async {
      final vm = await _ac(tester);

      for (final ekler in const [
        ['lük'],
        ['lük', 'cü'],
        ['lük', 'cü', 'ler'],
      ]) {
        final once = vm.toplamSkor;
        await _gonder(tester, vm, ekler);
        expect(vm.toplamSkor - once, ekler.length + 1, reason: '$ekler');
      }

      final bulunanlardan = vm.toplamSkor;
      await _gonder(tester, vm, ['x']); // geçersiz
      await _gonder(tester, vm, ['lük']); // tekrar
      expect(vm.toplamSkor, bulunanlardan);
    });
  });

  group('ekranda', () {
    testWidgets('360x800: altta küçük ve soluk görünür', (tester) async {
      final vm = await _ac(tester);

      final bilgi = _bilgi(vm);
      expect(bilgi, findsOneWidget);
      final yazi = tester.widget<Text>(bilgi).style!;
      expect(yazi.fontSize, Yazilar.yardimci.fontSize);
      expect(yazi.color, Renkler.bosYazi);

      final dugmeler = tester.getRect(find.byType(EylemDugmeleri));
      final kutu = tester.getRect(bilgi);
      expect(kutu.top, greaterThanOrEqualTo(dugmeler.bottom));
      expect(kutu.bottom, lessThanOrEqualTo(800));
      expect(kutu.left, greaterThanOrEqualTo(Olculer.bosluk16));
      expect(kutu.right, lessThanOrEqualTo(360 - Olculer.bosluk16));
      expect(tester.takeException(), isNull);
    });

    testWidgets('1200 dp pencerede 480 dp sütunun içinde kalır', (
      tester,
    ) async {
      final vm = await _ac(tester, boyut: const Size(1200, 800));

      final kutu = tester.getRect(_bilgi(vm));
      const sol = (1200 - Olculer.icerikEnFazlaGenislik) / 2;
      expect(kutu.left, greaterThanOrEqualTo(sol));
      expect(kutu.right, lessThanOrEqualTo(sol + Olculer.icerikEnFazlaGenislik));
    });

    testWidgets('yer yoksa gizlenir; oyun alanı kaydırılmaz', (tester) async {
      final vm = await _ac(tester, boyut: const Size(360, 568));

      expect(_bilgi(vm), findsNothing);
      expect(tester.takeException(), isNull);
      expect(
        tester.getRect(find.byType(EylemDugmeleri)).bottom,
        lessThanOrEqualTo(568),
      );
    });

    testWidgets('büyük yazıda (2.0) yeterli yükseklikte görünür ve taşmaz', (
      tester,
    ) async {
      final vm = await _ac(
        tester,
        boyut: const Size(360, 2000),
        yaziOlcegi: 2,
      );

      expect(tester.takeException(), isNull);
      expect(_bilgi(vm), findsOneWidget);
      expect(tester.getRect(_bilgi(vm)).bottom, lessThanOrEqualTo(2000));
    });

    /// Yüksekliği tek tek değiştirir: her yükseklikte taşma olmamalı, bilgi
    /// görünüyorsa ekranın içinde kalmalı. Sınır pencerelerini yakalamak için
    /// adım küçüktür. Taramanın anlamlı olması için hem görünen hem gizli
    /// yükseklik bulunmalıdır.
    Future<void> tara(
      WidgetTester tester,
      OyunViewModel vm, {
      required int ilk,
      required int son,
      int adim = 1,
    }) async {
      var gorunen = 0;
      var gizli = 0;
      for (var yukseklik = ilk; yukseklik <= son; yukseklik += adim) {
        tester.view.physicalSize = Size(360, yukseklik.toDouble());
        await tester.pump();
        expect(tester.takeException(), isNull, reason: 'yükseklik $yukseklik');
        if (_bilgi(vm).evaluate().isEmpty) {
          gizli++;
        } else {
          gorunen++;
          expect(
            tester.getRect(_bilgi(vm)).bottom,
            lessThanOrEqualTo(yukseklik),
            reason: 'yükseklik $yukseklik',
          );
        }
      }
      expect(gorunen, greaterThan(0));
      expect(gizli, greaterThan(0));
    }

    testWidgets('liste yokken sınır yüksekliklerinde taşma olmaz', (
      tester,
    ) async {
      final vm = await _ac(tester);
      await tara(tester, vm, ilk: 560, son: 900);
    });

    testWidgets('büyük yazıda (2.0) sınır yüksekliklerinde taşma olmaz', (
      tester,
    ) async {
      final vm = await _ac(tester, yaziOlcegi: 2, boyut: const Size(360, 900));
      await tara(tester, vm, ilk: 900, son: 2000, adim: 3);
    });

    final listeSatirlari = find.descendant(
      of: find.byType(BulunanlarBolumu),
      matching: find.byType(KelimeSatiriGorunumu),
    );

    testWidgets('az kelime varken liste satırlarını kesmeden birlikte görünür', (
      tester,
    ) async {
      // Testte yazı tipi yüklü değildir ve kare genişlikli yedek yazı daha çok
      // satıra sarılır; bu yüzden 800 dp yerine 1000 dp yüksekliğiyle sınanır.
      final vm = await _ac(
        tester,
        veri: OrnekVeri.ikiDoluKok(),
        boyut: const Size(360, 1000),
      );
      await _gonder(tester, vm, ['lük']);
      await _gonder(tester, vm, ['lük', 'cü']);
      await _gonder(tester, vm, ['lük', 'cü', 'ler']);

      expect(listeSatirlari, findsNWidgets(3));
      expect(_bilgi(vm), findsOneWidget);
      expect(
        tester.getRect(_bilgi(vm)).top,
        greaterThanOrEqualTo(tester.getRect(listeSatirlari.last).bottom),
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('liste açıkken sınır yüksekliklerinde taşma olmaz', (
      tester,
    ) async {
      final vm = await _ac(
        tester,
        veri: OrnekVeri.ikiDoluKok(),
        boyut: const Size(360, 1000),
      );
      await _gonder(tester, vm, ['lük']);
      await _gonder(tester, vm, ['lük', 'cü']);
      await _gonder(tester, vm, ['lük', 'cü', 'ler']);

      await tara(tester, vm, ilk: 640, son: 1100);
    });

    testWidgets('liste yeri istediğinde bilgi önce gizlenir', (tester) async {
      final vm = await _ac(
        tester,
        veri: OrnekVeri.dortDoluKok(),
        bosluk: const FakeViewPadding(top: 24, bottom: 48),
      );
      for (var kok = 0; kok < 3; kok++) {
        for (final ekler in const [
          ['lük'],
          ['lük', 'cü'],
          ['lük', 'cü', 'ler'],
        ]) {
          await _gonder(tester, vm, ekler);
        }
      }
      await tester.pumpAndSettle();

      expect(vm.oncekiKoklerinKelimeleri, hasLength(9));
      expect(_bilgi(vm), findsNothing);
      expect(find.byType(BulunanlarBolumu), findsOneWidget);
    });
  });
}
