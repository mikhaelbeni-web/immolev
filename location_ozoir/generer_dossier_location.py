#!/usr/bin/env python3
"""Dossier de location à envoyer aux agents (PDF A4, plan A3 CADCraft inséré).

Usage : python3 generer_dossier_location.py <numéro d'option>   (1 = local entier ; 2 et 3 = divisions en deux lots)

Les pages de texte sont écrites en HTML et imprimées en PDF par le Chromium de Playwright (html_vers_pdf.js), avec
les polices Fraunces et Public Sans chargées depuis Google Fonts. Le plan est la page PDF vectorielle exportée par
CADCraft (construire_plan_dossier_cadcraft.sh), insérée telle quelle (A3 paysage, 1:250).
Charte reprise du dossier de vente « Tourelles » : ardoise, crème, bronze et vert.
Toutes les valeurs chiffrées viennent des paramètres ci-dessous et de donnees/surfaces_local_brut.json.
"""
import json, os, re, shutil, subprocess, sys, tempfile, html
import pymupdf
from PIL import Image

ICI = os.path.dirname(os.path.abspath(__file__))

# ------------------------------------------------------------------ paramètres du bailleur (à ajuster)
LOYER_M2 = 200.0        # €/m²/an HT HC, loyer demandé
TF_M2 = 23.476          # €/m²/an : taxe foncière + TEOM (avis 2025), quote-part du grand local répartie à la surface
CHARGES_M2 = 7.878      # €/m²/an : charges 2024 imputées au grand local (hors taxe foncière, hors travaux exceptionnels)
DEPOT_MOIS = 3          # dépôt de garantie, en mois de loyer HT HC
BAIL = "Bail commercial de 9 ans (3/6/9), soumis au statut des baux commerciaux"
BAIL_COURT = "bail commercial 3/6/9"
DISPONIBILITE = "Immédiate"
DATE = "décembre 2026"

S = json.load(open(os.path.join(ICI, "donnees", "surfaces_local_brut.json")))
V = {v["repere"]: v for v in S["volumes"]}
TOTAL = S["total"]
LOCAUX = [v for v in S["volumes"] if v["repere"].startswith("L")]
ST_LOCAUX = sum(v["surface"] for v in LOCAUX)

PLAN = os.path.join(ICI, "plan_dossier", "Plan_local_dossier.pdf")            # plan A3 CADCraft aux couleurs du dossier
APERCU = os.path.join(ICI, "plan_dossier", "apercu_plan_dossier.png")         # son aperçu PNG (image de couverture)

OPTIONS = {
    1: {
        "titre": "Local entier, pour un seul preneur",
        "court": "Local entier",
        "fichier": "Dossier_location_option_1_local_entier.pdf",
        "plan": PLAN,
        "lots": [{"nom": "Local entier", "contenu": "Plateau, réserve et locaux annexes", "surface": TOTAL}],
    },
    # Options 2 et 3 : lots définis à partir des tracés du bailleur, surfaces calculées dans CADCraft.
}

# ------------------------------------------------------------------ charte
# Couleurs des volumes (barre des surfaces et teintes du plan) : vert, bronze et bleu de la charte, assez saturés pour
# rester distincts, y compris pour un lecteur daltonien (palette vérifiée sur le fond crème).
C_PLATEAU, C_RESERVE, C_LOCAUX = "#1E7F5C", "#C08A3C", "#2D6DA8"
POLICES = ("https://fonts.googleapis.com/css2?family=Fraunces:opsz,wght@9..144,300..700"
           "&family=Public+Sans:wght@400;500;600;700&display=block")

# ------------------------------------------------------------------ mise en forme des nombres
def nb(v, d=0):
    s = f"{v:,.{d}f}".replace(",", " ").replace(".", ",")
    return s.replace(" ", " ")          # espace fine insécable entre les milliers
def eur(v, arrondi=1):
    return nb(round(v / arrondi) * arrondi) + "\u00a0€"
def m2(v, d=1):
    return nb(v, d) + "\u00a0m²"
E = html.escape

def insecables(h):
    """Espace insécable dans les nombres (« 20 969 ») : texte seul, balises et attributs (icônes SVG) intacts."""
    return re.sub(r">([^<]+)<", lambda m: ">" + re.sub(r"(?<=\d) (?=\d{3}(?!\d))", "\u00a0", m.group(1)) + "<", h)

