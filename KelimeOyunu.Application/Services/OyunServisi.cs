using KelimeOyunu.Application.Ports;
using KelimeOyunu.Domain.Models;
using KelimeOyunu.Domain.Services;

namespace KelimeOyunu.Application.Services;

/// <summary>
/// KelimeTuru'nü yönetir; tur bitince yüksek skoru port üzerinden kaydeder.
/// </summary>
public sealed class OyunServisi
{
    private readonly IEnYuksekSkorDeposu _skorDeposu;
    private KelimeTuru? _tur;

    public OyunServisi(IEnYuksekSkorDeposu skorDeposu)
    {
        _skorDeposu = skorDeposu ?? throw new ArgumentNullException(nameof(skorDeposu));
    }

    public bool Baslatildi => _tur is not null;

    public string Kok => Tur.Kok;

    public IReadOnlyList<string> Kartlar => Tur.Kartlar;

    public int KalanHamle => Tur.KalanHamle;

    public int ToplamSkor => Tur.ToplamSkor;

    public bool TurBittiMi => Tur.TurBittiMi;

    public int KokBulunanSayisi => Tur.KokBulunanSayisi;

    public int KokToplamSayisi => Tur.KokToplamSayisi;

    public IReadOnlyList<int> BulunmamisEkSayilari => Tur.BulunmamisEkSayilari;

    private KelimeTuru Tur
        => _tur ?? throw new InvalidOperationException("Oyun başlatılmadı. Önce Baslat çağrılmalı.");

    public void Baslat(KelimeVerisi veri, Random? rastgele = null)
    {
        ArgumentNullException.ThrowIfNull(veri);
        _tur = new KelimeTuru(veri, rastgele ?? Random.Shared);
    }

    public GonderimSonucu Gonder(IEnumerable<string> kartlar)
    {
        var sonuc = Tur.Gonder(kartlar);
        TurBittiyseSkoruKaydet();
        return sonuc;
    }

    public void YeniTur() => Tur.YeniTur();

    public int YuksekSkoriGetir() => _skorDeposu.YuksekSkoriGetir();

    private void TurBittiyseSkoruKaydet()
    {
        if (Tur.TurBittiMi && Tur.ToplamSkor > _skorDeposu.YuksekSkoriGetir())
        {
            _skorDeposu.YuksekSkoriKaydet(Tur.ToplamSkor);
        }
    }
}
