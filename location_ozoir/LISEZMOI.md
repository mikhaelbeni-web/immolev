# Mise en location du local – Centre commercial Béatrice, Ozoir-la-Ferrière

Dossiers à envoyer aux agents immobiliers pour le grand local du rez-de-chaussée, en trois formules :

| Option | Formule | État |
|---|---|---|
| 1 | Local entier, un seul preneur (2 427,5 m²) | dossier prêt : `dossiers/Dossier_location_option_1_local_entier.pdf` |
| 2 | Division en deux lots, variante 1 | en attente du tracé sur `plans_a_dessiner/Plan_a_dessiner_variante_1.pdf` |
| 3 | Division en deux lots, variante 2 | en attente du tracé sur `plans_a_dessiner/Plan_a_dessiner_variante_2.pdf` |

## Plans à dessiner (`plans_a_dessiner/`)

Fonds de plan A3 paysage à l'échelle 1:250 exacte, construits avec CADCraft à partir du local brut
(`../plans_franprix/Local_brut_Ozoir_RDC.dwg`) :

- quadrillage de 5 m repéré (colonnes A à M, sans I ; lignes 1 à 11) pour relever un tracé fait à la main ;
- entrées en façade E1 et E2, issues de secours S1 à S3 (relevées sur le plan d'aménagement d'origine), baie de livraison ;
- cartouche : mode d'emploi, surfaces de référence, cases « Lot A / Lot B », points d'attention pour une division ;
- `Plan_a_dessiner.dwg` : même dessin, avec un calque vide `SEPARATION_LOTS` (calque courant à l'ouverture)
  pour tracer la limite dans un logiciel de DAO.

Pour dessiner : tracer la limite entre les deux lots (feutre ou annotation du PDF), écrire A et B, renvoyer le PDF annoté
ou une photo prise à plat avec les quatre coins du cadre visibles. Le tracé est relevé sur le quadrillage ; les surfaces des
lots sont calculées dans CADCraft (commandes BOUNDARY et AREA sur les contours du local brut), puis les dossiers des
options 2 et 3 sont générés avec le même modèle que l'option 1.

## Dossier de location (`dossiers/`)

PDF A4 de cinq pages : couverture et chiffres clés, description et tableau des surfaces, plan A3 vectoriel CADCraft,
situation et environnement (avec extrait du plan de masse), conditions financières et informations réglementaires.

Paramètres en tête de `generer_dossier_location.py` :

| Paramètre | Valeur | Origine |
|---|---|---|
| `LOYER_M2` | 200 €/m²/an HT HC | loyer demandé par le bailleur |
| `TF_M2` | 23,476 €/m²/an | taxe foncière + TEOM 2025 : quote-part du grand local, répartie à la surface (2 427,48 m²) |
| `CHARGES_M2` | 7,878 €/m²/an | charges 2024 imputées au grand local, hors taxe foncière et hors travaux exceptionnels |
| `DEPOT_MOIS` | 3 | dépôt de garantie, en mois de loyer HT HC |
| `BAIL` | « Bail commercial de 9 ans (3/6/9), soumis au statut des baux commerciaux » | choisi par le bailleur |
| `DISPONIBILITE` | « Immédiate » | à confirmer par le bailleur |

Les surfaces viennent de `donnees/surfaces_local_brut.json` (aires des contours du local brut, commande AREA de CADCraft).

## Reconstruire

```bash
./construire_plans_a_dessiner_cadcraft.sh ../plans_franprix/Local_brut_Ozoir_RDC.dwg plans_a_dessiner /chemin/vers/cadcraft-cli
python3 generer_dossier_location.py 1
```

Le premier script n'appelle que `cadcraft-cli` (CADCraft 0.21.0) ; son résultat est identique d'une exécution à l'autre.
Le second demande Python 3 avec PyMuPDF et Pillow, et Node.js avec Playwright (Chromium) pour imprimer les pages de texte ;
`html_vers_pdf.js` refuse d'imprimer si une page déborde sur son pied de page.

## Sources de la page « Situation et environnement »

Insee (populations de référence 2022, via Wikipédia) et répertoire BANATIC du ministère de l'Intérieur ;
délibérations de la communauté de communes Les Portes briardes entre villes et forêts ; Insee Filosofi 2021 repris par
habity.fr ; temps de trajet RER indicatifs (rome2rio, horaires-de-trains.fr) ; trafic de la N104 : DiRIF et Région
Île-de-France ; places de stationnement comptées sur le plan de masse du géomètre-expert (lignes de séparation des places).

## Limites

Surfaces calculées sur plan, sans relevé sur site ; hauteurs reprises du plan d'aménagement de 2019 ; taxe foncière et
charges estimées sur les derniers montants connus (avis 2025, charges 2024). Le DPE de 2018 est à renouveler avant publication.
