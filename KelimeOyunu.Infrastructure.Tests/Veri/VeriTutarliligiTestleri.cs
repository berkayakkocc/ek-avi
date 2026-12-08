using KelimeOyunu.Domain.Models;
using KelimeOyunu.Domain.Services;
using KelimeOyunu.Infrastructure.Veri;

namespace KelimeOyunu.Infrastructure.Tests.Veri;

public class VeriTutarliligiTestleri
{
    private static KelimeVerisi Yukle()
    {
        using var dosya = File.OpenRead(Path.Combine(AppContext.BaseDirectory, "kelimeler.json"));
        return KelimeDeposu.Yukle(dosya);
    }

    [Fact]
    public void Veri_HerKayitTutarli()
    {
        var veri = Yukle();
        var kokler = veri.Roots.Select(TurkceMetin.Normalize).ToHashSet(StringComparer.Ordinal);
        var kartlar = veri.Cards.Select(TurkceMetin.Normalize).ToHashSet(StringComparer.Ordinal);
        var hatalar = new List<string>();

        foreach (var k in veri.Words)
        {
            if (!kokler.Contains(TurkceMetin.Normalize(k.Root)))
            {
                hatalar.Add($"{k.Word}: kok '{k.Root}' roots icinde yok");
            }

            foreach (var ek in k.Affixes.Where(e => !kartlar.Contains(TurkceMetin.Normalize(e))))
            {
                hatalar.Add($"{k.Word}: ek '{ek}' cards icinde yok");
            }

            if (k.Affixes.Count is < 1 or > 3)
            {
                hatalar.Add($"{k.Word}: ek sayisi {k.Affixes.Count} (1-3 olmali)");
            }

            if (TurkceMetin.Normalize(k.Root + string.Concat(k.Affixes)) != TurkceMetin.Normalize(k.Word))
            {
                hatalar.Add($"{k.Word}: kok+ekler='{k.Root + string.Concat(k.Affixes)}' kelimeye esit degil");
            }
        }

        Assert.True(hatalar.Count == 0, string.Join(Environment.NewLine, hatalar));
    }

    [Fact]
    public void Veri_KelimelerTekildir()
    {
        var veri = Yukle();
        var tekrarlar = veri.Words
            .GroupBy(k => TurkceMetin.Normalize(k.Word))
            .Where(g => g.Count() > 1)
            .Select(g => $"{g.Key} x{g.Count()}")
            .ToList();

        Assert.True(tekrarlar.Count == 0, string.Join(", ", tekrarlar));
    }

    [Fact]
    public void Veri_HerKokunEnAzBirTuretmesiVar()
    {
        var veri = Yukle();
        var eksik = veri.Roots
            .Where(kok => !veri.Words.Any(k => TurkceMetin.Normalize(k.Root) == TurkceMetin.Normalize(kok)))
            .ToList();

        Assert.True(eksik.Count == 0, "Turetmesi olmayan kokler: " + string.Join(", ", eksik));
    }
}
