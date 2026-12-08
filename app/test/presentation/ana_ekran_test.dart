import 'package:ek_avi/application/services/oyun_servisi.dart';
import 'package:ek_avi/domain/models/kelime_kaydi.dart';
import 'package:ek_avi/domain/models/kelime_verisi.dart';
import 'package:ek_avi/domain/rules/oyun_kurallari.dart';
import 'package:ek_avi/presentation/ana_ekran.dart';
import 'package:ek_avi/presentation/metinler/ui_metinleri.dart';
import 'package:ek_avi/presentation/tema/olculer.dart';
import 'package:ek_avi/presentation/tema/renkler.dart';
import 'package:ek_avi/presentation/tema/uygulama_temasi.dart';
import 'package:ek_avi/presentation/view_models/oyun_view_model.dart';
import 'package:ek_avi/presentation/widgets/bulunanlar_bolumu.dart';
import 'package:ek_avi/presentation/widgets/ek_karti.dart';
import 'package:ek_avi/presentation/widgets/kelime_satiri_gorunumu.dart';
import 'package:ek_avi/presentation/widgets/kok_kutusu.dart';
import 'package:ek_avi/presentation/widgets/onizleme_kutulari.dart';
import 'package:ek_avi/presentation/widgets/tur_sonu_paneli.dart';
import 'package:flutter/rendering.dart';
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
  bool rekorKalici = true,
  Exception? yuklemeHatasi,
  Size boyut = const Size(360, 800),
  FakeViewPadding bosluk = FakeViewPadding.zero,
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = boyut;
  tester.view.padding = bosluk;
  addTearDown(tester.view.reset);

  final saglayici = SahteVeriSaglayici(veri ?? OrnekVeri.goz())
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

Finder _kart(String metin) => find.widgetWithText(EkKarti, metin);

Finder _dugme(String metin) => find.ancestor(
  of: find.text(metin),
  matching: find.bySubtype<ButtonStyleButton>(),
);

bool _etkin(WidgetTester tester, Finder dugme) =>
    tester.widget<ButtonStyleButton>(dugme).onPressed != null;

bool _kartEtkin(WidgetTester tester, String metin) => _etkin(
  tester,
  find.descendant(
    of: _kart(metin),
    matching: find.bySubtype<ButtonStyleButton>(),
  ),
);

Future<void> _dokun(WidgetTester tester, Finder hedef) async {
  await tester.tap(hedef);
  await tester.pump();
}

Future<void> _gonder(WidgetTester tester, List<String> ekler) async {
  for (final ek in ekler) {
    await _dokun(tester, _kart(ek));
  }
  await _dokun(tester, _dugme(UiMetinleri.gonder));
  await tester.pumpAndSettle();
}

Finder _onizlemede(String metin) => find.descendant(
  of: find.byType(OnizlemeKutulari),
  matching: find.text(metin),
);

Color? _renk(WidgetTester tester, String metin) =>
    tester.widget<Text>(find.text(metin)).style?.color;

/// Üstteki panelden bağımsız sınama: oyun katmanı (yığının ilk çocuğu)
/// [hedef]in merkezine gelen dokunuşu hedefe ulaştırıyor mu?
bool _oyunKatmaniDokunusAlir(WidgetTester tester, Finder hedef) {
  final yigin = tester.renderObject<RenderStack>(
    find
        .ancestor(
          of: find.byKey(AnaEkran.oyunAlaniAnahtari),
          matching: find.byType(Stack),
        )
        .first,
  );
  final katman = yigin.firstChild!;
  final sonuc = BoxHitTestResult();
  katman.hitTest(
    sonuc,
    position: katman.globalToLocal(tester.getCenter(hedef)),
  );
  final hedefNesnesi = tester.renderObject(hedef);
  return sonuc.path.any((giris) => giris.target == hedefNesnesi);
}

