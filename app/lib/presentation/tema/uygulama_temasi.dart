import 'package:material_ui/material_ui.dart';

import 'olculer.dart';
import 'renkler.dart';

/// Yazı stilleri (docs/tasarim.md, "Yazı boyutları").
abstract final class Yazilar {
  static const String aile = 'OpenSans';

  static const TextStyle skor = TextStyle(
    fontFamily: aile,
    fontSize: 16,
    fontWeight: FontWeight.w500,
    color: Renkler.metin,
  );
  static const TextStyle kok = TextStyle(
    fontFamily: aile,
    fontSize: 32,
    fontWeight: FontWeight.bold,
    color: Renkler.beyaz,
  );
  static const TextStyle kart = TextStyle(
    fontFamily: aile,
    fontSize: 18,
    fontWeight: FontWeight.w600,
    color: Renkler.kartYazi,
  );
  static const TextStyle kutu = TextStyle(
    fontFamily: aile,
    fontSize: 16,
    fontWeight: FontWeight.bold,
    color: Renkler.beyaz,
  );
  static const TextStyle bulunduMetni = TextStyle(
    fontFamily: aile,
    fontSize: 14,
    fontWeight: FontWeight.bold,
    color: Renkler.bulundu,
  );
  static const TextStyle yardimci = TextStyle(
    fontFamily: aile,
    fontSize: 12,
    color: Renkler.bosYazi,
  );
  static const TextStyle mesaj = TextStyle(
    fontFamily: aile,
    fontSize: 14,
    color: Renkler.metin,
  );
  static const TextStyle panelBasligi = TextStyle(
    fontFamily: aile,
    fontSize: 22,
    fontWeight: FontWeight.bold,
    color: Renkler.metin,
  );
  static const TextStyle panelMetni = TextStyle(
    fontFamily: aile,
    fontSize: 18,
    color: Renkler.metin,
  );
  static const TextStyle gonder = TextStyle(
    fontFamily: aile,
    fontSize: 18,
    fontWeight: FontWeight.bold,
  );
  static const TextStyle temizle = TextStyle(fontFamily: aile, fontSize: 16);
}

/// Uygulamanın teması ve düğme stilleri (MAUI `Styles.xaml` karşılığı).
abstract final class UygulamaTemasi {
  static final ThemeData tema = ThemeData(
    fontFamily: Yazilar.aile,
    scaffoldBackgroundColor: Renkler.zemin,
    colorScheme: ColorScheme.fromSeed(seedColor: Renkler.primary)
        .copyWith(primary: Renkler.primary, onPrimary: Renkler.beyaz),
    // Masaüstünde de düğme yükseklikleri tasarımdaki gibi kalır.
    visualDensity: VisualDensity.standard,
    filledButtonTheme: FilledButtonThemeData(style: _gonderStili),
    outlinedButtonTheme: OutlinedButtonThemeData(style: _temizleStili),
  );

  static final ButtonStyle kartStili = _ortak(Yazilar.kart).copyWith(
    backgroundColor: WidgetStateProperty.resolveWith((durumlar) {
      if (durumlar.contains(WidgetState.disabled)) return Renkler.bosCerceve;
      if (durumlar.contains(WidgetState.pressed)) return Renkler.kartMorBasili;
      return Renkler.kartMor;
    }),
    foregroundColor: const WidgetStatePropertyAll(Renkler.kartYazi),
    padding: const WidgetStatePropertyAll(EdgeInsets.zero),
  );

  static final ButtonStyle _gonderStili = _ortak(Yazilar.gonder).copyWith(
    backgroundColor: WidgetStateProperty.resolveWith(
      (durumlar) => durumlar.contains(WidgetState.pressed)
          ? Renkler.tertiary
          : Renkler.primary,
    ),
    foregroundColor: const WidgetStatePropertyAll(Renkler.beyaz),
  );

  static final ButtonStyle _temizleStili = _ortak(Yazilar.temizle).copyWith(
    backgroundColor: WidgetStateProperty.resolveWith(
      (durumlar) => durumlar.contains(WidgetState.pressed)
          ? Renkler.kartMor
          : Renkler.seffaf,
    ),
    foregroundColor: const WidgetStatePropertyAll(Renkler.primary),
    side: const WidgetStatePropertyAll(
      BorderSide(color: Renkler.primary, width: Olculer.cerceveKalinligi),
    ),
  );

  static ButtonStyle _ortak(TextStyle yazi) => ButtonStyle(
    textStyle: WidgetStatePropertyAll(yazi),
    shape: const WidgetStatePropertyAll(
      RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(Olculer.dugmeKose)),
      ),
    ),
    minimumSize: const WidgetStatePropertyAll(Size(0, Olculer.dugmeYuksekligi)),
    padding: const WidgetStatePropertyAll(
      EdgeInsets.symmetric(horizontal: Olculer.bosluk8),
    ),
    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
  );
}
