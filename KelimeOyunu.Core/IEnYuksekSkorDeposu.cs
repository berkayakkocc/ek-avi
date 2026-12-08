namespace KelimeOyunu.Core;

public interface IEnYuksekSkorDeposu
{
    int YuksekSkoriGetir();

    void YuksekSkoriKaydet(int skor);
}
