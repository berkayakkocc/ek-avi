namespace KelimeOyunu.Domain.Rules;

public static class OyunKurallari
{
    public const int HamleSiniri = 10;

    public const int EnFazlaEkSayisi = 3;

    /// <summary>Puan = ek sayısı + 1.</summary>
    public static int PuanHesapla(int ekSayisi) => ekSayisi + 1;
}
