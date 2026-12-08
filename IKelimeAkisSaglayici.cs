namespace KelimeOyunu;

public interface IKelimeAkisSaglayici
{
	Task<Stream> AkisAcAsync(CancellationToken iptalBelirteci);
}

public sealed class UygulamaPaketiKelimeAkisSaglayici : IKelimeAkisSaglayici
{
	private const string DosyaAdi = "kelimeler.json";

	public Task<Stream> AkisAcAsync(CancellationToken iptalBelirteci)
		=> FileSystem.OpenAppPackageFileAsync(DosyaAdi);
}
