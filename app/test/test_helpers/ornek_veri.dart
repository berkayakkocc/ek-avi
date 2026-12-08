import 'package:ek_avi/domain/models/kelime_kaydi.dart';
import 'package:ek_avi/domain/models/kelime_verisi.dart';

/// Domain testlerinde ortak kullanılan küçük kelime kümeleri.
abstract final class OrnekVeri {
  /// "göz": 1, 2 ve 3 ekli üç kelime. [kokler] içindeki diğer köklerin
  /// türetmesi yoktur. [ikinciEkKelimeYazimi] 2 ve 3 ekli kelimelerin yazımını
  /// değiştirir; ek dizilimi aynı kalır.
  static KelimeVerisi goz([
    List<String> kokler = const ['göz'],
    String ikinciEkKelimeYazimi = 'cü',
  ]) => KelimeVerisi(
    kokler,
    const ['lük', 'cü', 'ler', 'x'],
    [
      const KelimeKaydi('gözlük', 'göz', ['lük']),
      KelimeKaydi('gözlük$ikinciEkKelimeYazimi', 'göz', const ['lük', 'cü']),
      KelimeKaydi('gözlük${ikinciEkKelimeYazimi}ler', 'göz', const [
        'lük',
        'cü',
        'ler',
      ]),
    ],
  );

  /// göz: 3 kelime (1, 2, 3 ek), el: 1 kelime (1 ek).
  static KelimeVerisi gozVeEl() =>
      const KelimeVerisi(['göz', 'el'], ['lük', 'cü', 'ler', 'ci'], [
        KelimeKaydi('gözlük', 'göz', ['lük']),
        KelimeKaydi('gözlükcü', 'göz', ['lük', 'cü']),
        KelimeKaydi('gözlükcüler', 'göz', ['lük', 'cü', 'ler']),
        KelimeKaydi('elci', 'el', ['ci']),
      ]);

  /// göz: 2 kelime, el: 1 kelime, ev: 1 kelime, ay: 1 kelime.
  static KelimeVerisi dortKok() => const KelimeVerisi(
    ['göz', 'el', 'ev', 'ay'],
    ['lük', 'cü', 'ci', 'ler', 'lar', 'x'],
    [
      KelimeKaydi('gözlük', 'göz', ['lük']),
      KelimeKaydi('gözlükcü', 'göz', ['lük', 'cü']),
      KelimeKaydi('elci', 'el', ['ci']),
      KelimeKaydi('evler', 'ev', ['ler']),
      KelimeKaydi('aylar', 'ay', ['lar']),
    ],
  );

  /// En kalabalık ekran: iki kökte de üçer kelime, dört kart.
  static KelimeVerisi ikiDoluKok() =>
      const KelimeVerisi(['göz', 'el'], ['lük', 'cü', 'ler', 'siz'], [
        KelimeKaydi('gözlük', 'göz', ['lük']),
        KelimeKaydi('gözlükcü', 'göz', ['lük', 'cü']),
        KelimeKaydi('gözlükcüler', 'göz', ['lük', 'cü', 'ler']),
        KelimeKaydi('ellük', 'el', ['lük']),
        KelimeKaydi('elcü', 'el', ['cü']),
        KelimeKaydi('elsizlerlük', 'el', ['siz', 'ler', 'lük']),
      ]);

  /// Dört kök, her birinde aynı ek dizilimli üçer kelime; kök sırası ne olursa
  /// olsun "lük", "lük+cü", "lük+cü+ler" gönderimleri kökü bitirir.
  static KelimeVerisi dortDoluKok() {
    const kokler = ['göz', 'el', 'ev', 'ay'];
    return KelimeVerisi(
      kokler,
      const ['lük', 'cü', 'ler'],
      [
        for (final kok in kokler) ...[
          KelimeKaydi('${kok}lük', kok, const ['lük']),
          KelimeKaydi('${kok}lükcü', kok, const ['lük', 'cü']),
          KelimeKaydi('${kok}lükcüler', kok, const ['lük', 'cü', 'ler']),
        ],
      ],
    );
  }

  /// Tek kök, tek kelime.
  static KelimeVerisi tekKelime() => const KelimeVerisi(['göz'], ['lük'], [
    KelimeKaydi('gözlük', 'göz', ['lük']),
  ]);
}
