namespace KelimeOyunu.Metinler;

/// <summary>Arayüzde kullanıcıya gösterilen tüm metinlerin tek kaynağı.</summary>
public static class UiMetinleri
{
	public const string IslemHatasi = "İşlem sırasında bir hata oluştu. Lütfen tekrar dene.";
	public const string VeriYuklenemedi = "Kelime verisi yüklenemedi. Lütfen uygulamayı yeniden başlatın.";
	public const string OyunaBasla = "Kartlara dokunarak kelimeyi oluştur.";
	public const string YeniOyunBasladi = "Yeni oyun başladı.";
	public const string ZatenBulundu = "Bu kelimeyi zaten buldun.";
	public const string GecersizKelime = "Geçersiz kelime.";

	public const string BosEk = "?";

	public const string PuanBicimi = "Puan {0}";
	public const string KalanBicimi = "Kalan {0}";

	public const string TurBitti = "Tur bitti!";
	public const string TurSkoruBicimi = "Tur skoru: {0}";
	public const string YuksekSkorBicimi = "En yüksek skor: {0}";

	public static string GecerliKelime(int puan) => $"Geçerli kelime! +{puan} puan.";

	public static string YeniKokEkli(string sonucMetni, string kok) => $"{sonucMetni} Yeni kök: {kok}";

	public static string EnFazlaEk(int sinir) => $"En fazla {sinir} ek seçebilirsin.";

	public static string KokIlerlemesi(int bulunan, int toplam) => $"Kök {bulunan}/{toplam}";

	public static string BulunanlarBasligi(bool acik, int sayi) => $"{(acik ? "▼" : "▶")} Bu turda bulunanlar ({sayi})";

	public static string BulunduSatiri(string kelime) => $"✓ {kelime}";

	public static string EkSayisi(int sayi) => $"({sayi} ekli)";
}
