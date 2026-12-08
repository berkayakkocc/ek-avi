using System.Collections.ObjectModel;
using System.ComponentModel;
using System.Runtime.CompilerServices;
using System.Windows.Input;
using KelimeOyunu.Abstractions;
using KelimeOyunu.Core.Abstractions;
using KelimeOyunu.Core.Infrastructure;
using KelimeOyunu.Domain.Models;
using KelimeOyunu.Domain.Rules;
using KelimeOyunu.Domain.Services;
using KelimeOyunu.Models;
using Microsoft.Extensions.Logging;

namespace KelimeOyunu.ViewModels;

public sealed class OyunViewModel : INotifyPropertyChanged
{
	private const string IslemHataMesaji = "İşlem sırasında bir hata oluştu. Lütfen tekrar dene.";
	private const int UyariHamleEsigi = 3;
	private const int KartSutunSayisi = 4;
	private static readonly Color VarsayilanMesajRengi = Color.FromArgb("#1A1A1A");
	private static readonly Color GecerliMesajRengi = Color.FromArgb("#2E9E4F");
	private static readonly Color HataMesajRengi = Color.FromArgb("#C62828");

	private readonly IKelimeAkisSaglayici _akisSaglayici;
	private readonly IEnYuksekSkorDeposu _skorDeposu;
	private readonly ILogger<OyunViewModel> _logger;
	private readonly Random _rastgele;
	private readonly Command _gonderKomutu;
	private readonly Command _temizleKomutu;
	private readonly Command<string> _kartSecKomutu;
	private readonly Command _yeniOyunKomutu;
	private KelimeTuru? _tur;
	private string _kok = string.Empty;
	private string _mesaj = string.Empty;
	private Color _mesajRengi = VarsayilanMesajRengi;
	private string _kokIlerlemesi = string.Empty;
	private int _toplamSkor;
	private int _kalanHamle;
	private int _yuksekSkor;
	private bool _turBitti;
	private bool _hazir;
	private bool _yukleniyor;
	private int _oncekiKoklerinKelimeSayisi;
	private readonly List<BulunanKelimeKaydi> _bulunanKayitlar = new();
	private BulunanKelimeKaydi? _yeniKayit;
	private readonly Command _bulunanlariDegistirKomutu;
	private bool _bulunanlarAcikMi = true;

	public OyunViewModel(IKelimeAkisSaglayici akisSaglayici, IEnYuksekSkorDeposu skorDeposu, ILogger<OyunViewModel> logger, Random? rastgele = null)
	{
		_akisSaglayici = akisSaglayici ?? throw new ArgumentNullException(nameof(akisSaglayici));
		_skorDeposu = skorDeposu ?? throw new ArgumentNullException(nameof(skorDeposu));
		_logger = logger ?? throw new ArgumentNullException(nameof(logger));
		_rastgele = rastgele ?? Random.Shared;
		_kartSecKomutu = new Command<string>(KartSec, _ => KartEklenebilirMi);
		_gonderKomutu = new Command(Gonder, () => OyunAktifMi && SecilenEkler.Count > 0);
		_temizleKomutu = new Command(Temizle, () => OyunAktifMi && SecilenEkler.Count > 0);
		_yeniOyunKomutu = new Command(YeniOyun, () => _hazir);
		_bulunanlariDegistirKomutu = new Command(() => BulunanlarAcikMi = !BulunanlarAcikMi);
		SecilenEkler.CollectionChanged += (_, _) => SecimDegisti();
		OncekiKoklerinKelimeleri.CollectionChanged += (_, _) => BulunanlarBilgisiniBildir();
	}

	public event PropertyChangedEventHandler? PropertyChanged;

	public ObservableCollection<string> Kartlar { get; } = new();

	public ObservableCollection<string> SecilenEkler { get; } = new();

	public ObservableCollection<KelimeSatiri> BulunanKelimeler { get; } = new();

	public ObservableCollection<KelimeSatiri> OncekiKoklerinKelimeleri { get; } = new();

	public ObservableCollection<KelimeSatiri> KalanKelimeYerTutuculari { get; } = new();

