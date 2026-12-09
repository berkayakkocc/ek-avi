import json, sys, os, re, time, urllib.request, urllib.parse
md, out, limit = sys.argv[1], sys.argv[2], int(sys.argv[3])
HEDEF_KOK = int(sys.argv[4]) if len(sys.argv) > 4 else 0  # .json aday dosyasında erken durdurma: bu kadar kök 3 doğrulanmış kelimeye ulaşınca dur (0 = kapalı)
kok_of = {}
words = []  # (kelime, grup)
sec = None
if md.endswith('.json'):  # {"kök": ["kelime", ...]} biçiminde aday dosyası
    _m = re.search(r'parti-(\d+)', os.path.basename(md)); _grup = 'parti-' + _m.group(1) if _m else 'aday'
    for _kok, _kelimeler in json.load(open(md, encoding='utf-8')).items():
        for _w in _kelimeler: words.append((_w, _grup)); kok_of[_w] = _kok
for l in ([] if md.endswith('.json') else open(md, encoding='utf-8')):
    if l.startswith('## Kelimeler'): sec = 'yeni'
    elif l.startswith('## Listeye alınmayan'): sec = 'atlanan'
    elif l.startswith('## Bilinen'): sec = None
    if not l.startswith('|') or sec is None: continue
    c = [x.strip() for x in l.strip().strip('|').split('|')]
    if sec == 'yeni' and len(c) >= 5 and c[3] in ('yüksek', 'orta', 'yüksek'):
        words.append((c[1], 'yeni'))
    elif sec == 'atlanan' and len(c) == 2 and c[0] not in ('Kök', '---'):
        for w in c[1].split(','): words.append((w.strip(), 'atlanan'))
res = json.load(open(out, encoding='utf-8')) if os.path.exists(out) else {}
done = 0
bulunan = {}  # kök -> doğrulanmış (bulundu) kelime sayısı
for _w, _v in res.items():
    if _w in kok_of and _v['sonuc'] == 'bulundu': bulunan[kok_of[_w]] = bulunan.get(kok_of[_w], 0) + 1
ist = {'istek': 0, 'sure': 0.0, 'zaman_asimi': 0, 'yeniden_deneme': 0, 'atlanan_erken': 0}
for w, g in words:
    if w in res and res[w]['sonuc'] != 'doğrulanamadı': continue
    if HEDEF_KOK and sum(1 for n in bulunan.values() if n >= 3) >= HEDEF_KOK:
        print('Erken durdurma: hedef kök sayısına ulaşıldı'); break
    if HEDEF_KOK and bulunan.get(kok_of.get(w), 0) >= 3: ist['atlanan_erken'] += 1; continue  # bu kök tamam
    if done >= limit: break
    r = None
    for deneme in range(4):  # ilk deneme + en fazla 3 yeniden deneme
        try:
            u = 'https://sozluk.gov.tr/gts?ara=' + urllib.parse.quote(w)
            if deneme: ist['yeniden_deneme'] += 1
            _t = time.time(); ist['istek'] += 1
            raw = urllib.request.urlopen(urllib.request.Request(u, headers={'User-Agent': 'Mozilla/5.0'}), timeout=20).read().decode('utf-8')
            ist['sure'] += time.time() - _t
            d = json.loads(raw)
            if isinstance(d, dict) and 'error' in d: r = {'sonuc': 'bulunamadı', 'madde': []}
            elif isinstance(d, list) and d:
                m = [x.get('madde') for x in d]
                r = {'sonuc': 'bulundu', 'madde': m[:5]} if w in m else {'sonuc': 'bulunamadı', 'madde': m[:5]}
            else: r = {'sonuc': 'doğrulanamadı', 'madde': []}
            break
        except Exception as e:
            ist['sure'] += time.time() - _t
            if 'timed out' in str(e): ist['zaman_asimi'] += 1
            r = {'sonuc': 'doğrulanamadı', 'madde': [], 'hata': str(e)[:80]}
            if deneme < 3: time.sleep(3 * (deneme + 1) ** 2)  # 3, 12, 27 sn
    r['grup'] = g
    res[w] = r; done += 1
    if r['sonuc'] == 'bulundu' and w in kok_of: bulunan[kok_of[w]] = bulunan.get(kok_of[w], 0) + 1
    json.dump(res, open(out, 'w', encoding='utf-8'), ensure_ascii=False, indent=1)
    print(w, g, r['sonuc'], r['madde'], r.get('hata', ''))
    time.sleep(1.2)
print('toplam aday', len(words), 'sorgulanan', done, 'kayıtlı', len(res))
print('istatistik', ist, 'ort. istek süresi', round(ist['sure'] / max(ist['istek'], 1), 2), 'sn')
