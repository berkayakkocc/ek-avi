import 'package:ek_avi/presentation/metinler/ui_metinleri.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('biçimli metinler beklenen çıktıyı verir', () {
    expect(UiMetinleri.puan(5), 'Puan 5');
    expect(UiMetinleri.kalan(3), 'Kalan 3');
    expect(UiMetinleri.turSkoru(12), 'Tur skoru: 12');
    expect(UiMetinleri.yuksekSkor(20), 'En yüksek skor: 20');
    expect(UiMetinleri.gecerliKelime(2), 'Geçerli kelime! +2 puan.');
    expect(UiMetinleri.yeniKokEkli('Tamam.', 'el'), 'Tamam. Yeni kök: el');
    expect(UiMetinleri.enFazlaEk(3), 'En fazla 3 ek seçebilirsin.');
    expect(UiMetinleri.kokIlerlemesi(1, 3), 'Kök 1/3');
    expect(UiMetinleri.secimSayaci(1, 3), '1/3');
    expect(UiMetinleri.bulunanlarBasligi(true, 2), '▼ Bu turda bulunanlar (2)');
    expect(
      UiMetinleri.bulunanlarBasligi(false, 2),
      '▶ Bu turda bulunanlar (2)',
    );
    expect(UiMetinleri.bulunduSatiri('gözlük'), '✓ gözlük');
    expect(UiMetinleri.ekSayisi(2), '(2 ekli)');
  });
}
