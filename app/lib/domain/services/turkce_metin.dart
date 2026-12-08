/// Türkçe metin işlemlerinin tek kaynağı.
/// Türkçe ve Latin karakterlerde C# ile aynı sonucu verir (`TurkceMetin`).
abstract final class TurkceMetin {
  static const int _buyukI = 0x49; // I
  static const int _kucukI = 0x69; // i
  static const int _noktaliBuyukI = 0x130; // İ
  static const int _noktasizKucukI = 0x131; // ı

  /// Kırpar, sonra tr-TR kurallarıyla önce büyük sonra küçük harfe çevirir.
  /// Null ya da yalnız boşluk girdisi boş dize döner.
  static String normalize(String? metin) {
    if (metin == null) {
      return '';
    }
    return String.fromCharCodes(
      _kirp(metin).runes.map((kod) => _kucult(_buyut(kod))),
    );
  }

  /// .NET `string.IsNullOrWhiteSpace` karşılığı.
  static bool bosMu(String? metin) => metin == null || _kirp(metin).isEmpty;

  // Dart `trim()` U+FEFF karakterini de siler; .NET silmez. Bu yüzden elle.
  static String _kirp(String metin) {
    var bas = 0;
    var son = metin.length;
    while (bas < son && _boslukMu(metin.codeUnitAt(bas))) {
      bas++;
    }
    while (son > bas && _boslukMu(metin.codeUnitAt(son - 1))) {
      son--;
    }
    return metin.substring(bas, son);
  }

  /// .NET `char.IsWhiteSpace` kümesi.
  static bool _boslukMu(int kod) =>
      (kod >= 0x09 && kod <= 0x0D) ||
      kod == 0x20 ||
      kod == 0x85 ||
      kod == 0xA0 ||
      kod == 0x1680 ||
      (kod >= 0x2000 && kod <= 0x200A) ||
      kod == 0x2028 ||
      kod == 0x2029 ||
      kod == 0x202F ||
      kod == 0x205F ||
      kod == 0x3000;

  static int _buyut(int kod) => switch (kod) {
    _kucukI => _noktaliBuyukI,
    _noktasizKucukI => _buyukI,
    _ => _tekKarakter(kod, String.fromCharCode(kod).toUpperCase()),
  };

  static int _kucult(int kod) => switch (kod) {
    _buyukI => _noktasizKucukI,
    _noktaliBuyukI => _kucukI,
    _ => _tekKarakter(kod, String.fromCharCode(kod).toLowerCase()),
  };

  /// .NET karakteri tek karaktere çevirir; genişleyen eşlemeler uygulanmaz.
  static int _tekKarakter(int kod, String cevrilen) {
    final kodlar = cevrilen.runes;
    return kodlar.length == 1 ? kodlar.first : kod;
  }
}
