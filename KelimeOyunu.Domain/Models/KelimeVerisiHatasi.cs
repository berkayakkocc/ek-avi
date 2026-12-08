namespace KelimeOyunu.Domain.Models;

public sealed class KelimeVerisiHatasi : Exception
{
    public KelimeVerisiHatasi(string message) : base(message) { }

    public KelimeVerisiHatasi(string message, Exception innerException) : base(message, innerException) { }
}
