namespace KelimeOyunu.Core;

public enum GonderimDurumu
{
    Gecerli,
    Gecersiz,
    ZatenBulundu,
}

public readonly record struct GonderimSonucu(GonderimDurumu Durum, int Puan);

public sealed class KelimeTuru
{
    public const int HamleSiniri = 10;

    private readonly KelimeVerisi _veri;
    private readonly IEnYuksekSkorDeposu _skorDeposu;
    private readonly Random _rastgele;
    private readonly KelimeDenetleyici _denetleyici;
    private readonly HashSet<string> _bulunanlar = new(StringComparer.Ordinal);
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

    /// <summary>Puan = ek sayısı + 1.</summary>
    public static int PuanHesapla(int ekSayisi) => ekSayisi + 1;

    /// <summary>Yeni bir kök ve ona ait kart setiyle turu baştan başlatır.</summary>
    /// <exception cref="InvalidOperationException">Hiçbir kökün geçerli türetmesi yoksa.</exception>
    public void YeniTur()
    {
        var adaylar = _veri.Roots
            .Where(kok => _veri.Words.Any(kayit => AyniKok(kayit.Root, kok)))
            .ToList();
        if (adaylar.Count == 0)
        {
            throw new InvalidOperationException("Geçerli türetmesi olan kök bulunamadı.");
        }

        _kok = adaylar[_rastgele.Next(adaylar.Count)];
        _kartlar = _veri.Words
            .Where(kayit => AyniKok(kayit.Root, _kok))
            .SelectMany(kayit => kayit.Affixes)
            .Distinct(StringComparer.Ordinal)
            .ToList();
        _bulunanlar.Clear();
        ToplamSkor = 0;
        KalanHamle = HamleSiniri;
    }

    /// <summary>
    /// Seçilen ek kartlarıyla türetilen kelimeyi gönderir. Her giriş 1 hamle sayılır;
    /// ancak 3'ten fazla kart (4 ve üzeri) içeren giriş reddedilir: hamle SAYILMAZ ve sonuç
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
        if (ekler.Count > KelimeDenetleyici.EnFazlaEkSayisi)
        {
            return new GonderimSonucu(GonderimDurumu.Gecersiz, 0);
        }

        var sonuc = Degerlendir(ekler);
        HamleyiIsle();
        return sonuc;
    }

    private GonderimSonucu Degerlendir(List<string> ekler)
    {
        if (!_denetleyici.GecerliMi(_kok, ekler))
        {
            return new GonderimSonucu(GonderimDurumu.Gecersiz, 0);
        }

        var anahtar = string.Join('+', ekler.Select(TurkceMetin.Normalize));
        if (!_bulunanlar.Add(anahtar))
        {
            return new GonderimSonucu(GonderimDurumu.ZatenBulundu, 0);
        }

        var puan = PuanHesapla(ekler.Count);
        ToplamSkor += puan;
        return new GonderimSonucu(GonderimDurumu.Gecerli, puan);
    }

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
