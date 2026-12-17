#!/usr/bin/env python3
"""Surfaces extérieures du local : cour de livraison (EXT1) et passage d'accès (EXT2).

Produit les commandes CADCraft (une par ligne) que construire_plan_dossier_cadcraft.sh applique au plan du dossier.

Géométrie, en mètres, dans le repère du DWG du local brut (plans_franprix/Local_brut_Ozoir_RDC.dwg), avant le
décalage du dessin :
  - côté bâtiment, les zones suivent les nus extérieurs des murs du DWG (réserve, L4, L5, plateau) ;
  - limite de propriété, clôture, portails, palier et rampe viennent du plan de masse du géomètre-expert (1/200, 2018 ;
    échelle vérifiée sur le quadrillage Lambert de 20 m), recalé sur le plan du local par une similitude ajustée sur
    8 angles de murs communs (écart moyen 0,11 m, maximum 0,20 m) ;
  - L4 (escalier du sous-sol) et L5 (réserve annexe), déjà comptés à l'intérieur, sont exclus des zones.
CADCraft 0.21 n'imprime ni les types de ligne ni les motifs de hachure : tiretés de la limite, piquets de la clôture
et texture des sols extérieurs sont donc dessinés en entités (traits, cercles, pastilles).

Usage :
  exterieurs_cadcraft.py mesures            commandes de mesure, à exécuter sur une copie du plan : AREA des deux zones
                                            et liste des entités du cartouche (pour les décaler par identifiant)
  exterieurs_cadcraft.py dessin <mesures>   commandes de dessin ; <mesures> = sortie JSON (une ligne par commande) de
                                            l'exécution des commandes de mesure
  exterieurs_cadcraft.py json <mesures>     contenu de surfaces_exterieures.json
"""
import json
import math
import sys

DY = -5.0  # le dessin est descendu de 5 m dans le cadre A3 pour que le passage tienne jusqu'au portail sud

# ------------------------------------------------------------------ géométrie (repère DWG d'origine)
EXT1 = [(51.918, 54.536), (54.536, 54.536), (54.536, 59.757), (58.221, 59.757), (54.809, 69.618), (53.437, 72.748),
        (46.127, 72.748), (46.127, 71.04), (47.436, 71.04), (47.436, 68.08), (51.903, 68.08)]
EXT2 = [(46.127, 72.748), (53.437, 72.748), (51.943, 76.155), (49.842, 80.907), (47.852, 85.47), (46.127, 85.259)]
LIMITE = [(58.221, 59.757), (54.809, 69.618), (51.943, 76.155), (49.842, 80.907), (47.852, 85.47), (47.62, 86.43)]
CLOTURE = [(46.127, 72.748), (50.90, 72.748)]                 # clôture, du mur du plateau au portail
PORTAIL_COUR = ((50.90, 72.748), (53.437, 72.748))             # portail à deux vantaux, limite côté ouest
PORTAIL_SUD = ((46.127, 85.259), (47.852, 85.47))              # portail sud, vers la voie de desserte
MUR_VOISIN = [(46.127, 76.034), (46.127, 86.43)]               # façade de la cellule voisine, le long du passage
PALIER = [(46.127, 72.99), (47.83, 72.99), (47.83, 75.25), (46.127, 75.25)]      # palier de l'issue de secours
RAMPE = [(46.127, 75.79), (47.835, 75.79), (47.835, 81.18), (47.30, 82.25), (46.127, 82.25)]

# étiquettes (centre, lignes : texte, hauteur, gras) et zones sans texture autour des textes
ETIQ_EXT1 = (54.70, 63.30)
ETIQ_EXT2 = (50.10, 76.25)   # partie large du passage, entre le palier et la limite
SANS_POINTS = [  # (xmin, ymin, xmax, ymax)
    (52.55, 61.55, 56.85, 63.75),   # étiquette EXT1
    (47.95, 74.55, 52.30, 76.70),   # étiquette EXT2
    (46.40, 68.80, 54.00, 70.35),   # étiquette de L4 (décalée, voir ETIQUETTE_L4) et son trait de rappel
    (52.35, 54.80, 54.25, 58.35),   # flèche et mot « Livraison »
    (51.35, 72.00, 53.00, 72.60),   # mot « Portail » (cour)
    (47.90, 72.00, 49.40, 72.60),   # mot « Clôture »
]


def f(v):
    return float(f"{v:.4f}")


def p(pt, dy=DY):
    return [f(pt[0]), f(pt[1] + dy)]


