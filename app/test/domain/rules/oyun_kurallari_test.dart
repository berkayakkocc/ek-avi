import 'package:ek_avi/domain/rules/oyun_kurallari.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('sabitler MVP kurallarını yansıtır', () {
    expect(OyunKurallari.hamleSiniri, 10);
    expect(OyunKurallari.enFazlaEkSayisi, 3);
  });
}
