using KelimeOyunu.Domain.Rules;

namespace KelimeOyunu.Domain.Tests.Rules;

public class OyunKurallariTests
{
    [Fact]
    public void Sabitler_MvpKurallariniYansitir()
    {
        Assert.Equal(10, OyunKurallari.HamleSiniri);
        Assert.Equal(3, OyunKurallari.EnFazlaEkSayisi);
    }

    [Theory]
    [InlineData(0, 1)]
    [InlineData(1, 2)]
    [InlineData(2, 3)]
    [InlineData(3, 4)]
    public void PuanHesapla_EkSayisiArtiBir(int ekSayisi, int beklenen)
        => Assert.Equal(beklenen, OyunKurallari.PuanHesapla(ekSayisi));
}
