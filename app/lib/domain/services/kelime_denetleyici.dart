import '../models/kelime_verisi.dart';
import '../rules/oyun_kurallari.dart';
import 'kelime_anahtari.dart';
import 'turkce_metin.dart';

final class KelimeDenetleyici {
  KelimeDenetleyici(KelimeVerisi veri)
    : _gecerliDizilimler = {
        for (final kayit in veri.words)
          _dizilimAnahtari(kayit.root, kayit.affixes),
      };

  final Set<String> _gecerliDizilimler;

  bool gecerliMi(String? kok, List<String?>? ekler) {
    if (TurkceMetin.bosMu(kok) ||
        ekler == null ||
        ekler.isEmpty ||
        ekler.length > OyunKurallari.enFazlaEkSayisi) {
      return false;
    }

    if (ekler.any(TurkceMetin.bosMu)) {
      return false;
    }

    return _gecerliDizilimler.contains(_dizilimAnahtari(kok, ekler));
  }

  static String _dizilimAnahtari(String? kok, Iterable<String?> ekler) =>
      KelimeAnahtari.olustur([kok, ...ekler]);
}
