/// Ek kartı ızgarasındaki bir kart: metni ve ızgaradaki konumu.
final class KartOgesi {
  const KartOgesi(this.metin, this.satir, this.sutun);

  final String metin;
  final int satir;
  final int sutun;

  @override
  bool operator ==(Object other) =>
      other is KartOgesi &&
      other.metin == metin &&
      other.satir == satir &&
      other.sutun == sutun;

  @override
  int get hashCode => Object.hash(metin, satir, sutun);

  @override
  String toString() => 'KartOgesi($metin, $satir, $sutun)';
}
