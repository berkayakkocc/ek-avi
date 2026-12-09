"""docs/kelime-parti-N-kontrol.md belgesini üretir.

Kullanım (kökten):
  python -I tools/kontrol_belgesi.py N TOPLAM_KOK TOPLAM_KART TOPLAM_KELIME "TDK istatistiği metni" [--cikti yol.md]

Parametreler:
  N                 Parti numarası; tools/parti-N-secim.json ve tools/parti-N-adaylar.json okunur.
  TOPLAM_KOK/KART/KELIME  Parti sonrası veri toplamları (dosyadan sayıp verin).
  istatistik        Belgeye yazılacak TDK sorgu istatistiği (tdk_sorgu.py'nin sonda yazdırdığı sayılar).
  --cikti           Varsayılan docs/kelime-parti-N-kontrol.md (VAR OLAN DOSYANIN ÜZERİNE YAZAR).
                    Deneme için başka bir yol verin.

Kaynaklar: tools/tdk-sonuc.json (sonuçlar), shared/kelimeler.json (ekler).
Belge: eklenen kökler/kelimeler ve TDK sonucu, bulunamayan adaylar, atılan kökler,
hiç sorgulanmayan kökler, bilinen sınırlar. Yedek liste (bulundu ama 3 sınırı yüzünden eklenmeyen)
BU BETİKTE YOK; Parti 3 ve 4 belgeleri bu yüzden yedek listesizdir.
"""
import argparse, json, sys
from pathlib import Path

KOK = Path(__file__).resolve().parent.parent


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("n"); ap.add_argument("kok"); ap.add_argument("kart"); ap.add_argument("kelime"); ap.add_argument("istatistik")
    ap.add_argument("--cikti")
    a = ap.parse_args()
    n, kok, kart, kelime, ist = a.n, a.kok, a.kart, a.kelime, a.istatistik
    sec = json.loads((KOK / f"tools/parti-{n}-secim.json").read_text(encoding="utf-8"))
    ad = json.loads((KOK / f"tools/parti-{n}-adaylar.json").read_text(encoding="utf-8"))
    r = json.loads((KOK / "tools/tdk-sonuc.json").read_text(encoding="utf-8"))
    v = json.loads((KOK / "shared/kelimeler.json").read_text(encoding="utf-8"))
    ekler = {w["word"]: "+".join(w["affixes"]) for w in v["words"]}
    L = [f"# Parti {n} — kelime kontrol listesi", "",
         f"**Durum:** {len(sec)} kök, {sum(map(len, sec.values()))} kelime eklendi (`tools/parti-{n}-secim.json`); hepsi TDK sorgusunda madde olarak bulundu (`tools/tdk-sonuc.json`). Toplam: {kok} kök, {kart} kart, {kelime} kelime. Yeni kart eklenmedi.", "",
         "## Yöntem", "",
         f"- Aday kelimeler `tools/kelime_uret.py` ile ses uyumu ve mevcut 17 kartla üretilebilirlik açısından doğrulandı ({sum(map(len, ad.values()))} aday, {len(ad)} kök; `tools/parti-{n}-adaylar.json`).",
         '- Her aday `tools/tdk_sorgu.py` ile `sozluk.gov.tr/gts` adresinden sorgulandı (resmî olmayan adres, kullanım koşulu kontrol edilmedi). "Bulundu" = dönen maddelerden biri kelimeyle birebir aynı.',
         "- Erken durdurma kullanıldı. Bulunamayan ya da doğrulanamayan kelime veriye alınmadı; 3 doğrulanmış kelimeye ulaşamayan kök atıldı.",
         f"- TDK sorgu istatistiği: {ist}",
         "- Kök kökeni (bilgimden, kaynaksız): Farsça/Arapça kökenli yerleşik kökler kalabilir (ör. `ateş`, `dert`, `pas`); yakın zamanda alınmış ya da ünlü uyumuna uymayan kökler adaylığa alınmadı.",
         "- Kökler, aynı ek örüntüsü üst üste gelmeyecek biçimde sıralanarak eklendi.", "",
         f"## Eklenen {len(sec)} kök ve kelimeler", "", "| Kök | Kelime | Ekler | TDK sonucu |", "|---|---|---|---|"]
    for kk, ws in sec.items():
        for w in ws:
            L.append(f"| {kk} | {w} | {ekler[w]} | bulundu ({r[w]['madde'][0]}) |")
    yok = [(kk, w, r[w]["sonuc"], r[w]["madde"]) for kk, ws in ad.items() for w in ws if w in r and r[w]["sonuc"] != "bulundu"]
    L += ["", "## Eklenmeyenler", "", 'TDK\'da madde olarak bulunamayan adaylar (veriye alınmadı; "madde başı değil" olabilir, geçersiz olduğu anlamına gelmez):', "", "| Kök | Aday | Sonuç |", "|---|---|---|"]
    for kk, w, s, m in yok:
        L.append(f"| {kk} | {w} | {s}{' (dönen: ' + ', '.join(m) + ')' if m else ''} |")
    atilan = [kk for kk in ad if kk not in sec and any(w in r for w in ad[kk])]
    sor = [kk for kk, ws in ad.items() if all(w not in r for w in ws)]
    L += ["", "3 doğrulanmış kelimeye ulaşamadığı için atılan kökler: " + ", ".join(atilan) + "."]
    if sor:
        L += ["", "Hiç sorgulanmayan kökler (erken durdurma): " + ", ".join(sor) + "."]
    L += ["", "## Bilinen sınırlar", "", '- "Bulundu" anlam ya da kullanım doğruluğunu denetlemez.', '- Kök başına tam 3 kelime kuralı korundu; kökte geçerli başka türevler yedek kalabilir ("haksız ret" riski).']
    cikti = Path(a.cikti) if a.cikti else KOK / f"docs/kelime-parti-{n}-kontrol.md"
    cikti.write_text("\n".join(L) + "\n", encoding="utf-8", newline="\n")
    print("yazıldı:", cikti)


if __name__ == "__main__":
    main()
