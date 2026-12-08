import 'dart:math';

import 'package:material_ui/material_ui.dart';

/// Sistem yazı boyutu büyüyünce sabit kutuların da büyümesi için ölçüm.
abstract final class YaziOlcegi {
  /// Kullanıcı [yazi] boyutunu tasarımdakinden büyük mü istiyor.
  static bool buyutulmus(BuildContext context, TextStyle yazi) {
    final boyut = yazi.fontSize ?? kDefaultFontSize;
    return MediaQuery.textScalerOf(context).scale(boyut) > boyut;
  }

  /// [taban] ile metnin gerçekte istediği yüksekliğin büyüğü. [genislik]
  /// verilirse metin o genişlikte alt satıra sarılarak ölçülür.
  static double yukseklik(
    BuildContext context, {
    required double taban,
    required TextStyle yazi,
    String metin = '',
    double genislik = double.infinity,
  }) {
    final olcer = TextPainter(
      text: TextSpan(
        // Boş metin de bir satırlık yer ayırır.
        text: metin.isEmpty ? ' ' : metin,
        style: DefaultTextStyle.of(context).style.merge(yazi),
      ),
      textScaler: MediaQuery.textScalerOf(context),
      textDirection: Directionality.of(context),
    )..layout(maxWidth: genislik);
    final olculen = olcer.height.ceilToDouble();
    olcer.dispose();
    return max(taban, olculen);
  }
}
