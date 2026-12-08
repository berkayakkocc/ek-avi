import 'package:material_ui/material_ui.dart';

import 'metinler/ui_metinleri.dart';

/// Şimdilik yalnızca başlığı gösteren boş ekran.
class AnaEkran extends StatelessWidget {
  const AnaEkran({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(body: Center(child: Text(UiMetinleri.uygulamaAdi)));
  }
}
