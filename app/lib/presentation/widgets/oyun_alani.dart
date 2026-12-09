import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../metinler/ui_metinleri.dart';
import '../tema/olculer.dart';
import '../view_models/oyun_view_model.dart';
import 'bulunanlar_bolumu.dart';
import 'eylem_dugmeleri.dart';
import 'kart_izgarasi.dart';
import 'kelime_kutusu.dart';
import 'kelime_satiri_gorunumu.dart';
import 'kok_kutusu.dart';
import 'mesaj_satiri.dart';
import 'nasil_oynanir_diyalogu.dart';
import 'onizleme_kutulari.dart';
import 'skor_satiri.dart';
import 'yardim_dugmesi.dart';

/// Oyun bölümlerinin dikey yerleşimi. Yer azalırsa kelime satırları ve
/// önizleme daralır; yine sığmazsa taşmak yerine kaydırılır.
class OyunAlani extends StatelessWidget {
  const OyunAlani({super.key, required this.viewModel});

  final OyunViewModel viewModel;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, kisit) {
      final vm = viewModel;
      final satirTabani = KelimeKutusu.yukseklik(context);
      final kok = KokKutusu.yukseklik(context);
      final mesaj = MesajSatiri.yukseklik(context, vm.mesaj, kisit.maxWidth);
      final baslik = BulunanlarBolumu.baslikYuksekligi(context);
      final listeEnAz = BulunanlarBolumu.listeEnAz(context);

      double satirYuksekligi(bool dar) => max(
        dar ? Olculer.kelimeSatiriDarYukseklik : Olculer.kelimeSatiriYuksekligi,
        satirTabani,
      );

      /// [liste] sıfırsa bulunanlar bölümünde yalnız başlık sayılır.
      double gerekli({
        required bool dar,
        required double bosluk,
        required double liste,
      }) {
        final satirSayisi =
            vm.bulunanKelimeler.length + vm.kalanKelimeYerTutuculari.length;
        final bolumler = [
          Olculer.skorYuksekligi,
          kok,
          satirSayisi * satirYuksekligi(dar) +
              max(satirSayisi - 1, 0) * Olculer.bosluk4,
          mesaj,
          _onizlemeYuksekligi(dar),
          KartIzgarasi.yukseklik(vm.kartOgeleri),
          Olculer.dugmeYuksekligi,
          if (vm.bulunanlarVar)
            baslik + (liste > 0 ? Olculer.bosluk4 + liste : 0),
        ];
        return bolumler.fold<double>(0, (toplam, y) => toplam + y) +
            (bolumler.length - 1) * bosluk;
      }

      bool darMi({required bool listeAcik}) =>
          gerekli(
            dar: false,
            bosluk: Olculer.bosluk8,
            liste: listeAcik ? listeEnAz : 0,
          ) >
          kisit.maxHeight;
      // Dar yerleşim de sığmazsa bölüm araları sıkışır.
      double boslukSec(bool dar) =>
          gerekli(dar: dar, bosluk: Olculer.bosluk8, liste: 0) > kisit.maxHeight
          ? Olculer.bosluk4
          : Olculer.bosluk8;

      final dar = darMi(listeAcik: vm.bulunanlarAcikMi);
      final bosluk = boslukSec(dar);
      // Liste kapalıyken de "açılırsa sığar mı" sorusu açık yerleşimle sorulur.
      final acikDar = darMi(listeAcik: true);
      final listeSigar =
          gerekli(dar: acikDar, bosluk: boslukSec(acikDar), liste: listeEnAz) <=
          kisit.maxHeight;
      return SingleChildScrollView(
        child: SizedBox(
          height: max(
            kisit.maxHeight,
            gerekli(dar: dar, bosluk: bosluk, liste: 0),
          ),
          child: _bolumler(
            context,
            dar: dar,
            bosluk: bosluk,
            satirYuksekligi: satirYuksekligi(dar),
            listeSigar: listeSigar,
          ),
        ),
      );
    },
  );

  static double _onizlemeYuksekligi(bool dar) =>
      dar ? Olculer.onizlemeDarYukseklik : Olculer.onizlemeYuksekligi;

  Widget _bolumler(
    BuildContext context, {
    required bool dar,
    required double bosluk,
    required double satirYuksekligi,
    required bool listeSigar,
  }) {
    final vm = viewModel;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: bosluk,
      children: [
        Row(
          spacing: Olculer.bosluk8,
          children: [
            Expanded(
              child: SkorSatiri(
                puan: vm.puanMetni,
                kalan: vm.kalanMetni,
                ilerleme: vm.kokIlerlemesi,
                rekor: vm.rekorMetni,
                kalanUyari: vm.kalanHamleUyari,
              ),
            ),
            YardimDugmesi(
              onBasildi: () => NasilOynanirDiyalogu.goster(
                context,
                vm.nasilOynanirMaddeleri,
              ),
            ),
          ],
        ),
        KokKutusu(kok: vm.kok),
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: Olculer.bosluk4,
          children: [
            for (final satir in [
              ...vm.bulunanKelimeler,
              ...vm.kalanKelimeYerTutuculari,
            ])
              SizedBox(
                height: satirYuksekligi,
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: KelimeSatiriGorunumu(satir: satir, kokGoster: false),
                ),
              ),
          ],
        ),
        MesajSatiri(mesaj: vm.mesaj, renk: vm.mesajRengi),
        SizedBox(
          height: _onizlemeYuksekligi(dar),
          child: OnizlemeKutulari(yuvalar: vm.yuvalar, sayac: vm.secimSayaci),
        ),
        KartIzgarasi(
          kartlar: vm.kartOgeleri,
          sutunSayisi: OyunViewModel.kartSutunSayisi,
          onSec: vm.kartEklenebilirMi ? vm.kartSec : null,
        ),
        EylemDugmeleri(
          onGonder: vm.gonderilebilirMi ? vm.gonder : null,
          onTemizle: vm.temizlenebilirMi ? vm.temizle : null,
        ),
        if (vm.bulunanlarVar)
          Expanded(
            child: BulunanlarBolumu(
              baslik: vm.bulunanlarBasligi,
              kapaliBaslik: UiMetinleri.bulunanlarBasligi(
                false,
                vm.oncekiKoklerinKelimeleri.length,
              ),
              acik: vm.bulunanlarAcikMi,
              acilabilir: listeSigar,
              satirlar: vm.oncekiKoklerinKelimeleri,
              onDegistir: vm.bulunanlariDegistir,
            ),
          ),
      ],
    );
  }
}
