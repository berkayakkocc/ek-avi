using System.Globalization;

namespace KelimeOyunu.Domain.Services;

public static class TurkceMetin
{
    private static readonly CultureInfo _turkceKultur = new("tr-TR");

    public static string Normalize(string? metin)
    {
        if (string.IsNullOrWhiteSpace(metin))
        {
            return string.Empty;
        }

        return metin.Trim().ToUpper(_turkceKultur).ToLower(_turkceKultur);
    }
}
