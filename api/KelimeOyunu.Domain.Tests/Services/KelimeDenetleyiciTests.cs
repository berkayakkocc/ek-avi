using KelimeOyunu.Domain.Models;
using KelimeOyunu.Domain.Services;

namespace KelimeOyunu.Domain.Tests.Services;

public class KelimeDenetleyiciTests
{
    private static KelimeDenetleyici Olustur()
    {
        var veri = new KelimeVerisi(
            new[] { "göz", "ışık", "kitap" },
            new[] { "lük", "çü", "lı" },
            new[]
            {
                new KelimeKaydi("gözlük", "göz", new[] { "lük" }),
                new KelimeKaydi("gözlükçü", "göz", new[] { "lük", "çü" }),
                new KelimeKaydi("ışıklı", "ışık", new[] { "lı" }),
            });
        return new KelimeDenetleyici(veri);
    }

    [Fact]
    public void GecerliMi_GozLukCu_Kabul()
        => Assert.True(Olustur().GecerliMi("göz", new[] { "lük", "çü" }));

    [Fact]
    public void GecerliMi_ListedeOlmayan_Ret()
        => Assert.False(Olustur().GecerliMi("kitap", new[] { "lük" }));

    [Fact]
    public void GecerliMi_EkSirasiTers_Ret()
        => Assert.False(Olustur().GecerliMi("göz", new[] { "çü", "lük" }));

    [Fact]
    public void GecerliMi_DortEk_Ret()
        => Assert.False(Olustur().GecerliMi("göz", new[] { "lük", "çü", "lı", "lük" }));

    [Fact]
    public void GecerliMi_BuyukHarfIsik_Kabul()
        => Assert.True(Olustur().GecerliMi("IŞIK", new[] { "LI" }));

    [Fact]
    public void GecerliMi_BuyukIVeIyiAyirir()
    {
        Assert.True(Olustur().GecerliMi("IŞIK", new[] { "LI" }));
        Assert.False(Olustur().GecerliMi("İŞİK", new[] { "Lİ" }));
    }

    [Fact]
    public void GecerliMi_BuyukHarfGoz_Kabul()
        => Assert.True(Olustur().GecerliMi("GÖZ", new[] { "LÜK" }));

    [Theory]
    [InlineData(null)]
    [InlineData("")]
    [InlineData("  ")]
    public void GecerliMi_BosKok_Ret(string? kok)
        => Assert.False(Olustur().GecerliMi(kok, new[] { "lük" }));

    [Fact]
    public void GecerliMi_NullVeBosEkler_Ret()
    {
        Assert.False(Olustur().GecerliMi("göz", null));
        Assert.False(Olustur().GecerliMi("göz", Array.Empty<string>()));
    }

    [Fact]
    public void GecerliMi_EklerdeNullVeyaBosEleman_Ret()
    {
        Assert.False(Olustur().GecerliMi("göz", new string?[] { null }!));
        Assert.False(Olustur().GecerliMi("göz", new[] { "" }));
    }

    [Fact]
    public void Olustur_NullVeri_ArgumentNullException()
        => Assert.Throws<ArgumentNullException>(() => new KelimeDenetleyici(null!));
}
