using KelimeOyunu.Core.Abstractions;

namespace KelimeOyunu.Infrastructure;

public sealed class PreferencesYuksekSkorDeposu : IEnYuksekSkorDeposu
{
	private const string Anahtar = "yuksek_skor";

	public int YuksekSkoriGetir() => Preferences.Default.Get(Anahtar, 0);

	public void YuksekSkoriKaydet(int skor) => Preferences.Default.Set(Anahtar, skor);
}
