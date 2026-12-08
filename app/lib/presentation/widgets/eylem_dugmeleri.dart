import 'package:material_ui/material_ui.dart';

import '../metinler/ui_metinleri.dart';
import '../tema/olculer.dart';
import 'pasif_soluk.dart';

/// Gönder (2 birim) ve Temizle (1 birim). null geri çağrı düğmeyi pasifler.
class EylemDugmeleri extends StatelessWidget {
  const EylemDugmeleri({
    super.key,
    required this.onGonder,
    required this.onTemizle,
  });

  final VoidCallback? onGonder;
  final VoidCallback? onTemizle;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: Olculer.dugmeYuksekligi,
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: Olculer.bosluk12,
      children: [
        Expanded(
          flex: 2,
          child: PasifSoluk(
            etkin: onGonder != null,
            child: FilledButton(
              onPressed: onGonder,
              child: const _DugmeMetni(UiMetinleri.gonder),
            ),
          ),
        ),
        Expanded(
          child: PasifSoluk(
            etkin: onTemizle != null,
            child: OutlinedButton(
              onPressed: onTemizle,
              child: const _DugmeMetni(UiMetinleri.temizle),
            ),
          ),
        ),
      ],
    ),
  );
}

class _DugmeMetni extends StatelessWidget {
  const _DugmeMetni(this.metin);

  final String metin;

  @override
  Widget build(BuildContext context) =>
      FittedBox(fit: BoxFit.scaleDown, child: Text(metin));
}
