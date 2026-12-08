import 'package:material_ui/material_ui.dart';

import '../tema/olculer.dart';
import '../tema/renkler.dart';
import '../tema/uygulama_temasi.dart';
import '../tema/yazi_olcegi.dart';

/// Kökün büyük yazıldığı tek yer.
class KokKutusu extends StatelessWidget {
  const KokKutusu({super.key, required this.kok});

  final String kok;

  static double yukseklik(BuildContext context) => YaziOlcegi.yukseklik(
    context,
    taban: Olculer.kokYuksekligi,
    yazi: Yazilar.kok,
  );

  @override
  Widget build(BuildContext context) => Container(
    height: yukseklik(context),
    alignment: Alignment.center,
    decoration: BoxDecoration(
      color: Renkler.primary,
      borderRadius: BorderRadius.circular(Olculer.buyukKose),
    ),
    child: FittedBox(
      fit: BoxFit.scaleDown,
      child: Text(kok, style: Yazilar.kok),
    ),
  );
}
