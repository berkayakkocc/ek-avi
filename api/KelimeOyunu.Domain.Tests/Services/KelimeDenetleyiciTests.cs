using KelimeOyunu.Domain.Models;
using KelimeOyunu.Domain.Services;

namespace KelimeOyunu.Domain.Tests.Services;

// Veri odaklı vakalar (geçerli/geçersiz kombinasyonlar, tr-TR büyük/küçük harf) shared/test-vakalari.json'a taşındı;
// bkz. OrtakVakaTestleri. Burada C#'a özgü null/boş argüman davranışı kalır.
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