	public string KokIlerlemesi { get => _kokIlerlemesi; private set => Ayarla(ref _kokIlerlemesi, value); }

	public ICommand KartSecKomutu => _kartSecKomutu;

	public ICommand GonderKomutu => _gonderKomutu;

	public ICommand TemizleKomutu => _temizleKomutu;

	public ICommand YeniOyunKomutu => _yeniOyunKomutu;

	public string Kok { get => _kok; private set => Ayarla(ref _kok, value); }

	public string Mesaj
	{
		get => _mesaj;
		private set
		{
			MesajRengi = VarsayilanMesajRengi;
			Ayarla(ref _mesaj, value);
		}
	}

	/// <summary>Mesaj rengi: geçerli kelime yeşil, geçersiz ve zaten bulundu kırmızı, diğerleri varsayılan.</summary>
	public Color MesajRengi { get => _mesajRengi; private set => Ayarla(ref _mesajRengi, value); }

	public int ToplamSkor { get => _toplamSkor; private set => Ayarla(ref _toplamSkor, value); }

	public int KalanHamle
	{
		get => _kalanHamle;
		private set
		{
			if (Ayarla(ref _kalanHamle, value))
			{
				Bildir(nameof(KalanHamleUyari));
			}
		}
	}

	/// <summary>Hamle azaldığında (3 ve altı) skor satırında uyarı rengi için true olur.</summary>
	public bool KalanHamleUyari => _hazir && _kalanHamle <= UyariHamleEsigi;

	public ICommand BulunanlariDegistirKomutu => _bulunanlariDegistirKomutu;

	/// <summary>"Bu turda bulunanlar" listesi açık mı; başlığa dokunarak değişir.</summary>
	public bool BulunanlarAcikMi
	{
		get => _bulunanlarAcikMi;
		private set
		{
			if (Ayarla(ref _bulunanlarAcikMi, value))
			{
				Bildir(nameof(BulunanlarBasligi));
			}
		}
	}

	/// <summary>Önceki köklerde bulunan kelime varsa bölüm görünür.</summary>
	public bool BulunanlarVar => OncekiKoklerinKelimeleri.Count > 0;

	public string BulunanlarBasligi
		=> $"{(_bulunanlarAcikMi ? "▼" : "▶")} Bu turda bulunanlar ({OncekiKoklerinKelimeleri.Count})";

	/// <summary>Önizlemedeki sabit yuvalar: seçilen ek kadar dolu, kalanı boş.</summary>
	public IReadOnlyList<EkKutusu> Yuvalar
		=> Enumerable.Range(0, OyunKurallari.EnFazlaEkSayisi)
			.Select(sira => sira < SecilenEkler.Count ? new EkKutusu(SecilenEkler[sira], true) : new EkKutusu(string.Empty, false))
			.ToList();

	public string SecimSayaci => $"{SecilenEkler.Count}/{OyunKurallari.EnFazlaEkSayisi}";

	/// <summary>Kartların 4 sütunlu ızgaradaki satır ve sütun konumlarıyla listesi.</summary>
	public IReadOnlyList<KartOgesi> KartOgeleri
		=> Kartlar.Select((kart, sira) => new KartOgesi(kart, sira / KartSutunSayisi, sira % KartSutunSayisi)).ToList();

	public int YuksekSkor { get => _yuksekSkor; private set => Ayarla(ref _yuksekSkor, value); }

	public bool TurBitti
	{
		get => _turBitti;
		private set
		{
			if (Ayarla(ref _turBitti, value))
			{
				Bildir(nameof(OyunAktifMi));
				Bildir(nameof(KartEklenebilirMi));
			}
		}
	}

	public bool Hazir
	{
		get => _hazir;
		private set
		{
			if (Ayarla(ref _hazir, value))
			{
				Bildir(nameof(KalanHamleUyari));
				Bildir(nameof(OyunAktifMi));
				Bildir(nameof(KartEklenebilirMi));
			}
		}
	}

	public bool OyunAktifMi => _hazir && !_turBitti;

	public bool KartEklenebilirMi => OyunAktifMi && SecilenEkler.Count < OyunKurallari.EnFazlaEkSayisi;