def cmd(nom, **kw):
    return f"{nom} {json.dumps(kw, ensure_ascii=False, separators=(',', ':'))}"


def dans(pt, poly):
    x, y = pt
    c = False
    for (x1, y1), (x2, y2) in zip(poly, poly[1:] + poly[:1]):
        if (y1 > y) != (y2 > y) and x < (x2 - x1) * (y - y1) / (y2 - y1) + x1:
            c = not c
    return c


def dist_bords(pt, poly):
    d = 1e9
    for a, b in zip(poly, poly[1:] + poly[:1]):
        ax, ay = a; bx, by = b; px, py = pt
        vx, vy = bx - ax, by - ay
        t = max(0.0, min(1.0, ((px - ax) * vx + (py - ay) * vy) / (vx * vx + vy * vy)))
        d = min(d, math.hypot(px - ax - t * vx, py - ay - t * vy))
    return d


def tirets(poly, motif, dy=DY):
    """Découpe une polyligne en traits selon un motif [(longueur, trait?)...] ; renvoie des commandes LINE."""
    out, i, reste, on = [], 0, motif[0][0], motif[0][1]
    for a, b in zip(poly, poly[1:]):
        L = math.dist(a, b); s = 0.0
        while s < L - 1e-9:
            pas = min(reste, L - s)
            if on:
                t0, t1 = s / L, (s + pas) / L
                q0 = (a[0] + (b[0] - a[0]) * t0, a[1] + (b[1] - a[1]) * t0)
                q1 = (a[0] + (b[0] - a[0]) * t1, a[1] + (b[1] - a[1]) * t1)
                out.append(cmd("line", points=[p(q0, dy), p(q1, dy)]))
            s += pas; reste -= pas
            if reste <= 1e-9:
                i = (i + 1) % len(motif); reste, on = motif[i]
    return out


MOTIF_LIMITE = [(0.90, True), (0.22, False), (0.12, True), (0.22, False)]


def aire(poly):
    return abs(sum(x1 * y2 - x2 * y1 for (x1, y1), (x2, y2) in zip(poly, poly[1:] + poly[:1]))) / 2


def m2(v):
    return f"{v:.1f}".replace(".", ",") + " m²"


# étiquette existante de L4 : décalée vers l'ouest pour dégager la limite de propriété ; le trait de rappel est raccourci
ETIQUETTE_L4 = {"fenetre": [[48.0, 68.8], [55.5, 70.4]], "textes": ("L4", "3,0 m²", "Escalier vers sous-sol"),
                "dx": -1.0}

# cartouche : fenêtre interrogée, et blocs à descendre pour loger deux lignes de tableau et une ligne de légende
FENETRE_CARTOUCHE = [[70.4, 21.0], [102.6, 48.3]]
BLOCS_CARTOUCHE = (((38.9, 48.3), -2.5),    # lignes H1 et H2 du tableau, légende
                   ((21.7, 38.9), -4.25))   # notes et leurs filets ; l'échelle et l'indice (y < 21,7) restent en place


def commandes_mesures():
    return [cmd("area", points=[p(q) for q in EXT1]), cmd("area", points=[p(q) for q in EXT2]),
            cmd("entities", window=FENETRE_CARTOUCHE, crossing=True, limit=1000),
            cmd("entities", window=ETIQUETTE_L4["fenetre"], crossing=True, limit=1000)]


def lire_mesures(chemin):
    """Surfaces mesurées (EXT1, EXT2) et listes d'entités (cartouche, étiquette de L4), lues dans la sortie de
    l'exécution des mesures (repère d'origine : les mesures portent sur une copie non décalée)."""
    aires, entites = [], []
    with open(chemin, encoding="utf-8") as fh:
        for ligne in fh:
            try:
                d = json.loads(ligne)
            except ValueError:
                continue
            if isinstance(d, dict) and "area" in d:
                aires.append(float(d["area"]))
            elif isinstance(d, dict) and "entities" in d:
                entites.append(d["entities"])
    if len(aires) != 2 or len(entites) != 2:
        sys.exit(f"mesures incomplètes dans {chemin} : {len(aires)} aire(s), {len(entites)} liste(s) d'entités")
    for zone, a in zip((EXT1, EXT2), aires):   # garde-fou : la mesure CADCraft doit retrouver la géométrie
        if abs(aire(zone) - a) > 0.05:
            sys.exit(f"surface mesurée {a} ≠ géométrie {aire(zone):.3f}")
    return aires, entites


