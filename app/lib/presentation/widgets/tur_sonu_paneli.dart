import 'package:material_ui/material_ui.dart';

import '../metinler/ui_metinleri.dart';
import '../tema/olculer.dart';
import '../tema/renkler.dart';
import '../tema/uygulama_temasi.dart';
import 'pasif_soluk.dart';

/// Tur bitince ekranı perdeleyip ortada içeriği kadar yer kaplayan kart.
class TurSonuPaneli extends StatelessWidget {
  const TurSonuPaneli({
    super.key,
    required this.turSkoru,
    required this.yuksekSkor,
    required this.onYeniOyun,
  });

  static const Key kartAnahtari = ValueKey('turSonuKarti');

  final int turSkoru;
  final int yuksekSkor;
  final VoidCallback? onYeniOyun;

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: Renkler.perde,
    child: Padding(
      padding: const EdgeInsets.all(Olculer.bosluk16),
      child: Center(child: _kart()),
    ),
  );

  Widget _kart() => Container(
    key: kartAnahtari,
    constraints: const BoxConstraints(
      minWidth: Olculer.panelEnAzGenislik,
      maxWidth: Olculer.panelEnFazlaGenislik,
    ),
    decoration: BoxDecoration(
      color: Renkler.surface,
      border: Border.all(
        color: Renkler.primary,
        width: Olculer.cerceveKalinligi,
      ),
      borderRadius: BorderRadius.circular(Olculer.buyukKose),
    ),
    child: SingleChildScrollView(
      padding: const EdgeInsets.all(Olculer.panelIcBosluk),
      child: IntrinsicWidth(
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
