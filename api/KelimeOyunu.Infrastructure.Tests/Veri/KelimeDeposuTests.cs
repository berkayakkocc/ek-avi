using System.Text;
using KelimeOyunu.Domain.Models;
using KelimeOyunu.Infrastructure.Veri;

namespace KelimeOyunu.Infrastructure.Tests.Veri;

public class KelimeDeposuTests
{
    private static MemoryStream Akis(string json) => new(Encoding.UTF8.GetBytes(json));

    [Fact]
    public void Yukle_GercekDosya_EnAz100Kok17Kart300Kelime()
    {
        using var dosya = File.OpenRead(Path.Combine(AppContext.BaseDirectory, "kelimeler.json"));
        var veri = KelimeDeposu.Yukle(dosya);
        Assert.True(veri.Roots.Count >= 100);
        Assert.True(veri.Cards.Count >= 17);
        Assert.True(veri.Words.Count >= 300);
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
