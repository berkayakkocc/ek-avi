using System.Globalization;
using KelimeOyunu.Domain.Models;
using KelimeOyunu.Domain.Rules;
using KelimeOyunu.Domain.Services;
using KelimeOyunu.TestHelpers.Veri;

namespace KelimeOyunu.Domain.Tests.Services;

/// <summary>shared/test-vakalari.json vakalarını Domain'e karşı çalıştırır.</summary>
public class OrtakVakaTestleri
{
    public static IEnumerable<object[]> NormalizasyonVakalari() => OrtakVakalar.NormalizasyonSatirlari();

    public static IEnumerable<object[]> DenetlemeVakalari() => OrtakVakalar.DenetlemeSatirlari();

    public static IEnumerable<object[]> PuanVakalari() => OrtakVakalar.PuanSatirlari();

    [Theory]
    [MemberData(nameof(NormalizasyonVakalari))]
    public void Normalize_OrtakVaka_BeklenenCikti(int indeks, string kaynak)
    {
        var vaka = OrtakVakalar.Normalizasyon[indeks];
        var onceki = CultureInfo.CurrentCulture;
        try
        {
            foreach (var kultur in new[] { "tr-TR", "" })
            {
                CultureInfo.CurrentCulture = new CultureInfo(kultur);
                Assert.True(
                    vaka.Beklenen == TurkceMetin.Normalize(vaka.Girdi),
                    $"{kaynak} [{kultur}] {vaka.Aciklama}");
            }
        }
        finally
        {
            CultureInfo.CurrentCulture = onceki;
        }
    }

    [Theory]
    [MemberData(nameof(PuanVakalari))]
    public void PuanHesapla_OrtakVaka_BeklenenPuan(int indeks, string kaynak)
    {
        var vaka = OrtakVakalar.Puan[indeks];

        Assert.True(vaka.BeklenenPuan == OyunKurallari.PuanHesapla(vaka.EkSayisi), $"{kaynak} {vaka.Aciklama}");
    }

    [Theory]
    [MemberData(nameof(DenetlemeVakalari))]
    public void Gonder_OrtakVaka_BeklenenDurumVePuan(int indeks, string kaynak)
    {
        var vaka = OrtakVakalar.Denetleme[indeks];
        var veri = OrtakVakalar.DenetlemeVerisi();
        var normKok = TurkceMetin.Normalize(vaka.Kok);
        var kok = veri.Roots.FirstOrDefault(r => TurkceMetin.Normalize(r) == normKok);

        // Denetleyici: tek başına kontrol (tur durumu gerektirmeyen vakalar).
        if (vaka.OncekiGonderimler.Count == 0)
        {
            var gecerli = new KelimeDenetleyici(veri).GecerliMi(vaka.Kok, vaka.Ekler);
            Assert.True(
                gecerli == (vaka.BeklenenDurum == GonderimDurumu.Gecerli),
                $"{kaynak} (denetleyici) {vaka.Aciklama}");
        }

        if (kok is null)
        {
            // Kök veride yok: tur kurulamaz; yalnız Gecersiz/0 puan beklenir.
            Assert.Equal(GonderimDurumu.Gecersiz, vaka.BeklenenDurum);
            Assert.Equal(0, vaka.BeklenenPuan);
            return;
        }

        var turVeri = new KelimeVerisi(
            new[] { kok },
            veri.Cards,
            veri.Words.Where(w => TurkceMetin.Normalize(w.Root) == normKok).ToList());
        var tur = new KelimeTuru(turVeri, new Random(7));

        foreach (var onceki in vaka.OncekiGonderimler)
        {
            tur.Gonder(onceki);
        }

        var sonuc = tur.Gonder(vaka.Ekler);
        var hamle = vaka.OncekiGonderimler.Count + 1;

        Assert.True(vaka.BeklenenDurum == sonuc.Durum, $"{kaynak} durum: {vaka.Aciklama}");
        Assert.True(vaka.BeklenenPuan == sonuc.Puan, $"{kaynak} puan: {vaka.Aciklama}");
        Assert.True(OyunKurallari.HamleSiniri - hamle == tur.KalanHamle, $"{kaynak} hamle: {vaka.Aciklama}");
        if (vaka.BeklenenToplamSkor is { } toplam)
        {
            Assert.True(toplam == tur.ToplamSkor, $"{kaynak} toplam skor: {vaka.Aciklama}");
        }
    }
}
