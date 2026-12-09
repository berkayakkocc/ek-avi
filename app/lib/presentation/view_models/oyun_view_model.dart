import 'dart:collection';
import 'dart:developer' as developer;
import 'dart:math';

import 'package:flutter/foundation.dart';

import '../../application/ports/i_kelime_verisi_saglayici.dart';
import '../../application/services/oyun_servisi.dart';
import '../../domain/models/gonderim_durumu.dart';
import '../../domain/models/gonderim_sonucu.dart';
import '../../domain/rules/oyun_kurallari.dart';
import '../metinler/ui_metinleri.dart';
import '../models/bulunan_kelime_kaydi.dart';
import '../models/ek_kutusu.dart';
import '../models/kart_ogesi.dart';
import '../models/kelime_satiri.dart';
import '../models/mesaj_rengi.dart';

/// Yakalanan hataların yazıldığı yer.
typedef HataGunlugu = void Function(Object hata, StackTrace iz);

/// Oyun ekranının durumu ve kullanıcı eylemleri.
class OyunViewModel extends ChangeNotifier {
  OyunViewModel(
    this._veriSaglayici,
    this._oyun, {
    Random? rastgele,
    HataGunlugu? hataGunlugu,
    this.rekorKalici = true,
  }) : _rastgele = rastgele ?? Random(),
       _hataGunlugu = hataGunlugu ?? _varsayilanGunluk;

  static const int _uyariHamleEsigi = 3;
  static const int kartSutunSayisi = 4;

  /// Skor deposu kalıcı değilse false; rekor yalnızca bu oturumda tutulur.
  final bool rekorKalici;

  final IKelimeVerisiSaglayici _veriSaglayici;
  final OyunServisi _oyun;
  final Random _rastgele;
  final HataGunlugu _hataGunlugu;

  final List<String> _secilenEkler = [];
  final List<BulunanKelimeKaydi> _bulunanKayitlar = [];
  int _oncekiKoklerinKelimeSayisi = 0;
  BulunanKelimeKaydi? _yeniKayit;

  String _kok = '';
  List<String> _kartlar = const [];
  String _mesaj = '';
  MesajRengi _mesajRengi = MesajRengi.metin;
  String _kokIlerlemesi = '';
  int _toplamSkor = 0;
  int _kalanHamle = 0;
  int _yuksekSkor = 0;
  bool _turBitti = false;
  bool _hazir = false;
  bool _yukleniyor = false;
  bool _gonderiliyor = false;
  bool _bulunanlarAcikMi = true;
  bool _atildi = false;
  List<KelimeSatiri> _bulunanKelimeler = const [];
  List<KelimeSatiri> _oncekiKoklerinKelimeleri = const [];
  List<KelimeSatiri> _kalanKelimeYerTutuculari = const [];

  String get kok => _kok;
  List<String> get kartlar => _kartlar;
  late final List<String> secilenEkler = UnmodifiableListView(_secilenEkler);

  /// Mevcut kökte bulunanlar.
  List<KelimeSatiri> get bulunanKelimeler => _bulunanKelimeler;
  List<KelimeSatiri> get oncekiKoklerinKelimeleri => _oncekiKoklerinKelimeleri;
  List<KelimeSatiri> get kalanKelimeYerTutuculari => _kalanKelimeYerTutuculari;

  String get mesaj => _mesaj;

  /// Geçerli kelime `bulundu`, geçersiz ve zaten bulundu `warn`, diğerleri
  /// `metin`.
  MesajRengi get mesajRengi => _mesajRengi;

  String get kokIlerlemesi => _kokIlerlemesi;
  int get toplamSkor => _toplamSkor;
  int get kalanHamle => _kalanHamle;
  int get yuksekSkor => _yuksekSkor;
  bool get turBitti => _turBitti;
  bool get hazir => _hazir;

  String get puanMetni => UiMetinleri.puan(_toplamSkor);
  String get kalanMetni => UiMetinleri.kalan(_kalanHamle);
  String get rekorMetni => UiMetinleri.rekor(_yuksekSkor);

  /// "Nasıl oynanır" maddeleri; kural sayıları [OyunKurallari]'ndan türetilir.
  List<String> get nasilOynanirMaddeleri => UiMetinleri.nasilOynanirMaddeleri(
    enFazlaEk: OyunKurallari.enFazlaEkSayisi,
    hamleSiniri: OyunKurallari.hamleSiniri,
    enFazlaEkPuani: OyunKurallari.puanHesapla(OyunKurallari.enFazlaEkSayisi),
  );

  /// Hamle azaldığında skor satırında uyarı rengi için true olur.
  bool get kalanHamleUyari => _hazir && _kalanHamle <= _uyariHamleEsigi;

