using System.Text.Json;
using System.Text.Json.Serialization;
using KelimeOyunu.Domain.Models;

namespace KelimeOyunu.TestHelpers.Veri;

/// <summary>shared/test-vakalari.json okuyucusu (test projeleri çıktı klasörüne link ile kopyalar).</summary>
public static class OrtakVakalar
{
    public sealed record NormalizasyonVakasi(string Kaynak, string Aciklama, string? Girdi, string Beklenen);

    public sealed record DenetlemeVakasi(
        string Kaynak,
        string Aciklama,
        string Kok,
        List<string> Ekler,
        List<List<string>> OncekiGonderimler,
        GonderimDurumu BeklenenDurum,
        int BeklenenPuan,
        int? BeklenenToplamSkor);

    public sealed record PuanVakasi(string Kaynak, string Aciklama, int EkSayisi, int BeklenenPuan);

    public sealed record VeriKaydi(string Word, string Root, List<string> Affixes);

    public sealed record VeriSeti(List<string> Roots, List<string> Cards, List<VeriKaydi> Words);

    private sealed record Dosya(
        List<NormalizasyonVakasi> Normalizasyon,
        VeriSeti DenetlemeVeri,
        List<DenetlemeVakasi> Denetleme,
        List<PuanVakasi> Puan);

    private static readonly Lazy<Dosya> Yuklu = new(Oku);

    public static IReadOnlyList<NormalizasyonVakasi> Normalizasyon => Yuklu.Value.Normalizasyon;

    public static IReadOnlyList<DenetlemeVakasi> Denetleme => Yuklu.Value.Denetleme;

    public static IReadOnlyList<PuanVakasi> Puan => Yuklu.Value.Puan;

    public static KelimeVerisi DenetlemeVerisi()
    {
        var v = Yuklu.Value.DenetlemeVeri;
        return new KelimeVerisi(
            v.Roots,
            v.Cards,
            v.Words.Select(w => new KelimeKaydi(w.Word, w.Root, w.Affixes)).ToList());
    }

    /// <summary>xUnit [MemberData] için: (indeks, kaynak). İndeks serileştirilebilir; vaka Normalizasyon[indeks] ile alınır.</summary>
    public static IEnumerable<object[]> NormalizasyonSatirlari()
        => Normalizasyon.Select((v, i) => new object[] { i, v.Kaynak });

    public static IEnumerable<object[]> DenetlemeSatirlari()
        => Denetleme.Select((v, i) => new object[] { i, v.Kaynak });

    public static IEnumerable<object[]> PuanSatirlari()
        => Puan.Select((v, i) => new object[] { i, v.Kaynak });

    private static Dosya Oku()
    {
        var yol = Path.Combine(AppContext.BaseDirectory, "test-vakalari.json");
        var secenekler = new JsonSerializerOptions
        {
            PropertyNameCaseInsensitive = true,
            Converters = { new JsonStringEnumConverter() },
        };
        using var akis = File.OpenRead(yol);
        return JsonSerializer.Deserialize<Dosya>(akis, secenekler)
            ?? throw new InvalidOperationException("test-vakalari.json okunamadi.");
    }
}
