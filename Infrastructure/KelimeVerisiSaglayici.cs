using KelimeOyunu.Application.Ports;
using KelimeOyunu.Domain.Models;
using KelimeOyunu.Infrastructure.Veri;

namespace KelimeOyunu.Infrastructure;

public sealed class KelimeVerisiSaglayici : IKelimeVerisiSaglayici
{
	private readonly IKelimeAkisSaglayici _akisSaglayici;

	public KelimeVerisiSaglayici(IKelimeAkisSaglayici akisSaglayici)
	{
		_akisSaglayici = akisSaglayici ?? throw new ArgumentNullException(nameof(akisSaglayici));
	}

	public async Task<KelimeVerisi> YukleAsync(CancellationToken iptalBelirteci)
	{
		await using var akis = await _akisSaglayici.AkisAcAsync(iptalBelirteci);
		return KelimeDeposu.Yukle(akis);
	}
}
