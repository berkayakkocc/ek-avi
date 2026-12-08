namespace KelimeOyunu.Domain.Services;

/// <summary>Kök ve ek dizilimlerini karşılaştırılabilir tek bir anahtara çevirir.</summary>
public static class KelimeAnahtari
{
    private const char Ayrac = '+';

    /// <summary>Parçaları Türkçe normalize edip ayraçla birleştirir.</summary>
    public static string Olustur(IEnumerable<string> parcalar)
        => string.Join(Ayrac, parcalar.Select(TurkceMetin.Normalize));

    /// <summary>Yalnızca ek parçalarından üretilmiş anahtardaki ek sayısı; boş anahtar 0 ek demektir.</summary>
    public static int EkSayisi(string ekAnahtari)
        => ekAnahtari.Length == 0 ? 0 : ekAnahtari.Count(karakter => karakter == Ayrac) + 1;
}
