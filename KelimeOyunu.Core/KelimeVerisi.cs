namespace KelimeOyunu.Core;

public sealed record KelimeKaydi(string Word, string Root, IReadOnlyList<string> Affixes);

public sealed record KelimeVerisi(
    IReadOnlyList<string> Roots,
    IReadOnlyList<string> Cards,
    IReadOnlyList<KelimeKaydi> Words);
