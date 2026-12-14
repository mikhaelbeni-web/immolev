# Fusionne les segments ouverts contigus (meme calque + couleur) en polylignes,
# supprime les doublons exacts. Lit/ecrit le format texte de geom2dwg.
import sys
from collections import defaultdict
src, out = sys.argv[1], sys.argv[2]
R = lambda x, y: (round(x, 4), round(y, 4))
header, closed_polys, opens, hatches = [], [], defaultdict(list), []
lines = open(src).read().split("\n")
i = 0
while i < len(lines):
    ln = lines[i]
    if ln.startswith("L "): header.append(ln)
    elif ln.startswith("P "):
        t = ln.split(); lay, aci, cl, n = t[1], t[2], t[3], int(t[4])
        v = list(map(float, t[5:5 + 2 * n])); pts = [R(v[j], v[j + 1]) for j in range(0, 2 * n, 2)]
        if cl == "1": closed_polys.append((lay, aci, pts))
        else: opens[(lay, aci)].append(pts)
    elif ln.startswith("H "):
        k = int(ln.split()[3]); hatches.append(lines[i:i + 1 + k]); i += k
    i += 1
n_in = sum(len(v) for v in opens.values())
merged = []
for key, segs in opens.items():
    seen, uniq = set(), []
    for s in segs:
        sig = tuple(s) if s[0] <= s[-1] else tuple(reversed(s))
        if sig in seen or len(set(s)) < 2: continue
        seen.add(sig); uniq.append(s)
    ends = defaultdict(list)
    for idx, s in enumerate(uniq):
        ends[s[0]].append(idx); ends[s[-1]].append(idx)
    used = [False] * len(uniq)
    def take(pt):
        for j in ends[pt]:
            if not used[j]: return j
        return None
    for idx in range(len(uniq)):
        if used[idx]: continue
        used[idx] = True; chain = list(uniq[idx])
        for direction in (0, 1):
            while True:
                pt = chain[-1]; j = take(pt)
                if j is None: break
                used[j] = True; s = uniq[j]
                chain.extend(s[1:] if s[0] == pt else list(reversed(s))[1:])
            chain.reverse()
        cl = len(chain) > 3 and chain[0] == chain[-1]
        merged.append((key[0], key[1], chain[:-1] if cl else chain, cl))
with open(out, "w") as f:
    f.write("\n".join(header) + "\n")
    for lay, aci, pts in closed_polys:
        f.write(f"P {lay} {aci} 1 {len(pts)} " + " ".join(f"{x} {y}" for x, y in pts) + "\n")
    for lay, aci, pts, cl in merged:
        f.write(f"P {lay} {aci} {int(cl)} {len(pts)} " + " ".join(f"{x} {y}" for x, y in pts) + "\n")
    for h in hatches: f.write("\n".join(h) + "\n")
print("ouvertes", n_in, "->", len(merged), "| fermees", len(closed_polys), "| hachures", len(hatches),
      "| total objets ~", len(merged) + len(closed_polys) + len(hatches))
