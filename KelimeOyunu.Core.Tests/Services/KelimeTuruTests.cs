using KelimeOyunu.Core.Abstractions;
using KelimeOyunu.Core.Models;
using KelimeOyunu.Core.Services;

namespace KelimeOyunu.Core.Tests.Services;

public class KelimeTuruTests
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
        new[] { "göz", "bos" },
        new[] { "lük", "cü", "ler", "x" },
        new[]
        {
            new KelimeKaydi("gözlük", "göz", new[] { "lük" }),
            new KelimeKaydi("gözlükçü", "göz", new[] { "lük", "cü" }),
            new KelimeKaydi("gözlükçüler", "göz", new[] { "lük", "cü", "ler" }),
        });

    private static (KelimeTuru Tur, SahteSkorDeposu Depo) Olustur(int baslangicSkoru = 0)
    {
        var depo = new SahteSkorDeposu { Skor = baslangicSkoru };
        return (new KelimeTuru(Veri(), depo, new Random(7)), depo);
    }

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
        var (tur, _) = Olustur();

        Assert.Equal("göz", tur.Kok);
        Assert.Equal(new[] { "cü", "ler", "lük" }, tur.Kartlar.OrderBy(k => k).ToArray());
        Assert.Equal(KelimeTuru.HamleSiniri, tur.KalanHamle);
        Assert.True(tur.Gonder(new[] { "lük" }).Durum == GonderimDurumu.Gecerli);
    }

    [Fact]
    public void Gonder_GecerliKelime_FormuleGorePuanVerir()
    {
        var (tur, _) = Olustur();

        Assert.Equal(2, tur.Gonder(new[] { "lük" }).Puan);
        Assert.Equal(3, tur.Gonder(new[] { "lük", "cü" }).Puan);
        Assert.Equal(4, tur.Gonder(new[] { "lük", "cü", "ler" }).Puan);
        Assert.Equal(9, tur.ToplamSkor);
        Assert.Equal(1, KelimeTuru.PuanHesapla(0));
    }

    [Fact]
    public void Gonder_Gecersiz_PuanSifirHamleSayilir()
    {
        var (tur, _) = Olustur();

        var sonuc = tur.Gonder(new[] { "cü" });

        Assert.Equal(GonderimDurumu.Gecersiz, sonuc.Durum);
        Assert.Equal(0, sonuc.Puan);
        Assert.Equal(9, tur.KalanHamle);
    }

    [Fact]
    public void Gonder_AyniKelimeIkinciKez_ZatenBulundu()
    {
        var (tur, _) = Olustur();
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
        var (tur, _) = Olustur();

        var sonuc = tur.Gonder(new[] { "lük", "cü", "ler", "lük" });

        Assert.Equal(GonderimDurumu.Gecersiz, sonuc.Durum);
        Assert.Equal(0, sonuc.Puan);
        Assert.Equal(9, tur.KalanHamle);
    }

    [Fact]
    public void Gonder_OnuncuHamledeTurBiter_OnBirinciReddedilir()
    {
        var (tur, _) = Olustur();

        HamleDoldur(tur, 9);
        Assert.False(tur.TurBittiMi);
        tur.Gonder(new[] { "x" });

        Assert.True(tur.TurBittiMi);
        Assert.Equal(0, tur.KalanHamle);
        Assert.Throws<InvalidOperationException>(() => tur.Gonder(new[] { "lük" }));
    }

    [Fact]
    public void TurSonu_SkorYuksekSkordenBuyukse_Yazilir()
    {
        var (tur, depo) = Olustur(baslangicSkoru: 1);
        tur.Gonder(new[] { "lük" });
        HamleDoldur(tur, 9);

        Assert.Equal(new[] { 2 }, depo.Yazilanlar);
        Assert.True(depo.OkumaSayisi > 0);
    }

    [Theory]
    [InlineData(2)]
    [InlineData(5)]
    public void TurSonu_SkorYuksekSkordenBuyukDegilse_Yazilmaz(int mevcut)
    {
        var (tur, depo) = Olustur(baslangicSkoru: mevcut);
        tur.Gonder(new[] { "lük" });
        HamleDoldur(tur, 9);

        Assert.Empty(depo.Yazilanlar);
    }

    [Fact]
    public void YeniTur_SayacVeSkoruSifirlar()
    {
        var (tur, _) = Olustur();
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
        var depo = new SahteSkorDeposu();
        var rastgele = new Random(1);
        var koksuz = new KelimeVerisi(new[] { "a" }, new[] { "b" }, new[] { new KelimeKaydi("xy", "x", new[] { "y" }) });

        Assert.Throws<ArgumentNullException>(() => new KelimeTuru(null!, depo, rastgele));
        Assert.Throws<ArgumentNullException>(() => new KelimeTuru(Veri(), null!, rastgele));
        Assert.Throws<ArgumentNullException>(() => new KelimeTuru(Veri(), depo, null!));
        Assert.Throws<InvalidOperationException>(() => new KelimeTuru(koksuz, depo, rastgele));
        Assert.Throws<ArgumentNullException>(() => Olustur().Tur.Gonder(null!));
    }

    [Fact]
    public void Kok_TuretmesiOlmayanKokSecilmez()
    {
        for (var tohum = 0; tohum < 20; tohum++)
        {
            var tur = new KelimeTuru(Veri(), new SahteSkorDeposu(), new Random(tohum));
            Assert.Equal("göz", tur.Kok);
        }
    }
}
