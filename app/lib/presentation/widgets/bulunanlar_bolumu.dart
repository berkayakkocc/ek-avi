import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../models/kelime_satiri.dart';
import '../tema/olculer.dart';
import '../tema/uygulama_temasi.dart';
import 'kelime_satiri_gorunumu.dart';

/// Açılıp kapanan "Bu turda bulunanlar" listesi; kalan yere göre küçülür.
class BulunanlarBolumu extends StatelessWidget {
  const BulunanlarBolumu({
    super.key,
    required this.baslik,
    required this.acik,
    required this.satirlar,
    required this.onDegistir,
  });

  final String baslik;
  final bool acik;
  final List<KelimeSatiri> satirlar;
  final VoidCallback onDegistir;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, kisit) {
      final listeYuksekligi = min(
        Olculer.bulunanListeYuksekligi,
        kisit.maxHeight - Olculer.bulunanBaslikYuksekligi - Olculer.bosluk4,
      );
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          InkWell(
            onTap: onDegistir,
            child: SizedBox(
              height: Olculer.bulunanBaslikYuksekligi,
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(baslik, maxLines: 1, style: Yazilar.yardimci),
              ),
            ),
          ),
          if (acik && listeYuksekligi >= Olculer.bulunanListeEnAz) ...[
            const SizedBox(height: Olculer.bosluk4),
            SizedBox(
              height: listeYuksekligi,
              child: ListView.separated(
                padding: EdgeInsets.zero,
                itemCount: satirlar.length,
                separatorBuilder: (_, _) =>
                    const SizedBox(height: Olculer.bosluk4),
                itemBuilder: (_, sira) => Align(
                  alignment: Alignment.centerLeft,
                  child: KelimeSatiriGorunumu(
                    satir: satirlar[sira],
                    kokGoster: true,
                  ),
                ),
              ),
            ),
          ],
        ],
      );
    },
  );
}
