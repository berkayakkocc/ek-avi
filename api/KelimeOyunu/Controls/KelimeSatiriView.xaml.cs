using KelimeOyunu.Models;

namespace KelimeOyunu.Controls;

/// <summary>Tek bir kelime satırını kutucuklarla çizer. Yeni bulunan satır için kısa büyüme animasyonu oynatır.</summary>
public partial class KelimeSatiriView : ContentView
{
	private const uint BuyumeSuresiMs = 160;
	private const uint DonusSuresiMs = 200;

	public static readonly BindableProperty KokGosterProperty = BindableProperty.Create(
		nameof(KokGoster),
		typeof(bool),
		typeof(KelimeSatiriView),
		true,
		propertyChanged: (bindable, _, yeniDeger) => ((KelimeSatiriView)bindable).KokKutusu.IsVisible = (bool)yeniDeger);

	public KelimeSatiriView()
	{
		InitializeComponent();
	}

	/// <summary>Satırın başındaki kök kutusunun görünüp görünmeyeceği.</summary>
	public bool KokGoster
	{
		get => (bool)GetValue(KokGosterProperty);
		set => SetValue(KokGosterProperty, value);
	}

	protected override void OnBindingContextChanged()
	{
		base.OnBindingContextChanged();
		if (BindingContext is KelimeSatiri { YeniBulundu: true })
		{
			_ = BulunmaAnimasyonuAsync();
		}
	}

	private async Task BulunmaAnimasyonuAsync()
	{
		AnchorX = 0;
		Opacity = 0.4;
		Scale = 0.9;
		await Task.WhenAll(this.FadeToAsync(1, BuyumeSuresiMs), this.ScaleToAsync(1.08, BuyumeSuresiMs, Easing.CubicOut));
		await this.ScaleToAsync(1, DonusSuresiMs, Easing.CubicIn);
	}
}
