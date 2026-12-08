import 'package:material_ui/material_ui.dart';

import '../models/kart_ogesi.dart';
import '../tema/olculer.dart';
import 'ek_karti.dart';

/// Ek kartlarını eşit sütunlu ızgaraya dizer; konumu [KartOgesi] belirler.
class KartIzgarasi extends StatelessWidget {
  const KartIzgarasi({
    super.key,
    required this.kartlar,
    required this.sutunSayisi,
    required this.onSec,
  });

  final List<KartOgesi> kartlar;
  final int sutunSayisi;

  /// null ise tüm kartlar pasiftir.
  final ValueChanged<String>? onSec;

  static int _satirSayisi(List<KartOgesi> kartlar) =>
      kartlar.isEmpty ? 0 : kartlar.last.satir + 1;

  /// Izgaranın kaplayacağı yükseklik; ekran yerleşimi bununla hesaplanır.
  static double yukseklik(List<KartOgesi> kartlar) {
    final satir = _satirSayisi(kartlar);
    return satir == 0
        ? 0
        : satir * Olculer.dugmeYuksekligi + (satir - 1) * Olculer.bosluk8;
  }

  @override
  Widget build(BuildContext context) => Column(
    spacing: Olculer.bosluk8,
    children: [
      for (var satir = 0; satir < _satirSayisi(kartlar); satir++)
        Row(
          spacing: Olculer.bosluk8,
          children: [
            for (var sutun = 0; sutun < sutunSayisi; sutun++)
              Expanded(child: _hucre(satir, sutun)),
          ],
        ),
    ],
  );

  Widget _hucre(int satir, int sutun) {
    for (final kart in kartlar) {
      if (kart.satir == satir && kart.sutun == sutun) {
        final sec = onSec;
        return EkKarti(
          metin: kart.metin,
          onSec: sec == null ? null : () => sec(kart.metin),
        );
      }
    }
    return const SizedBox.shrink();
  }
}
