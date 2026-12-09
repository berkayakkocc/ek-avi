"""Kelime listesi büyütme aracı (docs/kelime-listesi-buyutme-plani.md).

Kullanım (kökten):
  python tools/kelime_uret.py adaylar göz süt ...   # 1-3'lü ek adaylarını yazdırır
  python tools/kelime_uret.py ekle tools/parti-1-secim.json   # seçimi doğrular ve shared/ + app/assets/ dosyalarına ekler

Aday üretimi yalnızca ses uyumunu (ünlü uyumu, ç/c) denetler; kelimenin Türkçe'de
var olduğunu DENETLEMEZ. O iş insan kontrolüdür.
"""
import itertools, json, re, shutil, sys
from pathlib import Path

KOK = Path(__file__).resolve().parent.parent
VERI = KOK / "shared" / "kelimeler.json"
KOPYA = KOK / "app" / "assets" / "kelimeler.json"

UNLU = "aıoueiöü"
SERT = "çfhkpsşt"
# Aile -> ünlüye göre ek biçimi. 'c' ailesinde ünsüz (ç/c) önceki harfe göre seçilir.
AILELER = {
    "lik": {"a": "lık", "ı": "lık", "e": "lik", "i": "lik", "o": "luk", "u": "luk", "ö": "lük", "ü": "lük"},
    "li": {"a": "lı", "ı": "lı", "e": "li", "i": "li", "o": "lu", "u": "lu", "ö": "lü", "ü": "lü"},
    "siz": {"a": "sız", "ı": "sız", "e": "siz", "i": "siz", "o": "suz", "u": "suz", "ö": "süz", "ü": "süz"},
    "ci": {"a": "ı", "ı": "ı", "e": "i", "i": "i", "o": "u", "u": "u", "ö": "ü", "ü": "ü"},
}


def son_unlu(metin):
    return next((h for h in reversed(metin) if h in UNLU), None)


def ek_bicimi(aile, onceki):
    unlu = son_unlu(onceki)
    if unlu is None:
        return None
    if aile == "ci":
        return ("ç" if onceki[-1] in SERT else "c") + AILELER["ci"][unlu]
    return AILELER[aile][unlu]


def kartlar():
    return json.loads(VERI.read_text(encoding="utf-8"))["cards"]


def adaylar(kok, kart_listesi):
    sonuc = []
    for uzunluk in (1, 2, 3):
        for aileler in itertools.product(AILELER, repeat=uzunluk):
            if any(a == b for a, b in zip(aileler, aileler[1:])):
                continue  # ardışık aynı aile yok
            metin, ekler = kok, []
            for aile in aileler:
                ek = ek_bicimi(aile, metin)
                if ek is None or ek not in kart_listesi:
                    break
                ekler.append(ek)
                metin += ek
            else:
                sonuc.append((metin, ekler))
    return sonuc


def ekle(secim_yolu):
    secim = json.loads(Path(secim_yolu).read_text(encoding="utf-8"))
    veri = json.loads(VERI.read_text(encoding="utf-8"))
    kart_listesi = veri["cards"]
    mevcut_kokler = {k for k in veri["roots"]}
    mevcut_kelimeler = {w["word"] for w in veri["words"]}
    kok_satirlari, kelime_bloklari = [], []
    for kok, kelimeler in secim.items():
        if kok in mevcut_kokler:
            sys.exit(f"HATA: kök zaten var: {kok}")
        harita = dict(adaylar(kok, kart_listesi))
        satirlar = []
        for kelime in kelimeler:
            if kelime not in harita:
                sys.exit(f"HATA: ses uyumuna uymuyor veya kartlarla üretilemiyor: {kok} -> {kelime}")
            if kelime in mevcut_kelimeler:
                sys.exit(f"HATA: kelime zaten var: {kelime}")
            mevcut_kelimeler.add(kelime)
            ekler = json.dumps(harita[kelime], ensure_ascii=False)
            satirlar.append(f'    {{ "word": "{kelime}", "root": "{kok}", "affixes": {ekler} }}')
        kok_satirlari.append(kok)
        kelime_bloklari.append(",\n".join(satirlar))

    metin = VERI.read_text(encoding="utf-8")
    kok_json = ", ".join(f'"{k}"' for k in kok_satirlari)
    # roots dizisinin sonuna (son kökten sonra, "]" öncesi) yeni satır ekle
    metin, n = re.subn(r'("meyve")\n  \]', lambda m: m.group(1) + ",\n    " + kok_json + "\n  ]", metin, count=1) \
        if '"meyve"\n  ]' in metin else (metin, 0)
    if n != 1:
        # genel durum: roots kapanışından önceki son satırın sonuna ekle
        metin, n = re.subn(r'(\n\s*"[^"\]]+")\n  \],\n  "cards"', lambda m: m.group(1) + ",\n    " + kok_json + '\n  ],\n  "cards"', metin, count=1)
        if n != 1:
            sys.exit("HATA: roots bloğu bulunamadı")
    kapanis = "\n  ]\n}"
    if not metin.rstrip("\n").endswith(kapanis):
        sys.exit("HATA: words bloğu kapanışı beklenen biçimde değil")
    govde = metin.rstrip("\n")[: -len(kapanis)]
    govde += ",\n\n" + ",\n\n".join(kelime_bloklari) + kapanis + "\n"
    VERI.write_text(govde, encoding="utf-8", newline="\n")
    json.loads(govde)  # geçerli JSON olmalı
    shutil.copyfile(VERI, KOPYA)
    print(f"{len(secim)} kök, {sum(len(v) for v in secim.values())} kelime eklendi.")


if __name__ == "__main__":
    if len(sys.argv) >= 3 and sys.argv[1] == "adaylar":
        kl = kartlar()
        for kok in sys.argv[2:]:
            print(kok, ":", "  ".join(f"{w}({'+'.join(e)})" for w, e in adaylar(kok, kl)))
    elif len(sys.argv) == 3 and sys.argv[1] == "ekle":
        ekle(sys.argv[2])
    else:
        sys.exit(__doc__)
