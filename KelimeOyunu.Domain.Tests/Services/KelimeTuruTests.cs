using KelimeOyunu.Domain.Models;
using KelimeOyunu.Domain.Rules;
using KelimeOyunu.Domain.Services;

namespace KelimeOyunu.Domain.Tests.Services;

public class KelimeTuruTests
{
    private static KelimeVerisi Veri() => new(
        new[] { "göz", "bos" },
        new[] { "lük", "cü", "ler", "x" },
        new[]
        {
            new KelimeKaydi("gözlük", "göz", new[] { "lük" }),
            new KelimeKaydi("gözlükçü", "göz", new[] { "lük", "cü" }),
            new KelimeKaydi("gözlükçüler", "göz", new[] { "lük", "cü", "ler" }),
        });

    private static KelimeTuru Olustur() => new(Veri(), new Random(7));

    private static void HamleDoldur(KelimeTuru tur, int adet)
    {
        for (var i = 0; i < adet; i++)
        {
            tur.Gonder(new[] { "x" });
        }
    }

    [Fact]
    public void TurBasi_KokVeKartSetiVerilir_KokteGecerliTuretmeVardir()
    {
        var tur = Olustur();

        Assert.Equal("göz", tur.Kok);
        Assert.Equal(new[] { "cü", "ler", "lük" }, tur.Kartlar.OrderBy(k => k).ToArray());
        Assert.Equal(OyunKurallari.HamleSiniri, tur.KalanHamle);
        Assert.True(tur.Gonder(new[] { "lük" }).Durum == GonderimDurumu.Gecerli);
    }

    [Fact]
    public void Gonder_GecerliKelime_FormuleGorePuanVerir()
    {
        var tur = Olustur();

        Assert.Equal(2, tur.Gonder(new[] { "lük" }).Puan);
        Assert.Equal(3, tur.Gonder(new[] { "lük", "cü" }).Puan);
        Assert.Equal(4, tur.Gonder(new[] { "lük", "cü", "ler" }).Puan);
        Assert.Equal(9, tur.ToplamSkor);
        Assert.Equal(1, OyunKurallari.PuanHesapla(0));
    }

    [Fact]
    public void Gonder_Gecersiz_PuanSifirHamleSayilir()
    {
        var tur = Olustur();

        var sonuc = tur.Gonder(new[] { "cü" });

        Assert.Equal(GonderimDurumu.Gecersiz, sonuc.Durum);
        Assert.Equal(0, sonuc.Puan);
        Assert.Equal(9, tur.KalanHamle);
    }

    [Fact]
    public void Gonder_AyniKelimeIkinciKez_ZatenBulundu()
    {
        var tur = Olustur();
        tur.Gonder(new[] { "lük" });

        var sonuc = tur.Gonder(new[] { "LÜK" });

        Assert.Equal(GonderimDurumu.ZatenBulundu, sonuc.Durum);
        Assert.Equal(0, sonuc.Puan);
        Assert.Equal(2, tur.ToplamSkor);
        Assert.Equal(8, tur.KalanHamle);
    }

    [Fact]
    public void Gonder_DortKart_GecersizVeBirHamleDuser()
    {
        var tur = Olustur();

        var sonuc = tur.Gonder(new[] { "lük", "cü", "ler", "lük" });

        Assert.Equal(GonderimDurumu.Gecersiz, sonuc.Durum);
        Assert.Equal(0, sonuc.Puan);
        Assert.Equal(9, tur.KalanHamle);
    }

    [Fact]
    public void Gonder_OnuncuHamledeTurBiter_OnBirinciReddedilir()
    {
        var tur = Olustur();

        HamleDoldur(tur, 9);
        Assert.False(tur.TurBittiMi);
        tur.Gonder(new[] { "x" });

        Assert.True(tur.TurBittiMi);
        Assert.Equal(0, tur.KalanHamle);
        Assert.Throws<InvalidOperationException>(() => tur.Gonder(new[] { "lük" }));
    }

    [Fact]
    public void YeniTur_SayacVeSkoruSifirlar()
    {
        var tur = Olustur();
        tur.Gonder(new[] { "lük" });
        HamleDoldur(tur, 9);

        tur.YeniTur();

        Assert.False(tur.TurBittiMi);
        Assert.Equal(10, tur.KalanHamle);
        Assert.Equal(0, tur.ToplamSkor);
        Assert.Equal(GonderimDurumu.Gecerli, tur.Gonder(new[] { "lük" }).Durum);
    }

    [Fact]
    public void Kurucu_NullArgumanVeKoksuzVeri_Firlatir()
    {
        var rastgele = new Random(1);
        var koksuz = new KelimeVerisi(new[] { "a" }, new[] { "b" }, new[] { new KelimeKaydi("xy", "x", new[] { "y" }) });

        Assert.Throws<ArgumentNullException>(() => new KelimeTuru(null!, rastgele));
        Assert.Throws<ArgumentNullException>(() => new KelimeTuru(Veri(), null!));
        Assert.Throws<InvalidOperationException>(() => new KelimeTuru(koksuz, rastgele));
        Assert.Throws<ArgumentNullException>(() => Olustur().Gonder(null!));
    }

    [Fact]
    public void Kok_TuretmesiOlmayanKokSecilmez()
    {
        for (var tohum = 0; tohum < 20; tohum++)
        {
            var tur = new KelimeTuru(Veri(), new Random(tohum));
            Assert.Equal("göz", tur.Kok);
        }
    }
}
