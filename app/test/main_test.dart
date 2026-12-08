import 'package:ek_avi/main.dart';
import 'package:ek_avi/presentation/ana_ekran.dart';
import 'package:ek_avi/presentation/metinler/ui_metinleri.dart';
import 'package:ek_avi/presentation/view_models/oyun_view_model.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:shared_preferences_platform_interface/types.dart';

/// Bozuk shared_preferences.json gibi okurken hata veren depo.
base class _OkunamayanDepo extends InMemorySharedPreferencesAsync {
  _OkunamayanDepo() : super.empty();

  int yazmaSayisi = 0;

  @override
  Future<Map<String, Object>> getPreferences(
    GetPreferencesParameters parameters,
    SharedPreferencesOptions options,
  ) => Future.error(const FormatException('bozuk dosya'));

  @override
  Future<bool> setInt(String key, int value, SharedPreferencesOptions options) {
    yazmaSayisi++;
    return super.setInt(key, value, options);
  }
}

/// Uygulamayı açar ve bir hamle oynanabildiğini doğrular.
Future<void> _acVeOyna(WidgetTester tester, List<Object> hatalar) async {
  // Asset okuma gerçek async gerektirir.
  await tester.runAsync(() async {
    await tester.pumpWidget(
      await uygulamaOlustur(hataGunlugu: (hata, _) => hatalar.add(hata)),
    );
    final vm = tester.element(find.byType(AnaEkran)).read<OyunViewModel>();
    for (var i = 0; i < 100 && !vm.hazir; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 20));
    }

    expect(vm.hazir, isTrue);
    expect(vm.yuksekSkor, 0);
    final hamle = vm.kalanHamle;
    vm.kartSec(vm.kartlar.first);
    await vm.gonder();
    expect(vm.kalanHamle, hamle - 1);
  });
}

void main() {
  testWidgets('okunamayan depoyla uygulama açılır ve hata loglanır', (
    tester,
  ) async {
    final platform = _OkunamayanDepo();
    SharedPreferencesAsyncPlatform.instance = platform;
    final hatalar = <Object>[];

    await _acVeOyna(tester, hatalar);

    expect(hatalar, [isA<FormatException>()]);
    await tester.pump();
    expect(find.text(UiMetinleri.rekorKaydedilemeyecek), findsOneWidget);
    expect(platform.yazmaSayisi, 0);
  });

  testWidgets('int olmayan skorla uygulama açılır, kayıt korunur', (
    tester,
  ) async {
    final platform = InMemorySharedPreferencesAsync.withData({
      'yuksek_skor': 'bozuk',
    });
    SharedPreferencesAsyncPlatform.instance = platform;
    final hatalar = <Object>[];

    await _acVeOyna(tester, hatalar);

    expect(hatalar, [isA<TypeError>()]);
    expect(
      await platform.getString('yuksek_skor', const SharedPreferencesOptions()),
      'bozuk',
    );
  });

  testWidgets('composition root ViewModel\'i sağlar ve başlatır', (
    tester,
  ) async {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.withData({'yuksek_skor': 7});

    // Asset okuma gerçek async gerektirir.
    await tester.runAsync(() async {
      await tester.pumpWidget(await uygulamaOlustur());
      final vm = tester.element(find.byType(AnaEkran)).read<OyunViewModel>();
      for (var i = 0; i < 100 && !vm.hazir; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 20));
      }

      expect(vm.hazir, isTrue);
      expect(vm.yuksekSkor, 7);
      expect(vm.rekorKalici, isTrue);
    });
  });
}
