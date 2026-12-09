import 'package:material_ui/material_ui.dart';

import '../tema/olculer.dart';
import '../tema/renkler.dart';
import '../tema/uygulama_temasi.dart';

/// Puan, kalan hamle, kök ilerlemesi ve rekor tek satırda. Dar yerde her
/// gösterge kendi hücresinde küçülür; taşmaz.
class SkorSatiri extends StatelessWidget {
  const SkorSatiri({
    super.key,
    required this.puan,
    required this.kalan,
    required this.ilerleme,
    required this.rekor,
    required this.kalanUyari,
  });

  final String puan;
  final String kalan;
  final String ilerleme;
  final String rekor;
  final bool kalanUyari;

  @override
  Widget build(BuildContext context) => Container(
    height: Olculer.skorYuksekligi,
    decoration: BoxDecoration(
      color: Renkler.surface,
      borderRadius: BorderRadius.circular(Olculer.dugmeKose),
    ),
    child: Row(
      children: [
        _hucre(puan),
        _hucre(kalan, uyari: kalanUyari),
        _hucre(ilerleme),
        _hucre(rekor),
      ],
    ),
  );

  Widget _hucre(String metin, {bool uyari = false}) => Expanded(
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: Olculer.bosluk4),
      child: Center(
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            metin,
            maxLines: 1,
            style: uyari
                ? Yazilar.skor.copyWith(color: Renkler.warn)
                : Yazilar.skor,
          ),
        ),
      ),
    ),
  );
}
