namespace KelimeOyunu.Domain.Models;

public sealed record KelimeKaydi(string Word, string Root, IReadOnlyList<string> Affixes);