# ------------------------------------------------------------------ pictogrammes (traits, grille 24 × 24)
ICONES = {
    "surface": '<path d="M4 9V5a1 1 0 0 1 1-1h4M15 4h4a1 1 0 0 1 1 1v4M20 15v4a1 1 0 0 1-1 1h-4M9 20H5a1 1 0 0 1-1-1v-4"/>',
    "reserve": '<path d="M12 3 20.5 7.5v9L12 21l-8.5-4.5v-9z"/><path d="M3.5 7.5 12 12l8.5-4.5M12 12v9"/>',
    "vitrine": '<path d="M4.5 10.5V20h15v-9.5"/><path d="M2.5 10.5h19L19.5 4h-15z"/><path d="M9.5 20v-5.5h5V20"/>',
    "hauteur": '<path d="M12 3.5v17M8.5 7 12 3.5 15.5 7M8.5 17 12 20.5 15.5 17"/>',
    "habitants": '<circle cx="9" cy="8" r="3.5"/><path d="M2.5 20c.4-3.6 3-6 6.5-6s6.1 2.4 6.5 6"/>'
                 '<path d="M15.5 4.7a3.4 3.4 0 0 1 0 6.6"/><path d="M17.8 14.3c2 .8 3.4 2.9 3.7 5.7"/>',
    "carte": '<path d="M3.5 6.5 9 4l6 2.5L20.5 4v13.5L15 20l-6-2.5-5.5 2.5z"/><path d="M9 4v13.5M15 6.5V20"/>',
    "train": '<rect x="5.5" y="3.5" width="13" height="13" rx="3"/><path d="M5.5 10.5h13M9 16.5 7 20.5M15 16.5l2 4"/>'
             '<path d="M9 13.6h.01M15 13.6h.01" stroke-width="2.4"/>',
    "route": '<path d="M9 3.5 5.5 20.5M15 3.5l3.5 17M12 4.5V7M12 10.5v3M12 17v3"/>',
    "euro": '<path d="M17.5 6.3a7 7 0 1 0 0 11.4"/><path d="M4 10h9.5M4 14h9.5"/>',
    "parking": '<rect x="3.5" y="3.5" width="17" height="17" rx="3.5"/><path d="M9.5 17V7H13a3 3 0 0 1 0 6H9.5"/>',
    "coche": '<path d="M5 12.5 9.5 17 19 7.5"/>',
    "feuille": '<path d="M5 19.5C5 11 10 5.5 19.5 4.5c.5 9.5-5 15-14.5 15z"/><path d="M5 19.5l8-8"/>',
    "document": '<path d="M6.5 3.5H14l4 4v13H6.5z"/><path d="M14 3.5v4h4M9.5 12H15M9.5 15.5H15"/>',
}
def ico(nom, cls="pastille"):
    return (f'<span class="{cls}"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.7" '
            f'stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">{ICONES[nom]}</svg></span>')

def tuile(icone, chiffre, lib):
    return (f'<div class="tuile">{ico(icone)}<div><div class="chiffre">{chiffre}</div>'
            f'<div class="lib">{lib}</div></div></div>')

def coches(items):
    return '<ul class="coches">' + "".join(f'<li>{ico("coche", "puce")}<span>{t}</span></li>' for t in items) + "</ul>"

