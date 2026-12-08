import sys, pymupdf
d = pymupdf.open(sys.argv[1]); out = sys.argv[2]; dpi = int(sys.argv[3])
for s in sys.argv[4:]:
    a, _, b = s.partition('-'); b = b or a
    for i in range(int(a), int(b) + 1):
        d[i - 1].get_pixmap(dpi=dpi, colorspace=pymupdf.csGRAY).save(f'{out}/s{i:03d}.png')
