import 'package:ek_avi/application/ports/i_en_yuksek_skor_deposu.dart';
import 'package:ek_avi/infrastructure/skor/bellek_yuksek_skor_deposu.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('0 ile başlar ve yalnızca daha yüksek skoru tutar', () async {
    final IEnYuksekSkorDeposu depo = BellekYuksekSkorDeposu();
    expect(depo.yuksekSkoriGetir(), 0);

    await depo.yuksekSkoriKaydet(8);
    await depo.yuksekSkoriKaydet(3);

    expect(depo.yuksekSkoriGetir(), 8);
  });
}
