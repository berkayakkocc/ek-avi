import 'package:ek_avi/application/services/oyun_servisi.dart';
import 'package:ek_avi/domain/rules/oyun_kurallari.dart';
import 'package:ek_avi/presentation/ana_ekran.dart';
import 'package:ek_avi/presentation/metinler/ui_metinleri.dart';
import 'package:ek_avi/presentation/tema/olculer.dart';
import 'package:ek_avi/presentation/tema/uygulama_temasi.dart';
import 'package:ek_avi/presentation/view_models/oyun_view_model.dart';
import 'package:ek_avi/presentation/widgets/skor_satiri.dart';
import 'package:ek_avi/presentation/widgets/yardim_dugmesi.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../test_helpers/ornek_veri.dart';
import '../test_helpers/sahte_skor_deposu.dart';
import '../test_helpers/sahte_veri_saglayici.dart';
import '../test_helpers/sifir_rastgele.dart';

Future<OyunViewModel> _ac(
  WidgetTester tester, {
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

Future<void> _gonder(
  WidgetTester tester,
  OyunViewModel vm,
  List<String> ekler,
) async {
  ekler.forEach(vm.kartSec);
  await vm.gonder();
  await tester.pump();
}

final Finder _dugme = find.byKey(YardimDugmesi.anahtar);
final Finder _diyalog = find.byType(AlertDialog);
final Finder _kapat = find.widgetWithText(TextButton, UiMetinleri.kapat);

Future<void> _diyaloguAc(WidgetTester tester) async {
  await tester.tap(_dugme);
  await tester.pumpAndSettle();
}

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

  group('"?" düğmesi ve diyalog', () {
    testWidgets('skor çubuğunun yanında, aynı satırda bir düğme var', (
      tester,
    ) async {
      await _ac(tester);

      expect(_dugme, findsOneWidget);
      final dugme = tester.getRect(_dugme);
      final satir = tester.getRect(find.byType(SkorSatiri));
      expect(dugme.left, greaterThanOrEqualTo(satir.right));
      expect(dugme.top, satir.top);
      expect(dugme.bottom, satir.bottom);
      expect(dugme.width, greaterThanOrEqualTo(Olculer.yardimDugmesiBoyutu));
      expect(dugme.right, lessThanOrEqualTo(360 - Olculer.bosluk16));
      expect(find.byIcon(YardimDugmesi.icon), findsOneWidget);
    });

    testWidgets('1200 dp pencerede 480 dp sütunun içinde kalır', (
      tester,
    ) async {
      await _ac(tester, boyut: const Size(1200, 800));

      const sag = (1200 + Olculer.icerikEnFazlaGenislik) / 2;
      expect(tester.getRect(_dugme).right, lessThanOrEqualTo(sag));
    });

    testWidgets('diyalog açılmadan metin ekranda yok', (tester) async {
      final vm = await _ac(tester);

      expect(_diyalog, findsNothing);
      expect(find.text(vm.nasilOynanirMetni), findsNothing);
    });

    testWidgets('basınca kurallardan türetilen metin ve başlık görünür', (
      tester,
    ) async {
      final vm = await _ac(tester);

      await _diyaloguAc(tester);

      expect(_diyalog, findsOneWidget);
      expect(find.text(UiMetinleri.nasilOynanirBasligi), findsOneWidget);
      expect(find.text(vm.nasilOynanirMetni), findsOneWidget);
      expect(_kapat, findsOneWidget);
    });

    testWidgets('Kapat diyaloğu kapatır ve oyun durumu değişmez', (
      tester,
    ) async {
      final vm = await _ac(tester);
      vm.kartSec('lük');
      await tester.pump();
      final hamle = vm.kalanHamle;
      final skor = vm.toplamSkor;

      await _diyaloguAc(tester);
      await tester.tap(_kapat);
      await tester.pumpAndSettle();

      expect(_diyalog, findsNothing);
      expect(find.text(vm.nasilOynanirMetni), findsNothing);
      expect(vm.secilenEkler, ['lük']);
      expect(vm.kalanHamle, hamle);
      expect(vm.toplamSkor, skor);
    });

    testWidgets('diyalog yeniden açılabilir', (tester) async {
      final vm = await _ac(tester);

      await _diyaloguAc(tester);
      await tester.tap(_kapat);
      await tester.pumpAndSettle();
      await _diyaloguAc(tester);

      expect(find.text(vm.nasilOynanirMetni), findsOneWidget);
    });

    testWidgets('düğme yerleşimi değiştirmez: Gönder yerinde kalır', (
      tester,
    ) async {
      final vm = await _ac(tester);
      final once = tester.getRect(find.text(UiMetinleri.gonder));

      await _diyaloguAc(tester);
      await tester.tap(_kapat);
      await tester.pumpAndSettle();

      expect(tester.getRect(find.text(UiMetinleri.gonder)), once);
      expect(vm.hazir, isTrue);
    });

    for (final (olcek, boyut) in const [
      (1.0, Size(320, 568)),
      (1.0, Size(360, 800)),
      (2.0, Size(320, 568)),
      (2.0, Size(320, 320)),
    ]) {
      testWidgets('dar ekranda ($boyut, yazı $olcek) taşma olmaz, Kapat '
          'erişilebilir kalır', (tester) async {
        final vm = await _ac(tester, boyut: boyut, yaziOlcegi: olcek);
        expect(tester.takeException(), isNull);

        await _diyaloguAc(tester);

        expect(tester.takeException(), isNull);
        final alan = Offset.zero & boyut;
        final diyalog = tester.getRect(_diyalog);
        expect(diyalog.left, greaterThanOrEqualTo(alan.left));
        expect(diyalog.right, lessThanOrEqualTo(alan.right));
        expect(diyalog.top, greaterThanOrEqualTo(alan.top));
        expect(diyalog.bottom, lessThanOrEqualTo(alan.bottom));
        // Metin sığmazsa diyalog içinde kayar; Kapat her zaman ekranda kalır.
        final kapat = tester.getRect(_kapat);
        expect(kapat.bottom, lessThanOrEqualTo(boyut.height));
        expect(kapat.right, lessThanOrEqualTo(boyut.width));

        await tester.tap(_kapat);
        await tester.pumpAndSettle();
        expect(_diyalog, findsNothing);
        expect(find.text(vm.nasilOynanirMetni), findsNothing);
      });
    }

    testWidgets('küçük ekranda uzun metin diyalog içinde kaydırılabilir', (
      tester,
    ) async {
      final vm = await _ac(
        tester,
        boyut: const Size(320, 320),
        yaziOlcegi: 2,
      );

      await _diyaloguAc(tester);

      final konum = tester
          .state<ScrollableState>(
            find.descendant(of: _diyalog, matching: find.byType(Scrollable)),
          )
          .position;
      expect(konum.maxScrollExtent, greaterThan(0));
      await tester.ensureVisible(find.text(vm.nasilOynanirMetni));
      await tester.pump();
      expect(tester.takeException(), isNull);
    });
  });
}
