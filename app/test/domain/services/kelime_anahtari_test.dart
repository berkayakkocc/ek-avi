import 'package:ek_avi/domain/services/kelime_anahtari.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('olustur parçaları normalize edip + ile birleştirir', () {
    expect(KelimeAnahtari.olustur(['GÖZ', ' LÜK ']), 'göz+lük');
    expect(KelimeAnahtari.olustur(<String>[]), '');
  });

  test('ekSayisi: boş anahtar 0, her + bir ek daha', () {
    expect(KelimeAnahtari.ekSayisi(''), 0);
    expect(KelimeAnahtari.ekSayisi('lük'), 1);
    expect(KelimeAnahtari.ekSayisi('lük+cü+ler'), 3);
  });
}
