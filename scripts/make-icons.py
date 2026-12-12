# Génère les icônes de l'app (casserole stylisée) sans dépendance externe autre que Pillow.
import sys
from PIL import Image, ImageDraw

def icon(size, pad_ratio=0.0):
    S = size * 4
    img = Image.new('RGB', (S, S), (200, 85, 61))
    d = ImageDraw.Draw(img)
    p = S * pad_ratio
    inner = S - 2 * p
    def X(v): return p + v * inner
    # couvercle
    d.rounded_rectangle([X(.22), X(.30), X(.78), X(.37)], radius=inner*.03, fill=(246, 239, 230))
    d.ellipse([X(.45), X(.22), X(.55), X(.32)], fill=(246, 239, 230))
    # marmite
    d.rounded_rectangle([X(.20), X(.40), X(.80), X(.74)], radius=inner*.08, fill=(246, 239, 230))
    d.rounded_rectangle([X(.10), X(.46), X(.22), X(.52)], radius=inner*.03, fill=(246, 239, 230))
    d.rounded_rectangle([X(.78), X(.46), X(.90), X(.52)], radius=inner*.03, fill=(246, 239, 230))
    # cœur
    c = (200, 85, 61)
    d.ellipse([X(.40), X(.49), X(.50), X(.59)], fill=c)
    d.ellipse([X(.50), X(.49), X(.60), X(.59)], fill=c)
    d.polygon([(X(.405), X(.565)), (X(.595), X(.565)), (X(.50), X(.67))], fill=c)
    return img.resize((size, size), Image.LANCZOS)

out = sys.argv[1]
icon(192).save(f'{out}/icon-192.png')
icon(512).save(f'{out}/icon-512.png')
icon(512, 0.12).save(f'{out}/icon-512-maskable.png')
icon(180).save(f'{out}/apple-touch-icon.png')
