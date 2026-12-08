namespace KelimeOyunu.Core;

public enum GonderimDurumu
{
    Gecerli,
    Gecersiz,
    ZatenBulundu,
}

/// <param name="KokDegisti">Bu gönderim kökü tamamlayıp yeni köke geçtiyse true.</param>
public readonly record struct GonderimSonucu(GonderimDurumu Durum, int Puan, bool KokDegisti = false);

public sealed class KelimeTuru
{
    public const int HamleSiniri = 10;

    private readonly KelimeVerisi _veri;
    private readonly IEnYuksekSkorDeposu _skorDeposu;
    private readonly Random _rastgele;
    private readonly KelimeDenetleyici _denetleyici;
    private readonly HashSet<string> _bulunanlar = new(StringComparer.Ordinal);
    private readonly List<string> _bulunanKelimeler = new();
    private readonly HashSet<string> _kullanilanKoklar = new(StringComparer.Ordinal);
    private Dictionary<string, string> _kokKelimeleri = new(StringComparer.Ordinal);
    private string _kok = string.Empty;
    private IReadOnlyList<string> _kartlar = Array.Empty<string>();

    public KelimeTuru(KelimeVerisi veri, IEnYuksekSkorDeposu skorDeposu, Random rastgele)
    {
        _veri = veri ?? throw new ArgumentNullException(nameof(veri));
        _skorDeposu = skorDeposu ?? throw new ArgumentNullException(nameof(skorDeposu));
        _rastgele = rastgele ?? throw new ArgumentNullException(nameof(rastgele));
        _denetleyici = new KelimeDenetleyici(veri);
        YeniTur();
    }

    public string Kok => _kok;

    public IReadOnlyList<string> Kartlar => _kartlar;

    public int KalanHamle { get; private set; }

    public int ToplamSkor { get; private set; }

    public bool TurBittiMi => KalanHamle <= 0;

    /// <summary>Tur boyunca (tüm köklerde) bulunan kelimeler, bulunma sırasıyla.</summary>
    public IReadOnlyList<string> BulunanKelimeler => _bulunanKelimeler;

    /// <summary>Mevcut kökte bulunan kelime sayısı.</summary>
    public int KokBulunanSayisi => _bulunanlar.Count;

    /// <summary>Mevcut kökün listedeki toplam geçerli kelime sayısı.</summary>
    public int KokToplamSayisi => _kokKelimeleri.Count;

    /// <summary>
    /// Mevcut kökün henüz bulunmamış kelimelerinin ek sayıları, küçükten büyüğe sıralı.
    /// Kelimelerin kendisi ve ek dizileri açığa çıkarılmaz.
    /// </summary>
    public IReadOnlyList<int> BulunmamisEkSayilari
        => _kokKelimeleri.Keys
            .Where(anahtar => !_bulunanlar.Contains(anahtar))
            .Select(EkSayisi)
            .Order()
            .ToList();

    private static int EkSayisi(string ekAnahtari)
        => ekAnahtari.Length == 0 ? 0 : ekAnahtari.Count(karakter => karakter == '+') + 1;

    /// <summary>
    /// Yeni kök gerekip de turda kullanılmamış kök kalmadıysa true olur. Bu durumda kök
    /// değişmez, tamamlanmış olarak ekranda kalır (bulunan kelimeler tekrar ZatenBulundu döner)
    /// ve tur kalan hamlelerle sürer. 10 hamlede bu duruma ulaşmak pratikte mümkün değildir:
    /// her kelime en az 1 hamle ister ve veride 10'dan çok kelime vardır.
    /// </summary>
    public bool TumKoklerTamamlandi { get; private set; }

    /// <summary>Puan = ek sayısı + 1.</summary>
    public static int PuanHesapla(int ekSayisi) => ekSayisi + 1;

    /// <summary>Yeni bir kök ve ona ait kart setiyle turu baştan başlatır.</summary>
    /// <exception cref="InvalidOperationException">Hiçbir kökün geçerli türetmesi yoksa.</exception>
    public void YeniTur()
    {
        _kullanilanKoklar.Clear();
        _bulunanKelimeler.Clear();
        TumKoklerTamamlandi = false;
        ToplamSkor = 0;
        KalanHamle = HamleSiniri;
        if (!KokSec())
        {
            throw new InvalidOperationException("Geçerli türetmesi olan kök bulunamadı.");
        }
    }

