import 'package:material_ui/material_ui.dart';

import '../models/mesaj_rengi.dart';
import '../tema/olculer.dart';
import '../tema/renkler.dart';
import '../tema/uygulama_temasi.dart';

/// Sabit yükseklikli tek satır mesaj; boşken de yer ayırır.
class MesajSatiri extends StatelessWidget {
  const MesajSatiri({super.key, required this.mesaj, required this.renk});

  final String mesaj;
  final MesajRengi renk;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: Olculer.mesajYuksekligi,
    child: Align(
      alignment: Alignment.centerLeft,
      child: Text(
        mesaj,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: Yazilar.mesaj.copyWith(color: Renkler.mesaj(renk)),
      ),
    ),
  );
}
