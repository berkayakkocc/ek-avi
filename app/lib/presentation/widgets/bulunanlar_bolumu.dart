import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../models/kelime_satiri.dart';
import '../tema/olculer.dart';
import '../tema/uygulama_temasi.dart';
import '../tema/yazi_olcegi.dart';
import 'kelime_kutusu.dart';
import 'kelime_satiri_gorunumu.dart';

/// Açılıp kapanan "Bu turda bulunanlar" listesi. Kalan yere sığan tam satır
/// kadar yükselir; sığmayan satırlar kaydırılır.
class BulunanlarBolumu extends StatelessWidget {
  const BulunanlarBolumu({
    super.key,
    required this.baslik,
    required this.kapaliBaslik,
    required this.acik,
    required this.acilabilir,
    required this.satirlar,
    required this.onDegistir,
  });

  final String baslik;

  /// Listeye yer yokken [baslik] yerine gösterilen kapalı başlık.
  final String kapaliBaslik;

  /// Kullanıcının tercihi.
  final bool acik;

  /// Listeye ekranda yer var mı; yoksa başlık dokunuşa kapalıdır.
  final bool acilabilir;
  final List<KelimeSatiri> satirlar;
  final VoidCallback onDegistir;

  static double baslikYuksekligi(BuildContext context) => YaziOlcegi.yukseklik(
    context,
    taban: Olculer.bulunanBaslikYuksekligi,
    yazi: Yazilar.yardimci,
  );

  /// Bundan az yer kalırsa liste gizlenir: bir satır tam görünmelidir.
  static double listeEnAz(BuildContext context) =>
      KelimeKutusu.yukseklik(context);

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, kisit) {
      final baslikAlani = baslikYuksekligi(context);
      final satir = KelimeKutusu.yukseklik(context);
      // Satır ve altındaki ayraç; liste yalnız bunun katlarında durur.
      final adim = satir + Olculer.bosluk4;
      final kalan = kisit.maxHeight - baslikAlani - Olculer.bosluk4;
      final gorunen = min((kalan + Olculer.bosluk4) ~/ adim, satirlar.length);
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          InkWell(
            onTap: acilabilir ? onDegistir : null,
            child: SizedBox(
              height: baslikAlani,
              child: Align(
                alignment: Alignment.centerLeft,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    acilabilir ? baslik : kapaliBaslik,
                    maxLines: 1,
                    style: Yazilar.yardimci,
                  ),
                ),
              ),
            ),
          ),
          if (acik && acilabilir && gorunen > 0) ...[
            const SizedBox(height: Olculer.bosluk4),
            SizedBox(
              height: gorunen * adim - Olculer.bosluk4,
              child: ListView.separated(
                // Yazı ölçeği değişince kaydırma fiziği de yenilenir.
                key: ValueKey(adim),
                physics: _SatiraOturanKaydirma(adim: adim),
                padding: EdgeInsets.zero,
                itemCount: satirlar.length,
                separatorBuilder: (_, _) =>
                    const SizedBox(height: Olculer.bosluk4),
                itemBuilder: (_, sira) => SizedBox(
                  height: satir,
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: KelimeSatiriGorunumu(
                      satir: satirlar[sira],
                      kokGoster: true,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ],
      );
    },
  );
}

/// Kaydırma bırakılınca en yakın satır sınırında durur; yarım satır kalmaz.
class _SatiraOturanKaydirma extends ScrollPhysics {
  const _SatiraOturanKaydirma({required this.adim, super.parent});

  /// Bir satır ile ayracının toplam yüksekliği.
  final double adim;

  /// Serbest kaydırmanın duracağı yeri okumak için yeterince uzak bir an (sn).
  static const double _sonAn = 10;

  @override
  _SatiraOturanKaydirma applyTo(ScrollPhysics? ancestor) =>
      _SatiraOturanKaydirma(adim: adim, parent: buildParent(ancestor));

  @override
  Simulation? createBallisticSimulation(
    ScrollMetrics position,
    double velocity,
  ) {
    final serbest = super.createBallisticSimulation(position, velocity);
    // Sınır dışındaki geri dönüş platform fiziğine bırakılır.
    if (position.outOfRange) return serbest;

    final durak = serbest?.x(_sonAn) ?? position.pixels;
    final hedef = ((durak / adim).roundToDouble() * adim).clamp(
      position.minScrollExtent,
      position.maxScrollExtent,
    );
    final tolerans = toleranceFor(position);
    if ((hedef - position.pixels).abs() < tolerans.distance) return null;
    return ScrollSpringSimulation(
      spring,
      position.pixels,
      hedef,
      velocity,
      tolerance: tolerans,
    );
  }
}
