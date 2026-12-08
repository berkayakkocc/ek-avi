namespace KelimeOyunu.Core.Services;

/// <param name="KokDegisti">Bu gönderim kökü tamamlayıp yeni köke geçtiyse true.</param>
public readonly record struct GonderimSonucu(GonderimDurumu Durum, int Puan, bool KokDegisti = false);
