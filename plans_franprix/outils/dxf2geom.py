import sys, ezdxf
from ezdxf.colors import aci2rgb
src, out = sys.argv[1], sys.argv[2]
_A = [(i, aci2rgb(i)) for i in range(1, 256) if i != 7]
_c = {}
def aci(c):
    if c is None: return 7
    c = tuple(c)
    if c == (255, 255, 255): return 255   # blanc reel (ACI 7 = noir a l'impression)
    if max(c) <= 40: return 7             # noir -> couleur 7 (convention CAO)
    if c not in _c:
        _c[c] = min(_A, key=lambda t: sum((a - b) ** 2 for a, b in zip(t[1], c)))[0]
    return _c[c]
d = ezdxf.readfile(src)
lay = {l.dxf.name: i for i, l in enumerate(d.layers)}
with open(out, "w") as f:
    for l in d.layers:
        f.write(f"L {l.dxf.name} {aci(l.rgb) if l.rgb else abs(l.color)}\n")
    for e in d.modelspace():
        li = lay[e.dxf.layer]
        a = aci(e.rgb) if e.rgb else e.dxf.color
        if e.dxftype() == "LWPOLYLINE":
            pts = [(x, y) for x, y, *_ in e.get_points()]
            f.write(f"P {li} {a} {int(e.closed)} {len(pts)} " + " ".join(f"{x:.5f} {y:.5f}" for x, y in pts) + "\n")
        elif e.dxftype() == "HATCH":
            a = aci(e.rgb) if e.rgb else (e.dxf.color if e.dxf.color < 256 else 7)
            paths = [[(v[0], v[1]) for v in p.vertices] for p in e.paths if len(p.vertices) >= 3]
            if not paths: continue
            f.write(f"H {li} {a} {len(paths)}\n")
            for p in paths:
                f.write(f"{len(p)} " + " ".join(f"{x:.5f} {y:.5f}" for x, y in p) + "\n")
