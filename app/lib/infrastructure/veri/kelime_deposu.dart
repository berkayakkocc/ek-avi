import 'dart:convert';
import 'dart:typed_data';

import '../../domain/models/kelime_kaydi.dart';
import '../../domain/models/kelime_verisi.dart';
import '../../domain/models/kelime_verisi_hatasi.dart';
import '../../domain/services/turkce_metin.dart';

/// Kelime dosyasını (JSON) çözer ve doğrular.
abstract final class KelimeDeposu {
  /// İçerik bozuk ya da eksikse [KelimeVerisiHatasi] fırlatır. Akışın kendi
  /// okuma hataları olduğu gibi iletilir. Dönen listeler değiştirilemez.
  static Future<KelimeVerisi> yukle(Stream<List<int>> akis) async {
    final baytlar = await akis.fold(
      BytesBuilder(),
      (biriken, parca) => biriken..add(parca),
    );
    return _dogrula(_coz(baytlar.takeBytes()));
  }

  static Object? _coz(Uint8List baytlar) {
    try {
      return jsonDecode(utf8.decode(baytlar));
    } on FormatException catch (hata) {
      throw KelimeVerisiHatasi('Kelime verisi geçerli bir JSON değil.', hata);
    }
  }

  static KelimeVerisi _dogrula(Object? kok) {
    if (kok == null) {
      throw const KelimeVerisiHatasi('Kelime verisi boş.');
    }
    if (kok is! Map<String, dynamic>) {
      throw const KelimeVerisiHatasi('Kelime verisi bir JSON nesnesi değil.');
    }

    return KelimeVerisi(
      _metinListesi(_alan(kok, 'roots'), 'roots'),
      _metinListesi(_alan(kok, 'cards'), 'cards'),
      _kelimeler(_alan(kok, 'words')),
    );
  }

  /// C# `PropertyNameCaseInsensitive` karşılığı; eşleşenlerin sonuncusu alınır.
  /// Alan adları Türkçe metin değildir: `TurkceMetin` burada "I" harfini "ı"
  /// yapacağı için kullanılmaz.
  static Object? _alan(Map<String, dynamic> nesne, String ad) {
    Object? deger;
    for (final MapEntry(:key, :value) in nesne.entries) {
      if (key.toLowerCase() == ad) {
        deger = value;
      }
    }
    return deger;
  }

  static List<String> _metinListesi(Object? deger, String alanAdi) {
    if (deger is! List ||
        deger.isEmpty ||
        !deger.every((oge) => oge is String && !TurkceMetin.bosMu(oge))) {
      throw KelimeVerisiHatasi(
        "'$alanAdi' alanı eksik, boş ya da geçersiz öğe içeriyor.",
      );
    }
    return List<String>.unmodifiable(deger);
  }

  static List<KelimeKaydi> _kelimeler(Object? deger) {
    if (deger is! List || deger.isEmpty) {
      throw const KelimeVerisiHatasi("'words' alanı eksik veya boş.");
    }
    return List.unmodifiable(deger.map(_kayit));
  }

  static KelimeKaydi _kayit(Object? satir) {
    const hata = KelimeVerisiHatasi(
      "'words' içinde eksik veya geçersiz bir kelime kaydı var.",
    );
    if (satir is! Map<String, dynamic>) {
      throw hata;
    }

    final word = _alan(satir, 'word');
    final root = _alan(satir, 'root');
    if (word is! String ||
        TurkceMetin.bosMu(word) ||
        root is! String ||
        TurkceMetin.bosMu(root)) {
      throw hata;
    }

    return KelimeKaydi(
      word,
      root,
      _metinListesi(_alan(satir, 'affixes'), 'affixes'),
    );
  }
}
