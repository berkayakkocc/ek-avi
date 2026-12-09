"""Aday dosyasını ses uyumu ve çakışma açısından doğrular (TDK kontrolünden ÖNCE).

Kullanım (kökten):
  python -I tools/aday_dogrula.py tools/parti-N-adaylar.json [--veri yol/kelimeler.json]

Parametreler:
  adaylar.json   {"kök": ["kelime", ...]} biçiminde aday dosyası (zorunlu).
  --veri         Karşılaştırılacak kelime verisi; varsayılan shared/kelimeler.json.
                 Kartlar da bu dosyadan okunur. Eklenmiş bir partiyi yeniden denemek için
                 partiden önceki sürümü verin (örn. git show <commit>:shared/kelimeler.json > geçici.json).

Her aday için denetler: kelime `kelime_uret.adaylar` ile mevcut kartlarla üretilebiliyor mu,
en çok 2 ekli mi, mevcut bir kelime mi; kök zaten var mı. Sorun varsa SORUN satırı yazar,
sonda özet verir; sorun varsa çıkış kodu 1 olur. Dosya yazmaz.
Yalnızca ses uyumunu denetler; kelimenin Türkçe'de var olduğunu denetlemez (o iş tdk_sorgu.py).
"""
import argparse, json, sys
from pathlib import Path

sys.dont_write_bytecode = True
sys.path.insert(0, str(Path(__file__).resolve().parent))
import kelime_uret as k  # noqa: E402

KOK = Path(__file__).resolve().parent.parent


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("adaylar")
    ap.add_argument("--veri", default=str(KOK / "shared" / "kelimeler.json"))
    a = ap.parse_args()
    aday = json.loads(Path(a.adaylar).read_text(encoding="utf-8"))
    veri = json.loads(Path(a.veri).read_text(encoding="utf-8"))
    kartlar, mevcut_kelime, mevcut_kok = veri["cards"], {w["word"] for w in veri["words"]}, set(veri["roots"])
    sorun = 0
    for kok, kelimeler in aday.items():
        harita = dict(k.adaylar(kok, kartlar))
        if kok in mevcut_kok:
            print("SORUN kök zaten var:", kok); sorun += 1
        for w in kelimeler:
            if w not in harita:
                print("SORUN ses uyumu/kart:", kok, w); sorun += 1
            elif len(harita[w]) > 2:
                print("SORUN 2'den fazla ek:", kok, w); sorun += 1
            if w in mevcut_kelime:
                print("SORUN kelime zaten var:", kok, w); sorun += 1
    print(f"{len(aday)} kök, {sum(len(v) for v in aday.values())} aday, {sorun} sorun")
    sys.exit(1 if sorun else 0)


if __name__ == "__main__":
    main()
