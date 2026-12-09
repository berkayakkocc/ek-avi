import 'package:ek_avi/application/services/oyun_servisi.dart';
import 'package:ek_avi/domain/rules/oyun_kurallari.dart';
import 'package:ek_avi/presentation/ana_ekran.dart';
import 'package:ek_avi/presentation/tema/olculer.dart';
import 'package:ek_avi/presentation/tema/uygulama_temasi.dart';
import 'package:ek_avi/presentation/view_models/oyun_view_model.dart';
import 'package:ek_avi/presentation/widgets/bilgi_satiri.dart';
import 'package:ek_avi/presentation/widgets/ek_karti.dart';
import 'package:ek_avi/presentation/widgets/kok_kutusu.dart';
import 'package:ek_avi/presentation/widgets/onizleme_kutulari.dart';
import 'package:ek_avi/presentation/widgets/tur_sonu_paneli.dart';
import 'package:ek_avi/presentation/metinler/ui_metinleri.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../test_helpers/ornek_veri.dart';
import '../test_helpers/sahte_skor_deposu.dart';
import '../test_helpers/sahte_veri_saglayici.dart';
import '../test_helpers/sifir_rastgele.dart';

Future<OyunViewModel> _ac(WidgetTester tester, Size boyut) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = boyut;
  addTearDown(tester.view.reset);

  final vm = OyunViewModel(
    SahteVeriSaglayici(OrnekVeri.goz()),
    OyunServisi(SahteSkorDeposu(skor: 4)),
    rastgele: SifirRastgele(),
    hataGunlugu: (_, _) {},
    // Bilgi satırı da görünsün: üst çubuk da sütunun içinde kalmalı.
    rekorKalici: false,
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

/// Sütundaki başlıca öğeler: üst bilgi çubuğu, kök, önizleme, kartlar, düğme.
List<Finder> _icerik() => [
  find.byType(BilgiSatiri),
  find.byType(KokKutusu),
  find.byType(OnizlemeKutulari),
  find.byType(EkKarti).first,
  find.byType(EkKarti).last,
  find.byType(FilledButton).first,
];

void main() {
  testWidgets('1200 dp genişlikte içerik azami genişliği aşmaz ve ortalanır', (
    tester,
  ) async {
    const genislik = 1200.0;
    await _ac(tester, const Size(genislik, 800));

    const sol = (genislik - Olculer.icerikEnFazlaGenislik) / 2;
    const sag = sol + Olculer.icerikEnFazlaGenislik;
    for (final hedef in _icerik()) {
      final dikdortgen = tester.getRect(hedef);
      expect(
        dikdortgen.width,
        lessThanOrEqualTo(Olculer.icerikEnFazlaGenislik),
        reason: hedef.toString(),
      );
      expect(dikdortgen.left, greaterThanOrEqualTo(sol));
      expect(dikdortgen.right, lessThanOrEqualTo(sag));
    }

    // Sütun ortalı: kök kutusu sütunun tam genişliğini (kenar boşlukları
    // hariç) doldurur ve ekranın ortasındadır.
    final kok = tester.getRect(find.byType(KokKutusu));
    expect(kok.center.dx, closeTo(genislik / 2, 0.5));
    expect(
      kok.width,
      Olculer.icerikEnFazlaGenislik - 2 * Olculer.bosluk16,
    );
  });

  testWidgets('360 dp telefon genişliğinde içerik tüm genişliği kullanır', (
    tester,
  ) async {
    await _ac(tester, const Size(360, 800));

    final kok = tester.getRect(find.byType(KokKutusu));
    expect(kok.left, Olculer.bosluk16);
    expect(kok.width, 360 - 2 * Olculer.bosluk16);
    expect(tester.getRect(find.byType(BilgiSatiri)).width, 360);
  });

  testWidgets('geniş pencerede tur sonu panelinin perdesi tüm genişliği kaplar,'
      ' kart 240-320 dp kalır', (tester) async {
    const genislik = 1200.0;
    final vm = await _ac(tester, const Size(genislik, 800));
    // Turu bitir: hamle sınırı dolana kadar gönderim yap.
    for (var i = 0; i < OyunKurallari.hamleSiniri; i++) {
      vm.kartSec('cü');
      await vm.gonder();
    }
    await tester.pumpAndSettle();
    expect(vm.turBitti, isTrue);

    expect(find.byType(TurSonuPaneli), findsOneWidget);
    expect(tester.getSize(find.byType(TurSonuPaneli)).width, genislik);
    final kart = tester.getRect(find.byKey(TurSonuPaneli.kartAnahtari));
    expect(kart.width, inInclusiveRange(240, Olculer.panelEnFazlaGenislik));
    expect(kart.center.dx, closeTo(genislik / 2, 0.5));
    expect(find.text(UiMetinleri.turBitti), findsOneWidget);
  });
}
