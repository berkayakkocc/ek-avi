using System.Text;
using KelimeOyunu.Domain.Models;
using KelimeOyunu.Core.Infrastructure;

namespace KelimeOyunu.Core.Tests.Infrastructure;

public class KelimeDeposuTests
{
    private static MemoryStream Akis(string json) => new(Encoding.UTF8.GetBytes(json));

    [Fact]
    public void Yukle_GercekDosya_20Kok17Kart60Kelime()
    {
        using var dosya = File.OpenRead(Path.Combine(AppContext.BaseDirectory, "kelimeler.json"));
        var veri = KelimeDeposu.Yukle(dosya);
        Assert.Equal(20, veri.Roots.Count);
        Assert.Equal(17, veri.Cards.Count);
        Assert.Equal(60, veri.Words.Count);
        Assert.Contains(veri.Words, k => k.Word == "gözlükçü" && k.Root == "göz" && k.Affixes.SequenceEqual(new[] { "lük", "çü" }));
    }

    [Fact]
    public void Yukle_NullAkis_ArgumentNullException()
        => Assert.Throws<ArgumentNullException>(() => KelimeDeposu.Yukle(null));

    [Theory]
    [InlineData("")]
    [InlineData("{ bozuk json")]
    [InlineData("null")]
    [InlineData("[]")]
    [InlineData("{\"roots\":[\"a\"],\"cards\":[\"b\"]}")]
    [InlineData("{\"roots\":[],\"cards\":[\"b\"],\"words\":[]}")]
    [InlineData("{\"roots\":[\"a\"],\"cards\":[\"b\"],\"words\":[{\"word\":\"ab\",\"root\":\"a\"}]}")]
    [InlineData("{\"roots\":[\"a\"],\"cards\":[\"b\"],\"words\":[{\"word\":\"\",\"root\":\"a\",\"affixes\":[\"b\"]}]}")]
    public void Yukle_BozukVeyaEksikJson_KelimeVerisiHatasiFirlatir(string json)
        => Assert.Throws<KelimeVerisiHatasi>(() => KelimeDeposu.Yukle(Akis(json)));
}
