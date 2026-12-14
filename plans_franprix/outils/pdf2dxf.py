import sys, math
import pymupdf as fitz
import ezdxf
from ezdxf import colors

SRC, OUT = sys.argv[1], sys.argv[2]
VER = sys.argv[3] if len(sys.argv) > 3 else "R2018"
PT_PER_M = 8.424          # barre d'echelle 0-5 m du plan : 42.12 pt
K = 1.0 / PT_PER_M        # pt -> m
TITLE_Y = 725.0           # sous cette ordonnee PDF : cartouche

NAMES = {
    (0, 0, 0): "NOIR_MURS_TRAITS", (255, 0, 255): "MAGENTA_GONDOLES",
    (0, 0, 255): "BLEU_MEUBLES", (0, 255, 0): "VERT", (255, 0, 0): "ROUGE_ISSUES_ANNOT",
    (41, 41, 41): "GRIS_FONCE", (193, 193, 193): "GRIS_CLAIR",
    (0, 124, 165): "BLEU_PETROLE", (255, 191, 127): "ORANGE_CLAIR",
    (255, 63, 0): "ORANGE_ROUGE", (255, 127, 0): "ORANGE",
}

doc = fitz.open(SRC)
page = doc[0]
H = page.rect.height
dxf = ezdxf.new(VER, setup=(VER != "R2000"))
dxf.header["$INSUNITS"] = 6      # metres
dxf.header["$MEASUREMENT"] = 1
msp = dxf.modelspace()
if VER == "R2000":
    # objets inexistants en R2000 (MATERIAL, MLEADERSTYLE) : LibreDWG les gere mal
    rd = dxf.rootdict
    for key in ("ACAD_MATERIAL", "ACAD_MLEADERSTYLE"):
        if key in rd:
            coll = rd[key]
            for name, obj in list(coll.items()):
                coll.discard(name)
                dxf.objects.delete_entity(obj)
            rd.discard(key)
            dxf.objects.delete_entity(coll)
    for a in ("HATCHBACKGROUNDCOLOR", "EZDXF"):
        if a not in dxf.appids:
            dxf.appids.add(a)
layers = {}
from collections import Counter
USE = Counter()
for _d in page.get_drawings():
    if _d["rect"].y0 <= TITLE_Y:
        for _c in (_d.get("color"), _d.get("fill")):
            if _c: USE[tuple(int(round(v * 255)) for v in _c)] += 1

from ezdxf.colors import aci2rgb
_ACI = [(i, aci2rgb(i)) for i in range(1, 256)]
_cache = {}
def aci(c):
    if c not in _cache:
        _cache[c] = min(_ACI, key=lambda t: sum((a - b) ** 2 for a, b in zip(t[1], c)))[0]
    return _cache[c]
OLD = VER == "R2000"

def rgb(c):
    return tuple(int(round(v * 255)) for v in c) if c else None

def layer_for(c, title):
    if title:
        c = (0, 0, 0); key = "T"
    else:
        key = c
    if key not in layers:
        if c not in NAMES and c[2] == 255 and c[0] == c[1] and 0 < c[0] < 255:
            base = "BLEU_DEGRADES_FROID"
        elif c == (255, 255, 255):
            base = "BLANC_MASQUES"
        else:
            base = None
        base = base or NAMES.get(c) or ("C_%02X%02X%02X" % c if USE[c] >= 300 else "DIVERS")
        name = "CARTOUCHE" if title else "PLAN_" + base
        if name not in dxf.layers:
            ly = dxf.layers.add(name)
            ly.color = aci({"DIVERS": (128, 128, 128), "BLEU_DEGRADES_FROID": (120, 120, 255)}.get(base, c))
            if not OLD: ly.rgb = {"DIVERS": (128, 128, 128), "BLEU_DEGRADES_FROID": (120, 120, 255)}.get(base, c)
        layers[key] = name
    return layers[key]

def P(pt):
    return (pt.x * K, (H - pt.y) * K)

def bez(p0, p1, p2, p3, n=8):
    out = []
    for i in range(1, n + 1):
        t = i / n; u = 1 - t
        x = u**3*p0.x + 3*u*u*t*p1.x + 3*u*t*t*p2.x + t**3*p3.x
        y = u**3*p0.y + 3*u*u*t*p1.y + 3*u*t*t*p2.y + t**3*p3.y
        out.append(fitz.Point(x, y))
    return out

def subpaths(items):
    """Decoupe les items d'un chemin PDF en polylignes continues."""
    paths, cur = [], []
    eps = 1e-3
    for it in items:
        op = it[0]
        if op == "re":
            r = it[1]
            if cur: paths.append(cur); cur = []
            paths.append([r.tl, r.tr, r.br, r.bl, r.tl]); continue
        if op == "qu":
            q = it[1]
            if cur: paths.append(cur); cur = []
            paths.append([q.ul, q.ur, q.lr, q.ll, q.ul]); continue
        a = it[1]
        if not cur or abs(cur[-1].x - a.x) > eps or abs(cur[-1].y - a.y) > eps:
            if cur: paths.append(cur)
            cur = [a]
        if op == "l":
            cur.append(it[2])
        elif op == "c":
            cur.extend(bez(it[1], it[2], it[3], it[4]))
    if cur: paths.append(cur)
    return paths

DRAWINGS = page.get_drawings()
for d in DRAWINGS:  # calques crees d'abord : handles bas et contigus
    t = d["rect"].y0 > TITLE_Y
    for c in (d.get("color"), d.get("fill")):
        if c: layer_for(rgb(c), t)
n_poly = n_hatch = 0
for d in DRAWINGS:
    title = d["rect"].y0 > TITLE_Y
    stroke, fill = rgb(d.get("color")), rgb(d.get("fill"))
    sps = subpaths(d["items"])
    if fill is not None and d["type"] in ("f", "fs"):
        lay = layer_for(fill, title)
        h = msp.add_hatch(dxfattribs={"layer": lay})
        if OLD: h.set_solid_fill(color=aci(fill))
        else:
            h.rgb = fill; h.set_solid_fill(color=7, rgb=fill)
        h.dxf.hatch_style = 0
        for sp in sps:
            pts = [P(p) for p in sp]
            if len(pts) >= 3:
                h.paths.add_polyline_path(pts, is_closed=True)
        n_hatch += 1
    if stroke is not None and d["type"] in ("s", "fs"):
        if d["type"] == "fs" and fill == stroke:
            continue  # contour identique au remplissage : redondant
        lay = layer_for(stroke, title)
        w = (d.get("width") or 0) * K
        for sp in sps:
            pts = [P(p) for p in sp]
            if len(pts) < 2: continue
            closed = len(pts) > 2 and math.dist(pts[0], pts[-1]) < 1e-6
            if closed: pts = pts[:-1]
            e = msp.add_lwpolyline(pts, close=closed, dxfattribs={"layer": lay})
            if OLD: e.dxf.color = aci(stroke)
            else: e.rgb = stroke
            n_poly += 1

dxf.saveas(OUT)
print("polylignes", n_poly, "hachures", n_hatch, "calques", len(set(layers.values())))
