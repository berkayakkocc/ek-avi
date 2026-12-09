import 'package:material_ui/material_ui.dart';

import '../tema/uygulama_temasi.dart';
import '../tema/yazi_olcegi.dart';

/// Oyun alanının altında küçük ve soluk kural özeti. Yer azsa oyun alanı onu
/// hiç göstermez ([OyunAlani]).
class NasilOynanirBilgisi extends StatelessWidget {
  const NasilOynanirBilgisi({super.key, required this.metin});

  final String metin;

  /// [metin]in [genislik]e sarılmış yüksekliği; yazı büyütmesini de sayar.
  static double yukseklik(
    BuildContext context,
    String metin,
    double genislik,
  ) => YaziOlcegi.yukseklik(
    context,
    taban: 0,
    yazi: Yazilar.yardimci,
    metin: metin,
    genislik: genislik,
  );

  @override
  Widget build(BuildContext context) =>
      Text(metin, textAlign: TextAlign.center, style: Yazilar.yardimci);
}
