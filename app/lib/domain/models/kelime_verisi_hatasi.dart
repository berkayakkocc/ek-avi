/// Kelime verisi okunamadığında ya da geçersiz olduğunda fırlatılır.
final class KelimeVerisiHatasi implements Exception {
  const KelimeVerisiHatasi(this.mesaj, [this.icHata]);

  final String mesaj;

  /// Hataya yol açan asıl hata; yoksa null.
  final Object? icHata;

  @override
  String toString() => 'KelimeVerisiHatasi: $mesaj';
}
