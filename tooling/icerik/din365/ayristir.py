"""Din Gorevlisi ile 365 Gun: OCR satirlarindan gun gun ayet, hadis, dua, fetva.
Arapca satirlar (Turkce OCR'da bozuk cikar) atilir; Turkce metin ve kaynak alinir."""
import json, re, sys, glob, os

OCR = sys.argv[1]
CIKTI = sys.argv[2]

HARF = re.compile(r"[A-Za-zÇĞİÖŞÜçğıöşüÂÎÛâîûÊê]")
GUN = re.compile(r"^(\S{1,4})\.\s*G[ÜU]N\b")
BASLIKLAR = {
    'ayet': re.compile(r"^Ayet.{0,4}Ker[iİıl]me", re.I),
    'hadis': re.compile(r"^Hadis.{0,4}[ŞS]erif", re.I),
    'dua': re.compile(r"^Dua\.?$", re.I),
    'fetva': re.compile(r"^Fetva\.?$", re.I),
}


def turkce_mi(s, esik=0.72):
    s = s.strip()
    if len(s) < 3:
        return False
    harf = len(HARF.findall(s))
    kelime = [w for w in s.split() if len(HARF.findall(w)) >= 2]
    return harf / max(1, len(s.replace(' ', ''))) > esik and len(kelime) >= max(1, len(s.split()) // 2)


def buyuk_mu(t):
    h = HARF.findall(t)
    return len(h) >= 3 and sum(c.isupper() for c in h) / len(h) > 0.7


satirlar = []  # (sayfa, satir)
for f in sorted(glob.glob(os.path.join(OCR, 's*.json'))):
    no = int(os.path.basename(f)[1:4])
    try:
        L = json.load(open(f, encoding='utf-8-sig'))
    except Exception:
        continue
    if isinstance(L, dict):
        L = [L]
    L = sorted((l for l in L if l and l.get('t')), key=lambda l: l['y'])
    for l in L:
        t = l['t'].strip()
        if l['y'] < 190:
            continue  # sayfa ust basligi (govde 220 pikselin altindan baslar)
        if re.fullmatch(r"[\dIVXLC]{1,4}", t):
            continue  # sayfa numarasi
        satirlar.append({'s': no, 't': t, 'h': l['h'], 'y': l['y']})

gunler = []
g = None
bolum = None
for i, l in enumerate(satirlar):
    t = l['t']
    if GUN.match(t) and len(t) < 14:
        continue
    if BASLIKLAR['ayet'].match(t):
        # Gun, ayet basligiyla baslar; gunun adi ayni sayfada hemen ustteki buyuk harfli satirlar
        ust = [x['t'] for x in satirlar[max(0, i - 6):i]
               if x['s'] == l['s'] and 300 < x['y'] < l['y'] and buyuk_mu(x['t'])
               and not GUN.match(x['t']) and len(HARF.findall(x['t'])) >= 3]
        g = {'gun': len(gunler) + 1, 'sayfa': l['s'], 'baslik': ' '.join(ust),
             'ayet': [], 'hadis': [], 'dua': [], 'fetva': []}
        gunler.append(g)
        bolum = 'ayet'
        continue
    if g is None:
        continue
    for ad, r in BASLIKLAR.items():
        if ad != 'ayet' and r.match(t):
            bolum = ad
            break
    else:
        g[bolum].append(l)

# Hadis basligi okunamadiysa: ayetin kaynak parantezinden sonraki satirlar hadistir
AYET_SONU = re.compile(r"\(\s*[^()]{2,30},\s*\d{1,3}\s*/\s*\d{1,3}[^()]*\)\s*\.?$")
for g in gunler:
    if not g['hadis']:
        for k, l in enumerate(g['ayet']):
            if AYET_SONU.search(l['t']):
                g['hadis'] = g['ayet'][k + 1:]
                g['ayet'] = g['ayet'][:k + 1]
                break


def birlestir(L):
    out = ''
    for l in L:
        t = l['t'].strip()
        if not out:
            out = t
        elif out.endswith('-') and t[:1].islower():
            out = out[:-1] + t
        else:
            out += ' ' + t
    return re.sub(r"\s+", " ", out).strip()


def turkce_kisim(L, tirnakla_basla):
    # Arapca blok basta, bozuk ve uzun satirlardir; Turkce ilk duzgun satirdan
    # sonra her sey alinir (kaynak satiri rakamli olsa da)
    bas = None
    for k, l in enumerate(L):
        tirnakli = re.match(r"^[\"“'‘]", l['t'])
        if l['h'] <= 46 and (turkce_mi(l['t'], 0.6) if tirnakli else turkce_mi(l['t'])) and (not tirnakla_basla or tirnakli):
            bas = k
            break
    if bas is None and tirnakla_basla:
        return turkce_kisim(L, False)
    return [l for l in L[bas:] if l['h'] <= 46] if bas is not None else []


SON_PARANTEZ = re.compile(r"\(([^()]*)\)\s*\.?\s*$")
TIRNAK_SONU = re.compile(r"[\"”’'](?=[^\"”’']*$)")


def metin_kaynak(metin):
    m = SON_PARANTEZ.search(metin)
    if m and re.search(r"\d|[A-ZÇĞİÖŞÜ][a-zçğıöşüâîû]+,", m.group(1)):
        return {'metin': metin[:m.start()].strip(), 'kaynak': m.group(1).strip()}
    # Kaynak parantezi bozuk okunmus: son kapanan tirnaktan sonrasi kaynaktir
    t = TIRNAK_SONU.search(metin)
    if t and 3 < len(metin) - t.end() < 120:
        kaynak = metin[t.end():].strip().strip('().; ')
        if re.search(r"\d|,", kaynak):
            return {'metin': metin[:t.end()].strip(), 'kaynak': kaynak}
    return {'metin': metin, 'kaynak': ''}
for g in gunler:
    for ad, tirnak in (('ayet', True), ('hadis', False), ('dua', False)):
        metin = birlestir(turkce_kisim(g[ad], tirnak))
        g[ad] = metin_kaynak(metin)
    g['fetva'] = birlestir(g['fetva'])
    g['baslik'] = re.sub(r"\s+", " ", g['baslik']).strip()

json.dump(gunler, open(CIKTI, 'w', encoding='utf-8'), ensure_ascii=False, indent=1)
print('gun', len(gunler))
eksik = [g['gun'] for g in gunler if not g['ayet']['kaynak'] or not g['hadis']['kaynak'] or not g['dua']['metin']]
print('eksik/supheli', len(eksik), eksik[:60])
print('basliksiz', [g['gun'] for g in gunler if not g['baslik']][:40])
