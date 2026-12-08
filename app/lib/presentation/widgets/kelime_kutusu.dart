import 'package:material_ui/material_ui.dart';

import '../tema/olculer.dart';
import '../tema/renkler.dart';
import '../tema/uygulama_temasi.dart';
import '../tema/yazi_olcegi.dart';
import 'kesik_cerceve.dart';

/// Kelime satırındaki tek kutucuk: kök, bulunan ek ya da boş "?".
class KelimeKutusu extends StatelessWidget {
  /// Mor dolgulu kök kutusu.
  const KelimeKutusu.kok(this.metin, {super.key}) : _dolgu = Renkler.primary;

  /// Yeşil dolgulu bulunmuş ek.
  const KelimeKutusu.bulundu(this.metin, {super.key})
    : _dolgu = Renkler.bulundu;

  /// Beyaz zeminli, kesik çerçeveli bulunmamış ek.
  const KelimeKutusu.bos(this.metin, {super.key}) : _dolgu = null;

  final String metin;
  final Color? _dolgu;

  static double yukseklik(BuildContext context) => YaziOlcegi.yukseklik(
    context,
    taban: Olculer.kutuYuksekligi,
    yazi: Yazilar.kutu,
  );

  @override
  Widget build(BuildContext context) {
    final dolgu = _dolgu;
    final icerik = Container(
      height: yukseklik(context),
      constraints: const BoxConstraints(minWidth: Olculer.kutuEnAzGenislik),
      padding: const EdgeInsets.symmetric(horizontal: Olculer.bosluk8),
      decoration: dolgu == null
          ? null
          : BoxDecoration(
              color: dolgu,
              borderRadius: BorderRadius.circular(Olculer.kutuKose),
            ),
      child: Center(
        widthFactor: 1,
        child: Text(
          metin,
          style: dolgu == null
              ? Yazilar.kutu.copyWith(color: Renkler.bosYazi)
              : Yazilar.kutu,
        ),
      ),
    );
    return dolgu == null
        ? KesikCerceve(zemin: Renkler.beyaz, child: icerik)
        : icerik;
  }
}
