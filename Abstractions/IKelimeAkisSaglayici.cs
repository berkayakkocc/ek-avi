namespace KelimeOyunu.Abstractions;

public interface IKelimeAkisSaglayici
{
	Task<Stream> AkisAcAsync(CancellationToken iptalBelirteci);
}
