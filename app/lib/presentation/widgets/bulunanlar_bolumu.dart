import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../models/kelime_satiri.dart';
import '../tema/olculer.dart';
import '../tema/uygulama_temasi.dart';
import '../tema/yazi_olcegi.dart';
import 'kelime_kutusu.dart';
import 'kelime_satiri_gorunumu.dart';

/// Açılıp kapanan "Bu turda bulunanlar" listesi; kalan yere göre küçülür.
class BulunanlarBolumu extends StatelessWidget {
  const BulunanlarBolumu({
    super.key,
    required this.baslik,
    required this.kapaliBaslik,
    required this.acik,
    required this.acilabilir,
    required this.satirlar,
    required this.onDegistir,
  });

  final String baslik;

  /// Listeye yer yokken [baslik] yerine gösterilen kapalı başlık.
  final String kapaliBaslik;

  /// Kullanıcının tercihi.
  final bool acik;

  /// Listeye ekranda yer var mı; yoksa başlık dokunuşa kapalıdır.
  final bool acilabilir;
  final List<KelimeSatiri> satirlar;
  final VoidCallback onDegistir;

  static double baslikYuksekligi(BuildContext context) => YaziOlcegi.yukseklik(
    context,
    taban: Olculer.bulunanBaslikYuksekligi,
    yazi: Yazilar.yardimci,
  );

  /// Liste en az bir kelime kutusunu tam gösterebilmelidir.
  static double listeEnAz(BuildContext context) =>
      max(Olculer.bulunanListeEnAz, KelimeKutusu.yukseklik(context));

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, kisit) {
      final baslikAlani = baslikYuksekligi(context);
      final listeYuksekligi = min(
        max(Olculer.bulunanListeYuksekligi, listeEnAz(context)),
        kisit.maxHeight - baslikAlani - Olculer.bosluk4,
      );
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          InkWell(
            onTap: acilabilir ? onDegistir : null,
            child: SizedBox(
              height: baslikAlani,
              child: Align(
                alignment: Alignment.centerLeft,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    acilabilir ? baslik : kapaliBaslik,
                    maxLines: 1,
                    style: Yazilar.yardimci,
                  ),
                ),
              ),
            ),
          ),
          if (acik && acilabilir) ...[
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
