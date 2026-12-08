import 'package:material_ui/material_ui.dart';

import '../metinler/ui_metinleri.dart';
import '../tema/olculer.dart';
import '../tema/renkler.dart';
import '../tema/uygulama_temasi.dart';
import 'pasif_soluk.dart';

/// Tur bitince oyun alanının üzerine çıkan panel.
class TurSonuPaneli extends StatelessWidget {
  const TurSonuPaneli({
    super.key,
    required this.turSkoru,
    required this.yuksekSkor,
    required this.onYeniOyun,
  });

  final int turSkoru;
  final int yuksekSkor;
  final VoidCallback? onYeniOyun;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(Olculer.panelIcBosluk),
    decoration: BoxDecoration(
      color: Renkler.surface,
      border: Border.all(
        color: Renkler.primary,
        width: Olculer.cerceveKalinligi,
      ),
      borderRadius: BorderRadius.circular(Olculer.buyukKose),
    ),
    child: Center(
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: Olculer.bosluk12,
          children: [
            const Text(
              UiMetinleri.turBitti,
              textAlign: TextAlign.center,
              style: Yazilar.panelBasligi,
            ),
            Text(
              UiMetinleri.turSkoru(turSkoru),
              textAlign: TextAlign.center,
              style: Yazilar.panelMetni,
            ),
            Text(
              UiMetinleri.yuksekSkor(yuksekSkor),
              textAlign: TextAlign.center,
              style: Yazilar.panelMetni,
            ),
            PasifSoluk(
              etkin: onYeniOyun != null,
              child: FilledButton(
                onPressed: onYeniOyun,
                child: const Text(UiMetinleri.yeniOyun),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
