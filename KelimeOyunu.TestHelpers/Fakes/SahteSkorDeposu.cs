using KelimeOyunu.Application.Ports;

namespace KelimeOyunu.TestHelpers.Fakes;

public sealed class SahteSkorDeposu : IEnYuksekSkorDeposu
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
