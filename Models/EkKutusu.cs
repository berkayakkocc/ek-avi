namespace KelimeOyunu.Models;

/// <summary>Bir ek kutusunun görünümünü belirler. Dolu kutuda ekin kendisi, boş kutuda "?" yazar.</summary>
public sealed record EkKutusu(string Metin, bool Dolu)
{
	public bool Bos => !Dolu;
}