/// Kaydırma yedeği devreye girmemiş ve Gönder/Temizle ekranın içinde olmalı.
void _kaydirmadanSigar(WidgetTester tester, double yukseklik) {
  expect(tester.takeException(), isNull);
  final kaydirma = tester.state<ScrollableState>(
    find
        .descendant(
          of: find.byKey(AnaEkran.oyunAlaniAnahtari),
          matching: find.byType(Scrollable),
        )
        .first,
  );
  expect(kaydirma.position.maxScrollExtent, 0);
  for (final metin in [UiMetinleri.gonder, UiMetinleri.temizle]) {
    expect(tester.getRect(_dugme(metin)).bottom, lessThanOrEqualTo(yukseklik));
  }
}

void main() {
  testWidgets('açılışta skor satırı, kök, yer tutucular ve kartlar görünür', (
    tester,
  ) async {
    await _ac(tester);

    expect(find.text(UiMetinleri.puan(0)), findsOneWidget);
    expect(
      find.text(UiMetinleri.kalan(OyunKurallari.hamleSiniri)),
      findsOneWidget,
    );
    expect(find.text(UiMetinleri.kokIlerlemesi(0, 3)), findsOneWidget);
    expect(
      find.descendant(of: find.byType(KokKutusu), matching: find.text('göz')),
      findsOneWidget,
    );
    // Kök yalnızca bir kez yazılır.
    expect(find.text('göz'), findsOneWidget);
    expect(find.byType(KelimeSatiriGorunumu), findsNWidgets(3));
    expect(find.text(UiMetinleri.bosEk), findsNWidgets(6));
    expect(find.text(UiMetinleri.ekSayisi(2)), findsOneWidget);
    expect(find.byType(EkKarti), findsNWidgets(3));
    expect(find.text(UiMetinleri.oyunaBasla), findsOneWidget);
    expect(_etkin(tester, _dugme(UiMetinleri.gonder)), isFalse);
    expect(_etkin(tester, _dugme(UiMetinleri.temizle)), isFalse);
    expect(find.byType(TurSonuPaneli), findsNothing);
    expect(find.text(UiMetinleri.rekorKaydedilemeyecek), findsNothing);
    expect(find.textContaining('Bu turda bulunanlar'), findsNothing);
  });

  testWidgets('kart seçme önizlemeyi doldurur, temizle boşaltır', (
    tester,
  ) async {
    await _ac(tester);

    await _dokun(tester, _kart('lük'));

    expect(_onizlemede('lük'), findsOneWidget);
    expect(_onizlemede(UiMetinleri.secimSayaci(1, 3)), findsOneWidget);
    expect(_etkin(tester, _dugme(UiMetinleri.gonder)), isTrue);

    await _dokun(tester, _dugme(UiMetinleri.temizle));

    expect(_onizlemede('lük'), findsNothing);
    expect(_onizlemede(UiMetinleri.secimSayaci(0, 3)), findsOneWidget);
  });

  testWidgets('4. kart eklenemez: tüm kartlar pasifleşir', (tester) async {
    final vm = await _ac(tester);
    for (final ek in ['lük', 'cü', 'ler']) {
      await _dokun(tester, _kart(ek));
    }

    for (final ek in vm.kartlar) {
      expect(_kartEtkin(tester, ek), isFalse);
    }
    await _dokun(tester, _kart('lük'));

    expect(vm.secilenEkler, ['lük', 'cü', 'ler']);
    expect(_onizlemede(UiMetinleri.secimSayaci(3, 3)), findsOneWidget);
    expect(vm.kalanHamle, OyunKurallari.hamleSiniri);
  });

  testWidgets('gönderim sonrası mesaj rengi sonuca göre değişir', (
    tester,
  ) async {
    await _ac(tester);
    expect(_renk(tester, UiMetinleri.oyunaBasla), Renkler.metin);

    await _gonder(tester, ['lük']);
    expect(_renk(tester, UiMetinleri.gecerliKelime(2)), Renkler.bulundu);
    expect(find.text(UiMetinleri.bulunduSatiri('gözlük')), findsOneWidget);

    await _gonder(tester, ['lük']);
    expect(_renk(tester, UiMetinleri.zatenBulundu), Renkler.warn);

    await _gonder(tester, ['cü']);
    expect(_renk(tester, UiMetinleri.gecersizKelime), Renkler.warn);
  });

  testWidgets('az hamle kalınca kalan metni uyarı rengine döner', (
    tester,
  ) async {
    await _ac(tester);
    expect(
      _renk(tester, UiMetinleri.kalan(OyunKurallari.hamleSiniri)),
      Renkler.metin,
    );

    for (var i = 0; i < OyunKurallari.hamleSiniri - 3; i++) {
      await _gonder(tester, ['cü']);
    }

    expect(_renk(tester, UiMetinleri.kalan(3)), Renkler.warn);
  });

  testWidgets('tur bitince panel üstte çıkar ve yeni oyun başlatır', (
    tester,
  ) async {
    final vm = await _ac(tester);
    final alttakiler = [
      _kart('lük'),
      _dugme(UiMetinleri.gonder),
      _dugme(UiMetinleri.temizle),
    ];
    // Sınama yönteminin kendisi: panel yokken dokunuş hedefe ulaşır.
    for (final hedef in alttakiler) {
      expect(_oyunKatmaniDokunusAlir(tester, hedef), isTrue);
    }
    await _gonder(tester, ['lük']);
    for (var i = 1; i < OyunKurallari.hamleSiniri; i++) {
      await _gonder(tester, ['cü']);
    }

    expect(find.byType(TurSonuPaneli), findsOneWidget);
    expect(find.text(UiMetinleri.turBitti), findsOneWidget);
    expect(find.text(UiMetinleri.turSkoru(2)), findsOneWidget);
    expect(find.text(UiMetinleri.yuksekSkor(4)), findsOneWidget);
    // Alttaki oyun alanı, panel örtmese de dokunuş almaz.
    for (final hedef in alttakiler) {
      expect(_oyunKatmaniDokunusAlir(tester, hedef), isFalse);
    }

    await _dokun(tester, _dugme(UiMetinleri.yeniOyun));

    expect(find.byType(TurSonuPaneli), findsNothing);
    expect(find.text(UiMetinleri.yeniOyunBasladi), findsOneWidget);
    expect(vm.kalanHamle, OyunKurallari.hamleSiniri);
  });

  testWidgets('bulunanlar bölümü açık başlar, başlığa dokununca daralır', (
    tester,
  ) async {
    await _ac(tester, veri: OrnekVeri.gozVeEl());
    await _gonder(tester, ['lük']);
    await _gonder(tester, ['lük', 'cü']);
    await _gonder(tester, ['lük', 'cü', 'ler']);
    final satirlar = find.descendant(
      of: find.byType(BulunanlarBolumu),
      matching: find.byType(KelimeSatiriGorunumu),
    );

    expect(satirlar, findsWidgets);
    expect(
      find.descendant(of: satirlar, matching: find.text('göz')),
      findsWidgets,
    );

    await _dokun(tester, find.text(UiMetinleri.bulunanlarBasligi(true, 3)));
    expect(satirlar, findsNothing);

    await _dokun(tester, find.text(UiMetinleri.bulunanlarBasligi(false, 3)));
    expect(satirlar, findsWidgets);
  });

  /// İlk kökün üç kelimesini bulur; "bulunanlar" bölümü ortaya çıkar.
  Future<OyunViewModel> kokDegistir(WidgetTester tester, Size boyut) async {
    final vm = await _ac(tester, veri: OrnekVeri.ikiDoluKok(), boyut: boyut);
    await _gonder(tester, ['lük']);
    await _gonder(tester, ['lük', 'cü']);
    await _gonder(tester, ['lük', 'cü', 'ler']);
    return vm;
  }

  final listeSatirlari = find.descendant(
    of: find.byType(BulunanlarBolumu),
    matching: find.byType(KelimeSatiriGorunumu),
  );

  testWidgets('listeye yer yoksa başlık kapalı görünür ve açılmaz', (
    tester,
  ) async {
    final vm = await kokDegistir(tester, const Size(360, 540));

    expect(listeSatirlari, findsNothing);
    expect(find.text(UiMetinleri.bulunanlarBasligi(true, 3)), findsNothing);
    final kapali = find.text(UiMetinleri.bulunanlarBasligi(false, 3));
    expect(kapali, findsOneWidget);

    await tester.tap(kapali, warnIfMissed: false);
    await tester.pump();

    expect(kapali, findsOneWidget);
    expect(listeSatirlari, findsNothing);
    // Kullanıcının tercihi değişmez; yer açılınca liste yine görünür.
    expect(vm.bulunanlarAcikMi, isTrue);
  });

  testWidgets('yalnız dar yerleşimde sığan liste kapatılıp yeniden açılır', (
    tester,
  ) async {
    await kokDegistir(tester, const Size(360, 570));
    expect(listeSatirlari, findsWidgets);

    await _dokun(tester, find.text(UiMetinleri.bulunanlarBasligi(true, 3)));
    expect(listeSatirlari, findsNothing);

    await _dokun(tester, find.text(UiMetinleri.bulunanlarBasligi(false, 3)));
    expect(listeSatirlari, findsWidgets);
  });

  /// Üç kökü bitirir: listede 9 kelime olur.
  Future<void> dokuzKelime(
    WidgetTester tester, {
    Size boyut = const Size(360, 800),
    double yaziOlcegi = 1,
  }) async {
    tester.platformDispatcher.textScaleFactorTestValue = yaziOlcegi;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await _ac(
      tester,
      veri: OrnekVeri.dortDoluKok(),
      boyut: boyut,
      bosluk: const FakeViewPadding(top: 24, bottom: 48),
    );
    for (var kok = 0; kok < 3; kok++) {
      for (final ekler in const [
        ['lük'],
        ['lük', 'cü'],
        ['lük', 'cü', 'ler'],
      ]) {
        // Büyütülmüş yazıda oyun alanı kaydırılabilir.
        await tester.ensureVisible(_dugme(UiMetinleri.gonder));
        await tester.pump();
        await _gonder(tester, ekler);
      }
    }
  }

  final liste = find.descendant(
    of: find.byType(BulunanlarBolumu),
    matching: find.byType(ListView),
  );

  /// Görünen her satır görünüm alanının tam içinde ve yükseklik, satır ile
  /// ayracın tam katı olmalı. Görünen satır sayısını döndürür.
  int tamSatirlar(WidgetTester tester) {
    final alan = tester.getRect(liste);
    final adet = listeSatirlari.evaluate().length;
    final kutular = [
      for (var i = 0; i < adet; i++)
        tester.getRect(
          find
              .ancestor(
                of: listeSatirlari.at(i),
                matching: find.byType(SizedBox),
              )
              .first,
        ),
    ];
    for (final kutu in kutular) {
      expect(kutu.top, greaterThanOrEqualTo(alan.top - 0.01));
      expect(kutu.bottom, lessThanOrEqualTo(alan.bottom + 0.01));
    }
    final satir = kutular.first.height;
    expect(
      alan.height,
      closeTo(adet * satir + (adet - 1) * Olculer.bosluk4, 0.01),
    );
    expect(kutular.first.top, closeTo(alan.top, 0.01));
    expect(kutular.last.bottom, closeTo(alan.bottom, 0.01));
    return adet;
  }

  for (final (olcek, boyut) in const [
    (1.0, Size(360, 800)),
    (1.3, Size(360, 800)),
    (2.0, Size(360, 1100)),
  ]) {
    testWidgets('liste satır kesmez, kaydırınca da (yazı $olcek)', (
      tester,
    ) async {
      await dokuzKelime(tester, boyut: boyut, yaziOlcegi: olcek);

      final adet = tamSatirlar(tester);
      expect(adet, lessThan(9));
      // Kalan alan kullanılır: altta bir satır daha sığacak yer kalmaz.
      final satir = tester.getSize(listeSatirlari.first).height;
      final artan =
          tester.getRect(find.byType(BulunanlarBolumu)).bottom -
          tester.getRect(liste).bottom;
      expect(artan, lessThan(satir + Olculer.bosluk4));

      // Satır arasında bırakılan kaydırma satır sınırına oturur.
      await tester.drag(liste, const Offset(0, -55));
      await tester.pumpAndSettle();
      tamSatirlar(tester);

      await tester.fling(liste, const Offset(0, -600), 2000);
      await tester.pumpAndSettle();
      tamSatirlar(tester);
      final konum = tester
          .state<ScrollableState>(
            find.descendant(of: liste, matching: find.byType(Scrollable)),
          )
          .position;
      expect(konum.pixels, konum.maxScrollExtent);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('360x800: listede en az 5 kelime tam görünür', (tester) async {
    await dokuzKelime(tester);

    expect(tamSatirlar(tester), greaterThanOrEqualTo(5));
  });

  final perde = find.byWidgetPredicate(
    (widget) => widget is ColoredBox && widget.color == Renkler.perde,
  );
  final panelKarti = find.byKey(TurSonuPaneli.kartAnahtari);

  Future<void> turuBitir(WidgetTester tester) async {
    for (var i = 0; i < OyunKurallari.hamleSiniri; i++) {
      await tester.ensureVisible(_dugme(UiMetinleri.gonder));
      await tester.pump();
      await _gonder(tester, ['cü']);
    }
  }

  testWidgets('tur sonu paneli ortada küçük karttır, perde gövdeyi kaplar', (
    tester,
  ) async {
    await _ac(
      tester,
      rekorKalici: false,
      bosluk: const FakeViewPadding(top: 24, bottom: 48),
    );
    expect(perde, findsNothing);

    await turuBitir(tester);

    const govde = Rect.fromLTRB(0, 24, 360, 752);
    expect(tester.getRect(perde), govde);
    expect(Renkler.perde.a, inExclusiveRange(0, 1));
    final kart = tester.getRect(panelKarti);
    expect(kart.width, lessThan(govde.width));
    expect(kart.height, lessThan(govde.height / 2));
    expect(kart.center.dx, closeTo(govde.center.dx, 0.5));
    expect(kart.center.dy, closeTo(govde.center.dy, 0.5));
    // Oyun perdenin arkasında çizilmeye devam eder.
    expect(find.byType(KokKutusu), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(AnaEkran.oyunAlaniAnahtari),
        matching: find.byType(TurSonuPaneli),
      ),
      findsNothing,
    );
  });

  testWidgets('küçük ekran ve büyük yazıda panel kartı içinden kaydırılır', (
    tester,
  ) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await _ac(tester, boyut: const Size(320, 320));

    await turuBitir(tester);

    expect(tester.takeException(), isNull);
    final kart = tester.getRect(panelKarti);
    expect(kart.top, greaterThanOrEqualTo(0));
    expect(kart.bottom, lessThanOrEqualTo(320));
    final konum = tester
        .state<ScrollableState>(
          find.descendant(of: panelKarti, matching: find.byType(Scrollable)),
        )
        .position;
    expect(konum.maxScrollExtent, greaterThan(0));
    await tester.ensureVisible(_dugme(UiMetinleri.yeniOyun));
    await tester.pump();
    await _dokun(tester, _dugme(UiMetinleri.yeniOyun));
    expect(find.byType(TurSonuPaneli), findsNothing);
  });

  testWidgets('kalıcı depo yoksa engellemeyen bilgi satırı görünür', (
    tester,
  ) async {
    final vm = await _ac(tester, rekorKalici: false);

    final bilgi = find.text(UiMetinleri.rekorKaydedilemeyecek);
    expect(bilgi, findsOneWidget);
    expect(
      tester.getRect(bilgi).bottom,
      lessThan(tester.getRect(find.byType(KokKutusu)).top),
    );
    await _dokun(tester, _kart('lük'));
    expect(vm.secilenEkler, ['lük']);
  });

  testWidgets('veri yüklenemezse mesaj kesilmeden görünür', (tester) async {
    await _ac(
      tester,
      yuklemeHatasi: Exception('okunamadı'),
      boyut: const Size(320, 568),
    );

    final mesaj = find.text(UiMetinleri.veriYuklenemedi);
    expect(mesaj, findsOneWidget);
    expect(tester.widget<Text>(mesaj).maxLines, isNull);
    expect(find.byType(EkKarti), findsNothing);
    expect(tester.takeException(), isNull);
  });

  for (final (ad, boyut, bosluk) in const [
    ('360x800', Size(360, 800), FakeViewPadding(top: 24, bottom: 48)),
    ('360x640', Size(360, 640), FakeViewPadding(top: 24, bottom: 48)),
    ('320x568', Size(320, 568), FakeViewPadding(top: 20)),
  ]) {
    testWidgets('$ad: Gönder/Temizle kaydırmadan sığar, taşma yok', (
      tester,
    ) async {
      await _ac(
        tester,
        veri: OrnekVeri.ikiDoluKok(),
        rekorKalici: false,
        boyut: boyut,
        bosluk: bosluk,
      );
      final yukseklik = boyut.height - bosluk.bottom;
      _kaydirmadanSigar(tester, yukseklik);

      await _gonder(tester, ['lük']);
      await _gonder(tester, ['lük', 'cü']);
      await _gonder(tester, ['lük', 'cü', 'ler']);

      // Kök değişti: bulunanlar bölümü de ekranda.
      expect(find.byType(BulunanlarBolumu), findsOneWidget);
      _kaydirmadanSigar(tester, yukseklik);
    });
  }

  testWidgets('çok küçük ekranda taşma yerine oyun alanı kaydırılır', (
    tester,
  ) async {
    await _ac(tester, boyut: const Size(320, 360));

    expect(tester.takeException(), isNull);
    await tester.ensureVisible(_dugme(UiMetinleri.gonder));
    await tester.pump();
    expect(
      tester.getRect(_dugme(UiMetinleri.gonder)).bottom,
      lessThanOrEqualTo(360),
    );
  });

  testWidgets('sekiz kart iki satıra dizilir', (tester) async {
    const ekler = ['a', 'b', 'c', 'd', 'e', 'f', 'g', 'h'];
    await _ac(
      tester,
      veri: KelimeVerisi(
        const ['ev'],
        ekler,
        [
          for (final ek in ekler) KelimeKaydi('ev$ek', 'ev', [ek]),
        ],
      ),
    );

    expect(tester.getTopLeft(_kart('e')).dx, tester.getTopLeft(_kart('a')).dx);
    expect(
      tester.getTopLeft(_kart('e')).dy,
      greaterThan(tester.getTopLeft(_kart('a')).dy),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('basılı kart küçülür', (tester) async {
    await _ac(tester);
    AnimatedScale olcek() => tester.widget<AnimatedScale>(
      find.descendant(of: _kart('lük'), matching: find.byType(AnimatedScale)),
    );
    expect(olcek().scale, 1);

    final basis = await tester.startGesture(tester.getCenter(_kart('lük')));
    await tester.pump(const Duration(milliseconds: 200));
    expect(olcek().scale, lessThan(1));

    await basis.up();
    await tester.pumpAndSettle();
    expect(olcek().scale, 1);
  });
}
