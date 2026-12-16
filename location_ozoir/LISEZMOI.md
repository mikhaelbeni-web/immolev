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

PDF de six pages (A4, sauf le plan en A3) :

1. couverture sur fond ardoise : aperçu du plan, surface, loyer, parking, disponibilité et type de bail ;
2. le local : chiffres clés illustrés (plateau, réserve, façade, hauteurs), caractéristiques, activités envisageables, atouts ;
3. surfaces : barre de répartition plateau / réserve / locaux annexes, puis tableau détaillé L1 à L12 ;
4. plan A3 vectoriel CADCraft à l'échelle 1:250 (`plan_dossier/Plan_local_dossier.pdf`) ;
5. situation sur fond ardoise : chiffres de la commune et de l'intercommunalité, accès, extrait du plan de masse ;
6. conditions financières, informations réglementaires et documents disponibles sur demande.

Mise en page reprise de la charte du dossier de vente Tourelles : ardoise `#1E2B2F`, crème `#F2F3EF`, bronze `#B8925A`,
vert `#2F5D50` ; titres et chiffres en Fraunces, texte en Public Sans. Les trois volumes du local ont leurs propres couleurs,
plus soutenues que la charte pour rester distinctes à l'œil comme pour un lecteur daltonien (palette contrôlée avec un
validateur de lisibilité) : plateau vert `#1E7F5C`, réserve bronze `#C08A3C`, locaux annexes bleu `#2D6DA8`. Les mêmes
couleurs, éclaircies, teintent le plan CADCraft.

## Plan du dossier (`plan_dossier/`)

`construire_plan_dossier_cadcraft.sh` part du local brut (`../plans_franprix/Local_brut_Ozoir_RDC.dwg`) et ne change que
la couleur des calques de teinte (`TEINTE_PLATEAU`, `TEINTE_RESERVE`, `TEINTE_LOCAUX`) ; le DWG source n'est pas modifié.
Il exporte avec CADCraft le plan A3 paysage à l'échelle 1:250 exacte et un aperçu PNG, recadré pour la couverture.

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
```

```bash
./construire_plan_dossier_cadcraft.sh ../plans_franprix/Local_brut_Ozoir_RDC.dwg plan_dossier /chemin/vers/cadcraft-cli
```

```bash
python3 generer_dossier_location.py 1
```

Les deux premiers scripts n'appellent que `cadcraft-cli` (CADCraft 0.21.0). Le troisième demande Python 3 avec PyMuPDF
et Pillow, et Node.js avec Playwright (Chromium) pour imprimer les pages de texte ; il charge les polices Fraunces et
Public Sans depuis Google Fonts, donc un accès réseau au moment de la génération. `html_vers_pdf.js` refuse d'imprimer
si ces polices ne sont pas chargées ou si une page déborde sur son pied de page.

## Sources de la page « Situation et environnement »

Insee (populations de référence 2022, via Wikipédia) et répertoire BANATIC du ministère de l'Intérieur ;
délibérations de la communauté de communes Les Portes briardes entre villes et forêts ; Insee Filosofi 2021 repris par
habity.fr ; temps de trajet RER indicatifs (rome2rio, horaires-de-trains.fr) ; trafic de la N104 : DiRIF et Région
Île-de-France ; places de stationnement comptées sur le plan de masse du géomètre-expert (lignes de séparation des places).

## Limites

Surfaces calculées sur plan, sans relevé sur site ; hauteurs reprises du plan d'aménagement de 2019 ; taxe foncière et
charges estimées sur les derniers montants connus (avis 2025, charges 2024). Le DPE de 2018 est à renouveler avant publication.
