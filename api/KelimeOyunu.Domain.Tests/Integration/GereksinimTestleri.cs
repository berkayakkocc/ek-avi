using System.Globalization;
using KelimeOyunu.Domain.Models;
using KelimeOyunu.Domain.Rules;
using KelimeOyunu.Domain.Services;
using KelimeOyunu.TestHelpers.Veri;

namespace KelimeOyunu.Domain.Tests.Integration;

public class GecerliKelimeKabulTestleri
{
    [Fact]
    public void GecerliMi_VeridekiHerKokunHerKelimesi_Kabul()
    {
        var veri = GercekVeri.Yukle();
        var denetleyici = new KelimeDenetleyici(veri);
        var hatalar = new List<string>();

        foreach (var kok in veri.Roots)
        {
            foreach (var kayit in veri.Words.Where(k => GercekVeri.Norm(k.Root) == GercekVeri.Norm(kok)))
            {
                if (!denetleyici.GecerliMi(kok, kayit.Affixes))
                {
                    hatalar.Add($"{kok} + [{string.Join(", ", kayit.Affixes)}] ({kayit.Word}) reddedildi");
                }
            }
        }

        Assert.True(hatalar.Count == 0, string.Join(Environment.NewLine, hatalar));
    }

    [Fact]
    public void GecerliMi_BirIkiUcKartliTumSiraliBirlesimler_YalnizcaListedekilerKabul()
    {
        var veri = GercekVeri.Yukle();
        var denetleyici = new KelimeDenetleyici(veri);
        var listedekiler = veri.Words
            .Select(k => GercekVeri.Anahtar(k.Root, k.Affixes))
            .ToHashSet(StringComparer.Ordinal);
        var hatalar = new List<string>();
        var sayac = 0;

        foreach (var kok in veri.Roots)
        {
            foreach (var dizi in GercekVeri.Diziler(veri.Cards, 1, 3))
            {
                sayac++;
                var beklenen = listedekiler.Contains(GercekVeri.Anahtar(kok, dizi));
                var gercek = denetleyici.GecerliMi(kok, dizi);
                if (beklenen != gercek && hatalar.Count < 50)
                {
                    hatalar.Add($"kok='{kok}' ekler=[{string.Join(", ", dizi)}] beklenen={beklenen} gercek={gercek}");
                }
            }
        }

        Assert.Equal(veri.Roots.Count * (17 + 17 * 17 + 17 * 17 * 17), sayac);
        Assert.True(hatalar.Count == 0, string.Join(Environment.NewLine, hatalar));
    }

    [Fact]
    public void GecerliMi_DortKartliHerDizi_ListedekiKelimeyeBenzese_deReddedilir()
    {
        var veri = GercekVeri.Yukle();
        var denetleyici = new KelimeDenetleyici(veri);
        var hatalar = new List<string>();

        foreach (var kayit in veri.Words)
        {
            // Listedeki kelimenin eklerine bir kart daha eklenmiş 4'lü (veya daha kısa listelerden 4'e tamamlanmış) diziler.
            foreach (var kart in veri.Cards)
            {
                var dortlu = kayit.Affixes.Concat(Enumerable.Repeat(kart, 4 - kayit.Affixes.Count)).ToList();
                if (dortlu.Count == 4 && denetleyici.GecerliMi(kayit.Root, dortlu))
                {
                    hatalar.Add($"{kayit.Root} + [{string.Join(", ", dortlu)}] kabul edildi");
                }
            }
        }

        Assert.True(hatalar.Count == 0, string.Join(Environment.NewLine, hatalar));
    }
}

public class TurKurallariTestleri
{
    private static KelimeTuru Olustur() => new(OrnekVeri.Goz(), new Random(42));

    private static void Gecersizler(KelimeTuru tur, int adet)
    {
        for (var i = 0; i < adet; i++)
        {
            tur.Gonder(new[] { "x" });
        }
    }

    [Fact]
    public void Gonder_HerCagri_TamBirHamleKullanir()
    {
        var tur = Olustur();

        for (var i = 1; i <= 9; i++)
        {
            tur.Gonder(new[] { "x" });
            Assert.Equal(10 - i, tur.KalanHamle);
            Assert.False(tur.TurBittiMi);
        }

        tur.Gonder(new[] { "x" });
        Assert.True(tur.TurBittiMi);
        Assert.Equal(0, tur.KalanHamle);
    }

    [Fact]
    public void Gonder_OnBirinciHamle_ReddedilirVeDurumDegismez()
    {
        var tur = Olustur();
        tur.Gonder(new[] { "lük" });
        Gecersizler(tur, 9);
        var skor = tur.ToplamSkor;

        Assert.ThrowsAny<Exception>(() => tur.Gonder(new[] { "lük", "cü" }));

        Assert.Equal(skor, tur.ToplamSkor);
        Assert.Equal(0, tur.KalanHamle);
    }

    [Fact]
    public void YeniTur_HamleVeSkoruSifirlarVeGecerliTuretmesiOlanKokSecer()
    {
        var veri = GercekVeri.Yukle();
        var tur = new KelimeTuru(veri, new Random(3));
        var denetleyici = new KelimeDenetleyici(veri);

        for (var i = 0; i < 25; i++)
        {
            var kok = tur.Kok;
            var gecerli = tur.Kartlar.Any(k => denetleyici.GecerliMi(kok, new[] { k }))
                || veri.Words.Any(w => GercekVeri.Norm(w.Root) == GercekVeri.Norm(kok));
            Assert.True(gecerli, $"'{kok}' icin gecerli turetme yok");
            Assert.NotEmpty(tur.Kartlar);

            tur.Gonder(new[] { "zzz" });
            tur.YeniTur();

            Assert.Equal(OyunKurallari.HamleSiniri, tur.KalanHamle);
            Assert.Equal(0, tur.ToplamSkor);
            Assert.False(tur.TurBittiMi);
        }
    }
}

public class TurkceNormalizasyonTestleri
{
    [Fact]
    public void Normalize_MakineKulturuInvariantOlsa_SonucDegismez()
    {
        var onceki = CultureInfo.CurrentCulture;
        try
        {
            CultureInfo.CurrentCulture = CultureInfo.InvariantCulture;
            Assert.Equal("ışık", TurkceMetin.Normalize("IŞIK"));
        }
        finally
        {
            CultureInfo.CurrentCulture = onceki;
        }
    }
}
