import 'package:ek_avi/application/services/oyun_servisi.dart';
import 'package:ek_avi/domain/rules/oyun_kurallari.dart';
import 'package:ek_avi/presentation/ana_ekran.dart';
import 'package:ek_avi/presentation/metinler/ui_metinleri.dart';
import 'package:ek_avi/presentation/tema/olculer.dart';
import 'package:ek_avi/presentation/tema/uygulama_temasi.dart';
import 'package:ek_avi/presentation/view_models/oyun_view_model.dart';
import 'package:ek_avi/presentation/widgets/skor_satiri.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../test_helpers/ornek_veri.dart';
import '../test_helpers/sahte_skor_deposu.dart';
import '../test_helpers/sahte_veri_saglayici.dart';
import '../test_helpers/sifir_rastgele.dart';

Future<OyunViewModel> _ac(
  WidgetTester tester, {
  int rekor = 4,
  Size boyut = const Size(360, 800),
  double yaziOlcegi = 1,
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = boyut;
  addTearDown(tester.view.reset);
  tester.platformDispatcher.textScaleFactorTestValue = yaziOlcegi;
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

  final vm = OyunViewModel(
    SahteVeriSaglayici(OrnekVeri.goz()),
    OyunServisi(SahteSkorDeposu(skor: rekor)),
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

/// Turu bitirir: ilk gönderim geçerli "gözlük" (2 puan), kalanı geçersiz.
Future<void> _turuBitir(WidgetTester tester, OyunViewModel vm) async {
  vm.kartSec('lük');
  await vm.gonder();
  for (var i = 1; i < OyunKurallari.hamleSiniri; i++) {
    vm.kartSec('cü');
    await vm.gonder();
  }
  await tester.pumpAndSettle();
  expect(vm.turBitti, isTrue);
}

Finder _skorSatirinda(String metin) =>
    find.descendant(of: find.byType(SkorSatiri), matching: find.text(metin));

void main() {
  testWidgets('skor satırında Puan, Kalan ve Kök yanında Rekor görünür', (
    tester,
  ) async {
    await _ac(tester);

    final puan = tester.getRect(_skorSatirinda(UiMetinleri.puan(0)));
    final kalan = tester.getRect(
      _skorSatirinda(UiMetinleri.kalan(OyunKurallari.hamleSiniri)),
    );
    final kok = tester.getRect(_skorSatirinda(UiMetinleri.kokIlerlemesi(0, 3)));
    final rekor = tester.getRect(_skorSatirinda(UiMetinleri.rekor(4)));

    // Dört gösterge aynı satırda, soldan sağa Puan, Kalan, Kök, Rekor.
    for (final dikdortgen in [puan, kalan, kok]) {
      expect(rekor.center.dy, closeTo(dikdortgen.center.dy, 0.5));
    }
    expect(puan.right, lessThanOrEqualTo(kalan.left));
    expect(kalan.right, lessThanOrEqualTo(kok.left));
    expect(kok.right, lessThanOrEqualTo(rekor.left));
  });

  testWidgets('rekor tur sonunda yeni skorla güncellenir', (tester) async {
    final vm = await _ac(tester, rekor: 0);
    expect(_skorSatirinda(UiMetinleri.rekor(0)), findsOneWidget);

    await _turuBitir(tester, vm);

    expect(vm.toplamSkor, 2);
    expect(_skorSatirinda(UiMetinleri.rekor(2)), findsOneWidget);
    expect(_skorSatirinda(UiMetinleri.rekor(0)), findsNothing);
  });

  testWidgets('tur skoru rekordan düşükse rekor değişmez', (tester) async {
    final vm = await _ac(tester, rekor: 4);

    await _turuBitir(tester, vm);

    expect(vm.toplamSkor, 2);
    expect(_skorSatirinda(UiMetinleri.rekor(4)), findsOneWidget);
  });

  testWidgets('tur sürerken rekor, turun puanıyla değişmez', (tester) async {
    final vm = await _ac(tester, rekor: 0);

    vm.kartSec('lük');
    await vm.gonder();
    await tester.pump();

    expect(_skorSatirinda(UiMetinleri.puan(2)), findsOneWidget);
    expect(_skorSatirinda(UiMetinleri.rekor(0)), findsOneWidget);
  });

  for (final (olcek, boyut) in const [
    (1.0, Size(320, 568)),
    (1.3, Size(320, 568)),
    (2.0, Size(320, 800)),
  ]) {
    testWidgets('dar ekranda ($boyut, yazı $olcek) dört gösterge taşmaz', (
      tester,
    ) async {
      await _ac(tester, rekor: 128, boyut: boyut, yaziOlcegi: olcek);

      expect(tester.takeException(), isNull);
      final satir = tester.getRect(find.byType(SkorSatiri));
      final metinler = [
        UiMetinleri.puan(0),
        UiMetinleri.kalan(OyunKurallari.hamleSiniri),
        UiMetinleri.kokIlerlemesi(0, 3),
        UiMetinleri.rekor(128),
      ];
      var oncekiSag = satir.left;
      for (final metin in metinler) {
        final kutu = tester.getRect(_skorSatirinda(metin));
        expect(kutu.left, greaterThanOrEqualTo(oncekiSag - 0.01), reason: metin);
        expect(kutu.right, lessThanOrEqualTo(satir.right + 0.01), reason: metin);
        expect(kutu.top, greaterThanOrEqualTo(satir.top - 0.01), reason: metin);
        expect(
          kutu.bottom,
          lessThanOrEqualTo(satir.bottom + 0.01),
          reason: metin,
        );
        oncekiSag = kutu.right;
      }
    });
  }

  testWidgets('1200 dp pencerede Rekor 480 dp sütunun içinde kalır', (
    tester,
  ) async {
    const genislik = 1200.0;
    await _ac(tester, boyut: const Size(genislik, 800));

    const sag = (genislik + Olculer.icerikEnFazlaGenislik) / 2;
    final rekor = tester.getRect(_skorSatirinda(UiMetinleri.rekor(4)));
    expect(rekor.right, lessThanOrEqualTo(sag));
    expect(tester.getRect(find.byType(SkorSatiri)).right, lessThanOrEqualTo(sag));
  });
}
