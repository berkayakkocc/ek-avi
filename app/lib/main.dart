import 'dart:async';
import 'dart:developer' as developer;

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'application/ports/i_en_yuksek_skor_deposu.dart';
import 'application/services/oyun_servisi.dart';
import 'infrastructure/skor/bellek_yuksek_skor_deposu.dart';
import 'infrastructure/skor/preferences_yuksek_skor_deposu.dart';
import 'infrastructure/veri/kelime_verisi_saglayici.dart';
import 'infrastructure/veri/uygulama_paketi_kelime_akis_saglayici.dart';
import 'presentation/ana_ekran.dart';
import 'presentation/metinler/ui_metinleri.dart';
import 'presentation/tema/uygulama_temasi.dart';
import 'presentation/view_models/oyun_view_model.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(await uygulamaOlustur());
}

/// Composition root: somut uygulamaları kurar ve ViewModel'i sağlar.
Future<Widget> uygulamaOlustur({
  HataGunlugu hataGunlugu = _acilisHatasiniYaz,
}) async {
  final skorDeposu = await _skorDeposuOlustur(hataGunlugu);
  return ChangeNotifierProvider<OyunViewModel>(
    create: (_) {
      final viewModel = OyunViewModel(
        KelimeVerisiSaglayici(UygulamaPaketiKelimeAkisSaglayici()),
        OyunServisi(skorDeposu),
        rekorKalici: skorDeposu is! BellekYuksekSkorDeposu,
      );
      unawaited(viewModel.baslat());
      return viewModel;
    },
    child: const EkAviApp(),
  );
}

/// Kalıcı depo okunamazsa uygulama yine açılır; bozuk kayıt silinmez.
Future<IEnYuksekSkorDeposu> _skorDeposuOlustur(HataGunlugu hataGunlugu) async {
  try {
    return await PreferencesYuksekSkorDeposu.olustur();
  } catch (hata, iz) {
    // Tipi uymayan kayıt Exception değil TypeError fırlatır.
    hataGunlugu(hata, iz);
    return BellekYuksekSkorDeposu();
  }
}

void _acilisHatasiniYaz(Object hata, StackTrace iz) => developer.log(
  'Skor deposu açılamadı; bellek içi depo kullanılıyor.',
  name: 'main',
  error: hata,
  stackTrace: iz,
);

/// Uygulamanın kök widget'ı.
class EkAviApp extends StatelessWidget {
  const EkAviApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: UiMetinleri.uygulamaAdi,
      theme: UygulamaTemasi.tema,
      debugShowCheckedModeBanner: false,
      home: const AnaEkran(),
    );
  }
}
