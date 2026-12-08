import '../../application/ports/i_kelime_akis_saglayici.dart';
import '../../application/ports/i_kelime_verisi_saglayici.dart';
import '../../domain/models/kelime_verisi.dart';
import 'kelime_deposu.dart';

/// Akışı açar ve [KelimeDeposu] ile çözer.
final class KelimeVerisiSaglayici implements IKelimeVerisiSaglayici {
  const KelimeVerisiSaglayici(this._akisSaglayici);

  final IKelimeAkisSaglayici _akisSaglayici;

  @override
  Future<KelimeVerisi> yukle() async =>
      KelimeDeposu.yukle(await _akisSaglayici.akisAc());
}
