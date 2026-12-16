#!/usr/bin/env python3
"""Dossier de location à envoyer aux agents (PDF A4, plan A3 CADCraft inséré).

Usage : python3 generer_dossier_location.py <numéro d'option>   (1 = local entier ; 2 et 3 = divisions en deux lots)

Les pages de texte sont écrites en HTML et imprimées en PDF par le Chromium de Playwright (html_vers_pdf.js) ;
le plan est la page PDF vectorielle exportée par CADCraft, insérée telle quelle (A3 paysage, 1:250).
Toutes les valeurs chiffrées viennent des paramètres ci-dessous et de donnees/surfaces_local_brut.json.
"""
import json, os, shutil, subprocess, sys, tempfile, html
import pymupdf
from PIL import Image

ICI = os.path.dirname(os.path.abspath(__file__))
DEPOT = os.path.dirname(ICI)

# ------------------------------------------------------------------ paramètres du bailleur (à ajuster)
LOYER_M2 = 200.0        # €/m²/an HT HC, loyer demandé
TF_M2 = 23.476          # €/m²/an : taxe foncière + TEOM (avis 2025), quote-part du grand local répartie à la surface
CHARGES_M2 = 7.878      # €/m²/an : charges 2024 imputées au grand local (hors taxe foncière, hors travaux exceptionnels)
DEPOT_MOIS = 3          # dépôt de garantie, en mois de loyer HT HC
BAIL = "Bail commercial de 9 ans (3/6/9), soumis au statut des baux commerciaux"
DISPONIBILITE = "Immédiate"
DATE = "décembre 2026"

S = json.load(open(os.path.join(ICI, "donnees", "surfaces_local_brut.json")))
V = {v["repere"]: v for v in S["volumes"]}
TOTAL = S["total"]
LOCAUX = [v for v in S["volumes"] if v["repere"].startswith("L")]
ST_LOCAUX = sum(v["surface"] for v in LOCAUX)

OPTIONS = {
    1: {
        "titre": "Local entier, pour un seul preneur",
        "fichier": "Dossier_location_option_1_local_entier.pdf",
        "plan": os.path.join(DEPOT, "plans_franprix", "Local_brut_Ozoir_RDC.pdf"),
        "lots": [{"nom": "Local entier", "contenu": "Plateau, réserve et locaux annexes", "surface": TOTAL}],
    },
    # Options 2 et 3 : lots définis à partir des tracés du bailleur, surfaces calculées dans CADCraft.
}

# ------------------------------------------------------------------ mise en forme des nombres
def nb(v, d=0):
    s = f"{v:,.{d}f}".replace(",", " ").replace(".", ",")
    return s.replace(" ", " ")          # espace fine insécable entre les milliers
def eur(v, arrondi=1):
    return nb(round(v / arrondi) * arrondi) + " €"
def m2(v, d=1):
    return nb(v, d) + " m²"
E = html.escape

