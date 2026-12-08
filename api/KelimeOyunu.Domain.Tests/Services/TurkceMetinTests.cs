using KelimeOyunu.Domain.Services;

namespace KelimeOyunu.Domain.Tests.Services;

public class TurkceMetinTests
{
    [Fact]
    public void Normalize_BuyukIsik_KucukIsigaEsittir()
    {
        Assert.Equal(TurkceMetin.Normalize("ışık"), TurkceMetin.Normalize("IŞIK"));
        Assert.Equal("ısık", TurkceMetin.Normalize("ISIK"));
    }

    [Fact]
    public void Normalize_NoktaliIVeNoktasizI_Karismaz()
    {
        Assert.Equal("i", TurkceMetin.Normalize("İ"));
        Assert.Equal("ı", TurkceMetin.Normalize("I"));
        Assert.NotEqual(TurkceMetin.Normalize("i"), TurkceMetin.Normalize("ı"));
        Assert.NotEqual(TurkceMetin.Normalize("İ"), TurkceMetin.Normalize("I"));
    }

    [Theory]
    [InlineData(null)]
    [InlineData("")]
    [InlineData("   ")]
    public void Normalize_BosGiris_BosDizeDoner(string? girdi)
        => Assert.Equal(string.Empty, TurkceMetin.Normalize(girdi));

    [Fact]
    public void Normalize_BasSonBosluklariKirpar()
        => Assert.Equal("göz", TurkceMetin.Normalize("  GÖZ "));
}
