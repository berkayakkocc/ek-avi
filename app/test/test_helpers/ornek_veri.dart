import 'package:ek_avi/domain/models/kelime_kaydi.dart';
import 'package:ek_avi/domain/models/kelime_verisi.dart';

/// Domain testlerinde ortak kullanılan küçük kelime kümeleri.
abstract final class OrnekVeri {
  static const List<KelimeKaydi> _gozKayitlari = [
    KelimeKaydi('gözlük', 'göz', ['lük']),
    KelimeKaydi('gözlükcü', 'göz', ['lük', 'cü']),
    KelimeKaydi('gözlükcüler', 'göz', ['lük', 'cü', 'ler']),
  ];

  /// Üç kelimeli "göz". [kokler] içindeki diğer köklerin türetmesi yoktur.
  static KelimeVerisi goz([List<String> kokler = const ['göz']]) =>
      KelimeVerisi(kokler, const ['lük', 'cü', 'ler'], _gozKayitlari);

  /// "göz" (3 kelime) ve "el" (1 kelime).
  static KelimeVerisi gozVeEl() =>
      const KelimeVerisi(['göz', 'el'], ['lük', 'cü', 'ler', 'li'], [
        ..._gozKayitlari,
        KelimeKaydi('elli', 'el', ['li']),
      ]);

  /// Dört kök; "göz" 2 kelimelidir.
  static KelimeVerisi dortKok() => const KelimeVerisi(
    ['göz', 'el', 'tuz', 'yol'],
    ['lük', 'cü', 'li', 'luk', 'cu'],
    [
      KelimeKaydi('gözlük', 'göz', ['lük']),
      KelimeKaydi('gözlükcü', 'göz', ['lük', 'cü']),
      KelimeKaydi('elli', 'el', ['li']),
      KelimeKaydi('tuzluk', 'tuz', ['luk']),
      KelimeKaydi('yolcu', 'yol', ['cu']),
      KelimeKaydi('yolculuk', 'yol', ['cu', 'luk']),
    ],
  );

  /// Tek kök, tek kelime.
  static KelimeVerisi tekKelime() => const KelimeVerisi(['göz'], ['lük'], [
    KelimeKaydi('gözlük', 'göz', ['lük']),
  ]);
}