	public string Onizleme => Kok + string.Concat(SecilenEkler);

	public async Task BaslatAsync(CancellationToken iptalBelirteci = default)
	{
		if (_tur is not null || _yukleniyor)
		{
			return;
		}

		_yukleniyor = true;
		try
		{
			await using var akis = await _akisSaglayici.AkisAcAsync(iptalBelirteci);
			var veri = KelimeDeposu.Yukle(akis);
			_tur = new KelimeTuru(veri, _rastgele);
		}
		catch (OperationCanceledException)
		{
			_tur = null;
			throw;
		}
		catch (Exception ex)
		{
			_tur = null;
			_logger.LogError(ex, "Kelime verisi yüklenemedi.");
			Mesaj = "Kelime verisi yüklenemedi. Lütfen uygulamayı yeniden başlatın.";
			return;
		}
		finally
		{
			_yukleniyor = false;
		}

		Hazir = true;
		TurDurumunuYenile();
		Mesaj = "Kartlara dokunarak kelimeyi oluştur.";
		KomutlariYenile();
	}

	private void KartSec(string? kart)
	{
		if (string.IsNullOrEmpty(kart))
		{
			return;
		}

		if (SecilenEkler.Count >= OyunKurallari.EnFazlaEkSayisi)
		{
			Mesaj = $"En fazla {OyunKurallari.EnFazlaEkSayisi} ek seçebilirsin.";
			return;
		}

		SecilenEkler.Add(kart);
	}

	private void Gonder()
	{
		if (_tur is null || SecilenEkler.Count == 0)
		{
			return;
		}

		try
		{
			var gonderilenKok = _tur.Kok;
			var gonderilenEkler = SecilenEkler.ToList();
			var sonuc = _tur.Gonder(gonderilenEkler);
			TurBittiyseSkoruKaydet(_tur);
			if (sonuc.Durum == GonderimDurumu.Gecerli)
			{
				_yeniKayit = new BulunanKelimeKaydi(gonderilenKok, gonderilenEkler);
				_bulunanKayitlar.Add(_yeniKayit);
			}
			if (sonuc.KokDegisti)
			{
				_oncekiKoklerinKelimeSayisi = _bulunanKayitlar.Count;
			}
			SecilenEkler.Clear();
			TurDurumunuYenile();
			_yeniKayit = null;
			var sonucMetni = sonuc.KokDegisti ? $"{SonucMesaji(sonuc)} Yeni kök: {_tur.Kok}" : SonucMesaji(sonuc);
			MesajiRenkliGoster(sonucMetni, SonucRengi(sonuc.Durum));
		}
		catch (Exception ex)
		{
			_logger.LogError(ex, "Gönderim sırasında hata oluştu.");
			Mesaj = IslemHataMesaji;
		}
	}

	private void Temizle() => SecilenEkler.Clear();

	private void YeniOyun()
	{
		if (_tur is null)
		{
			return;
		}

		try
		{
			_tur.YeniTur();
			_oncekiKoklerinKelimeSayisi = 0;
			_bulunanKayitlar.Clear();
			OncekiKoklerinKelimeleri.Clear();
			BulunanKelimeler.Clear();
			KalanKelimeYerTutuculari.Clear();
			SecilenEkler.Clear();
			Mesaj = "Yeni oyun başladı.";
			TurDurumunuYenile();
		}
		catch (Exception ex)
		{
			_logger.LogError(ex, "Yeni oyun başlatılırken hata oluştu.");
			Mesaj = IslemHataMesaji;
		}
	}

	private static string SonucMesaji(GonderimSonucu sonuc) => sonuc.Durum switch
	{
		GonderimDurumu.Gecerli => $"Geçerli kelime! +{sonuc.Puan} puan.",
		GonderimDurumu.ZatenBulundu => "Bu kelimeyi zaten buldun.",
		_ => "Geçersiz kelime.",
	};

	private static Color SonucRengi(GonderimDurumu durum) => durum switch
	{
		GonderimDurumu.Gecerli => GecerliMesajRengi,
		GonderimDurumu.ZatenBulundu => HataMesajRengi,
		_ => HataMesajRengi,
	};

