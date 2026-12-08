/// Bir ek kutusunun görünümünü belirler.
final class EkKutusu {
  const EkKutusu(this.metin, this.dolu);

  final String metin;
  final bool dolu;

  bool get bos => !dolu;

  @override
  bool operator ==(Object other) =>
      other is EkKutusu && other.metin == metin && other.dolu == dolu;

  @override
  int get hashCode => Object.hash(metin, dolu);

  @override
  String toString() => 'EkKutusu($metin, dolu: $dolu)';
}
