using KelimeOyunu.Application.Ports;
using KelimeOyunu.Application.Services;
using KelimeOyunu.Infrastructure;
using KelimeOyunu.ViewModels;
using KelimeOyunu.Views;
using Microsoft.Extensions.Logging;

namespace KelimeOyunu;

public static class MauiProgram
{
	public static MauiApp CreateMauiApp()
	{
		var builder = MauiApp.CreateBuilder();
		builder
			.UseMauiApp<App>()
			.ConfigureFonts(fonts =>
			{
				fonts.AddFont("OpenSans-Regular.ttf", "OpenSansRegular");
				fonts.AddFont("OpenSans-Semibold.ttf", "OpenSansSemibold");
			});

		builder.Services.AddSingleton<IEnYuksekSkorDeposu, PreferencesYuksekSkorDeposu>();
		builder.Services.AddSingleton<IKelimeAkisSaglayici, UygulamaPaketiKelimeAkisSaglayici>();
		builder.Services.AddSingleton<IKelimeVerisiSaglayici, KelimeVerisiSaglayici>();
		builder.Services.AddSingleton<OyunServisi>();
		builder.Services.AddSingleton<OyunViewModel>();
		builder.Services.AddTransient<MainPage>();

#if DEBUG
		builder.Logging.AddDebug();
#endif

		return builder.Build();
	}
}
