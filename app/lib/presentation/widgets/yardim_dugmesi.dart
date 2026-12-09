import 'package:material_ui/material_ui.dart';

import '../metinler/ui_metinleri.dart';
import '../tema/olculer.dart';
import '../tema/renkler.dart';

/// Skor çubuğunun yanındaki küçük yardım düğmesi; basınca [onBasildi] çağrılır.
class YardimDugmesi extends StatelessWidget {
  const YardimDugmesi({super.key, required this.onBasildi});

  static const Key anahtar = ValueKey('yardimDugmesi');
  static const IconData icon = Icons.help_outline;

  final VoidCallback onBasildi;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: UiMetinleri.nasilOynanirBasligi,
    excludeSemantics: true,
    child: Material(
      key: anahtar,
      color: Renkler.surface,
      borderRadius: BorderRadius.circular(Olculer.dugmeKose),
      child: InkWell(
        borderRadius: BorderRadius.circular(Olculer.dugmeKose),
        onTap: onBasildi,
        child: SizedBox.square(
          dimension: Olculer.yardimDugmesiBoyutu,
          // Metin değil simge: "?" metni boş ek kutularının "?" işaretiyle
          // karışırdı.
          child: const Center(
            child: Icon(
              icon,
              size: Olculer.yardimSimgeBoyutu,
              color: Renkler.metin,
            ),
          ),
        ),
      ),
    ),
  );
}
