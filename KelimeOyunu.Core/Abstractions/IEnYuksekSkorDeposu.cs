namespace KelimeOyunu.Core.Abstractions;

public interface IEnYuksekSkorDeposu
{
    int YuksekSkoriGetir();

    void YuksekSkoriKaydet(int skor);
}
