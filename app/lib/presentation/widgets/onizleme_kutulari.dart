import 'package:material_ui/material_ui.dart';

import '../models/ek_kutusu.dart';
import '../tema/olculer.dart';
import '../tema/renkler.dart';
import '../tema/uygulama_temasi.dart';
import 'kesik_cerceve.dart';

/// Seçilen kartların sabit yuvaları ve sayaç.
class OnizlemeKutulari extends StatelessWidget {
  const OnizlemeKutulari({
    super.key,
    required this.yuvalar,
    required this.sayac,
  });

  final List<EkKutusu> yuvalar;
  final String sayac;

  @override
  Widget build(BuildContext context) => Row(
    spacing: Olculer.bosluk8,
    children: [
      for (final yuva in yuvalar) _Yuva(yuva),
      Text(sayac, style: Yazilar.yardimci),
    ],
  );
}

class _Yuva extends StatelessWidget {
  const _Yuva(this.yuva);

  final EkKutusu yuva;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: Olculer.yuvaGenisligi,
    height: Olculer.yuvaYuksekligi,
    child: yuva.bos
        ? const KesikCerceve()
        : DecoratedBox(
            decoration: BoxDecoration(
              color: Renkler.kartMor,
              borderRadius: BorderRadius.circular(Olculer.kutuKose),
            ),
            child: Center(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(yuva.metin, style: Yazilar.kart),
              ),
            ),
          ),
  );
}
