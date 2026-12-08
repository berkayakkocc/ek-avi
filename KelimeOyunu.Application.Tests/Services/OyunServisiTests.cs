using KelimeOyunu.Application.Ports;
using KelimeOyunu.Application.Services;
using KelimeOyunu.Domain.Models;

namespace KelimeOyunu.Application.Tests.Services;

public class OyunServisiTests
{
    // Aşama 5'te TestHelpers'a taşınacak.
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

    private static (OyunServisi Servis, SahteSkorDeposu Depo) Olustur(int mevcutSkor = 0)
    {
        var depo = new SahteSkorDeposu { Skor = mevcutSkor };
        var servis = new OyunServisi(depo);
        servis.Baslat(Veri(), new Random(7));
        return (servis, depo);
    }

    private static void GecersizDoldur(OyunServisi servis, int adet)
    {
        for (var i = 0; i < adet; i++)
        {
            servis.Gonder(new[] { "x" });
        }
    }

    [Fact]
    public void TurSonu_SkorYuksekSkordenBuyukse_Yazilir()
    {
        var (servis, depo) = Olustur(mevcutSkor: 1);
        servis.Gonder(new[] { "lük" });
        GecersizDoldur(servis, 9);

        Assert.Equal(new[] { 2 }, depo.Yazilanlar);
        Assert.True(depo.OkumaSayisi > 0);
    }

    [Fact]
    public void TurSonu_MevcutSkorSifirken_Yazilir()
    {
        var (servis, depo) = Olustur();
        servis.Gonder(new[] { "lük" });
        GecersizDoldur(servis, 9);

        Assert.True(servis.TurBittiMi);
        Assert.Equal(new[] { 2 }, depo.Yazilanlar);
    }

    [Theory]
    [InlineData(2)]
    [InlineData(5)]
    [InlineData(10)]
    public void TurSonu_SkorYuksekSkordenBuyukDegilse_Yazilmaz(int mevcut)
    {
        var (servis, depo) = Olustur(mevcutSkor: mevcut);
        servis.Gonder(new[] { "lük" });
        GecersizDoldur(servis, 9);

        Assert.Empty(depo.Yazilanlar);
        Assert.Equal(mevcut, depo.Skor);
    }

    [Fact]
    public void TurSonuGelmeden_Yazilmaz()
    {
        var (servis, depo) = Olustur();
        servis.Gonder(new[] { "lük" });
        GecersizDoldur(servis, 8);

        Assert.False(servis.TurBittiMi);
        Assert.Empty(depo.Yazilanlar);
    }

    [Fact]
    public void Gonder_SonucuVeTurDurumunuIletir()
    {
        var (servis, _) = Olustur();
        var sonuc = servis.Gonder(new[] { "lük" });

        Assert.Equal(GonderimDurumu.Gecerli, sonuc.Durum);
        Assert.Equal(2, servis.ToplamSkor);
        Assert.Equal(9, servis.KalanHamle);
        Assert.Equal("göz", servis.Kok);
        Assert.Equal(1, servis.KokBulunanSayisi);
        Assert.Equal(3, servis.KokToplamSayisi);
        Assert.Contains("lük", servis.Kartlar);
        Assert.NotEmpty(servis.BulunmamisEkSayilari);
    }

    [Fact]
    public void YeniTur_SkoruVeHamleyiSifirlar()
    {
        var (servis, _) = Olustur();
        servis.Gonder(new[] { "lük" });
        servis.YeniTur();

        Assert.Equal(0, servis.ToplamSkor);
        Assert.Equal(10, servis.KalanHamle);
    }

    [Fact]
    public void YuksekSkoriGetir_DeponunDegeriniDondurur()
    {
        var (servis, _) = Olustur(mevcutSkor: 7);

        Assert.Equal(7, servis.YuksekSkoriGetir());
    }

    [Fact]
    public void Baslatilmadan_Kullanilirsa_Hata()
    {
        var servis = new OyunServisi(new SahteSkorDeposu());

        Assert.False(servis.Baslatildi);
        Assert.Throws<InvalidOperationException>(() => servis.Kok);
        Assert.Throws<InvalidOperationException>(() => servis.Gonder(new[] { "lük" }));
    }

    [Fact]
    public void Baslat_SonrasiBaslatildiTrueOlur()
    {
        var (servis, _) = Olustur();

        Assert.True(servis.Baslatildi);
    }

    [Fact]
    public void Baslat_RastgeleVerilmezse_Calisir()
    {
        var servis = new OyunServisi(new SahteSkorDeposu());
        servis.Baslat(Veri());

        Assert.Equal("göz", servis.Kok);
    }

    [Fact]
    public void Olusturucu_NullDeposuReddeder()
        => Assert.Throws<ArgumentNullException>(() => new OyunServisi(null!));

    [Fact]
    public void Baslat_NullVeriyiReddeder()
    {
        var servis = new OyunServisi(new SahteSkorDeposu());

        Assert.Throws<ArgumentNullException>(() => servis.Baslat(null!));
    }
}
