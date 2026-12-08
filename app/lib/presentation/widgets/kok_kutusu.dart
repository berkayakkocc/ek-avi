import 'package:material_ui/material_ui.dart';

import '../tema/olculer.dart';
import '../tema/renkler.dart';
import '../tema/uygulama_temasi.dart';

/// Kökün büyük yazıldığı tek yer.
class KokKutusu extends StatelessWidget {
  const KokKutusu({super.key, required this.kok});

  final String kok;

  @override
  Widget build(BuildContext context) => Container(
    height: Olculer.kokYuksekligi,
    alignment: Alignment.center,
    decoration: BoxDecoration(
      color: Renkler.primary,
      borderRadius: BorderRadius.circular(Olculer.buyukKose),
    ),
    child: Text(kok, style: Yazilar.kok),
  );
}