def ordonnees(g):
    t = g["type"]
    if t == "text":
        return [g["insert"]["y"]] + ([g["alignPt"]["y"]] if "alignPt" in g else [])
    if t == "solid":
        return [q["y"] for q in g["corners"]]
    if t == "line":
        return [g["a"]["y"], g["b"]["y"]]
    if t == "lwPolyline":
        return [v["p"]["y"] for v in g["vertices"]]
    sys.exit(f"entité du cartouche de type inattendu : {t}")


def blocs_cartouche(entites):
    """Identifiants des entités de chaque bloc du cartouche ; le cadre et la séparation verticale restent en place."""
    blocs = [[] for _ in BLOCS_CARTOUCHE]
    for e in entites:
        if e["layer"] == "CADRE":
            continue
        ys = ordonnees(e["geometry"])
        for i, ((y0, y1), _) in enumerate(BLOCS_CARTOUCHE):
            if y0 <= min(ys) and max(ys) <= y1:
                blocs[i].append(e["handle"])
                break
        else:
            if max(ys) > BLOCS_CARTOUCHE[-1][0][0]:   # à cheval sur deux blocs : la mise en page ne serait plus sûre
                sys.exit(f"entité {e['handle']} du cartouche à cheval sur deux blocs (y {min(ys):.3f}–{max(ys):.3f})")
    if not all(blocs):
        sys.exit("bloc du cartouche vide : plan source inattendu")
    return blocs


def etiquette_l4(entites):
    """Commandes qui décalent l'étiquette de L4 et raccourcissent son trait de rappel."""
    textes = {e["geometry"]["value"]: e["handle"] for e in entites
              if e["geometry"]["type"] == "text" and e["layer"] == "TEXTES_SURFACES"}
    manque = [t for t in ETIQUETTE_L4["textes"] if t not in textes]
    rappels = [e for e in entites if e["geometry"]["type"] == "line" and e["layer"] == "ANNOTATIONS"]
    if manque or len(rappels) != 1:
        sys.exit(f"étiquette de L4 introuvable (textes manquants : {manque}, traits de rappel : {len(rappels)})")
    g = rappels[0]["geometry"]
    bout = max((g["a"], g["b"]), key=lambda q: q["x"])   # extrémité côté étiquette
    dx = ETIQUETTE_L4["dx"]
    return [cmd("move", handles=[textes[t] for t in ETIQUETTE_L4["textes"]], delta=[dx, 0]),
            cmd("change", handles=[rappels[0]["handle"]], point=p((bout["x"] + dx, bout["y"]))),
            cmd("select", clear=True)]


