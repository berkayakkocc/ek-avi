import 'package:material_ui/material_ui.dart';

import '../tema/olculer.dart';
import '../tema/renkler.dart';
import '../tema/uygulama_temasi.dart';

/// Ekranın üstünde, oyunu engellemeyen küçük bilgi satırı.
class BilgiSatiri extends StatelessWidget {
  const BilgiSatiri({super.key, required this.metin});

  final String metin;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    color: Renkler.surface,
    padding: const EdgeInsets.symmetric(
      horizontal: Olculer.bosluk16,
      vertical: Olculer.bosluk4,
    ),
    // Tek satırda kalır; oyun alanından yer çalmaz.
    child: FittedBox(
      fit: BoxFit.scaleDown,
      child: Text(metin, style: Yazilar.yardimci),
    ),
  );
}
