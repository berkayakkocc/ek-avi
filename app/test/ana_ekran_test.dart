import 'package:ek_avi/main.dart';
import 'package:ek_avi/presentation/ana_ekran.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('ana ekran Ek Avı başlığını gösterir', (tester) async {
    await tester.pumpWidget(const EkAviApp());
    expect(find.byType(AnaEkran), findsOneWidget);
    expect(find.text('Ek Avı'), findsOneWidget);
  });
}
