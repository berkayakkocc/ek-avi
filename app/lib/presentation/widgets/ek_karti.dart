import 'package:material_ui/material_ui.dart';

import '../tema/olculer.dart';
import '../tema/uygulama_temasi.dart';
import 'pasif_soluk.dart';

/// Dokunulabilir ek kartı; basılıyken hafifçe küçülür.
class EkKarti extends StatefulWidget {
  const EkKarti({super.key, required this.metin, required this.onSec});

  final String metin;

  /// null ise kart pasiftir.
  final VoidCallback? onSec;

  @override
  State<EkKarti> createState() => _EkKartiState();
}

class _EkKartiState extends State<EkKarti> {
  static const Duration _basmaSuresi = Duration(milliseconds: 80);

  bool _basili = false;

  void _basiliAta(bool deger) {
    // Parmak kalkmadan kart ağaçtan çıkarsa olay yine de gelebilir.
    if (!mounted) return;
    setState(() => _basili = deger);
  }

  @override
  Widget build(BuildContext context) {
    final etkin = widget.onSec != null;
    return Listener(
      onPointerDown: (_) => _basiliAta(true),
      onPointerUp: (_) => _basiliAta(false),
      onPointerCancel: (_) => _basiliAta(false),
      child: AnimatedScale(
        scale: _basili && etkin ? Olculer.basiliOlcek : 1,
        duration: _basmaSuresi,
        child: PasifSoluk(
          etkin: etkin,
          child: SizedBox(
            height: Olculer.dugmeYuksekligi,
            width: double.infinity,
            child: FilledButton(
              style: UygulamaTemasi.kartStili,
              onPressed: widget.onSec,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(widget.metin),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
