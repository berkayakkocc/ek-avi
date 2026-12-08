using KelimeOyunu.Domain.Models;

namespace KelimeOyunu.TestHelpers.Veri;

public static class OrnekVeri
{
    /// <summary>
    /// göz kökü: gözlük (1 ek), gözlük+ikinci ek (2 ek), +ler (3 ek). Kartlar: lük, cü, ler, x.
    /// <paramref name="kokler"/> ek köklerle genişletilebilir; <paramref name="ikinciEkKelimeYazimi"/>
    /// 2 ve 3 ekli kelimelerin yazımını değiştirir (ek dizilimi aynı kalır).
    /// </summary>
    public static KelimeVerisi Goz(string[]? kokler = null, string ikinciEkKelimeYazimi = "cü")
        => new(
            kokler ?? new[] { "göz" },
            new[] { "lük", "cü", "ler", "x" },
            new[]
            {
                new KelimeKaydi("gözlük", "göz", new[] { "lük" }),
                new KelimeKaydi("gözlük" + ikinciEkKelimeYazimi, "göz", new[] { "lük", "cü" }),
                new KelimeKaydi("gözlük" + ikinciEkKelimeYazimi + "ler", "göz", new[] { "lük", "cü", "ler" }),
            });

    /// <summary>göz: 3 kelime (1, 2, 3 ek), el: 1 kelime (1 ek).</summary>
    public static KelimeVerisi GozVeEl()
        => new(
            new[] { "göz", "el" },
            new[] { "lük", "cü", "ler", "ci" },
            new[]
            {
                new KelimeKaydi("gözlük", "göz", new[] { "lük" }),
                new KelimeKaydi("gözlükcü", "göz", new[] { "lük", "cü" }),
                new KelimeKaydi("gözlükcüler", "göz", new[] { "lük", "cü", "ler" }),
                new KelimeKaydi("elci", "el", new[] { "ci" }),
            });

    /// <summary>göz: 2 kelime, el: 1 kelime, ev: 1 kelime, ay: 1 kelime.</summary>
    public static KelimeVerisi DortKok()
        => new(
            new[] { "göz", "el", "ev", "ay" },
            new[] { "lük", "cü", "ci", "ler", "lar", "x" },
            new[]
            {
                new KelimeKaydi("gözlük", "göz", new[] { "lük" }),
                new KelimeKaydi("gözlükcü", "göz", new[] { "lük", "cü" }),
                new KelimeKaydi("elci", "el", new[] { "ci" }),
                new KelimeKaydi("evler", "ev", new[] { "ler" }),
                new KelimeKaydi("aylar", "ay", new[] { "lar" }),
            });
}