	// Mesaj setter'ı rengi varsayılana çektiği için renk her zaman mesajdan SONRA atanır.
	private void MesajiRenkliGoster(string mesaj, Color renk)
	{
		Mesaj = mesaj;
		MesajRengi = renk;
	}

	// Gecici kopru (Asama 2'de OyunServisi'ne tasinacak): tur artik skor kaydetmez.
	private void TurBittiyseSkoruKaydet(KelimeTuru tur)
	{
		if (tur.TurBittiMi && tur.ToplamSkor > _skorDeposu.YuksekSkoriGetir())
		{
			_skorDeposu.YuksekSkoriKaydet(tur.ToplamSkor);
		}
	}

	private void TurDurumunuYenile()
	{
		if (_tur is null)
		{
			return;
		}

		try
		{
			Kok = _tur.Kok;
			ToplamSkor = _tur.ToplamSkor;
			KalanHamle = _tur.KalanHamle;
			TurBitti = _tur.TurBittiMi;
			YuksekSkor = _skorDeposu.YuksekSkoriGetir();
			KokIlerlemesi = $"Kök {_tur.KokBulunanSayisi}/{_tur.KokToplamSayisi}";
			KelimeListeleriniYenile(_tur);

			Kartlar.Clear();
			foreach (var kart in _tur.Kartlar)
			{
				Kartlar.Add(kart);
			}

			Bildir(nameof(KartOgeleri));
		}
		catch (Exception ex)
		{
			_logger.LogError(ex, "Tur durumu yenilenirken hata oluştu.");
			Mesaj = IslemHataMesaji;
		}

		Bildir(nameof(Onizleme));
		KomutlariYenile();
	}

	private void KelimeListeleriniYenile(KelimeTuru tur)
	{
		var ayrimNoktasi = Math.Clamp(_oncekiKoklerinKelimeSayisi, 0, _bulunanKayitlar.Count);
		Doldur(OncekiKoklerinKelimeleri, _bulunanKayitlar.Take(ayrimNoktasi).Select(KayittanSatirOlustur));
		Doldur(BulunanKelimeler, _bulunanKayitlar.Skip(ayrimNoktasi).Select(KayittanSatirOlustur));
		Doldur(KalanKelimeYerTutuculari, tur.BulunmamisEkSayilari.Select(ekSayisi => KelimeSatiri.BulunmamisOlustur(tur.Kok, ekSayisi)));
	}

	private KelimeSatiri KayittanSatirOlustur(BulunanKelimeKaydi kayit)
		=> KelimeSatiri.BulunmusOlustur(kayit, ReferenceEquals(kayit, _yeniKayit));

	private static void Doldur(ObservableCollection<KelimeSatiri> hedef, IEnumerable<KelimeSatiri> kaynak)
	{
		hedef.Clear();
		foreach (var oge in kaynak)
		{
			hedef.Add(oge);
		}
	}

	private void SecimDegisti()
	{
		Bildir(nameof(Onizleme));
		Bildir(nameof(Yuvalar));
		Bildir(nameof(SecimSayaci));
		Bildir(nameof(KartEklenebilirMi));
		KomutlariYenile();
	}

	private void BulunanlarBilgisiniBildir()
	{
		Bildir(nameof(BulunanlarVar));
		Bildir(nameof(BulunanlarBasligi));
	}

	private void KomutlariYenile()
	{
		_kartSecKomutu.ChangeCanExecute();
		_gonderKomutu.ChangeCanExecute();
		_temizleKomutu.ChangeCanExecute();
		_yeniOyunKomutu.ChangeCanExecute();
	}

	private bool Ayarla<T>(ref T alan, T deger, [CallerMemberName] string? ozellikAdi = null)
	{
		if (EqualityComparer<T>.Default.Equals(alan, deger))
		{
			return false;
		}

		alan = deger;
		Bildir(ozellikAdi);
		return true;
	}

	private void Bildir(string? ozellikAdi)
		=> PropertyChanged?.Invoke(this, new PropertyChangedEventArgs(ozellikAdi));
}
