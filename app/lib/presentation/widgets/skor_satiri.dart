import 'package:material_ui/material_ui.dart';

import '../tema/olculer.dart';
import '../tema/renkler.dart';
import '../tema/uygulama_temasi.dart';

/// Puan, kalan hamle ve kök ilerlemesi tek satırda.
class SkorSatiri extends StatelessWidget {
  const SkorSatiri({
    super.key,
    required this.puan,
    required this.kalan,
    required this.ilerleme,
    required this.kalanUyari,
  });

  final String puan;
  final String kalan;
  final String ilerleme;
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
      ],
    ),
  );

  Widget _hucre(String metin, {bool uyari = false}) => Expanded(
    child: Center(
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          metin,
          style: uyari
              ? Yazilar.skor.copyWith(color: Renkler.warn)
              : Yazilar.skor,
        ),
      ),
    ),
  );
}
