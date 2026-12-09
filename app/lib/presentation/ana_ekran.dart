import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'metinler/ui_metinleri.dart';
import 'tema/olculer.dart';
import 'tema/renkler.dart';
import 'tema/uygulama_temasi.dart';
import 'view_models/oyun_view_model.dart';
import 'widgets/bilgi_satiri.dart';
import 'widgets/oyun_alani.dart';
import 'widgets/tur_sonu_paneli.dart';

/// Oyun ekranı: [OyunViewModel]'i dinler ve kullanıcı olaylarını ona iletir.
class AnaEkran extends StatelessWidget {
  const AnaEkran({super.key});

  static const Key oyunAlaniAnahtari = ValueKey('oyunAlani');

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<OyunViewModel>();
    // Üst çubuk yok; açık zeminde durum çubuğu simgeleri koyu olmalı.
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        body: SafeArea(
          // Perde, kenar boşlukları dahil gövdenin tamamını örter.
          child: Stack(
            fit: StackFit.expand,
            children: [
              // Geniş pencerede içerik tek, ortalanmış sütunda kalır; perde ve
              // tur sonu paneli sütunun dışında, gövdenin tamamını örter.
              Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: Olculer.icerikEnFazlaGenislik,
                  ),
                  child: Column(
                    children: [
                      if (!vm.rekorKalici)
                        const BilgiSatiri(
                          metin: UiMetinleri.rekorKaydedilemeyecek,
                        ),
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(
                            Olculer.bosluk16,
                            Olculer.bosluk8,
                            Olculer.bosluk16,
                            Olculer.bosluk16,
                          ),
                          child: vm.hazir ? _oyun(vm) : _hazirDegil(vm),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              if (vm.hazir && vm.turBitti)
                TurSonuPaneli(
                  turSkoru: vm.toplamSkor,
                  yuksekSkor: vm.yuksekSkor,
                  onYeniOyun: vm.yeniOyunBaslatilabilirMi ? vm.yeniOyun : null,
                ),
            ],
          ),
        ),
      ),
    );
  }

  /// Tur bitince oyun görünür kalır ama dokunuş ve semantik almaz.
  Widget _oyun(OyunViewModel vm) => AbsorbPointer(
    absorbing: vm.turBitti,
    child: ExcludeSemantics(
      excluding: vm.turBitti,
      child: OyunAlani(key: oyunAlaniAnahtari, viewModel: vm),
    ),
  );

  /// Yükleme sürerken boş; yükleme hatasında mesajın tamamı görünür.
  Widget _hazirDegil(OyunViewModel vm) => Center(
    child: Text(
      vm.mesaj,
      textAlign: TextAlign.center,
      style: Yazilar.mesaj.copyWith(color: Renkler.mesaj(vm.mesajRengi)),
    ),
  );
}
