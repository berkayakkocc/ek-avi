import 'gonderim_durumu.dart';

/// Bir gönderimin sonucu. Aynı alanlara sahip iki sonuç eşittir.
final class GonderimSonucu {
  const GonderimSonucu(this.durum, this.puan, {this.kokDegisti = false});

  final GonderimDurumu durum;
  final int puan;

  /// Bu gönderim kökü tamamlayıp yeni köke geçtiyse true.
  final bool kokDegisti;

  @override
  bool operator ==(Object other) =>
      other is GonderimSonucu &&
      other.durum == durum &&
      other.puan == puan &&
      other.kokDegisti == kokDegisti;

  @override
  int get hashCode => Object.hash(durum, puan, kokDegisti);

  @override
  String toString() =>
      'GonderimSonucu(${durum.name}, puan: $puan, kokDegisti: $kokDegisti)';
}
