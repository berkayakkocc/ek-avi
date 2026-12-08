using System.Text.Json;
using System.Text.Json.Serialization;
using KelimeOyunu.Domain.Models;

namespace KelimeOyunu.Core.Infrastructure;

public static class KelimeDeposu
{
    private static readonly JsonSerializerOptions _secenekler = new() { PropertyNameCaseInsensitive = true };

    public static KelimeVerisi Yukle(Stream? akis)
    {
        ArgumentNullException.ThrowIfNull(akis);
        return Dogrula(Oku(akis));
    }

    private static KelimeDosyasi? Oku(Stream akis)
    {
        try
        {
            return JsonSerializer.Deserialize<KelimeDosyasi>(akis, _secenekler);
        }
        catch (JsonException ex)
        {
            throw new KelimeVerisiHatasi("Kelime verisi geçerli bir JSON değil.", ex);
        }
    }

    private static KelimeVerisi Dogrula(KelimeDosyasi? dosya)
    {
        if (dosya is null)
        {
            throw new KelimeVerisiHatasi("Kelime verisi boş.");
        }

        var kokler = ListeyiAl(dosya.Roots, "roots");
        var kartlar = ListeyiAl(dosya.Cards, "cards");
        var kelimeler = KelimeleriAl(dosya.Words);
        return new KelimeVerisi(kokler, kartlar, kelimeler);
    }

    private static IReadOnlyList<string> ListeyiAl(List<string>? liste, string alanAdi)
    {
        if (liste is null || liste.Count == 0 || liste.Any(string.IsNullOrWhiteSpace))
        {
            throw new KelimeVerisiHatasi($"'{alanAdi}' alanı eksik, boş ya da geçersiz öğe içeriyor.");
        }

        return liste;
    }

    private static IReadOnlyList<KelimeKaydi> KelimeleriAl(List<KelimeSatiri>? satirlar)
    {
        if (satirlar is null || satirlar.Count == 0)
        {
            throw new KelimeVerisiHatasi("'words' alanı eksik veya boş.");
        }

        return satirlar.Select(KayitOlustur).ToList();
    }

    private static KelimeKaydi KayitOlustur(KelimeSatiri? satir)
    {
        if (satir is null || string.IsNullOrWhiteSpace(satir.Word) || string.IsNullOrWhiteSpace(satir.Root)
            || satir.Affixes is null || satir.Affixes.Count == 0 || satir.Affixes.Any(string.IsNullOrWhiteSpace))
        {
            throw new KelimeVerisiHatasi("'words' içinde eksik veya geçersiz bir kelime kaydı var.");
        }

        return new KelimeKaydi(satir.Word, satir.Root, satir.Affixes);
    }

    private sealed class KelimeDosyasi
    {
        [JsonPropertyName("roots")] public List<string>? Roots { get; set; }
        [JsonPropertyName("cards")] public List<string>? Cards { get; set; }
        [JsonPropertyName("words")] public List<KelimeSatiri>? Words { get; set; }
    }

    private sealed class KelimeSatiri
    {
        [JsonPropertyName("word")] public string? Word { get; set; }
        [JsonPropertyName("root")] public string? Root { get; set; }
        [JsonPropertyName("affixes")] public List<string>? Affixes { get; set; }
    }
}
