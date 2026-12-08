using KelimeOyunu.Core.Abstractions;
using KelimeOyunu.Core.Models;
using KelimeOyunu.Core.Services;
using KelimeOyunu.Core.Tests.Integration;

namespace KelimeOyunu.Core.Tests.Services;

public class KelimeTuruKokGecisiTests
{
    private sealed class SahteSkorDeposu : IEnYuksekSkorDeposu
    {
        public int YuksekSkoriGetir() => 0;

        public void YuksekSkoriKaydet(int skor)
        {
        }
    }

    // göz: 2 kelime, el: 1 kelime, ev: 1 kelime, ay: 1 kelime.
    private static KelimeVerisi Veri() => new(
        new[] { "göz", "el", "ev", "ay" },
        new[] { "lük", "cü", "ci", "ler", "lar", "x" },
        new[]
        {
            new KelimeKaydi("gözlük", "göz", new[] { "lük" }),
            new KelimeKaydi("gözlükcü", "göz", new[] { "lük", "cü" }),
            new KelimeKaydi("elci", "el", new[] { "ci" }),
            new KelimeKaydi("evler", "ev", new[] { "ler" }),
            new KelimeKaydi("aylar", "ay", new[] { "lar" }),
        });

    private static KelimeTuru TurOlustur(int tohum = 11)
        => new(Veri(), new SahteSkorDeposu(), new Random(tohum));

    // Sabit tohumlar taranır; ilk kökü 2 kelimeli "göz" olan ilk tohum kullanılır (deterministik).
    private static KelimeTuru GozIleBaslayanTur()
    {
        for (var tohum = 0; tohum < 100; tohum++)
        {
            var tur = TurOlustur(tohum);
            if (tur.Kok == "göz")
            {
                return tur;
            }
        }

        throw new InvalidOperationException("göz ile başlayan tohum bulunamadı.");
    }

    private static IReadOnlyList<KelimeKaydi> KokKayitlari(string kok)
        => Veri().Words.Where(k => k.Root == kok).ToList();

    private static GonderimSonucu Gonder(KelimeTuru tur, KelimeKaydi kayit)
        => tur.Gonder(kayit.Affixes);

    [Fact]
    public void KokTamamlaninca_YeniKokSecilirVeKokDegistiDoner()
    {
        var tur = TurOlustur();
        var ilkKok = tur.Kok;
        var kayitlar = KokKayitlari(ilkKok);

        GonderimSonucu son = default;
        foreach (var kayit in kayitlar)
        {
            son = Gonder(tur, kayit);
        }

        Assert.NotEqual(ilkKok, tur.Kok);
        Assert.True(son.KokDegisti);
        Assert.Equal(GonderimDurumu.Gecerli, son.Durum);
        Assert.NotEmpty(tur.Kartlar);
        Assert.Equal(KokKayitlari(tur.Kok).Count, tur.KokToplamSayisi);
    }

    [Fact]
    public void KokDegisince_HamleSayisiSifirlanmazVeSkorKorunur()
    {
        var tur = TurOlustur();
        var kayitlar = KokKayitlari(tur.Kok);

        foreach (var kayit in kayitlar)
        {
            Gonder(tur, kayit);
        }

        Assert.Equal(KelimeTuru.HamleSiniri - kayitlar.Count, tur.KalanHamle);
        Assert.Equal(kayitlar.Sum(k => KelimeTuru.PuanHesapla(k.Affixes.Count)), tur.ToplamSkor);
        Assert.False(tur.TurBittiMi);
    }

    [Fact]
    public void YeniKok_TurdaDahaOnceCikmamisKoklerdenSecilir()
    {
        var tur = TurOlustur(5);
        var kullanilanlar = new List<string> { tur.Kok };

        for (var gecis = 0; gecis < 3; gecis++)
        {
            foreach (var kayit in KokKayitlari(tur.Kok))
            {
                Gonder(tur, kayit);
            }

            if (tur.TumKoklerTamamlandi)
            {
                break;
            }

            Assert.DoesNotContain(tur.Kok, kullanilanlar);
            kullanilanlar.Add(tur.Kok);
        }

        Assert.Equal(4, kullanilanlar.Count);
        Assert.Equal(kullanilanlar.Count, kullanilanlar.Distinct().Count());
    }

    [Fact]
    public void BulunanKelimeler_TurBoyuncaBulunanlariSirayla_VeIlerlemeDogru()
    {
        var tur = GozIleBaslayanTur();
        var kayitlar = KokKayitlari(tur.Kok);
        Assert.Empty(tur.BulunanKelimeler);
        Assert.Equal(0, tur.KokBulunanSayisi);

        Gonder(tur, kayitlar[0]);

        Assert.Equal(new[] { kayitlar[0].Word }, tur.BulunanKelimeler.ToArray());
        Assert.Equal(1, tur.KokBulunanSayisi);
        Assert.Equal(kayitlar.Count, tur.KokToplamSayisi);

        foreach (var kayit in kayitlar.Skip(1))
        {
            Gonder(tur, kayit);
        }

        // Kök değişti: tur boyunca bulunanlar korunur, ilerleme yeni kök için sıfırdan başlar.
        Assert.Equal(kayitlar.Select(k => k.Word).ToArray(), tur.BulunanKelimeler.ToArray());
        Assert.Equal(0, tur.KokBulunanSayisi);
    }

