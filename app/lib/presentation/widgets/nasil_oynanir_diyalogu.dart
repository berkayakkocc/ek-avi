import 'package:material_ui/material_ui.dart';

import '../metinler/ui_metinleri.dart';
import '../tema/olculer.dart';
import '../tema/uygulama_temasi.dart';

/// "Nasıl oynanır" kuralları diyaloğu: her kural ayrı madde. Geniş ekranda
/// içerik sütunuyla aynı azami genişlikte ortada açılır. Maddeler sığmazsa
/// diyalog içinde kayar; Kapat düğmesi her zaman görünür kalır.
abstract final class NasilOynanirDiyalogu {
  static Future<void> goster(BuildContext context, List<String> maddeler) =>
      showDialog<void>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          constraints: const BoxConstraints(
            minWidth: Olculer.diyalogEnAzGenislik,
            maxWidth: Olculer.icerikEnFazlaGenislik,
          ),
          scrollable: true,
          title: const Text(UiMetinleri.nasilOynanirBasligi),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: Olculer.bosluk8,
            children: [for (final madde in maddeler) _Madde(madde)],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text(UiMetinleri.kapat),
            ),
          ],
        ),
      );
}

class _Madde extends StatelessWidget {
  const _Madde(this.metin);

  final String metin;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: Olculer.bosluk8,
    children: [
      // Ekran okuyucu her satırda ayrıca "madde" okumasın.
      const ExcludeSemantics(
        child: Text(UiMetinleri.maddeIsareti, style: Yazilar.mesaj),
      ),
      Expanded(child: Text(metin, style: Yazilar.mesaj)),
    ],
  );
}
