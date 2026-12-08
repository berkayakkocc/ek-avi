import 'turkce_metin.dart';

/// Kök ve ek dizilimlerini karşılaştırılabilir tek bir anahtara çevirir.
abstract final class KelimeAnahtari {
  static const String _ayrac = '+';

  /// Parçaları Türkçe normalize edip ayraçla birleştirir.
  static String olustur(Iterable<String?> parcalar) =>
      parcalar.map(TurkceMetin.normalize).join(_ayrac);

  /// Yalnızca ek parçalarından üretilmiş anahtardaki ek sayısı; boş anahtar
  /// 0 ek demektir.
  static int ekSayisi(String ekAnahtari) =>
      ekAnahtari.isEmpty ? 0 : _ayrac.allMatches(ekAnahtari).length + 1;
}
