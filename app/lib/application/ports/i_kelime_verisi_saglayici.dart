import '../../domain/models/kelime_verisi.dart';

/// Çözülmüş kelime verisini yükler.
abstract interface class IKelimeVerisiSaglayici {
  Future<KelimeVerisi> yukle();
}
