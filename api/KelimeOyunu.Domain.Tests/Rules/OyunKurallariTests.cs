using KelimeOyunu.Domain.Rules;

namespace KelimeOyunu.Domain.Tests.Rules;

// PuanHesapla vakaları shared/test-vakalari.json "puan" kategorisine taşındı (OrtakVakaTestleri).
public class OyunKurallariTests
{
    [Fact]
    public void Sabitler_MvpKurallariniYansitir()
    {
        Assert.Equal(10, OyunKurallari.HamleSiniri);
        Assert.Equal(3, OyunKurallari.EnFazlaEkSayisi);
    }
}
