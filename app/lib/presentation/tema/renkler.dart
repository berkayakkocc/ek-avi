import 'package:material_ui/material_ui.dart';

import '../models/mesaj_rengi.dart';

/// Renklerin tek kaynağı; adlar MAUI `Colors.xaml` anahtarlarının karşılığıdır.
abstract final class Renkler {
  static const Color primary = Color(0xFF512BD4);
  static const Color tertiary = Color(0xFF2B0B98);
  static const Color beyaz = Color(0xFFFFFFFF);
  static const Color seffaf = Color(0x00000000);
  static const Color kartMor = Color(0xFFE4DDF7);
  static const Color kartMorBasili = Color(0xFFCFC3EE);
  static const Color kartYazi = Color(0xFF2B2140);
  static const Color bulundu = Color(0xFF2E9E4F);
  static const Color bosCerceve = Color(0xFF9E9E9E);
  static const Color bosYazi = Color(0xFF616161);
  static const Color surface = Color(0xFFF3F1F8);
  static const Color zemin = Color(0xFFFAFAFA);
  static const Color metin = Color(0xFF1A1A1A);
  static const Color warn = Color(0xFFC62828);

  /// Tur sonu panelinin arkasındaki yarı saydam koyu katman.
  static const Color perde = Color(0x99000000);

  static Color mesaj(MesajRengi renk) => switch (renk) {
    MesajRengi.metin => metin,
    MesajRengi.bulundu => bulundu,
    MesajRengi.warn => warn,
  };
}
