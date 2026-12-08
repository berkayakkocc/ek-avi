using KelimeOyunu.Domain.Models;
using KelimeOyunu.Domain.Services;
using KelimeOyunu.Infrastructure.Veri;

namespace KelimeOyunu.TestHelpers.Veri;

public static class GercekVeri
{
    public static KelimeVerisi Yukle()
    {
        using var dosya = File.OpenRead(Path.Combine(AppContext.BaseDirectory, "kelimeler.json"));
        return KelimeDeposu.Yukle(dosya);
    }

    public static string Norm(string s) => TurkceMetin.Normalize(s);

    public static string Anahtar(string kok, IEnumerable<string> ekler)
        => KelimeAnahtari.Olustur(new[] { kok }.Concat(ekler));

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
