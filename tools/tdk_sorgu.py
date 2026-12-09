import json, sys, os, re, time, urllib.request, urllib.parse
md, out, limit = sys.argv[1], sys.argv[2], int(sys.argv[3])
words = []  # (kelime, grup)
sec = None
for l in open(md, encoding='utf-8'):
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
for w, g in words:
    if w in res and res[w]['sonuc'] != 'doğrulanamadı': continue
    if done >= limit: break
    r = None
    for deneme in range(4):  # ilk deneme + en fazla 3 yeniden deneme
        try:
            u = 'https://sozluk.gov.tr/gts?ara=' + urllib.parse.quote(w)
            raw = urllib.request.urlopen(urllib.request.Request(u, headers={'User-Agent': 'Mozilla/5.0'}), timeout=20).read().decode('utf-8')
            d = json.loads(raw)
            if isinstance(d, dict) and 'error' in d: r = {'sonuc': 'bulunamadı', 'madde': []}
            elif isinstance(d, list) and d:
                m = [x.get('madde') for x in d]
                r = {'sonuc': 'bulundu', 'madde': m[:5]} if w in m else {'sonuc': 'bulunamadı', 'madde': m[:5]}
            else: r = {'sonuc': 'doğrulanamadı', 'madde': []}
            break
        except Exception as e:
            r = {'sonuc': 'doğrulanamadı', 'madde': [], 'hata': str(e)[:80]}
            if deneme < 3: time.sleep(3 * (deneme + 1) ** 2)  # 3, 12, 27 sn
    r['grup'] = g
    res[w] = r; done += 1
    json.dump(res, open(out, 'w', encoding='utf-8'), ensure_ascii=False, indent=1)
    print(w, g, r['sonuc'], r['madde'], r.get('hata', ''))
    time.sleep(1.2)
print('toplam aday', len(words), 'sorgulanan', done, 'kayıtlı', len(res))