    [Fact]
    public void Ilerleme_IkiUcKelimeliKoktaYarimKalirsa_KokDegismez()
    {
        var veri = new KelimeVerisi(
            new[] { "göz" },
            new[] { "lük", "cü", "ler" },
            new[]
            {
                new KelimeKaydi("gözlük", "göz", new[] { "lük" }),
                new KelimeKaydi("gözlükcü", "göz", new[] { "lük", "cü" }),
                new KelimeKaydi("gözlükcüler", "göz", new[] { "lük", "cü", "ler" }),
            });
        var tur = new KelimeTuru(veri, new SahteSkorDeposu(), new Random(1));

        tur.Gonder(new[] { "lük" });
        var sonuc = tur.Gonder(new[] { "lük", "cü" });

        Assert.Equal(2, tur.KokBulunanSayisi);
        Assert.Equal(3, tur.KokToplamSayisi);
        Assert.False(sonuc.KokDegisti);
        Assert.False(tur.TumKoklerTamamlandi);
    }

    [Fact]
    public void KokDegismeyenGonderimler_BayrakFalse()
    {
        var tur = GozIleBaslayanTur();
        var kayit = KokKayitlari(tur.Kok)[0];

        Assert.False(tur.Gonder(new[] { "x" }).KokDegisti);
        var gecerli = Gonder(tur, kayit);
        Assert.Equal(GonderimDurumu.Gecerli, gecerli.Durum);
        Assert.False(gecerli.KokDegisti);
        Assert.False(tur.Gonder(new[] { "lük", "cü", "ler", "lar" }).KokDegisti);
    }

    [Fact]
    public void ZatenBulunan_KokDegisimindenSonraEskiKokKelimesiGecersizOlur()
    {
        var tur = TurOlustur();
        var ilkKayitlar = KokKayitlari(tur.Kok);
        foreach (var kayit in ilkKayitlar)
        {
            Gonder(tur, kayit);
        }

        var sonuc = tur.Gonder(ilkKayitlar[0].Affixes);

        Assert.False(sonuc.KokDegisti);
        Assert.Equal(GonderimDurumu.Gecersiz, sonuc.Durum);
    }

    [Fact]
    public void YeniKokYoksa_SonKokTamamlanmisKalirVeTurDevamEder()
    {
        var veri = new KelimeVerisi(
            new[] { "göz" },
            new[] { "lük" },
            new[] { new KelimeKaydi("gözlük", "göz", new[] { "lük" }) });
        var tur = new KelimeTuru(veri, new SahteSkorDeposu(), new Random(1));

        var sonuc = tur.Gonder(new[] { "lük" });

        Assert.False(sonuc.KokDegisti);
        Assert.True(tur.TumKoklerTamamlandi);
        Assert.Equal("göz", tur.Kok);
        Assert.Equal(1, tur.KokBulunanSayisi);
        Assert.Equal(1, tur.KokToplamSayisi);
        Assert.False(tur.TurBittiMi);
        Assert.Equal(GonderimDurumu.ZatenBulundu, tur.Gonder(new[] { "lük" }).Durum);
    }

    [Fact]
    public void YeniTur_KokGecisDurumunuSifirlar()
    {
        var tur = TurOlustur();
        foreach (var kayit in KokKayitlari(tur.Kok))
        {
            Gonder(tur, kayit);
        }

        tur.YeniTur();

        Assert.Empty(tur.BulunanKelimeler);
        Assert.Equal(0, tur.KokBulunanSayisi);
        Assert.False(tur.TumKoklerTamamlandi);
        Assert.Equal(KelimeTuru.HamleSiniri, tur.KalanHamle);
    }

    [Fact]
    public void GercekVeri_OnHamledeTumKoklerTamamlanamaz()
    {
        var veri = GercekVeri.Yukle();
        var kokSayisi = veri.Roots.Count;
        var enAzHamle = veri.Words.Count;

        // Tüm köklerin tamamlanması her kelime için en az 1 hamle ister.
        Assert.True(enAzHamle > KelimeTuru.HamleSiniri, $"{enAzHamle} kelime 10 hamlede bitirilemez");
        Assert.True(kokSayisi > 1);

        var tur = new KelimeTuru(veri, new SahteSkorDeposu(), new Random(3));
        var gorulen = new HashSet<string> { tur.Kok };
        while (!tur.TurBittiMi)
        {
            var kayit = veri.Words.First(k => GercekVeri.Norm(k.Root) == GercekVeri.Norm(tur.Kok)
                && !tur.BulunanKelimeler.Contains(k.Word));
            tur.Gonder(kayit.Affixes);
            gorulen.Add(tur.Kok);
        }

        Assert.False(tur.TumKoklerTamamlandi);
        Assert.True(gorulen.Count < kokSayisi);
        Assert.Equal(KelimeTuru.HamleSiniri, tur.BulunanKelimeler.Count);
    }
}
