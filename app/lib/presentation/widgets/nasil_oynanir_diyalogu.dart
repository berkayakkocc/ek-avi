import 'package:material_ui/material_ui.dart';

import '../metinler/ui_metinleri.dart';

/// "Nasıl oynanır" kuralları diyaloğu. Metin sığmazsa diyalog içinde kayar;
/// Kapat düğmesi her zaman görünür kalır.
abstract final class NasilOynanirDiyalogu {
  static Future<void> goster(BuildContext context, String metin) =>
      showDialog<void>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          scrollable: true,
          title: const Text(UiMetinleri.nasilOynanirBasligi),
          content: Text(metin),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text(UiMetinleri.kapat),
            ),
          ],
        ),
      );
}