def commandes_dessin(mesures):
    (a1, a2), (ent_cartouche, ent_l4) = lire_mesures(mesures)
    blocs = blocs_cartouche(ent_cartouche)
    c = []
    # 1. tout le dessin descend de 5 m (le cadre, le cartouche et la ligne de séparation restent en place)
    c += [cmd("select", window=[[2.6, 14.0], [70.4, 83.1]], crossing=False), cmd("move", delta=[0, DY]),
          cmd("select", clear=True)]
    c += etiquette_l4(ent_l4)
    # 2. contours (non imprimés) et teintes des zones
    c += [cmd("layer.new", name="CONTOURS_EXTERIEURS", color="8", lineweight=0.09),
          cmd("layer.new", name="TEINTE_EXTERIEUR", color="240,239,233", lineweight=0.0)]
    for zone in (EXT1, EXT2):
        c += [cmd("layer.current", name="CONTOURS_EXTERIEURS"),
              cmd("pline", vertices=[p(q) for q in zone], closed=True),
              cmd("layer.current", name="TEINTE_EXTERIEUR"),
              cmd("hatch", handles=["{last}"], pattern="SOLID")]
    c += [cmd("qselect", layer="TEINTE_EXTERIEUR", type="Hatch"), cmd("draworder", order="back"),
          cmd("select", clear=True), cmd("layer.set", name="CONTOURS_EXTERIEURS", plot=False)]
    # 3. texture : pastilles en quinconce, à distance des bords, des ouvrages et des textes
    c.append(cmd("layer.new", name="TEXTURE_EXTERIEUR", color="168,166,158", lineweight=0.0, current=True))
    pas, n = 0.62, 0
    for zone in (EXT1, EXT2):
        xs = [q[0] for q in zone]; ys = [q[1] for q in zone]
        j, y = 0, min(ys) + pas / 2
        while y < max(ys):
            x = min(xs) + (pas / 2 if j % 2 else 0) + pas / 4
            while x < max(xs):
                pt = (x, y)
                if (dans(pt, zone) and dist_bords(pt, zone) > 0.22 and not dans(pt, PALIER) and not dans(pt, RAMPE)
                        and dist_bords(pt, RAMPE) > 0.12 and dist_bords(pt, PALIER) > 0.12
                        and not any(b[0] <= x <= b[2] and b[1] <= y <= b[3] for b in SANS_POINTS)):
                    c.append(cmd("donut", center=p(pt), inside=0, outside=0.07)); n += 1
                x += pas
            y += pas * math.sqrt(3) / 2; j += 1
    # 4. ouvrages : palier et rampe de l'issue de secours, façade de la cellule voisine
    c.append(cmd("layer.new", name="OUVRAGES_EXTERIEURS", color="7", lineweight=0.18, current=True))
    c += [cmd("pline", vertices=[p(q) for q in PALIER], closed=True),
          cmd("pline", vertices=[p(q) for q in RAMPE], closed=True)]
    # hachure de la rampe (traits à 45°, comme sur le plan de masse)
    y0 = RAMPE[0][1]
    for k in range(1, 40):
        a = (RAMPE[0][0], y0 + 0.45 * k); b = (a[0] + 8.0, a[1] - 8.0)
        seg = []
        for s in range(0, 401):
            q = (a[0] + (b[0] - a[0]) * s / 400, a[1] + (b[1] - a[1]) * s / 400)
            if dans(q, RAMPE):
                seg.append(q)
        if len(seg) >= 2 and math.dist(seg[0], seg[-1]) > 0.15:
            c.append(cmd("line", points=[p(seg[0]), p(seg[-1])]))
    c.append(cmd("layer.new", name="MURS_VOISINS", color="7", lineweight=0.35, current=True))
    c.append(cmd("line", points=[p(q) for q in MUR_VOISIN]))
    # 5. limite de propriété (trait mixte rouge) et clôture (trait et piquets), portails
    c.append(cmd("layer.new", name="LIMITE_PROPRIETE", color="190,30,45", lineweight=0.35, current=True))
    c += tirets(LIMITE, MOTIF_LIMITE)
    c.append(cmd("layer.new", name="CLOTURE", color="70,70,70", lineweight=0.25, current=True))
    c.append(cmd("line", points=[p(q) for q in CLOTURE]))
    L = math.dist(*CLOTURE); k = 0.45
    while k < L - 0.2:
        c.append(cmd("circle", center=p((CLOTURE[0][0] + k, CLOTURE[0][1])), radius=0.07)); k += 0.9
    for (a, b), sens in ((PORTAIL_COUR, 1), (PORTAIL_SUD, -1)):
        ux, uy = (b[0] - a[0]) / math.dist(a, b), (b[1] - a[1]) / math.dist(a, b)
        v = math.dist(a, b) / 2 * 0.98
        for h, d, rot in ((a, (ux, uy), sens), (b, (-ux, -uy), -sens)):
            ang = math.radians(30) * rot
            dx = d[0] * math.cos(ang) - d[1] * math.sin(ang); dy = d[0] * math.sin(ang) + d[1] * math.cos(ang)
            c.append(cmd("line", points=[p(h), p((h[0] + v * dx, h[1] + v * dy))]))
    # 6. textes
    g, r = "LIB_GRAS", "LIB_REGULIER"
    c += [cmd("layer.current", name="TEXTES_SURFACES")]
    for (x, y), rep, surf, lib in ((ETIQ_EXT1, "EXT1", a1, "Cour de livraison"), (ETIQ_EXT2, "EXT2", a2, "Passage d'accès")):
        c += [cmd("style.current", name=g), cmd("text", at=p((x, y)), text=rep, height=0.5, justify="MC"),
              cmd("style.current", name=r), cmd("text", at=p((x, y - 0.7)), text=m2(surf), height=0.42, justify="MC"),
              cmd("text", at=p((x, y - 1.35)), text=lib, height=0.36, justify="MC")]
    c += [cmd("layer.current", name="ANNOTATIONS"), cmd("style.current", name=r),
          cmd("text", at=p((52.17, 72.30)), text="Portail", height=0.3, justify="MC"),
          cmd("text", at=p((48.65, 72.30)), text="Clôture", height=0.3, justify="MC"),
          cmd("text", at=p((46.95, 85.85)), text="Portail", height=0.3, justify="MC"),
          cmd("text", at=p((37.0, 79.0)), text="Cellule voisine (non comprise)", height=0.36, justify="MC")]
    d = (LIMITE[1][0] - LIMITE[0][0], LIMITE[1][1] - LIMITE[0][1]); nd = math.hypot(*d)
    milieu = ((LIMITE[0][0] + LIMITE[1][0]) / 2, (LIMITE[0][1] + LIMITE[1][1]) / 2)
    pos = (milieu[0] + 0.42 * d[1] / nd, milieu[1] - 0.42 * d[0] / nd)
    rot = math.degrees(math.atan2(-d[1], -d[0]))
    c += [cmd("layer.current", name="LIMITE_PROPRIETE"),
          cmd("text", at=p(pos), text="Limite de propriété", height=0.3, justify="MC", rotation=f(rot))]
    # 7. cartouche : deux lignes du tableau (EXT1, EXT2) et une ligne de légende de plus
    #    (déplacement par identifiants : la sélection par fenêtre de CADCraft écarte les longues lignes de texte)
    for handles, (_, dy) in zip(blocs, BLOCS_CARTOUCHE):
        c.append(cmd("move", handles=handles, delta=[0, dy]))
    c += [cmd("select", clear=True), cmd("layer.current", name="CARTOUCHE"), cmd("style.current", name=r)]
    for y, rep, lib, surf in ((47.69, "EXT1", "Cour de livraison (extérieur)", a1),
                              (46.44, "EXT2", "Passage d'accès (extérieur)", a2)):
        c += [cmd("text", at=[71.75, y], text=rep, height=0.6, justify="ML"),
              cmd("text", at=[75.0, y], text=lib, height=0.6, justify="ML"),
              cmd("text", at=[101.25, y], text=m2(surf), height=0.6, justify="MR")]
    yl = 35.815
    c += [cmd("layer.current", name="TEINTE_EXTERIEUR"),
          cmd("solid", points=[[71.75, yl - 0.5], [74.0, yl - 0.5], [71.75, yl + 0.5], [74.0, yl + 0.5]]),
          cmd("layer.current", name="TEXTURE_EXTERIEUR")]
    for i, x in enumerate((72.05, 72.6, 73.15, 73.7)):
        for yy in ((yl - 0.25, yl + 0.25) if i % 2 == 0 else (yl,)):
            c.append(cmd("donut", center=[x, yy], inside=0, outside=0.07))
    c += [cmd("layer.current", name="CARTOUCHE"),
          cmd("pline", vertices=[[71.75, yl - 0.5], [74.0, yl - 0.5], [74.0, yl + 0.5], [71.75, yl + 0.5]], closed=True),
          cmd("text", at=[74.75, yl], text="Cour et passage extérieurs", height=0.6, justify="ML"),
          cmd("layer.current", name="LIMITE_PROPRIETE")]
    c += tirets([(86.5, yl), (88.75, yl)], MOTIF_LIMITE, dy=0)
    c += [cmd("layer.current", name="CARTOUCHE"),
          cmd("text", at=[89.5, yl], text="Limite de propriété", height=0.6, justify="ML"),
          cmd("layer.current", name="0")]
    print(f"texture : {n} pastilles ; cartouche : {' + '.join(str(len(b)) for b in blocs)} entités décalées",
          file=sys.stderr)
    return c


