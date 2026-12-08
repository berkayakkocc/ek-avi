import 'package:material_ui/material_ui.dart';

import '../tema/olculer.dart';
import '../tema/renkler.dart';

/// Kesik çizgili, yuvarlak köşeli boş kutu.
class KesikCerceve extends StatelessWidget {
  const KesikCerceve({super.key, this.zemin = Renkler.seffaf, this.child});

  final Color zemin;
  final Widget? child;

  @override
  Widget build(BuildContext context) =>
      CustomPaint(painter: _KesikCizici(zemin), child: child);
}

class _KesikCizici extends CustomPainter {
  const _KesikCizici(this.zemin);

  final Color zemin;

  @override
  void paint(Canvas canvas, Size size) {
    final kutu = RRect.fromRectAndRadius(
      (Offset.zero & size).deflate(Olculer.cerceveKalinligi / 2),
      const Radius.circular(Olculer.kutuKose),
    );
    canvas.drawRRect(kutu, Paint()..color = zemin);

    final kalem = Paint()
      ..color = Renkler.bosCerceve
      ..style = PaintingStyle.stroke
      ..strokeWidth = Olculer.cerceveKalinligi;
    for (final yol in (Path()..addRRect(kutu)).computeMetrics()) {
      for (
        var bas = 0.0;
        bas < yol.length;
        bas += Olculer.kesikUzunlugu + Olculer.kesikAraligi
      ) {
        canvas.drawPath(
          yol.extractPath(bas, bas + Olculer.kesikUzunlugu),
          kalem,
        );
      }
    }
  }

  @override
  bool shouldRepaint(_KesikCizici eski) => eski.zemin != zemin;
}
