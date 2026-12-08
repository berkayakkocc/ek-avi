import 'package:material_ui/material_ui.dart';

import '../tema/olculer.dart';

/// Pasif kart ve düğmeleri soluk gösterir.
class PasifSoluk extends StatelessWidget {
  const PasifSoluk({super.key, required this.etkin, required this.child});

  final bool etkin;
  final Widget child;

  @override
  Widget build(BuildContext context) =>
      Opacity(opacity: etkin ? 1 : Olculer.pasifOpaklik, child: child);
}
