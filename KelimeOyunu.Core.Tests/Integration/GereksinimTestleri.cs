using System.Globalization;
using KelimeOyunu.Core.Abstractions;
using KelimeOyunu.Core.Models;
using KelimeOyunu.Core.Services;
using KelimeOyunu.Core.Infrastructure;

namespace KelimeOyunu.Core.Tests.Integration;

internal static class GercekVeri
{
    public static KelimeVerisi Yukle()
    {
        using var dosya = File.OpenRead(Path.Combine(AppContext.BaseDirectory, "kelimeler.json"));
        return KelimeDeposu.Yukle(dosya);
    }

    public static string Norm(string s) => TurkceMetin.Normalize(s);

    public static string Anahtar(string kok, IEnumerable<string> ekler)
        => string.Join('+', new[] { kok }.Concat(ekler).Select(Norm));

    public static IEnumerable<List<string>> Diziler(IReadOnlyList<string> kartlar, int enAz, int enCok)
    {
        var simdiki = new List<List<string>> { new() };
        for (var uzunluk = 1; uzunluk <= enCok; uzunluk++)
        {
            var sonraki = new List<List<string>>();
            foreach (var onek in simdiki)
            {
                foreach (var kart in kartlar)
                {
                    sonraki.Add(new List<string>(onek) { kart });
                }
            }

            simdiki = sonraki;
            if (uzunluk >= enAz)
            {
                foreach (var dizi in simdiki)
                {
                    yield return dizi;
                }
            }
        }
    }
}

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

    [Fact]
    public void GecerliMi_DortKartliVeriIleListedeOlsaBile_Reddedilir()
    {
        var veri = new KelimeVerisi(
            new[] { "a" },
            new[] { "b", "c", "d", "e" },
            new[] { new KelimeKaydi("abcde", "a", new[] { "b", "c", "d", "e" }) });

        Assert.False(new KelimeDenetleyici(veri).GecerliMi("a", new[] { "b", "c", "d", "e" }));
    }
}

public class VeriTutarliligiTestleri
{
    [Fact]
    public void Veri_HerKayitTutarli()
    {
        var veri = GercekVeri.Yukle();
        var kokler = veri.Roots.Select(GercekVeri.Norm).ToHashSet(StringComparer.Ordinal);
        var kartlar = veri.Cards.Select(GercekVeri.Norm).ToHashSet(StringComparer.Ordinal);
        var hatalar = new List<string>();

        foreach (var k in veri.Words)
        {
            if (!kokler.Contains(GercekVeri.Norm(k.Root)))
            {
                hatalar.Add($"{k.Word}: kok '{k.Root}' roots icinde yok");
            }

            foreach (var ek in k.Affixes.Where(e => !kartlar.Contains(GercekVeri.Norm(e))))
            {
                hatalar.Add($"{k.Word}: ek '{ek}' cards icinde yok");
            }

            if (k.Affixes.Count is < 1 or > 3)
            {
                hatalar.Add($"{k.Word}: ek sayisi {k.Affixes.Count} (1-3 olmali)");
            }

            if (GercekVeri.Norm(k.Root + string.Concat(k.Affixes)) != GercekVeri.Norm(k.Word))
            {
                hatalar.Add($"{k.Word}: kok+ekler='{k.Root + string.Concat(k.Affixes)}' kelimeye esit degil");
            }
        }

        Assert.True(hatalar.Count == 0, string.Join(Environment.NewLine, hatalar));
    }

    [Fact]
    public void Veri_KelimelerTekildir()
    {
        var veri = GercekVeri.Yukle();
        var tekrarlar = veri.Words
            .GroupBy(k => GercekVeri.Norm(k.Word))
            .Where(g => g.Count() > 1)
            .Select(g => $"{g.Key} x{g.Count()}")
            .ToList();

        Assert.True(tekrarlar.Count == 0, string.Join(", ", tekrarlar));
    }

    [Fact]
    public void Veri_HerKokunEnAzBirTuretmesiVar()
    {
        var veri = GercekVeri.Yukle();
        var eksik = veri.Roots
            .Where(kok => !veri.Words.Any(k => GercekVeri.Norm(k.Root) == GercekVeri.Norm(kok)))
            .ToList();

        Assert.True(eksik.Count == 0, "Turetmesi olmayan kokler: " + string.Join(", ", eksik));
    }
}

public class TurKurallariTestleri
{
    private sealed class SahteSkorDeposu : IEnYuksekSkorDeposu
    {
        public int Skor { get; set; }
        public List<int> Yazilanlar { get; } = new();
        public int YuksekSkoriGetir() => Skor;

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
        return (new KelimeTuru(Veri(), depo, new Random(42)), depo);
    }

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
        var (tur, _) = Olustur();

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
        var (tur, _) = Olustur();
        tur.Gonder(new[] { "lük" });
        Gecersizler(tur, 9);
        var skor = tur.ToplamSkor;

        Assert.ThrowsAny<Exception>(() => tur.Gonder(new[] { "lük", "cü" }));

