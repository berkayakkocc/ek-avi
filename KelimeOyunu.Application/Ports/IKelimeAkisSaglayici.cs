namespace KelimeOyunu.Application.Ports;

public interface IKelimeAkisSaglayici
{
	Task<Stream> AkisAcAsync(CancellationToken iptalBelirteci);
}
