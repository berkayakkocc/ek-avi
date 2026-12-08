import 'package:ek_avi/application/services/oyun_servisi.dart';
import 'package:ek_avi/domain/rules/oyun_kurallari.dart';
import 'package:ek_avi/presentation/ana_ekran.dart';
import 'package:ek_avi/presentation/metinler/ui_metinleri.dart';
import 'package:ek_avi/presentation/tema/olculer.dart';
import 'package:ek_avi/presentation/tema/uygulama_temasi.dart';
import 'package:ek_avi/presentation/view_models/oyun_view_model.dart';
import 'package:ek_avi/presentation/widgets/kok_kutusu.dart';
import 'package:ek_avi/presentation/widgets/mesaj_satiri.dart';
import 'package:ek_avi/presentation/widgets/skor_satiri.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../test_helpers/ornek_veri.dart';
import '../test_helpers/sahte_skor_deposu.dart';
import '../test_helpers/sahte_veri_saglayici.dart';
import '../test_helpers/sifir_rastgele.dart';

const double _pay = 0.5;

/// Kutusuna sığmayan her metni nedeniyle birlikte döndürür. Sabit yükseklikli
/// kutuda kırpılan metin hata fırlatmadığı için boyutlar tek tek ölçülür.
List<String> _kirpilanMetinler(WidgetTester tester) {
  final sorunlar = <String>[];
  for (final p in tester.renderObjectList<RenderParagraph>(
    find.byType(RichText),
  )) {
    final metin = p.text.toPlainText();
    void ekle(String neden) => sorunlar.add('"$metin": $neden');
    String s(double d) => d.toStringAsFixed(1);

    if (p.didExceedMaxLines) ekle('satır sınırında kesildi');
    final gerekenYukseklik = p.getMaxIntrinsicHeight(p.size.width);
    if (gerekenYukseklik > p.size.height + _pay) {
      ekle('yükseklik ${s(gerekenYukseklik)} > ${s(p.size.height)}');
    }
    // Tek satırlık metinde tamamı, sarılabilende en uzun sözcük sığmalı.
    final gerekenGenislik = p.maxLines == 1 || !p.softWrap
        ? p.getMaxIntrinsicWidth(double.infinity)
        : p.getMinIntrinsicWidth(double.infinity);
    if (gerekenGenislik > p.size.width + _pay) {
      ekle('genişlik ${s(gerekenGenislik)} > ${s(p.size.width)}');
    }

    Rect ekranda(RenderBox kutu) => MatrixUtils.transformRect(
      kutu.getTransformTo(null),
      Offset.zero & kutu.size,
    );
    final alan = ekranda(p);
    for (var ata = p.parent; ata != null; ata = ata.parent) {
      if (ata is! RenderBox) continue;
      final dis = ekranda(ata);
      if (ata is RenderAbstractViewport) {
        // Kaydırılan içerik dışarıda kalabilir ama görüş alanına sığmalı.
        if (alan.height > dis.height + _pay) {
          ekle('kaydırma alanından uzun ${s(alan.height)} > ${s(dis.height)}');
        }
        break;
      }
      if (alan.left < dis.left - _pay ||
          alan.top < dis.top - _pay ||
          alan.right > dis.right + _pay ||
          alan.bottom > dis.bottom + _pay) {
        ekle('${ata.runtimeType} dışına taşıyor');
        break;
      }
    }
  }
  return sorunlar;
}

