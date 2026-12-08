using KelimeOyunu.Core.Abstractions;
using KelimeOyunu.Core.Models;
using KelimeOyunu.Core.Services;

namespace KelimeOyunu.Core.Tests.Services;

public class KelimeTuruBulunmamisTests
{
    private sealed class SahteSkorDeposu : IEnYuksekSkorDeposu
    {
        public int YuksekSkoriGetir() => 0;

        public void YuksekSkoriKaydet(int skor)
        {
        }
    }

    // göz: 3 kelime (1, 2, 3 ek), el: 1 kelime (1 ek).
    private static KelimeVerisi Veri() => new(
        new[] { "göz", "el" },
        new[] { "lük", "cü", "ler", "ci" },
        new[]
        {
            new KelimeKaydi("gözlük", "göz", new[] { "lük" }),
            new KelimeKaydi("gözlükcü", "göz", new[] { "lük", "cü" }),
            new KelimeKaydi("gözlükcüler", "göz", new[] { "lük", "cü", "ler" }),
            new KelimeKaydi("elci", "el", new[] { "ci" }),
        });

    private static KelimeTuru TurOlustur(string kok)
    {
        for (var tohum = 0; tohum < 100; tohum++)
        {
            var tur = new KelimeTuru(Veri(), new SahteSkorDeposu(), new Random(tohum));
            if (tur.Kok == kok)
            {
                return tur;
            }
        }

        throw new InvalidOperationException($"{kok} ile başlayan tohum bulunamadı.");
    }

    [Fact]
    public void BaslangicTa_KokunTumKelimeleriBulunmamistir_SiraliDoner()
    {
        var tur = TurOlustur("göz");

        Assert.Equal(new[] { 1, 2, 3 }, tur.BulunmamisEkSayilari.ToArray());
    }

    [Fact]
    public void BirKelimeBulunmusKokta_IkiEleman()
    {
        var tur = TurOlustur("göz");

        tur.Gonder(new[] { "lük", "cü" });

        Assert.Equal(new[] { 1, 3 }, tur.BulunmamisEkSayilari.ToArray());
        Assert.Equal(2, tur.BulunmamisEkSayilari.Count);
    }

    [Fact]
    public void KelimeBulununca_Azalir_GecersizVeTekrarGonderimDegistirmez()
    {
        var tur = TurOlustur("göz");

        tur.Gonder(new[] { "lük" });
        Assert.Equal(2, tur.BulunmamisEkSayilari.Count);

        tur.Gonder(new[] { "lük" });
        tur.Gonder(new[] { "ci" });
        Assert.Equal(2, tur.BulunmamisEkSayilari.Count);

        tur.Gonder(new[] { "lük", "cü" });
        Assert.Single(tur.BulunmamisEkSayilari);
    }

    [Fact]
    public void Sirali_BuyukEkSayisiOnceBulununcaDaKucundenBuyuge()
    {
        var tur = TurOlustur("göz");

        tur.Gonder(new[] { "lük" });

        Assert.Equal(new[] { 2, 3 }, tur.BulunmamisEkSayilari.ToArray());
    }

    [Fact]
    public void YeniKokteYeniKokeGoreHesaplanir()
    {
        var tur = TurOlustur("göz");

        tur.Gonder(new[] { "lük" });
        tur.Gonder(new[] { "lük", "cü" });
        var sonuc = tur.Gonder(new[] { "lük", "cü", "ler" });

        Assert.True(sonuc.KokDegisti);
        Assert.Equal("el", tur.Kok);
        Assert.Equal(new[] { 1 }, tur.BulunmamisEkSayilari.ToArray());
    }

    [Fact]
    public void TumKoklerTamamlandi_BosListeDoner()
    {
        var veri = new KelimeVerisi(
            new[] { "göz" },
            new[] { "lük" },
            new[] { new KelimeKaydi("gözlük", "göz", new[] { "lük" }) });
        var tur = new KelimeTuru(veri, new SahteSkorDeposu(), new Random(1));

        tur.Gonder(new[] { "lük" });

        Assert.True(tur.TumKoklerTamamlandi);
        Assert.Empty(tur.BulunmamisEkSayilari);
    }

    [Fact]
    public void EkiOlmayanKelime_SifirEkSayisiOlarakDoner()
    {
        var veri = new KelimeVerisi(
            new[] { "göz" },
            new[] { "lük" },
            new[]
            {
                new KelimeKaydi("göz", "göz", Array.Empty<string>()),
                new KelimeKaydi("gözlük", "göz", new[] { "lük" }),
            });
        var tur = new KelimeTuru(veri, new SahteSkorDeposu(), new Random(1));

        Assert.Equal(new[] { 0, 1 }, tur.BulunmamisEkSayilari.ToArray());
    }

    [Fact]
    public void YeniTur_ListeyiYenidenHesaplar()
    {
        var tur = TurOlustur("göz");
        tur.Gonder(new[] { "lük" });

        tur.YeniTur();

        var beklenen = tur.Kok == "göz" ? new[] { 1, 2, 3 } : new[] { 1 };
        Assert.Equal(beklenen, tur.BulunmamisEkSayilari.ToArray());
    }

    [Fact]
    public void DonusTipi_TamOlarakIReadOnlyListInt()
    {
        var ozellik = typeof(KelimeTuru).GetProperty(nameof(KelimeTuru.BulunmamisEkSayilari));

        Assert.NotNull(ozellik);
        Assert.Equal(typeof(IReadOnlyList<int>), ozellik!.PropertyType);
    }
}
