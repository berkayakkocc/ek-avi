/// Kelime verisinin ham bayt akışını açar.
abstract interface class IKelimeAkisSaglayici {
  Future<Stream<List<int>>> akisAc();
}
