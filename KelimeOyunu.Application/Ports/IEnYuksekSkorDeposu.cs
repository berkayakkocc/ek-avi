namespace KelimeOyunu.Application.Ports;

public interface IEnYuksekSkorDeposu
{
    int YuksekSkoriGetir();

    void YuksekSkoriKaydet(int skor);
}
