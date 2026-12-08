using KelimeOyunu.Core.Models;

namespace KelimeOyunu.Core.Services;

public sealed class KelimeDenetleyici
{
    public const int EnFazlaEkSayisi = 3;

    private readonly HashSet<string> _gecerliDizilimler;

    public KelimeDenetleyici(KelimeVerisi veri)
    {
        ArgumentNullException.ThrowIfNull(veri);
        _gecerliDizilimler = veri.Words
            .Select(kayit => DizilimAnahtari(kayit.Root, kayit.Affixes))
            .ToHashSet(StringComparer.Ordinal);
    }

    public bool GecerliMi(string? kok, IReadOnlyList<string>? ekler)
    {
        if (string.IsNullOrWhiteSpace(kok) || ekler is null
            || ekler.Count == 0 || ekler.Count > EnFazlaEkSayisi)
        {
            return false;
        }

        if (ekler.Any(string.IsNullOrWhiteSpace))
        {
            return false;
        }

        return _gecerliDizilimler.Contains(DizilimAnahtari(kok, ekler));
    }

    private static string DizilimAnahtari(string kok, IEnumerable<string> ekler)
        => string.Join('+', new[] { kok }.Concat(ekler).Select(TurkceMetin.Normalize));
}
