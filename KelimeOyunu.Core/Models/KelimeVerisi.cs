namespace KelimeOyunu.Core.Models;

public sealed record KelimeVerisi(
    IReadOnlyList<string> Roots,
    IReadOnlyList<string> Cards,
    IReadOnlyList<KelimeKaydi> Words);