  bool get oyunAktifMi => _hazir && !_turBitti;

  bool get kartEklenebilirMi =>
      _eylemKabulEdilirMi &&
      _secilenEkler.length < OyunKurallari.enFazlaEkSayisi;

  bool get gonderilebilirMi => _eylemKabulEdilirMi && _secilenEkler.isNotEmpty;

  bool get temizlenebilirMi => gonderilebilirMi;

  bool get yeniOyunBaslatilabilirMi => _hazir && !_gonderiliyor;

  bool get _eylemKabulEdilirMi => oyunAktifMi && !_gonderiliyor;

  /// "Bu turda bulunanlar" listesi açık mı.
  bool get bulunanlarAcikMi => _bulunanlarAcikMi;

  /// Önceki köklerde bulunan kelime varsa bölüm görünür.
  bool get bulunanlarVar => _oncekiKoklerinKelimeleri.isNotEmpty;

  String get bulunanlarBasligi => UiMetinleri.bulunanlarBasligi(
    _bulunanlarAcikMi,
    _oncekiKoklerinKelimeleri.length,
  );

  /// Önizlemedeki sabit yuvalar: seçilen ek kadar dolu, kalanı boş.
  List<EkKutusu> get yuvalar => List.generate(
    OyunKurallari.enFazlaEkSayisi,
    (sira) => sira < _secilenEkler.length
        ? EkKutusu(_secilenEkler[sira], true)
        : const EkKutusu('', false),
  );

  String get secimSayaci => UiMetinleri.secimSayaci(
    _secilenEkler.length,
    OyunKurallari.enFazlaEkSayisi,
  );

  /// Kartların ızgaradaki satır ve sütun konumlarıyla listesi.
  List<KartOgesi> get kartOgeleri => [
    for (final (sira, kart) in _kartlar.indexed)
      KartOgesi(kart, sira ~/ kartSutunSayisi, sira % kartSutunSayisi),
  ];

  String get onizleme => _kok + _secilenEkler.join();

  /// Veriyi yükleyip ilk turu başlatır. Hata olursa mesaj gösterilir.
  Future<void> baslat() async {
    if (_oyun.baslatildi || _yukleniyor) return;

    _yukleniyor = true;
    try {
      final veri = await _veriSaglayici.yukle();
      _oyun.baslat(veri, _rastgele);
    } catch (hata, iz) {
      _hataGunlugu(hata, iz);
      _mesajAta(UiMetinleri.veriYuklenemedi);
      notifyListeners();
      return;
    } finally {
      _yukleniyor = false;
    }

    _hazir = true;
    _turDurumunuYenile();
    _mesajAta(UiMetinleri.oyunaBasla);
    notifyListeners();
  }

  void kartSec(String kart) {
    if (!_eylemKabulEdilirMi || kart.isEmpty) return;

    if (_secilenEkler.length >= OyunKurallari.enFazlaEkSayisi) {
      _mesajAta(UiMetinleri.enFazlaEk(OyunKurallari.enFazlaEkSayisi));
    } else {
      _secilenEkler.add(kart);
    }
    notifyListeners();
  }

  void temizle() {
    if (!temizlenebilirMi) return;

    _secilenEkler.clear();
    notifyListeners();
  }

  /// Seçili ekleri gönderir. Hata fırlatmaz; gönderim sürerken diğer eylemler
  /// kabul edilmez.
  Future<void> gonder() async {
    if (!gonderilebilirMi) return;

    _gonderiliyor = true;
    notifyListeners();
    try {
      await _gonderVeUygula();
    } catch (hata, iz) {
      _hataGunlugu(hata, iz);
      _mesajAta(UiMetinleri.islemHatasi);
    } finally {
      _gonderiliyor = false;
      notifyListeners();
    }
  }

  void yeniOyun() {
    if (!yeniOyunBaslatilabilirMi) return;

    try {
      _oyun.yeniTur();
      _oncekiKoklerinKelimeSayisi = 0;
      _bulunanKayitlar.clear();
      _secilenEkler.clear();
      _mesajAta(UiMetinleri.yeniOyunBasladi);
      _turDurumunuYenile();
    } catch (hata, iz) {
      _hataGunlugu(hata, iz);
      _mesajAta(UiMetinleri.islemHatasi);
    }
    notifyListeners();
  }

  void bulunanlariDegistir() {
    _bulunanlarAcikMi = !_bulunanlarAcikMi;
    notifyListeners();
  }

  @override
  void notifyListeners() {
    // Bekleyen bir Future, ViewModel atıldıktan sonra tamamlanabilir.
    if (!_atildi) super.notifyListeners();
  }

  @override
  void dispose() {
    _atildi = true;
    super.dispose();
  }

