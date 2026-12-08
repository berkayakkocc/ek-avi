/// Bulunan bir kelimenin kök ve ek bilgisi.
final class BulunanKelimeKaydi {
  const BulunanKelimeKaydi(this.kok, this.ekler);

  final String kok;
  final List<String> ekler;

  String get kelime => kok + ekler.join();
}
