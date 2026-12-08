namespace KelimeOyunu.Models;

/// <summary>Ek kartı ızgarasındaki bir kart: metni ve 4 sütunlu ızgaradaki konumu.</summary>
public sealed record KartOgesi(string Metin, int Satir, int Sutun);
