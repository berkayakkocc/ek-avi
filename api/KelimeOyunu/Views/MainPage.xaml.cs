using KelimeOyunu.ViewModels;

namespace KelimeOyunu.Views;

public partial class MainPage : ContentPage
{
	private readonly OyunViewModel _viewModel;

	public MainPage(OyunViewModel viewModel)
	{
		InitializeComponent();
		_viewModel = viewModel;
		BindingContext = viewModel;
	}

	protected override async void OnAppearing()
	{
		base.OnAppearing();
		await _viewModel.BaslatAsync();
	}
}
