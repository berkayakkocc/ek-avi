import 'package:material_ui/material_ui.dart';

import '../models/mesaj_rengi.dart';
import '../tema/olculer.dart';
import '../tema/renkler.dart';
import '../tema/uygulama_temasi.dart';
import '../tema/yazi_olcegi.dart';

/// Mesaj satırı; boşken de yer ayırır. Normal yazı boyutunda tek satırdır,
/// büyütülmüş yazıda alt satıra sarılır ve satır büyür.
class MesajSatiri extends StatelessWidget {
  const MesajSatiri({super.key, required this.mesaj, required this.renk});

  final String mesaj;
  final MesajRengi renk;

  /// [genislik] satırın kaplayacağı genişliktir.
  static double yukseklik(
    BuildContext context,
    String mesaj,
    double genislik,
  ) => YaziOlcegi.yukseklik(
    context,
    taban: Olculer.mesajYuksekligi,
    yazi: Yazilar.mesaj,
    metin: mesaj,
    genislik: YaziOlcegi.buyutulmus(context, Yazilar.mesaj)
        ? genislik
        : double.infinity,
  );

  @override
  Widget build(BuildContext context) {
    final sarilir = YaziOlcegi.buyutulmus(context, Yazilar.mesaj);
    return LayoutBuilder(
      builder: (context, kisit) => SizedBox(
        height: yukseklik(context, mesaj, kisit.maxWidth),
        child: Align(
          alignment: Alignment.centerLeft,
          child: Text(
            mesaj,
            maxLines: sarilir ? null : 1,
            overflow: sarilir ? null : TextOverflow.ellipsis,
            style: Yazilar.mesaj.copyWith(color: Renkler.mesaj(renk)),
          ),
        ),
      ),
    );
  }
}
