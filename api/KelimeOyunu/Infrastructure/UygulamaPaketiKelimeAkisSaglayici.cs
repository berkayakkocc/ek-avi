using KelimeOyunu.Application.Ports;

namespace KelimeOyunu.Infrastructure;

public sealed class UygulamaPaketiKelimeAkisSaglayici : IKelimeAkisSaglayici
{
	private const string DosyaAdi = "kelimeler.json";

	public Task<Stream> AkisAcAsync(CancellationToken iptalBelirteci)
		=> FileSystem.OpenAppPackageFileAsync(DosyaAdi);
}
