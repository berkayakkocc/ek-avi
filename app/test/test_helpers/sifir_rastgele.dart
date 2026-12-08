import 'dart:math';

/// Her zaman ilk adayı seçtiren rastgele kaynak.
final class SifirRastgele implements Random {
  @override
  int nextInt(int max) => 0;

  @override
  double nextDouble() => 0;

  @override
  bool nextBool() => false;
}
