import 'package:material_ui/material_ui.dart';

import 'presentation/ana_ekran.dart';

void main() {
  runApp(const EkAviApp());
}

/// Uygulamanın kök widget'ı.
class EkAviApp extends StatelessWidget {
  const EkAviApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      title: 'Ek Avı',
      home: AnaEkran(),
    );
  }
}