        Assert.Equal(skor, tur.ToplamSkor);
        Assert.Equal(0, tur.KalanHamle);
    }

    [Theory]
    [InlineData(1, 2)]
    [InlineData(2, 3)]
    [InlineData(3, 4)]
    public void Gonder_GecerliKelime_PuanHesaplaKadarPuanVerir(int ekSayisi, int beklenenPuan)
    {
        var (tur, _) = Olustur();
        var kartlar = new[] { "lük", "cü", "ler" }.Take(ekSayisi).ToArray();

        var sonuc = tur.Gonder(kartlar);

        Assert.Equal(GonderimDurumu.Gecerli, sonuc.Durum);
        Assert.Equal(KelimeTuru.PuanHesapla(ekSayisi), sonuc.Puan);
        Assert.Equal(beklenenPuan, sonuc.Puan);
        Assert.Equal(beklenenPuan, tur.ToplamSkor);
    }

    [Fact]
    public void Gonder_GecersizKelime_SifirPuanGecersizDondurur()
    {
        var (tur, _) = Olustur();

        var sonuc = tur.Gonder(new[] { "cü", "lük" });

        Assert.Equal(GonderimDurumu.Gecersiz, sonuc.Durum);
        Assert.Equal(0, sonuc.Puan);
        Assert.Equal(0, tur.ToplamSkor);
        Assert.Equal(9, tur.KalanHamle);
    }

    [Fact]
    public void Gonder_AyniGecerliKelimeTekrar_ZatenBulunduSifirPuan()
    {
        var (tur, _) = Olustur();
        tur.Gonder(new[] { "lük", "cü" });
        var skor = tur.ToplamSkor;

        var sonuc = tur.Gonder(new[] { "lük", "cü" });

        Assert.Equal(GonderimDurumu.ZatenBulundu, sonuc.Durum);
        Assert.Equal(0, sonuc.Puan);
        Assert.Equal(skor, tur.ToplamSkor);
    }

    // MVP.md Kararlar madde 5: 3'ten fazla ek gönderimi GEÇERSİZ sayılır, 1 hamle düşer, puan 0.
    [Fact]
    public void Gonder_DortKart_GecersizSayilirBirHamleDuserPuanSifir()
    {
        var (tur, _) = Olustur();

        var sonuc = tur.Gonder(new[] { "lük", "cü", "ler", "x" });

        Assert.Equal(GonderimDurumu.Gecersiz, sonuc.Durum);
        Assert.Equal(0, sonuc.Puan);
        Assert.Equal(0, tur.ToplamSkor);
        Assert.Equal(9, tur.KalanHamle);
    }

    [Fact]
    public void TurSonu_SkorStoreDanBuyukse_Kaydedilir()
    {
        var (tur, depo) = Olustur(mevcutSkor: 1);
        tur.Gonder(new[] { "lük" });
        Gecersizler(tur, 9);

        Assert.Equal(new[] { 2 }, depo.Yazilanlar);
    }

    [Theory]
    [InlineData(2)]
    [InlineData(10)]
    public void TurSonu_SkorStoreDanBuyukDegilse_Kaydedilmez(int mevcut)
    {
        var (tur, depo) = Olustur(mevcutSkor: mevcut);
        tur.Gonder(new[] { "lük" });
        Gecersizler(tur, 9);

        Assert.Empty(depo.Yazilanlar);
        Assert.Equal(mevcut, depo.Skor);
    }

    [Fact]
    public void TurSonuGelmeden_Kaydedilmez()
    {
        var (tur, depo) = Olustur();
        tur.Gonder(new[] { "lük" });
        Gecersizler(tur, 8);

        Assert.Empty(depo.Yazilanlar);
    }

    [Fact]
    public void YeniTur_HamleVeSkoruSifirlarVeGecerliTuretmesiOlanKokSecer()
    {
        var veri = GercekVeri.Yukle();
        var depo = new SahteSkorDeposu();
        var tur = new KelimeTuru(veri, depo, new Random(3));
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

            Assert.Equal(KelimeTuru.HamleSiniri, tur.KalanHamle);
            Assert.Equal(0, tur.ToplamSkor);
            Assert.False(tur.TurBittiMi);
        }
    }
}

public class TurkceNormalizasyonTestleri
{
    private static void TrIle(Action eylem)
    {
        var onceki = CultureInfo.CurrentCulture;
        try
        {
            CultureInfo.CurrentCulture = new CultureInfo("tr-TR");
            eylem();
        }
        finally
        {
            CultureInfo.CurrentCulture = onceki;
        }
    }

    [Fact]
    public void Normalize_BuyukIsikVeKucukIsik_Esit()
        => TrIle(() => Assert.Equal(TurkceMetin.Normalize("ışık"), TurkceMetin.Normalize("IŞIK")));

    [Fact]
    public void Normalize_ISIKileIsik_Farkli()
        => TrIle(() => Assert.NotEqual(TurkceMetin.Normalize("ışık"), TurkceMetin.Normalize("ISIK")));

    // Türkçede "İ" büyük "i"dir; ayrı tutulması gerekenler i/ı çiftleridir (MVP kabul kriteri 3).
    [Fact]
    public void Normalize_NoktaliVeNoktasizI_Karismaz()
        => TrIle(() =>
        {
            Assert.NotEqual(TurkceMetin.Normalize("i"), TurkceMetin.Normalize("ı"));
            Assert.NotEqual(TurkceMetin.Normalize("İ"), TurkceMetin.Normalize("ı"));
            Assert.NotEqual(TurkceMetin.Normalize("I"), TurkceMetin.Normalize("i"));
            Assert.NotEqual(TurkceMetin.Normalize("İ"), TurkceMetin.Normalize("I"));
            Assert.Equal(TurkceMetin.Normalize("İ"), TurkceMetin.Normalize("i"));
            Assert.Equal(TurkceMetin.Normalize("I"), TurkceMetin.Normalize("ı"));
        });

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