# ------------------------------------------------------------------ image de couverture (plan brut CADCraft)
def image_couverture(dossier):
    im = Image.open(os.path.join(DEPOT, "plans_franprix", "apercu_local_brut.png")).convert("RGB")
    px = im.size[0] / 420.0                      # pixels par mm de papier (A3 paysage)
    # zone du dessin (sans cartouche) : papier x 18–268 mm, y 34–262 mm depuis le haut
    c = im.crop((int(18 * px), int(34 * px), int(268 * px), int(262 * px)))
    c = c.resize((c.size[0] * 1400 // c.size[0], c.size[1] * 1400 // c.size[0]), Image.LANCZOS)
    p = os.path.join(dossier, "couverture.png")
    c.save(p, optimize=True)
    return p

# ------------------------------------------------------------------ pages
CSS = """
@page { size: A4; margin: 0; }
* { box-sizing: border-box; }
body { margin: 0; font-family: "Liberation Sans", Arial, Helvetica, sans-serif; color: #1c2630; font-size: 10pt; line-height: 1.38; }
.page { width: 210mm; height: 297mm; padding: 15mm 16mm 16mm; position: relative; page-break-after: always; overflow: hidden; }
.page:last-child { page-break-after: auto; }
.bandeau { background: #17324d; color: #fff; margin: -15mm -16mm 0; padding: 9mm 16mm 8mm; }
.bandeau .surtitre { font-size: 10pt; letter-spacing: .18em; text-transform: uppercase; color: #9fc3e6; font-weight: 700; }
.bandeau h1 { font-size: 27pt; margin: 2mm 0 1.5mm; line-height: 1.1; }
.bandeau .adresse { font-size: 11pt; color: #dfe9f3; }
.option { display: inline-block; margin-top: 6mm; padding: 2mm 4mm; border: .5mm solid #17324d; border-radius: 1.5mm; font-weight: 700; color: #17324d; font-size: 10.5pt; }
.visuel { margin-top: 5mm; text-align: center; }
.visuel img { width: 150mm; border: .3mm solid #d6dde5; }
.kpis { display: grid; grid-template-columns: 1fr 1fr; gap: 3.5mm; margin-top: 5mm; }
.kpi { border: .35mm solid #d6dde5; border-left: 1.6mm solid #17324d; border-radius: 1.2mm; padding: 2.8mm 4mm; }
.kpi .v { font-size: 17pt; font-weight: 700; color: #17324d; line-height: 1.15; }
.kpi .l { font-size: 8.8pt; color: #56636f; margin-top: .6mm; }
h2 { font-size: 17pt; color: #17324d; margin: 0 0 4mm; padding-bottom: 2mm; border-bottom: .6mm solid #17324d; }
h3 { font-size: 11pt; color: #17324d; margin: 5mm 0 2mm; text-transform: uppercase; letter-spacing: .04em; }
p { margin: 0 0 2.2mm; }
ul { margin: 0 0 2mm; padding-left: 5mm; }
li { margin: 0 0 1.4mm; }
table { border-collapse: collapse; width: 100%; font-size: 9.2pt; }
th { text-align: left; font-size: 8.6pt; color: #56636f; font-weight: 700; border-bottom: .4mm solid #17324d; padding: 1.4mm 2mm; }
td { padding: 1.25mm 2mm; border-bottom: .2mm solid #dde3ea; vertical-align: top; }
td.n, th.n { text-align: right; white-space: nowrap; }
tr.fort td { font-weight: 700; }
tr.total td { font-weight: 700; border-top: .4mm solid #17324d; border-bottom: .4mm solid #17324d; background: #eef3f8; }
.gris { color: #6b7783; }
.note { font-size: 8.2pt; color: #56636f; margin-top: 2.5mm; }
.conditions td:first-child { width: 47mm; color: #3d4a56; font-weight: 700; }
.conditions td { padding: 1.9mm 2mm; }
.conditions .v { font-weight: 700; color: #17324d; }
.encadre { background: #eef3f8; border-radius: 1.5mm; padding: 3mm 4mm; margin-top: 3mm; }
.masse { margin-top: 4mm; text-align: center; }
.masse img { width: 118mm; border: .3mm solid #d6dde5; }
.legende { font-size: 8pt; color: #56636f; margin-top: 1.2mm; text-align: center; }
.sources { font-size: 7.6pt; color: #6b7783; margin-top: 4mm; border-top: .2mm solid #dde3ea; padding-top: 2mm; }
.pied { position: absolute; left: 16mm; right: 16mm; bottom: 8mm; font-size: 7.6pt; color: #7d8994; display: flex; justify-content: space-between; border-top: .2mm solid #dde3ea; padding-top: 1.6mm; }
"""

def pied(n, tot):
    return (f'<div class="pied"><span>Local commercial – Centre commercial Béatrice, Ozoir-la-Ferrière – {DATE}</span>'
            f'<span>Document non contractuel – page {n} / {tot}</span></div>')

def page_couverture(opt, img, tot):
    lots = opt["lots"]
    surf = sum(l["surface"] for l in lots)
    loyer = surf * LOYER_M2
    if len(lots) == 1:
        k1 = (m2(surf), "surface totale : plateau, réserve et locaux annexes")
        k3 = (eur(loyer) + " HT HC / an", f"soit {nb(LOYER_M2)} €/m²/an – {eur(loyer / 12)} HT HC par mois")
    else:
        k1 = (" + ".join(m2(l["surface"], 0) for l in lots), "deux lots : " + " et ".join(l["nom"] for l in lots))
        k3 = (f"{nb(LOYER_M2)} €/m²/an HT HC", "loyer de chaque lot au prorata de sa surface")
    return f"""
<section class="page">
  <div class="bandeau">
    <div class="surtitre">À louer – local commercial</div>
    <h1>{nb(int(TOTAL))} m² en rez-de-chaussée</h1>
    <div class="adresse">Centre commercial Béatrice · rue Auguste Hudier · 77330 Ozoir-la-Ferrière (Seine-et-Marne)</div>
  </div>
  <div class="option">Option {opt['numero']} – {E(opt['titre'])}</div>
  <div class="visuel"><img src="{os.path.basename(img)}" alt="Plan du local"></div>
  <div class="kpis">
    <div class="kpi"><div class="v">{k1[0]}</div><div class="l">{E(k1[1])}</div></div>
    <div class="kpi"><div class="v">{m2(V['P']['surface'], 0)}</div><div class="l">plateau de vente d'un seul tenant, façade vitrée sur le parking</div></div>
    <div class="kpi"><div class="v">{k3[0]}</div><div class="l">{E(k3[1])}</div></div>
    <div class="kpi"><div class="v">≈ 130 places</div><div class="l">parking en surface du centre commercial, devant le local</div></div>
  </div>
  {pied(1, tot)}
</section>"""

def page_local(tot):
    lignes = []
    for v in S["volumes"]:
        fort = ' class="fort"' if v["repere"] in ("P", "R") else ""
        d = v["designation"] + (f' <span class="gris">({E(v["usage_precedent"])})</span>' if v["usage_precedent"] else "")
        lignes.append(f'<tr{fort}><td>{v["repere"]}</td><td>{d}</td><td class="n">{m2(v["surface"])}</td></tr>')
        if v["repere"] == "R":
            pass
    lignes.append(f'<tr><td></td><td>Sous-total des locaux annexes L1 à L12</td><td class="n">{m2(ST_LOCAUX)}</td></tr>')
    lignes.append(f'<tr class="total"><td></td><td>Surface totale du local</td><td class="n">{m2(TOTAL)}</td></tr>')
    return f"""
<section class="page">
  <h2>Le local</h2>
  <p>Ancienne moyenne surface alimentaire en rez-de-chaussée, au cœur d'un centre commercial de proximité.
  Le plan joint présente le local à l'état brut : murs maçonnés, poteaux, façade vitrée et escaliers ;
  les aménagements de l'ancien exploitant n'y figurent pas.</p>
  <h3>Caractéristiques</h3>
  <ul>
    <li>Plateau de vente de {m2(V['P']['surface'], 0)} d'un seul tenant (environ 36 m × 52 m), une seule file centrale
        de quatre poteaux espacés d'environ 12,8 m.</li>
    <li>Façade vitrée d'environ 22,5 m sur le parking, avec deux entrées.</li>
    <li>Réserve de {m2(V['R']['surface'], 0)} d'un seul volume, avec baie de livraison d'environ 2,6 m de large.</li>
    <li>Locaux annexes ({m2(ST_LOCAUX, 0)}) : sas d'entrée, bureau avec escalier vers l'étage, local technique (TGBT),
        accès au sous-sol, anciens vestiaires et sanitaires, local déchets, chaufferie.</li>
    <li>Hauteurs relevées sur le plan d'aménagement de 2019 : environ 3,9 à 4,7 m sous poutre et 4,5 à 6,0 m
        sous plafond selon les zones (à vérifier sur place).</li>
    <li>Trois issues de secours, vers le passage latéral et vers la cour.</li>
    <li>Non comptés dans les surfaces : sous-sol, mezzanine (niveau +2,29 m) et étage, desservis par les escaliers existants.</li>
  </ul>
  <h3>Surfaces</h3>
  <table>
    <tr><th style="width:14mm">Repère</th><th>Désignation</th><th class="n">Surface</th></tr>
    {''.join(lignes)}
  </table>
  <p class="note">Surfaces au nu intérieur des murs, calculées avec CADCraft sur les contours du plan d'aménagement existant ;
  poteaux non déduits. Les deux bandes « hors projet » ({m2(S['hors_projet'][0]['surface'])} et {m2(S['hors_projet'][1]['surface'])})
  et le passage extérieur ne sont pas compris. Document établi sans relevé sur site : un mesurage contradictoire est recommandé
  avant signature.</p>
  {pied(2, tot)}
</section>"""

def page_situation(n, tot):
    return f"""
<section class="page">
  <h2>Situation et environnement</h2>
  <h3>Le centre commercial</h3>
  <p>Le centre commercial Béatrice réunit, rue Auguste Hudier, une quinzaine de commerces et services de proximité
  autour d'un parking en surface d'environ 130 places. Le local en est la plus grande cellule : sa façade vitrée
  et ses deux entrées donnent directement sur le parking. Il a été exploité en supermarché jusqu'en 2025.</p>
  <h3>La commune</h3>
  <ul>
    <li>Ozoir-la-Ferrière (Seine-et-Marne), à une trentaine de kilomètres au sud-est de Paris : environ 21 000 habitants
        (Insee, population de référence 2022 : 20 969).</li>
    <li>Siège de la communauté de communes Les Portes briardes entre villes et forêts : cinq communes (Férolles-Attilly,
        Gretz-Armainvilliers, Lésigny, Ozoir-la-Ferrière, Tournan-en-Brie), environ 46 500 habitants.</li>
    <li>Revenu disponible médian d'environ 27 300 € par unité de consommation (2021), au-dessus de la médiane nationale.</li>
  </ul>
  <h3>Accès</h3>
  <ul>
    <li>RER E (branche Haussmann-Saint-Lazare – Tournan), gare d'Ozoir-la-Ferrière : environ 40 minutes de Magenta
        et de Haussmann-Saint-Lazare.</li>
    <li>Route : RN4 et Francilienne (N104), axe régional qui supporte jusqu'à 115 000 véhicules par jour entre l'A4 et la RN4.</li>
  </ul>
  <h3>Points forts pour un preneur</h3>
  <ul>
    <li>Format de moyenne surface déjà exploité : plateau régulier, une seule file de poteaux, réserve et livraison intégrées.</li>
    <li>Stationnement au pied du local, dans un centre de proximité fréquenté au quotidien.</li>
    <li>Activités envisageables : commerce alimentaire ou spécialisé, discount, loisirs, services ou santé,
        sous réserve des autorisations nécessaires.</li>
  </ul>
  <div class="masse"><img src="extrait_plan_de_masse.png" alt="Plan de masse du centre commercial">
  <div class="legende">Plan de masse du centre commercial (extrait du plan du géomètre-expert) : le local, le parking
  et les entrées du centre sur l'avenue Auguste-Hudier.</div></div>
  <div class="sources">Sources : Insee, populations de référence 2022 (reprises par Wikipédia) et répertoire BANATIC du ministère de l'Intérieur ;
  délibérations de la communauté de communes ; Insee Filosofi 2021, repris par habity.fr ; temps de trajet indicatifs
  (rome2rio, horaires-de-trains.fr) ; trafic de la N104 : DiRIF et Région Île-de-France ; nombre de places compté
  sur le plan de masse du géomètre (centre commercial, cadastre section BE n° 68 et 73).</div>
  {pied(n, tot)}
</section>"""

def page_conditions(opt, n, tot):
    lots = opt["lots"]
    plusieurs = len(lots) > 1
    cols = lots + ([{"nom": "Ensemble", "surface": sum(l["surface"] for l in lots)}] if plusieurs else [])
    def ligne(lib, f, fort=False):
        cl = ' class="v"' if fort else ""
        return "<tr><td>" + lib + "</td>" + "".join(f'<td{cl}>{f(c)}</td>' for c in cols) + "</tr>"
    rows = []
    if plusieurs:
        rows.append("<tr><td></td>" + "".join(f'<td class="v">{E(c["nom"])}</td>' for c in cols) + "</tr>")
    else:
        rows.append(ligne("Lot proposé", lambda c: E(c["nom"]) + " – " + E(c["contenu"].lower())))
    rows.append(ligne("Surface", lambda c: m2(c["surface"]), True))
    rows.append(ligne("Loyer annuel", lambda c: f'<span class="v">{eur(c["surface"] * LOYER_M2)} HT HC</span><br>'
                      f'{nb(LOYER_M2)} €/m²/an, TVA en sus'))
    rows.append(ligne("Loyer mensuel", lambda c: f'{eur(c["surface"] * LOYER_M2 / 12)} HT HC'))
    rows.append(ligne("Taxe foncière et TEOM", lambda c: f'≈ {eur(c["surface"] * TF_M2, 100)} / an '
                      f'(≈ {nb(TF_M2, 1)} €/m²)<br><span class="gris">estimation sur l\'avis 2025, refacturée au prorata de la surface</span>'))
    rows.append(ligne("Charges courantes", lambda c: f'≈ {eur(c["surface"] * CHARGES_M2, 100)} / an '
                      f'(≈ {nb(CHARGES_M2, 1)} €/m²)<br><span class="gris">estimation sur les charges 2024 du local : entretien et nettoyage des parties communes, '
                      f'assurance, électricité, gestion technique, taxe sur les surfaces de stationnement</span>'))
    rows.append(ligne("Coût d'occupation estimé", lambda c: f'≈ {eur(c["surface"] * (LOYER_M2 + TF_M2 + CHARGES_M2), 100)} HT / an '
                      f'(≈ {nb(LOYER_M2 + TF_M2 + CHARGES_M2)} €/m²)<br><span class="gris">loyer, taxe foncière et charges</span>'))
    rows.append(ligne("Dépôt de garantie", lambda c: f'{DEPOT_MOIS} mois de loyer HT HC, soit {eur(c["surface"] * LOYER_M2 * DEPOT_MOIS / 12)}'))
    rows.append(ligne("Indexation", lambda c: "Annuelle, sur l'indice des loyers commerciaux (ILC)"))
    rows.append(ligne("Bail", lambda c: E(BAIL)))
    rows.append(ligne("Disponibilité", lambda c: E(DISPONIBILITE)))
    grand = TOTAL > 2000 and not plusieurs
    return f"""
<section class="page">
  <h2>Conditions de location – option {opt['numero']}</h2>
  <table class="conditions">{''.join(rows)}</table>
  <h3>Informations réglementaires</h3>
  <ul>
    <li>Diagnostic de performance énergétique : diagnostic de 2018, à renouveler.</li>
    <li>Diagnostic amiante (DTA) : établi en 2018, disponible.</li>
    {'<li>Local de plus de 2 000 m² : annexe environnementale obligatoire au bail (art. L.125-9 du code de l’environnement).</li>' if grand else ''}
    <li>Dispositif Éco Énergie Tertiaire applicable au bâtiment (plus de 1 000 m² d'activité tertiaire).</li>
    <li>État des risques à annexer au bail.</li>
  </ul>
  <h3>Documents disponibles sur demande</h3>
  <p>Plan DWG du local à l'état brut (CADCraft), plan de masse du centre commercial, plan cadastral,
  diagnostic amiante, avis de taxe foncière 2025.</p>
  <div class="encadre note" style="margin-top:5mm">Montants hors taxes. Taxe foncière et charges : estimations établies sur les derniers montants connus,
  à confirmer dans l'état prévisionnel joint au bail. Surfaces calculées sur plan, sans relevé sur site.</div>
  {pied(n, tot)}
</section>"""

# ------------------------------------------------------------------ assemblage
def main():
    num = int(sys.argv[1]) if len(sys.argv) > 1 else 1
    opt = dict(OPTIONS[num]); opt["numero"] = num
    tot = 5
    tmp = tempfile.mkdtemp(prefix="dossier_")
    img = image_couverture(tmp)
    shutil.copy(os.path.join(ICI, "donnees", "extrait_plan_de_masse.png"), tmp)
    corps = (page_couverture(opt, img, tot) + page_local(tot) + page_situation(4, tot) + page_conditions(opt, 5, tot))
    doc_html = f'<!doctype html><html lang="fr"><head><meta charset="utf-8"><title>Dossier de location – option {num}</title><style>{CSS}</style></head><body>{corps}</body></html>'
    h = os.path.join(tmp, "dossier.html")
    open(h, "w", encoding="utf-8").write(doc_html)
    texte_pdf = os.path.join(tmp, "texte.pdf")
    subprocess.run(["node", os.path.join(ICI, "html_vers_pdf.js"), h, texte_pdf], check=True)
    texte = pymupdf.open(texte_pdf)
    assert texte.page_count == 4, f"{texte.page_count} pages de texte au lieu de 4 : une page déborde"
    plan = pymupdf.open(opt["plan"])
    out = pymupdf.open()
    out.insert_pdf(texte, from_page=0, to_page=1)
    out.insert_pdf(plan)
    out.insert_pdf(texte, from_page=2, to_page=3)
    out.set_metadata({"title": f"Local commercial à louer – Ozoir-la-Ferrière – option {num}",
                      "subject": "Dossier de location", "creator": "CADCraft (plan) et Chromium (texte)"})
    os.makedirs(os.path.join(ICI, "dossiers"), exist_ok=True)
    dest = os.path.join(ICI, "dossiers", opt["fichier"])
    out.save(dest, garbage=4, deflate=True)
    print(dest, out.page_count, "pages")

if __name__ == "__main__":
    main()