    /// <summary>Turda kullanılmamış, geçerli türetmesi olan bir kök seçer; yoksa false döner.</summary>
    private bool KokSec()
    {
        var adaylar = _veri.Roots
            .Where(kok => !_kullanilanKoklar.Contains(TurkceMetin.Normalize(kok)))
            .Where(kok => _veri.Words.Any(kayit => AyniKok(kayit.Root, kok)))
            .ToList();
        if (adaylar.Count == 0)
        {
            return false;
        }

        _kok = adaylar[_rastgele.Next(adaylar.Count)];
        _kullanilanKoklar.Add(TurkceMetin.Normalize(_kok));
        var kokKayitlari = _veri.Words.Where(kayit => AyniKok(kayit.Root, _kok)).ToList();
        _kartlar = kokKayitlari
            .SelectMany(kayit => kayit.Affixes)
            .Distinct(StringComparer.Ordinal)
            .ToList();
        _kokKelimeleri = new Dictionary<string, string>(StringComparer.Ordinal);
        foreach (var kayit in kokKayitlari)
        {
            _kokKelimeleri.TryAdd(EkAnahtari(kayit.Affixes), kayit.Word);
        }

        _bulunanlar.Clear();
        return true;
    }

    /// <summary>
    /// Seçilen ek kartlarıyla türetilen kelimeyi gönderir. Her giriş 1 hamle sayılır.
    /// 3'ten fazla kart (4 ve üzeri) içeren giriş geçersizdir: 1 hamle düşer ve sonuç
    /// Geçersiz (puan 0) olur.
    /// </summary>
    /// <exception cref="InvalidOperationException">Tur bitmişse.</exception>
    public GonderimSonucu Gonder(IEnumerable<string> kartlar)
    {
        ArgumentNullException.ThrowIfNull(kartlar);
        if (TurBittiMi)
        {
            throw new InvalidOperationException("Tur bitti; yeni hamle kabul edilmez.");
        }

        var ekler = kartlar.ToList();
        var sonuc = ekler.Count > KelimeDenetleyici.EnFazlaEkSayisi
            ? new GonderimSonucu(GonderimDurumu.Gecersiz, 0)
            : Degerlendir(ekler);
        HamleyiIsle();
        return sonuc;
    }

    private GonderimSonucu Degerlendir(List<string> ekler)
    {
        if (!_denetleyici.GecerliMi(_kok, ekler))
        {
            return new GonderimSonucu(GonderimDurumu.Gecersiz, 0);
        }

        var anahtar = EkAnahtari(ekler);
        if (!_bulunanlar.Add(anahtar))
        {
            return new GonderimSonucu(GonderimDurumu.ZatenBulundu, 0);
        }

        var puan = PuanHesapla(ekler.Count);
        ToplamSkor += puan;
        _bulunanKelimeler.Add(_kokKelimeleri.TryGetValue(anahtar, out var kelime) ? kelime : _kok + string.Concat(ekler));
        var kokDegisti = _bulunanlar.Count >= _kokKelimeleri.Count && YeniKokeGec();
        return new GonderimSonucu(GonderimDurumu.Gecerli, puan, kokDegisti);
    }

    private bool YeniKokeGec()
    {
        if (KokSec())
        {
            return true;
        }

        TumKoklerTamamlandi = true;
        return false;
    }

    private static string EkAnahtari(IEnumerable<string> ekler)
        => string.Join('+', ekler.Select(TurkceMetin.Normalize));

    private void HamleyiIsle()
    {
        KalanHamle--;
        if (TurBittiMi && ToplamSkor > _skorDeposu.YuksekSkoriGetir())
        {
            _skorDeposu.YuksekSkoriKaydet(ToplamSkor);
        }
    }

    private static bool AyniKok(string a, string b)
        => TurkceMetin.Normalize(a) == TurkceMetin.Normalize(b);
}
