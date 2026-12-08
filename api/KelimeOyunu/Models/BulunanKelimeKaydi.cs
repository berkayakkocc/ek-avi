namespace KelimeOyunu.Models;

/// <summary>Bulunan bir kelimenin kök ve ek bilgisi.</summary>
public sealed record BulunanKelimeKaydi(string Kok, IReadOnlyList<string> Ekler)
{
	public string Kelime => Kok + string.Concat(Ekler);
}
