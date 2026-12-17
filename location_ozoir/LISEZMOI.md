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

PDF de cinq pages (A4, sauf le plan en A3) :

1. couverture sur fond ardoise : aperçu du plan, surface, loyer, parking, disponibilité et type de bail ;
2. descriptif : chiffres clés illustrés (plateau, réserve, vitrine, hauteurs), caractéristiques techniques, activités
   envisageables, atouts ;
3. plan A3 vectoriel à l'échelle 1:250 (`plan_dossier/Plan_local_dossier.pdf`), dont le cartouche porte le tableau
   détaillé des surfaces (L1 à L12) ;
4. situation et accès sur fond ardoise : chiffres de la commune et de l'intercommunalité, accès, extrait du plan de masse ;
5. conditions financières, diagnostics et obligations, documents disponibles sur demande.

Le dossier n'a plus de page dédiée aux surfaces : le tableau du cartouche du plan suffit, à la demande du bailleur.

Rédaction destinée aux agents et aux preneurs : vocabulaire de la commercialisation (plateau de vente, linéaire de
vitrine, locaux sociaux, provision pour charges…), surfaces arrondies au m² dans le texte et au dixième dans le
tableau des conditions et sur le plan, aucune mention des outils de production (le générateur refuse d'écrire un
dossier qui en contiendrait).
Le loyer du local entier est fixé par le bailleur à 420 000 € HT HC par an (`LOYER_ANNUEL`). Le prix au m² affiché s'en déduit sur la surface arrondie à 0,1 m² : 420 000 € / 2 427,5 m² = 173 €/m²/an ;
il sert de base au loyer de chaque lot, au prorata de sa surface, pour les options 2 et 3.

Le sous-sol, la mezzanine (niveau +2,29) et l'étage sont compris dans la location, sans supplément de loyer (choix du
bailleur) ; ils ne sont ni représentés ni comptés dans les surfaces, qui sont celles du rez-de-chaussée. Pour les
options 2 et 3, il faudra préciser à quel lot chacun de ces niveaux est rattaché (étage par l'escalier du bureau L2,
sous-sol par l'escalier L4 à accès extérieur, mezzanine depuis la réserve).

Mise en page reprise de la charte du dossier de vente Tourelles : ardoise `#1E2B2F`, crème `#F2F3EF`, bronze `#B8925A`,
vert `#2F5D50` ; titres et chiffres en Fraunces, texte en Public Sans. Sur le plan, les trois volumes du local sont
teintés en vert clair (plateau), bronze clair (réserve) et bleu clair (locaux annexes), éclaircis d'une palette
contrôlée pour rester distincte à l'œil comme pour un lecteur daltonien.

Paramètres en tête de `generer_dossier_location.py` :

| Paramètre | Valeur | Origine |
|---|---|---|
| `LOYER_ANNUEL` | 420 000 € HT HC par an (local entier), soit 173 €/m²/an | loyer demandé par le bailleur |
| `TF_M2` | 23,476 €/m²/an | taxe foncière + TEOM 2025 : quote-part du grand local, répartie à la surface (2 427,48 m²) |
| `CHARGES_M2` | 7,878 €/m²/an | charges 2024 imputées au grand local, hors taxe foncière et hors travaux exceptionnels |
| `DEPOT_MOIS` | 3 | dépôt de garantie, en mois de loyer HT HC |
| `DROIT_ENTREE` | 0 € | aucun droit d'entrée (pas-de-porte) : « Sans droit d'entrée » en couverture, « Néant » dans les conditions |
| `BAIL` | « Bail commercial de 9 ans (3/6/9), articles L.145-1 et suivants du code de commerce » | choisi par le bailleur |
| `DISPONIBILITE` | « Immédiate » | à confirmer par le bailleur |
| `DPE` | « nouveau diagnostic à venir » | à remplacer par la classe énergie dès que le nouveau DPE est établi |

Les surfaces viennent de `donnees/surfaces_local_brut.json` (aires des contours du local brut, commande AREA de CADCraft).

## Plan du dossier (`plan_dossier/`)

`construire_plan_dossier_cadcraft.sh` part du local brut (`../plans_franprix/Local_brut_Ozoir_RDC.dwg`), dont il ne
modifie qu'une copie, et n'utilise que CADCraft :

- couleurs des calques de teinte (`TEINTE_PLATEAU`, `TEINTE_RESERVE`, `TEINTE_LOCAUX`) ;
- textes du cartouche remplacés (commande FIND) : désignations commerciales des locaux, « emprises non comprises » à la
  place de « hors projet », « total rez-de-chaussée », notes reformulées sans mention du logiciel (dont la note 3 :
  sous-sol, mezzanine et étage compris dans la location), indice B ;
- étiquettes des deux emprises non comprises ramenées à 0,30 m de haut pour tenir dans leur bande.

Le script s'arrête si un texte à remplacer est introuvable ou s'il reste une mention à retirer. Il exporte le plan A3
paysage à l'échelle 1:250 exacte et un aperçu PNG, recadré pour la couverture.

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