# ------------------------------------------------------------------ image de couverture (plan CADCraft du dossier)
def image_couverture(dossier):
    im = Image.open(APERCU).convert("RGB")
    px = im.size[0] / 420.0                      # pixels par mm de papier (A3 paysage)
    # zone du dessin (sans cartouche) : papier x 18–268 mm, y 34–262 mm depuis le haut
    c = im.crop((int(18 * px), int(34 * px), int(268 * px), int(262 * px)))
    c = c.resize((1400, c.size[1] * 1400 // c.size[0]), Image.LANCZOS)
    p = os.path.join(dossier, "couverture.png")
    c.save(p, optimize=True)
    return p

# ------------------------------------------------------------------ feuille de style
CSS = """
@page { size: A4; margin: 0; }
* { box-sizing: border-box; }
:root { --ardoise: #1E2B2F; --creme: #F2F3EF; --bronze: #B8925A; --vert: #2F5D50; --texte2: #4A5552; --note: #6B7570;
        --filet: #C5CCC6; --panneau: #E4E7E1; --sur-fonce: #C9D1CD; --filet-fonce: #42535A; --tuile-fonce: #26363B; }
body { margin: 0; font-family: "Public Sans", "Liberation Sans", Arial, sans-serif; color: var(--ardoise);
       font-size: 9.6pt; line-height: 1.45; }
.page { width: 210mm; height: 297mm; padding: 17mm 17mm 20mm; position: relative; page-break-after: always;
        overflow: hidden; background: var(--creme); }
.page:last-child { page-break-after: auto; }
.page.fonce { background: var(--ardoise); color: var(--creme); }
h1, h2, .chiffre { font-family: "Fraunces", Georgia, serif; font-weight: 400; }
.surtitre { font-size: 8pt; font-weight: 600; letter-spacing: .24em; text-transform: uppercase; color: var(--vert); }
.fonce .surtitre { color: var(--bronze); }
h1 { font-size: 36pt; line-height: 1.05; margin: 7mm 0 3.5mm; color: var(--creme); letter-spacing: -.01em; }
h2 { font-size: 22pt; line-height: 1.13; margin: 2.5mm 0 4.5mm; color: var(--ardoise); letter-spacing: -.005em; }
.fonce h2 { color: var(--creme); }
h3 { font-size: 8pt; font-weight: 600; letter-spacing: .2em; text-transform: uppercase; color: var(--vert); margin: 8mm 0 3.5mm; }
.fonce h3 { color: var(--bronze); }
p { margin: 0 0 2.4mm; }
.chapo { font-size: 10.4pt; line-height: 1.5; color: var(--texte2); }
.fonce .chapo { color: var(--sur-fonce); }
.gris { color: var(--note); font-weight: 400; }
.n { text-align: right; white-space: nowrap; }

/* couverture */
.couverture { padding: 15mm 17mm 20mm; }
.haut { display: flex; justify-content: space-between; align-items: center; }
.etiquette { border: .3mm solid var(--bronze); color: var(--bronze); border-radius: 10mm; padding: 1.2mm 4mm;
             font-size: 8pt; font-weight: 600; letter-spacing: .06em; }
.sous-titre { font-size: 10.6pt; color: var(--sur-fonce); margin: 0; }
.carte-plan { margin: 8mm 0 0; background: #fff; border-radius: 3mm; padding: 4mm; }
.carte-plan img { display: block; width: 100%; height: 146mm; object-fit: contain; }
.insec { white-space: nowrap; }
.etiquettes { display: flex; gap: 2.5mm; margin-top: 7mm; }
.etiquettes span { border: .3mm solid var(--filet-fonce); color: var(--sur-fonce); border-radius: 10mm; padding: 1.2mm 3.8mm; font-size: 8pt; }
.kpis-couv { display: grid; grid-template-columns: 1.05fr 1.25fr .9fr; margin-top: 8mm; border-top: .3mm solid var(--filet-fonce); }
.kpis-couv > div { padding: 5mm 4mm 0 0; }
.kpis-couv > div + div { padding-left: 5mm; border-left: .3mm solid var(--filet-fonce); }
.kpis-couv .chiffre { font-size: 24pt; color: var(--bronze); line-height: 1.05; white-space: nowrap; }
.kpis-couv .lib { font-size: 8.4pt; color: var(--sur-fonce); margin-top: 1.6mm; line-height: 1.4; }

/* tuiles chiffrées avec pictogramme */
.tuiles { display: grid; grid-template-columns: 1fr 1fr; gap: 4mm; margin: 6mm 0 1mm; }
.tuiles.trois { grid-template-columns: 1fr 1fr 1fr; }
.tuile { background: #fff; border-radius: 2.5mm; padding: 4.6mm 4.4mm; display: flex; gap: 3.2mm; align-items: flex-start; }
.fonce .tuile { background: var(--tuile-fonce); }
.pastille { flex: none; width: 9.5mm; height: 9.5mm; border-radius: 50%; background: var(--vert); color: var(--creme);
            display: flex; align-items: center; justify-content: center; }
.pastille svg { width: 5.4mm; height: 5.4mm; }
.fonce .pastille { background: rgba(184, 146, 90, .18); color: var(--bronze); }
.tuile .chiffre { font-size: 18pt; line-height: 1.05; color: var(--vert); white-space: nowrap; }
.fonce .tuile .chiffre { color: var(--creme); }
.tuile .lib { font-size: 8.3pt; color: var(--texte2); margin-top: 1.2mm; line-height: 1.35; }
.fonce .tuile .lib { color: var(--sur-fonce); }

/* listes à coches et étiquettes d'activités */
ul.coches { list-style: none; padding: 0; margin: 0; }
ul.coches li { display: flex; gap: 2.6mm; margin: 0 0 2.9mm; }
.puce { flex: none; width: 5mm; height: 5mm; border-radius: 50%; background: var(--panneau); color: var(--vert);
        display: flex; align-items: center; justify-content: center; margin-top: .25mm; }
.puce svg { width: 3.3mm; height: 3.3mm; }
.encadre { background: var(--panneau); border-radius: 2.5mm; padding: 5mm 5.5mm; margin-top: 6.5mm; }
.encadre h3 { margin-top: 0; }
.activites { display: flex; flex-wrap: wrap; gap: 2mm; }
.activites span { background: #fff; border-radius: 10mm; padding: 1.3mm 3.6mm; font-size: 8.6pt; font-weight: 600; color: var(--vert); }
.encadre .gris { font-size: 8pt; margin: 3mm 0 0; }
.atouts { background: var(--ardoise); border-radius: 3mm; padding: 7mm 5.5mm; display: grid; grid-template-columns: repeat(3, 1fr);
          gap: 4mm; margin-top: 6.5mm; }
.atouts > div { display: flex; gap: 3mm; align-items: flex-start; }
.atouts .pastille { background: rgba(184, 146, 90, .18); color: var(--bronze); }
.atouts b { display: block; font-family: "Fraunces", Georgia, serif; font-weight: 400; font-size: 12pt; line-height: 1.15; color: var(--creme); }
.atouts span:not(.pastille) { display: block; font-size: 8.1pt; color: var(--sur-fonce); margin-top: 1.2mm; line-height: 1.35; }

/* barre des surfaces */
.barre { display: flex; gap: .6mm; height: 12mm; margin: 6mm 0 3.5mm; }
.barre div { height: 100%; display: flex; align-items: center; padding-left: 2.6mm; font-size: 8.6pt; font-weight: 700; }
.barre div:last-child { border-radius: 0 1.1mm 1.1mm 0; }
.legende-barre { display: flex; flex-wrap: wrap; gap: 2mm 7mm; font-size: 8.8pt; color: var(--texte2); margin-bottom: 9mm; }
.legende-barre b { color: var(--ardoise); }
.legende-barre i, .rep i { display: inline-block; width: 3mm; height: 3mm; border-radius: .7mm; margin-right: 1.8mm; vertical-align: -.35mm; }

/* tableaux */
table { border-collapse: collapse; width: 100%; }
.surfaces { font-size: 9.3pt; }
.surfaces th { text-align: left; font-size: 7.4pt; font-weight: 600; letter-spacing: .16em; text-transform: uppercase;
               color: var(--note); padding: 0 2.5mm 2mm; border-bottom: .35mm solid var(--ardoise); }
.surfaces th.n { text-align: right; }
.surfaces td { padding: 2.4mm 2.5mm; border-bottom: .2mm solid #D9DED8; }
.surfaces tr.fort td { font-weight: 700; }
.surfaces tr.sous td { background: var(--panneau); font-weight: 600; }
.surfaces tr.total td { background: var(--ardoise); color: var(--creme); font-weight: 700; font-size: 10pt; border-bottom: 0; padding: 2.4mm 2.5mm; }
.rep { font-weight: 600; white-space: nowrap; }
.note { font-size: 7.9pt; color: var(--note); margin-top: 3mm; line-height: 1.45; }

/* plan de masse et sources */
.masse { margin: 6mm 0 0; background: #fff; border-radius: 3mm; padding: 3mm 3mm 2mm; }
.masse img { display: block; width: 100%; height: 108mm; object-fit: contain; }
.masse figcaption { font-size: 7.8pt; color: var(--texte2); text-align: center; margin-top: 1.5mm; }
.sources { font-size: 6.9pt; color: #8E9B97; margin-top: 4mm; line-height: 1.45; }

/* conditions */
.carte-prix { background: var(--ardoise); color: var(--creme); border-radius: 3mm; padding: 6mm 6mm 5.5mm;
              display: grid; grid-template-columns: 1.1fr 1fr 1.1fr; margin: 1mm 0 5mm; }
.carte-prix > div + div { border-left: .3mm solid var(--filet-fonce); padding-left: 5mm; }
.carte-prix .chiffre { font-size: 20pt; color: var(--bronze); line-height: 1.05; white-space: nowrap; }
.carte-prix .lib { font-size: 8pt; color: var(--sur-fonce); margin-top: 1.5mm; line-height: 1.35; }
.conditions { font-size: 9.1pt; }
.conditions td { padding: 2mm 2.5mm; border-bottom: .2mm solid #D9DED8; vertical-align: top; }
.conditions td:first-child { width: 44mm; font-weight: 600; color: var(--vert); }
.conditions .sec { color: var(--note); font-size: 8pt; }
.conditions tr.tete td { background: var(--vert); color: var(--creme); font-weight: 700; }
.deux-col { display: grid; grid-template-columns: 1fr 1fr; gap: 7mm; }
.deux-col h3 { display: flex; align-items: center; gap: 2.2mm; }
.deux-col h3 .puce { background: var(--vert); color: var(--creme); margin: 0; }
.deux-col ul { margin: 0; padding-left: 4.2mm; font-size: 8.7pt; }
.deux-col li { margin: 0 0 1.6mm; }
.deux-col p { font-size: 8.7pt; }

.pied { position: absolute; left: 17mm; right: 17mm; bottom: 9mm; font-size: 7pt; color: var(--note); display: flex;
        justify-content: space-between; border-top: .2mm solid var(--filet); padding-top: 1.8mm; letter-spacing: .02em; }
.fonce .pied { color: #8E9B97; border-top-color: var(--filet-fonce); }
"""

def pied(n, tot):
    return (f'<div class="pied"><span>Centre commercial Béatrice · Ozoir-la-Ferrière · {DATE}</span>'
            f'<span>Document non contractuel · page {n} / {tot}</span></div>')

# ------------------------------------------------------------------ pages
def page_couverture(opt, img, n, tot):
    lots = opt["lots"]
    surf = sum(l["surface"] for l in lots)
    if len(lots) == 1:
        titre = f'{nb(int(TOTAL))}\u00a0m² de commerce <span class="insec">en rez-de-chaussée</span>'
        k1 = (m2(surf), "surface totale : plateau, réserve et locaux annexes")
        k2 = (eur(surf * LOYER_M2), f"HT HC par an, soit {nb(LOYER_M2)}\u00a0€/m² et {eur(surf * LOYER_M2 / 12)} par mois")
    else:
        titre = "Deux lots de " + " et ".join(m2(l["surface"], 0) for l in lots)
        k1 = (m2(surf), "au total : " + " et ".join(f'{E(l["nom"])} {m2(l["surface"], 0)}' for l in lots))
        k2 = (f"{nb(LOYER_M2)}\u00a0€/m²", "HT HC par an, loyer de chaque lot au prorata de sa surface")
    return f"""
<section class="page fonce couverture">
  <div class="haut"><div class="surtitre">À louer · local commercial</div>
    <div class="etiquette">Option {opt['numero']} · {E(opt['court'])}</div></div>
  <h1>{titre}</h1>
  <p class="sous-titre">Le grand local du centre commercial Béatrice · rue Auguste Hudier · 77330 Ozoir-la-Ferrière</p>
  <figure class="carte-plan"><img src="{os.path.basename(img)}" alt="Plan du local à l'état brut"></figure>
  <div class="kpis-couv">
    <div><div class="chiffre">{k1[0]}</div><div class="lib">{k1[1]}</div></div>
    <div><div class="chiffre">{k2[0]}</div><div class="lib">{k2[1]}</div></div>
    <div><div class="chiffre">≈\u00a0130</div><div class="lib">places de parking en surface, devant le local</div></div>
  </div>
  <div class="etiquettes"><span>Disponibilité : {E(DISPONIBILITE.lower())}</span><span>{E(BAIL_COURT[0].upper() + BAIL_COURT[1:])}</span>
    <span>Façade vitrée sur le parking</span></div>
  {pied(n, tot)}
</section>"""

def page_local(n, tot):
    tuiles = "".join([
        tuile("surface", m2(V['P']['surface'], 0), "plateau de vente d'un seul tenant, environ 36\u00a0×\u00a052\u00a0m"),
        tuile("reserve", m2(V['R']['surface'], 0), "réserve d'un seul volume, baie de livraison d'environ 2,6 m"),
        tuile("vitrine", "22,5 m", "de façade vitrée sur le parking, avec deux entrées"),
        tuile("hauteur", "3,9 à 4,7 m", "sous poutre, et 4,5 à 6,0 m sous plafond selon les zones"),
    ])
    carac = coches([
        "Une seule file centrale de quatre poteaux, espacés d'environ 12,8 m : un plateau facile à aménager.",
        f"Locaux annexes ({m2(ST_LOCAUX, 0)}) : sas d'entrée, bureau avec escalier vers l'étage, local technique (TGBT), "
        "accès au sous-sol, anciens vestiaires et sanitaires, local déchets, chaufferie.",
        "Trois issues de secours, vers le passage latéral et vers la cour.",
        "Non comptés dans les surfaces : sous-sol, mezzanine (niveau +2,29 m) et étage, desservis par les escaliers existants.",
        "Plan présenté à l'état brut : les aménagements de l'ancien exploitant n'y figurent pas. "
        "Hauteurs reprises du plan d'aménagement de 2019, à vérifier sur place.",
    ])
    activites = "".join(f"<span>{a}</span>" for a in
                        ["Alimentaire", "Discount", "Commerce spécialisé", "Loisirs et sport", "Services", "Santé"])
    return f"""
<section class="page">
  <div class="surtitre">Le local</div>
  <h2>Une moyenne surface d'un seul tenant, vitrée sur le parking</h2>
  <p class="chapo">Ancienne moyenne surface alimentaire en rez-de-chaussée, la plus grande cellule du centre commercial
  Béatrice. Un grand plateau régulier, une réserve avec livraison intégrée et des locaux annexes déjà cloisonnés.</p>
  <div class="tuiles">{tuiles}</div>
  <h3>Caractéristiques</h3>
  {carac}
  <div class="encadre">
    <h3>Activités envisageables</h3>
    <div class="activites">{activites}</div>
    <p class="gris">Sous réserve des autorisations nécessaires et des règles du centre commercial.</p>
  </div>
  <div class="atouts">
    <div>{ico("vitrine")}<div><b>La plus grande cellule du centre</b><span>vitrine de 22,5 m et deux entrées sur le parking</span></div></div>
    <div>{ico("parking")}<div><b>≈\u00a0130 places de parking</b><span>en surface, au pied du local</span></div></div>
    <div>{ico("reserve")}<div><b>Livraison intégrée</b><span>réserve de {m2(V['R']['surface'], 0)} avec baie de livraison</span></div></div>
  </div>
  {pied(n, tot)}
</section>"""

def page_surfaces(n, tot):
    couleur = lambda rep: C_PLATEAU if rep == "P" else C_RESERVE if rep == "R" else C_LOCAUX
    lignes = []
    for v in S["volumes"]:
        fort = ' class="fort"' if v["repere"] in ("P", "R") else ""
        d = E(v["designation"]) + (f' <span class="gris">({E(v["usage_precedent"])})</span>' if v["usage_precedent"] else "")
        lignes.append(f'<tr{fort}><td class="rep"><i style="background:{couleur(v["repere"])}"></i>{v["repere"]}</td>'
                      f'<td>{d}</td><td class="n">{m2(v["surface"])}</td></tr>')
    lignes.append(f'<tr class="sous"><td></td><td>Sous-total des locaux annexes L1 à L12</td><td class="n">{m2(ST_LOCAUX)}</td></tr>')
    lignes.append(f'<tr class="total"><td></td><td>Surface totale du local</td><td class="n">{m2(TOTAL)}</td></tr>')
    parts = [("Plateau", V["P"]["surface"], C_PLATEAU, "#fff"), ("Réserve", V["R"]["surface"], C_RESERVE, "#1E2B2F"),
             ("Locaux annexes", ST_LOCAUX, C_LOCAUX, "#fff")]
    segs = "".join(f'<div style="flex:{s:.2f} 1 0;background:{c};color:{t}">'
                   f'{nb(100 * s / TOTAL) + " %" if s / TOTAL > .1 else ""}</div>' for _, s, c, t in parts)
    leg = "".join(f'<span><i style="background:{c}"></i><b>{nom}</b> · {m2(s)} · {nb(100 * s / TOTAL, 1)} %</span>'
                  for nom, s, c, _ in parts)
    return f"""
<section class="page">
  <div class="surtitre">Surfaces</div>
  <h2>{m2(TOTAL)} mesurés sur plan avec CADCraft</h2>
  <div class="barre">{segs}</div>
  <div class="legende-barre">{leg}</div>
  <table class="surfaces">
    <tr><th style="width:19mm">Repère</th><th>Désignation</th><th class="n">Surface</th></tr>
    {''.join(lignes)}
  </table>
  <p class="note">Surfaces au nu intérieur des murs, calculées avec CADCraft sur les contours du plan d'aménagement existant ;
  poteaux non déduits. Les deux bandes « hors projet » ({m2(S['hors_projet'][0]['surface'])} et {m2(S['hors_projet'][1]['surface'])})
  et le passage extérieur ne sont pas compris. Document établi sans relevé sur site : un mesurage contradictoire est
  recommandé avant signature. Plan détaillé à la page suivante.</p>
  {pied(n, tot)}
</section>"""

def page_situation(n, tot):
    tuiles = "".join([
        tuile("habitants", "≈ 21 000", "habitants à Ozoir-la-Ferrière (Insee, population 2022 : 20 969)"),
        tuile("carte", "≈ 46 500", "habitants dans les cinq communes des Portes briardes"),
        tuile("euro", "≈ 27 300 €", "revenu disponible médian par unité de consommation (2021)"),
        tuile("train", "≈ 40 min", "de Magenta et d'Haussmann-Saint-Lazare en RER E"),
        tuile("route", "115 000", "véhicules par jour au plus sur la N104, entre l'A4 et la RN4"),
        tuile("parking", "≈ 130", "places de parking en surface, devant le local"),
    ])
    return f"""
<section class="page fonce">
  <div class="surtitre">Situation</div>
  <h2>Ozoir-la-Ferrière, à 30 km au sud-est de Paris</h2>
  <p class="chapo">Le centre commercial Béatrice réunit, rue Auguste Hudier, une quinzaine de commerces et services de
  proximité autour de son parking. Le local en est la plus grande cellule : sa façade vitrée et ses deux entrées donnent
  directement sur le parking. Il a été exploité en supermarché jusqu'en 2025. Ozoir-la-Ferrière est le siège de
  la communauté de communes Les Portes briardes entre villes et forêts.</p>
  <div class="tuiles trois">{tuiles}</div>
  <figure class="masse"><img src="extrait_plan_de_masse.png" alt="Plan de masse du centre commercial">
    <figcaption>Plan de masse du centre commercial (extrait du plan du géomètre-expert) : le local, le parking et les
    entrées du centre sur l'avenue Auguste-Hudier.</figcaption></figure>
  <div class="sources">Sources : Insee, populations de référence 2022 (reprises par Wikipédia) et répertoire BANATIC du
  ministère de l'Intérieur ; délibérations de la communauté de communes (Férolles-Attilly, Gretz-Armainvilliers, Lésigny,
  Ozoir-la-Ferrière, Tournan-en-Brie) ; Insee Filosofi 2021, repris par habity.fr ; temps de trajet indicatifs (rome2rio,
  horaires-de-trains.fr) ; trafic de la N104 : DiRIF et Région Île-de-France ; nombre de places compté sur le plan de
  masse du géomètre (centre commercial, cadastre section BE n° 68 et 73).</div>
  {pied(n, tot)}
</section>"""

def page_conditions(opt, n, tot):
    lots = opt["lots"]
    plusieurs = len(lots) > 1
    surf = sum(l["surface"] for l in lots)
    cols = lots + ([{"nom": "Ensemble", "surface": surf}] if plusieurs else [])
    def ligne(lib, f):
        return "<tr><td>" + lib + "</td>" + "".join(f'<td>{f(c)}</td>' for c in cols) + "</tr>"
    rows = []
    if plusieurs:
        rows.append('<tr class="tete"><td></td>' + "".join(f'<td>{E(c["nom"])}</td>' for c in cols) + "</tr>")
    else:
        rows.append(ligne("Lot proposé", lambda c: E(c["nom"]) + " : " + E(c["contenu"].lower())))
    rows.append(ligne("Surface", lambda c: f'<b>{m2(c["surface"])}</b>'))
    rows.append(ligne("Loyer", lambda c: f'<b>{eur(c["surface"] * LOYER_M2)} HT HC par an</b><br>'
                      f'<span class="sec">{nb(LOYER_M2)}\u00a0€/m²/an, TVA en sus · {eur(c["surface"] * LOYER_M2 / 12)} par mois</span>'))
    rows.append(ligne("Taxe foncière et TEOM", lambda c: f'≈ {eur(c["surface"] * TF_M2, 100)} par an (≈\u00a0{nb(TF_M2, 1)}\u00a0€/m²)<br>'
                      '<span class="sec">estimation sur l\'avis 2025, refacturée au prorata de la surface</span>'))
    rows.append(ligne("Charges courantes", lambda c: f'≈ {eur(c["surface"] * CHARGES_M2, 100)} par an (≈\u00a0{nb(CHARGES_M2, 1)}\u00a0€/m²)<br>'
                      '<span class="sec">estimation sur les charges 2024 du local : entretien et nettoyage des parties '
                      'communes, assurance, électricité, gestion technique, taxe sur les surfaces de stationnement</span>'))
    rows.append(ligne("Dépôt de garantie", lambda c: f'{DEPOT_MOIS} mois de loyer HT HC, soit {eur(c["surface"] * LOYER_M2 * DEPOT_MOIS / 12)}'))
    rows.append(ligne("Indexation", lambda c: "Annuelle, sur l'indice des loyers commerciaux (ILC)"))
    rows.append(ligne("Bail", lambda c: E(BAIL)))
    rows.append(ligne("Disponibilité", lambda c: E(DISPONIBILITE)))
    cout = LOYER_M2 + TF_M2 + CHARGES_M2
    if plusieurs:
        titre = f'{nb(LOYER_M2)}\u00a0€ HT HC le m² par an, <span class="insec">en {BAIL_COURT}</span>'
        carte = "".join(f'<div><div class="chiffre">{eur(l["surface"] * LOYER_M2)}</div>'
                        f'<div class="lib">{E(l["nom"])} · {m2(l["surface"], 0)} · HT HC par an</div></div>' for l in lots[:2])
        carte += (f'<div><div class="chiffre">≈\u00a0{nb(cout)}\u00a0€/m²</div>'
                  f'<div class="lib">coût d\'occupation annuel estimé : loyer, taxe foncière et charges</div></div>')
    else:
        titre = f'{eur(surf * LOYER_M2)} HT HC par an, <span class="insec">en {BAIL_COURT}</span>'
        carte = (f'<div><div class="chiffre">{eur(surf * LOYER_M2)}</div><div class="lib">loyer annuel HT HC, '
                 f'soit {nb(LOYER_M2)}\u00a0€/m²</div></div>'
                 f'<div><div class="chiffre">{eur(surf * LOYER_M2 / 12)}</div><div class="lib">loyer mensuel HT HC</div></div>'
                 f'<div><div class="chiffre">≈ {eur(surf * cout, 100)}</div><div class="lib">coût d\'occupation annuel '
                 f'estimé (≈\u00a0{nb(cout)}\u00a0€/m²) : loyer, taxe foncière et charges</div></div>')
    grand = TOTAL > 2000 and not plusieurs
    reglementaire = "".join(f"<li>{t}</li>" for t in [
        "Diagnostic de performance énergétique : diagnostic de 2018, à renouveler.",
        "Diagnostic amiante (DTA) : établi en 2018, disponible.",
        *(["Local de plus de 2 000 m² : annexe environnementale obligatoire au bail (art. L.125-9 du code de "
           "l'environnement)."] if grand else []),
        "Dispositif Éco Énergie Tertiaire applicable au bâtiment (plus de 1 000 m² d'activité tertiaire).",
        "État des risques à annexer au bail.",
    ])
    documents = "".join(f"<li>{t}</li>" for t in [
        "Plan DWG du local à l'état brut (CADCraft)", "Plan de masse du centre commercial", "Plan cadastral",
        "Diagnostic amiante", "Avis de taxe foncière 2025"])
    return f"""
<section class="page">
  <div class="surtitre">Conditions · option {opt['numero']}</div>
  <h2>{titre}</h2>
  <div class="carte-prix">{carte}</div>
  <table class="conditions">{''.join(rows)}</table>
  <div class="deux-col">
    <div><h3>{ico("feuille", "puce")}Informations réglementaires</h3><ul>{reglementaire}</ul></div>
    <div><h3>{ico("document", "puce")}Documents sur demande</h3><ul>{documents}</ul></div>
  </div>
  <div class="encadre note">Montants hors taxes. Taxe foncière et charges : estimations établies sur les derniers montants
  connus, à confirmer dans l'état prévisionnel joint au bail. Surfaces calculées sur plan, sans relevé sur site.</div>
  {pied(n, tot)}
</section>"""

# ------------------------------------------------------------------ assemblage
def main():
    num = int(sys.argv[1]) if len(sys.argv) > 1 else 1
    opt = dict(OPTIONS[num]); opt["numero"] = num
    tot = 6                                       # 5 pages de texte + le plan A3, inséré en 4e position
    tmp = tempfile.mkdtemp(prefix="dossier_")
    img = image_couverture(tmp)
    shutil.copy(os.path.join(ICI, "donnees", "extrait_plan_de_masse.png"), tmp)
    corps = (page_couverture(opt, img, 1, tot) + page_local(2, tot) + page_surfaces(3, tot)
             + page_situation(5, tot) + page_conditions(opt, 6, tot))
    corps = insecables(corps)
    doc_html = (f'<!doctype html><html lang="fr"><head><meta charset="utf-8"><title>Dossier de location – option {num}</title>'
                f'<link rel="stylesheet" href="{POLICES}"><style>{CSS}</style></head><body>{corps}</body></html>')
    h = os.path.join(tmp, "dossier.html")
    open(h, "w", encoding="utf-8").write(doc_html)
    texte_pdf = os.path.join(tmp, "texte.pdf")
    subprocess.run(["node", os.path.join(ICI, "html_vers_pdf.js"), h, texte_pdf], check=True)
    texte = pymupdf.open(texte_pdf)
    assert texte.page_count == 5, f"{texte.page_count} pages de texte au lieu de 5 : une page déborde"
    plan = pymupdf.open(opt["plan"])
    out = pymupdf.open()
    out.insert_pdf(texte, from_page=0, to_page=2)
    out.insert_pdf(plan)
    out.insert_pdf(texte, from_page=3, to_page=4)
    out.set_metadata({"title": f"Local commercial à louer – Ozoir-la-Ferrière – option {num}",
                      "subject": "Dossier de location", "creator": "CADCraft (plan) et Chromium (texte)"})
    os.makedirs(os.path.join(ICI, "dossiers"), exist_ok=True)
    dest = os.path.join(ICI, "dossiers", opt["fichier"])
    out.save(dest, garbage=4, deflate=True)
    print(dest, out.page_count, "pages")

if __name__ == "__main__":
    main()