Future<OyunViewModel> _ac(
  WidgetTester tester, {
  required Size boyut,
  required double olcek,
  bool rekorKalici = true,
  Exception? yuklemeHatasi,
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = boyut;
  addTearDown(tester.view.reset);
  tester.platformDispatcher.textScaleFactorTestValue = olcek;
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

  final saglayici = SahteVeriSaglayici(OrnekVeri.ikiDoluKok())
    ..yuklemeHatasi = yuklemeHatasi;
  final vm = OyunViewModel(
    saglayici,
    OyunServisi(SahteSkorDeposu(skor: 4)),
    rastgele: SifirRastgele(),
    hataGunlugu: (_, _) {},
    rekorKalici: rekorKalici,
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

/// Ekran küçükken düğmeler kaydırma alanında kalabildiği için doğrudan
/// ViewModel üzerinden oynanır.
Future<void> _gonder(
  WidgetTester tester,
  OyunViewModel vm,
  List<String> ekler,
) async {
  ekler.forEach(vm.kartSec);
  await vm.gonder();
  await tester.pumpAndSettle();
}

void main() {
  // Varsayılan test fontu yerine gerçek ölçüler.
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    final yukleyici = FontLoader(Yazilar.aile);
    for (final agirlik in ['Regular', 'Medium', 'Semibold', 'Bold']) {
      yukleyici.addFont(rootBundle.load('assets/fonts/OpenSans-$agirlik.ttf'));
    }
    await yukleyici.load();
  });

  for (final boyut in const [Size(360, 800), Size(320, 480)]) {
    final ad = '${boyut.width.toInt()}x${boyut.height.toInt()}';

    testWidgets('$ad, yazı ölçeği 2.0: oyun boyunca hiçbir metin kırpılmaz', (
      tester,
    ) async {
      final vm = await _ac(tester, boyut: boyut, olcek: 2, rekorKalici: false);
      final sorunlar = <String>{};
      void denetle(String durum) {
        final hata = tester.takeException();
        if (hata != null) {
          sorunlar.add('[$durum] ${hata.toString().split('\n').first}');
        }
        sorunlar.addAll(_kirpilanMetinler(tester).map((s) => '[$durum] $s'));
      }

      denetle('açılış ve bilgi satırı');
      vm.kartSec('lük');
      await tester.pump();
      denetle('kart seçili');
      vm.temizle();
      await _gonder(tester, vm, ['lük']);
      denetle('bulundu');
      await _gonder(tester, vm, ['cü']);
      denetle('geçersiz');
      await _gonder(tester, vm, ['lük', 'cü']);
      await _gonder(tester, vm, ['lük', 'cü', 'ler']);
      denetle('yeni kök ve bulunanlar');
      while (!vm.turBitti) {
        await _gonder(tester, vm, ['cü', 'cü']);
      }
      expect(find.text(UiMetinleri.turBitti), findsOneWidget);
      denetle('tur sonu paneli');

      expect(vm.kalanHamle, 0);
      expect(sorunlar, isEmpty, reason: '\n${sorunlar.join('\n')}');
    });

    testWidgets('$ad, yazı ölçeği 2.0: veri hatası kırpılmaz', (tester) async {
      await _ac(
        tester,
        boyut: boyut,
        olcek: 2,
        rekorKalici: false,
        yuklemeHatasi: Exception('okunamadı'),
      );

      expect(find.text(UiMetinleri.veriYuklenemedi), findsOneWidget);
      expect(tester.takeException(), isNull);
      expect(_kirpilanMetinler(tester), isEmpty);
    });
  }

  testWidgets('360x800, yazı ölçeği 2.0: bulunanlar listesi açık görünür', (
    tester,
  ) async {
    final vm = await _ac(tester, boyut: const Size(360, 800), olcek: 2);
    await _gonder(tester, vm, ['lük']);
    await _gonder(tester, vm, ['lük', 'cü']);
    await _gonder(tester, vm, ['lük', 'cü', 'ler']);

    expect(find.text(UiMetinleri.bulunanlarBasligi(true, 3)), findsOneWidget);
    expect(find.text('✓ gözlük'), findsOneWidget);
    expect(_kirpilanMetinler(tester), isEmpty);
  });

  testWidgets('ölçek 1.0: kutular tasarım yüksekliğinde kalır', (tester) async {
    final vm = await _ac(tester, boyut: const Size(360, 800), olcek: 1);
    await _gonder(tester, vm, ['lük']);

    double yukseklik(Type tip) => tester.getSize(find.byType(tip)).height;
    expect(yukseklik(SkorSatiri), Olculer.skorYuksekligi);
    expect(yukseklik(KokKutusu), Olculer.kokYuksekligi);
    expect(yukseklik(MesajSatiri), Olculer.mesajYuksekligi);
    expect(
      tester.widget<Text>(find.text(UiMetinleri.gecerliKelime(2))).maxLines,
      1,
    );
    expect(OyunKurallari.hamleSiniri - vm.kalanHamle, 1);
    expect(_kirpilanMetinler(tester), isEmpty);
  });
}
