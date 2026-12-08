using KelimeOyunu.Domain.Models;

namespace KelimeOyunu.Application.Ports;

public interface IKelimeVerisiSaglayici
{
    Task<KelimeVerisi> YukleAsync(CancellationToken cancellationToken);
}
