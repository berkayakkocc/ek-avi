import 'package:ek_avi/domain/models/gonderim_durumu.dart';
import 'package:ek_avi/domain/models/gonderim_sonucu.dart';
import 'package:ek_avi/domain/models/kelime_verisi_hatasi.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('GonderimSonucu değer eşitliği; kokDegisti varsayılan false', () {
    // const olmayan nesneler: eşitlik kimlikten değil == işlecinden gelmeli.
    final puan = int.parse('2');
    final a = GonderimSonucu(GonderimDurumu.gecerli, puan);
    final b = GonderimSonucu(GonderimDurumu.gecerli, puan);
    final c = GonderimSonucu(GonderimDurumu.gecerli, puan, kokDegisti: true);

    expect(a.kokDegisti, isFalse);
    expect(a, b);
    expect(a.hashCode, b.hashCode);
    expect(a, isNot(c));
    expect(a.toString(), contains('gecerli'));
  });

  test('KelimeVerisiHatasi mesajı ve iç hatayı taşır', () {
    const ic = FormatException('bozuk');
    const hata = KelimeVerisiHatasi('okunamadı', ic);

    expect(hata, isA<Exception>());
    expect(hata.mesaj, 'okunamadı');
    expect(hata.icHata, same(ic));
    expect(hata.toString(), contains('okunamadı'));
    expect(const KelimeVerisiHatasi('x').icHata, isNull);
  });
}
