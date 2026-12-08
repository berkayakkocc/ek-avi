using KelimeOyunu.Metinler;

namespace KelimeOyunu.Models;

/// <summary>Kelime listesindeki tek bir satır: kök kutusu, ek kutuları ve durum bilgisi.</summary>
public sealed class KelimeSatiri
{
	public KelimeSatiri(string kok, IReadOnlyList<EkKutusu> ekKutulari, bool bulundu, string kelime, bool yeniBulundu = false)
	{
		Kok = kok;
		EkKutulari = ekKutulari;
		Bulundu = bulundu;
		Kelime = kelime;
		YeniBulundu = yeniBulundu;
	}

	public string Kok { get; }

	public IReadOnlyList<EkKutusu> EkKutulari { get; }

	public bool Bulundu { get; }

	public bool Bulunmadi => !Bulundu;

	public string Kelime { get; }

	/// <summary>Bulunma sonucu: satırın "✓ kelime" metni.</summary>
	public string BulunduMetni => UiMetinleri.BulunduSatiri(Kelime);

	/// <summary>Bulunmamış satırdaki "(2 ekli)" açıklaması.</summary>
	public string EkSayisiMetni => UiMetinleri.EkSayisi(EkKutulari.Count);

	/// <summary>Satır bu gönderimde yeni bulunduysa true; görünüm bunu animasyon için kullanır.</summary>
	public bool YeniBulundu { get; }

	public static KelimeSatiri BulunmamisOlustur(string kok, int ekSayisi)
	{
		var bosKutular = Enumerable.Repeat(new EkKutusu(UiMetinleri.BosEk, false), Math.Max(ekSayisi, 0)).ToList();
		return new KelimeSatiri(kok, bosKutular, false, string.Empty);
	}

	public static KelimeSatiri BulunmusOlustur(BulunanKelimeKaydi kayit, bool yeniBulundu)
	{
		var doluKutular = kayit.Ekler.Select(ek => new EkKutusu(ek, true)).ToList();
		return new KelimeSatiri(kayit.Kok, doluKutular, true, kayit.Kelime, yeniBulundu);
	}
}