def surfaces_json(mesures):
    (a1, a2), _ = lire_mesures(mesures)
    print(f"surfaces extérieures : EXT1 {a1:.4f} m², EXT2 {a2:.4f} m², total {a1 + a2:.4f} m²", file=sys.stderr)
    return json.dumps({
        "source": "Aires des zones extérieures du plan du dossier, commande AREA de CADCraft 0.21.0 ; limite de "
                  "propriété relevée sur le plan de masse du géomètre-expert (1/200), sans bornage",
        "unite": "m²",
        "zones": [{"repere": "EXT1", "designation": "Cour de livraison", "surface": round(a1, 4)},
                  {"repere": "EXT2", "designation": "Passage d'accès", "surface": round(a2, 4)}],
        "total": round(a1 + a2, 4)}, ensure_ascii=False, indent=1)


if __name__ == "__main__":
    if len(sys.argv) == 2 and sys.argv[1] == "mesures":
        print("\n".join(commandes_mesures()))
    elif len(sys.argv) == 3 and sys.argv[1] == "dessin":
        print("\n".join(commandes_dessin(sys.argv[2])))
    elif len(sys.argv) == 3 and sys.argv[1] == "json":
        print(surfaces_json(sys.argv[2]))
    else:
        sys.exit(__doc__)
