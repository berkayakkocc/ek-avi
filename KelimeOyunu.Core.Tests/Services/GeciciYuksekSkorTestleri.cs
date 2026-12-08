using KelimeOyunu.Core.Abstractions;
using KelimeOyunu.Domain.Models;
using KelimeOyunu.Domain.Services;

namespace KelimeOyunu.Core.Tests.Services;

/// <summary>
/// GECICI: Yuksek skor kaydi artik KelimeTuru'nde degil. Bu testler, eski davranisi
/// OyunViewModel'deki koprunun birebir kopyasi olan yardimciyla korur.
/// Asama 2'de OyunServisi ile birlikte Application.Tests'e tasinacak.
/// </summary>
public class GeciciYuksekSkorTestleri
{
    private sealed class SahteSkorDeposu : IEnYuksekSkorDeposu
    {
        public int Skor { get; set; }
        public int OkumaSayisi { get; private set; }
        public List<int> Yazilanlar { get; } = new();

        public int YuksekSkoriGetir()
        {
            OkumaSayisi++;
            return Skor;
        }

        public void YuksekSkoriKaydet(int skor)
        {
            Yazilanlar.Add(skor);
            Skor = skor;
        }
    }

    private static KelimeVerisi Veri() => new(
        new[] { "göz" },
        new[] { "lük", "cü", "ler", "x" },
        new[]
        {
            new KelimeKaydi("gözlük", "göz", new[] { "lük" }),
            new KelimeKaydi("gözlükcü", "göz", new[] { "lük", "cü" }),
            new KelimeKaydi("gözlükcüler", "göz", new[] { "lük", "cü", "ler" }),
        });

    private static (KelimeTuru Tur, SahteSkorDeposu Depo) Olustur(int mevcutSkor = 0)
    {
        var depo = new SahteSkorDeposu { Skor = mevcutSkor };
        return (new KelimeTuru(Veri(), new Random(7)), depo);
    }

    private static void Gonder(KelimeTuru tur, SahteSkorDeposu depo, params string[] kartlar)
    {
        tur.Gonder(kartlar);
        if (tur.TurBittiMi && tur.ToplamSkor > depo.YuksekSkoriGetir())
        {
            depo.YuksekSkoriKaydet(tur.ToplamSkor);
        }
    }

    private static void GecersizDoldur(KelimeTuru tur, SahteSkorDeposu depo, int adet)
    {
        for (var i = 0; i < adet; i++)
        {
            Gonder(tur, depo, "x");
        }
    }

    [Fact]
    public void TurSonu_SkorYuksekSkordenBuyukse_Yazilir()
    {
        var (tur, depo) = Olustur(mevcutSkor: 1);
        Gonder(tur, depo, "lük");
        GecersizDoldur(tur, depo, 9);

        Assert.Equal(new[] { 2 }, depo.Yazilanlar);
        Assert.True(depo.OkumaSayisi > 0);
    }

    [Theory]
    [InlineData(2)]
    [InlineData(5)]
    [InlineData(10)]
    public void TurSonu_SkorYuksekSkordenBuyukDegilse_Yazilmaz(int mevcut)
    {
        var (tur, depo) = Olustur(mevcutSkor: mevcut);
        Gonder(tur, depo, "lük");
        GecersizDoldur(tur, depo, 9);

        Assert.Empty(depo.Yazilanlar);
        Assert.Equal(mevcut, depo.Skor);
    }

    [Fact]
    public void TurSonuGelmeden_Yazilmaz()
    {
        var (tur, depo) = Olustur();
        Gonder(tur, depo, "lük");
        GecersizDoldur(tur, depo, 8);

        Assert.Empty(depo.Yazilanlar);
    }
}