  Future<void> _gonderVeUygula() async {
    final oncekiKok = _oyun.kok;
    final oncekiSkor = _oyun.toplamSkor;
    final oncekiHamle = _oyun.kalanHamle;
    final ekler = List<String>.unmodifiable(_secilenEkler);

    GonderimSonucu? sonuc;
    try {
      sonuc = await _oyun.gonder(ekler);
    } catch (hata, iz) {
      _hataGunlugu(hata, iz);
    }

    // Skor yazılamasa da hamle işlenmiş olabilir; sonuç gelmediyse ne olduğu
    // oyun durumundan okunur.
    if (_oyun.kalanHamle != oncekiHamle) {
      final gecerli = sonuc == null
          ? _oyun.toplamSkor > oncekiSkor
          : sonuc.durum == GonderimDurumu.gecerli;
      if (gecerli) {
        final kayit = BulunanKelimeKaydi(oncekiKok, ekler);
        _yeniKayit = kayit;
        _bulunanKayitlar.add(kayit);
      }
      if (sonuc?.kokDegisti ?? _oyun.kok != oncekiKok) {
        _oncekiKoklerinKelimeSayisi = _bulunanKayitlar.length;
      }
      _secilenEkler.clear();
    }

    _turDurumunuYenile();
    _yeniKayit = null;

    if (sonuc == null) {
      _mesajAta(UiMetinleri.islemHatasi);
      return;
    }

    final metin = _sonucMesaji(sonuc);
    _mesajiRenkliGoster(
      sonuc.kokDegisti ? UiMetinleri.yeniKokEkli(metin, _oyun.kok) : metin,
      _sonucRengi(sonuc.durum),
    );
  }

  /// Her mesaj ataması rengi varsayılana döndürür.
  void _mesajAta(String mesaj) {
    _mesajRengi = MesajRengi.metin;
    _mesaj = mesaj;
  }

  // _mesajAta rengi sıfırladığı için renk her zaman mesajdan SONRA atanır.
  void _mesajiRenkliGoster(String mesaj, MesajRengi renk) {
    _mesajAta(mesaj);
    _mesajRengi = renk;
  }

  static String _sonucMesaji(GonderimSonucu sonuc) => switch (sonuc.durum) {
    GonderimDurumu.gecerli => UiMetinleri.gecerliKelime(sonuc.puan),
    GonderimDurumu.zatenBulundu => UiMetinleri.zatenBulundu,
    GonderimDurumu.gecersiz => UiMetinleri.gecersizKelime,
  };

  static MesajRengi _sonucRengi(GonderimDurumu durum) => switch (durum) {
    GonderimDurumu.gecerli => MesajRengi.bulundu,
    GonderimDurumu.zatenBulundu || GonderimDurumu.gecersiz => MesajRengi.warn,
  };

  void _turDurumunuYenile() {
    try {
      _kok = _oyun.kok;
      _toplamSkor = _oyun.toplamSkor;
      _kalanHamle = _oyun.kalanHamle;
      _turBitti = _oyun.turBittiMi;
      _yuksekSkor = _oyun.yuksekSkoriGetir();
      _kokIlerlemesi = UiMetinleri.kokIlerlemesi(
        _oyun.kokBulunanSayisi,
        _oyun.kokToplamSayisi,
      );
      _kelimeListeleriniYenile();
      _kartlar = _oyun.kartlar;
    } catch (hata, iz) {
      _hataGunlugu(hata, iz);
      _mesajAta(UiMetinleri.islemHatasi);
    }
  }

  void _kelimeListeleriniYenile() {
    final ayrim = _oncekiKoklerinKelimeSayisi.clamp(0, _bulunanKayitlar.length);
    _oncekiKoklerinKelimeleri = _satirlar(_bulunanKayitlar.take(ayrim));
    _bulunanKelimeler = _satirlar(_bulunanKayitlar.skip(ayrim));
    _kalanKelimeYerTutuculari = List.unmodifiable([
      for (final ekSayisi in _oyun.bulunmamisEkSayilari)
        KelimeSatiri.bulunmamis(_oyun.kok, ekSayisi),
    ]);
  }

  List<KelimeSatiri> _satirlar(Iterable<BulunanKelimeKaydi> kayitlar) =>
      List.unmodifiable([
        for (final kayit in kayitlar)
          KelimeSatiri.bulunmus(
            kayit,
            yeniBulundu: identical(kayit, _yeniKayit),
          ),
      ]);

  static void _varsayilanGunluk(Object hata, StackTrace iz) => developer.log(
    'Oyun işlemi başarısız.',
    name: 'OyunViewModel',
    error: hata,
    stackTrace: iz,
  );
}
