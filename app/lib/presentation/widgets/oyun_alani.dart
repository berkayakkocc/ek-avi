import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../tema/olculer.dart';
import '../view_models/oyun_view_model.dart';
import 'bulunanlar_bolumu.dart';
import 'eylem_dugmeleri.dart';
import 'kart_izgarasi.dart';
import 'kelime_satiri_gorunumu.dart';
import 'kok_kutusu.dart';
import 'mesaj_satiri.dart';
import 'onizleme_kutulari.dart';
import 'skor_satiri.dart';

/// Oyun bölümlerinin dikey yerleşimi. Yer azalırsa kelime satırları ve
/// önizleme daralır; yine sığmazsa taşmak yerine kaydırılır.
class OyunAlani extends StatelessWidget {
  const OyunAlani({super.key, required this.viewModel});

  final OyunViewModel viewModel;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, kisit) {
      final dar =
          _gerekliYukseklik(
            dar: false,
            bosluk: Olculer.bosluk8,
            listeYuksekligi: Olculer.bulunanListeEnAz,
          ) >
          kisit.maxHeight;
      // Dar yerleşim de sığmazsa bölüm araları sıkışır.
      final sikisik =
          _gerekliYukseklik(
            dar: dar,
            bosluk: Olculer.bosluk8,
            listeYuksekligi: 0,
          ) >
          kisit.maxHeight;
      final bosluk = sikisik ? Olculer.bosluk4 : Olculer.bosluk8;
      final enAz = _gerekliYukseklik(
        dar: dar,
        bosluk: bosluk,
        listeYuksekligi: 0,
      );
      return SingleChildScrollView(
        child: SizedBox(
          height: max(kisit.maxHeight, enAz),
          child: _bolumler(dar: dar, bosluk: bosluk),
        ),
      );
    },
  );

  static double _satirYuksekligi(bool dar) =>
      dar ? Olculer.kelimeSatiriDarYukseklik : Olculer.kelimeSatiriYuksekligi;

  static double _onizlemeYuksekligi(bool dar) =>
      dar ? Olculer.onizlemeDarYukseklik : Olculer.onizlemeYuksekligi;

  /// [listeYuksekligi] sıfırsa bulunanlar bölümünde yalnız başlık sayılır.
  double _gerekliYukseklik({
    required bool dar,
    required double bosluk,
    required double listeYuksekligi,
  }) {
    final vm = viewModel;
    final satirSayisi =
        vm.bulunanKelimeler.length + vm.kalanKelimeYerTutuculari.length;
    final bolumler = [
      Olculer.skorYuksekligi,
      Olculer.kokYuksekligi,
      satirSayisi * _satirYuksekligi(dar) +
          max(satirSayisi - 1, 0) * Olculer.bosluk4,
      Olculer.mesajYuksekligi,
      _onizlemeYuksekligi(dar),
      KartIzgarasi.yukseklik(vm.kartOgeleri),
      Olculer.dugmeYuksekligi,
      if (vm.bulunanlarVar)
        Olculer.bulunanBaslikYuksekligi +
            (vm.bulunanlarAcikMi && listeYuksekligi > 0
                ? Olculer.bosluk4 + listeYuksekligi
                : 0),
    ];
    return bolumler.fold<double>(0, (toplam, y) => toplam + y) +
        (bolumler.length - 1) * bosluk;
  }

  Widget _bolumler({required bool dar, required double bosluk}) {
    final vm = viewModel;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: bosluk,
      children: [
        SkorSatiri(
          puan: vm.puanMetni,
          kalan: vm.kalanMetni,
          ilerleme: vm.kokIlerlemesi,
          kalanUyari: vm.kalanHamleUyari,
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
                height: _satirYuksekligi(dar),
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
              acik: vm.bulunanlarAcikMi,
              satirlar: vm.oncekiKoklerinKelimeleri,
              onDegistir: vm.bulunanlariDegistir,
            ),
          ),
      ],
    );
  }
}
