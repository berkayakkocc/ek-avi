import 'package:material_ui/material_ui.dart';

import '../models/kelime_satiri.dart';
import '../tema/olculer.dart';
import '../tema/uygulama_temasi.dart';
import 'kelime_kutusu.dart';

/// Tek bir kelime satırı. Yeni bulunan satır kısa bir büyüme animasyonu oynatır.
class KelimeSatiriGorunumu extends StatefulWidget {
  const KelimeSatiriGorunumu({
    super.key,
    required this.satir,
    required this.kokGoster,
  });

  final KelimeSatiri satir;

  /// Satırın başındaki kök kutusunun görünüp görünmeyeceği.
  final bool kokGoster;

  @override
  State<KelimeSatiriGorunumu> createState() => _KelimeSatiriGorunumuState();
}

class _KelimeSatiriGorunumuState extends State<KelimeSatiriGorunumu>
    with SingleTickerProviderStateMixin {
  static const int _buyumeMs = 160;
  static const int _donusMs = 200;

  late final AnimationController _animasyon;
  late final CurvedAnimation _opaklikEgrisi;
  late final Animation<double> _opaklik;
  late final Animation<double> _olcek;

  @override
  void initState() {
    super.initState();
    _animasyon = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: _buyumeMs + _donusMs),
      value: 1,
    );
    _opaklikEgrisi = CurvedAnimation(
      parent: _animasyon,
      curve: const Interval(0, _buyumeMs / (_buyumeMs + _donusMs)),
    );
    _opaklik = Tween<double>(begin: 0.4, end: 1).animate(_opaklikEgrisi);
    _olcek = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween<double>(
          begin: 0.9,
          end: 1.08,
        ).chain(CurveTween(curve: Curves.easeOutCubic)),
        weight: _buyumeMs.toDouble(),
      ),
      TweenSequenceItem(
        tween: Tween<double>(
          begin: 1.08,
          end: 1,
        ).chain(CurveTween(curve: Curves.easeInCubic)),
        weight: _donusMs.toDouble(),
      ),
    ]).animate(_animasyon);
    _yeniyseOynat();
  }

  @override
  void didUpdateWidget(KelimeSatiriGorunumu oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.satir, widget.satir)) _yeniyseOynat();
  }

  @override
  void dispose() {
    _opaklikEgrisi.dispose();
    _animasyon.dispose();
    super.dispose();
  }

  void _yeniyseOynat() {
    if (widget.satir.yeniBulundu) _animasyon.forward(from: 0);
  }

  @override
  Widget build(BuildContext context) {
    final satir = widget.satir;
    return FadeTransition(
      opacity: _opaklik,
      child: ScaleTransition(
        scale: _olcek,
        alignment: Alignment.centerLeft,
        // Uzun satır dar ekranda taşmak yerine küçülür.
        child: FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: Olculer.bosluk6,
            children: [
              if (widget.kokGoster) KelimeKutusu.kok(satir.kok),
              for (final kutu in satir.ekKutulari)
                kutu.dolu
                    ? KelimeKutusu.bulundu(kutu.metin)
                    : KelimeKutusu.bos(kutu.metin),
              satir.bulundu
                  ? Text(satir.bulunduMetni, style: Yazilar.bulunduMetni)
                  : Text(satir.ekSayisiMetni, style: Yazilar.yardimci),
            ],
          ),
        ),
      ),
    );
  }
}
