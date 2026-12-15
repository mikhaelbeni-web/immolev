# Plan Franprix Ozoir-la-Ferrière (magasin 8206) refait avec CADCraft

Source : `Plan_franprix - copie 2.pdf` (plan d'implantation du 01/08/2019, « PROJET 1 »).

Tous les fichiers de ce dossier sont produits par **CADCraft 0.21.0** (`cadcraft-cli`, build 8c0f7658), logiciel de CAO 2D/3D libre et open source (<https://github.com/storytold/cadcraft>) : import du PDF, calques, mesure des surfaces, tableau, enregistrement DWG/DXF, export CSV et aperçus PNG. Les deux scripts `.sh` ne font qu'appeler `cadcraft-cli`.

## Fichiers

| Fichier | Contenu |
|---|---|
| `Franprix_Ozoir_8206_plan.dwg` | le plan, DWG AutoCAD 2018 (AC1032), en mètres à l'échelle 1:1 |
| `Franprix_Ozoir_8206_plan.dxf` | le même plan en DXF 2018 |
| `Franprix_Ozoir_8206_surfaces.dwg` | le plan, plus le contour, le remplissage et la surface de chaque pièce, et le tableau des surfaces (calques `SURFACES_*`) |
| `Franprix_Ozoir_8206_surfaces.csv` | le tableau des surfaces, exporté par CADCraft |
| `apercu_plan.png`, `apercu_surfaces.png`, `apercu_tableau_surfaces.png` | rendus CADCraft des deux DWG |
| `construire_plan_cadcraft.sh` | refait le plan à partir du PDF |
| `construire_surfaces_cadcraft.sh` | refait le DWG des surfaces à partir du plan |

Le DWG 2018 s'ouvre dans AutoCAD 2018 ou plus récent, BricsCAD, DraftSight, ZWCAD, etc. Pour un logiciel plus ancien, CADCraft enregistre aussi en versions 2000, 2004, 2007, 2010 et 2013 (`saveas {"path":"…","version":2004}`).

## Surfaces

« Plan » : surface écrite sur le plan par son auteur, au 0,1 m². « CADCraft » : aire mesurée par la commande AREA de CADCraft sur le contour rouge qui délimite la pièce sur le plan (surface intérieure, murs exclus). Les sommes et les écarts viennent des formules du tableau CADCraft.

| Pièce | Plan (m²) | CADCraft (m²) | Écart (m²) |
|---|---:|---:|---:|
| Surface de vente | 1752 | 1752,37 | +0,37 |
| RESERVE 02 | 426,7 | 426,55 | −0,15 |
| RESERVE 03 | 22,1 | 22,16 | +0,06 |
| Chambre froide 03 | 21,4 | 21,37 | −0,03 |
| Laboratoire | 20,6 | 20,56 | −0,04 |
| RESERVE 01 | 19,9 | 19,95 | +0,05 |
| Chaufferie | 19,7 | 19,68 | −0,02 |
| Chambre froide Matières premières | 16,9 | 16,97 | +0,07 |
| Chambre froide Produit fini | 16,6 | 16,67 | +0,07 |
| Local compactage | 12,8 | 12,78 | −0,02 |
| Chambre froide 01 | 11,8 | 11,78 | −0,02 |
| Chambre froide 02 | 8,7 | 8,68 | −0,02 |
| DGT (bas) | 8,4 | 8,35 | −0,05 |
| Bureau RDC | 8,3 | 8,26 | −0,04 |
| DGT (haut) | 7,6 | 7,66 | +0,06 |
| Vestiaires femmes | 7,3 | 7,26 | −0,04 |
| Vestiaires hommes | 7,2 | 7,18 | −0,02 |
| Sanitaires 01 | 6,9 | 6,94 | +0,04 |
| Sanitaires 02 | 6,9 | 6,86 | −0,04 |
| SAS transfert de fonds | 3,5 | 3,49 | −0,01 |
| Local TGBT (non visité) | 2,3 | 2,34 | +0,04 |
| SUIF | 2,3 | 2,34 | +0,04 |
| Local | 1,9 | 1,90 | 0 |
| Tableau divisionnaire | 0,3 | 0,25 | −0,05 |
| **Sous-total locaux annexes (23)** | **660,1** | **659,98** | **−0,12** |
| **TOTAL magasin (vente + annexes)** | **2412,1** | **2412,35** | **+0,25** |
| Accès salle machine sous-sol (non chiffré) | – | 3,04 |  |
| Local plonge (déjà compté dans RESERVE 02) | – | 3,02 |  |
| Local four (déjà compté dans RESERVE 02) | – | 4,79 |  |
| Surface hors projet (haut) | – | 392,32 |  |
| Surface hors projet (gauche, haut) | – | 37,77 |  |
| Surface hors projet (gauche, bas) | – | 36,86 |  |
| **Total surfaces hors projet (3)** | **–** | **466,95** |  |

- Les surfaces de référence restent celles du plan. CADCraft retrouve celles des 22 petites pièces à ±0,07 m² près, ce qui correspond à la précision du PDF : ses coordonnées sont arrondies au 1/600 de pouce, soit environ 1,4 cm à l'échelle réelle. Sur les deux grandes surfaces, l'écart vaut −0,15 m² (−0,04 %) pour la RESERVE 02 et +0,37 m² pour la surface de vente, que le plan donne au m² près (1752). Les deux décimales de CADCraft n'apportent donc pas de précision supplémentaire.
- Le tableau additionne les valeurs arrondies au centième. La somme des aires non arrondies donne 659,96 m² pour les annexes, 2412,34 m² pour le magasin et 466,94 m² pour les surfaces hors projet.
- Toutes les zones dessinées réunies (magasin, accès à la salle machine, surfaces hors projet) totalisent 2882,32 m².
- Le local plonge et le local four sont cloisonnés à l'intérieur de la RESERVE 02 et déjà comptés dans ses 426,7 m². Leurs contours ont été relevés sur les faces intérieures de leurs murs.
- Le plan ne montre que le rez-de-chaussée. La mezzanine (« Accès Zone de Vie Mezzanine »), le bureau R+1 et la salle machine du sous-sol n'y sont pas dessinés : leurs surfaces manquent à tous les totaux.

## Échelle

CADCraft importe le PDF en millimètres de papier. Le « 1/250e » du cartouche ne vaut pas pour ce PDF, qui est une impression réduite sur A4.

1. La barre d'échelle 0–5 m mesure 14,859 mm dans CADCraft, d'où un premier facteur de 0,3364964. Les coordonnées du PDF étant arrondies au 1/600 de pouce, ce facteur reste incertain à ±0,3 % sur les longueurs.
2. Les 24 surfaces écrites, comparées aux aires CADCraft des contours rouges, donnent un calage plus fin : aires × 0,997597 ± 0,00015, soit longueurs × 0,998798. Les 22 petites pièces seules donnent 0,9975 ± 0,0007, ce qui confirme ce calage.

Facteur retenu : 0,3360919, soit 1 m réel = 2,97537 mm sur le PDF. Il s'écarte de 0,12 % de la barre d'échelle, dans l'incertitude de celle-ci.

Ce calage utilise les surfaces écrites : l'accord des totaux « Plan » et « CADCraft » en découle en partie. Les contours sont validés par les écarts pièce par pièce : au plus 0,07 m² sur les 22 petites pièces, −0,04 % sur la RESERVE 02, et dans l'arrondi au m² pour la surface de vente (χ² = 29,8 pour 23 degrés de liberté). L'incertitude d'échelle restante vaut ±0,4 m² sur le total du magasin.

## Calques

Le plan compte 118 201 objets (61 244 lignes, 36 507 polylignes, 20 450 hachures), rangés par couleur d'origine du PDF :

| Calque | Couleur d'origine | Objets |
|---|---|---:|
| `NOIR` | noir | 27 476 |
| `MAGENTA` | 255,0,255 | 11 543 |
| `BLEU` | 0,0,255 | 12 079 |
| `VERT` | 0,255,0 | 10 227 |
| `ROUGE` | 255,0,0, dont les contours de surface des pièces | 4 144 |
| `GRIS_FONCE` | 41,41,41 | 5 853 |
| `GRIS_CLAIR` | 193,193,193, dont les cadres gris des surfaces | 3 302 |
| `BLEU_PETROLE` | 0,124,165 | 3 062 |
| `ORANGE_CLAIR` | 255,191,127 | 4 421 |
| `ORANGE` | 255,127,0 | 461 |
| `CARTOUCHE` | tout ce qui est sous le plan : cartouche, logo franprix, mentions | 3 615 |
| `AUTRES_COULEURS_TRAITS` | traits des autres couleurs | 20 759 |
| `AUTRES_COULEURS_REMPLISSAGES` | remplissages des autres couleurs | 11 259 |

Le DWG des surfaces ajoute 91 objets sur quatre calques :

| Calque | Contenu |
|---|---|
| `SURFACES_CONTOURS` | 30 contours fermés (jaune, épaisseur 0,35 mm) |
| `SURFACES_REMPLISSAGES` | 30 remplissages transparents à 75 % : vert = vente, cyan = annexes, orange = accès salle machine, gris = hors projet, magenta = locaux compris dans la RESERVE 02 |
| `SURFACES_TEXTES` | 30 étiquettes « CADCraft : surface », à la suite de la surface écrite sur le plan |
| `SURFACES_TABLEAU` | le tableau des surfaces, à droite du plan |

## Limites

- Les textes du plan sont des tracés vectoriels (le PDF ne contient aucun texte sélectionnable) : pour en modifier un, il faut le supprimer et le réécrire.
- Le tableau « Éléments Vitaminés » est une image dans le PDF. CADCraft n'importe pas les images d'un PDF : ce tableau manque. Le logo franprix, vectoriel, est bien présent (la version précédente de ce fichier le disait absent à tort).
- CADCraft n'importe pas les 2 938 remplissages blancs du PDF (masques) : un trait masqué en blanc dans le PDF peut réapparaître.
- La commande AUDIT de CADCraft supprime 2 329 lignes de longueur nulle (points de 0,13 mm sur le papier), invisibles en CAO.
- Les hachures gris foncé (41,41,41) se voient mal sur fond noir : passer en fond blanc ou changer la couleur du calque `GRIS_FONCE`.
- CADCraft 0.21 n'enregistre dans le DWG que les styles de cellule Title, Header et Data : le tableau n'utilise que ces trois styles. Le format décimal des cellules n'est pas enregistré : après un recalcul, un écart nul s'affiche « 0 ».
- Le plan est fait de lignes, de polylignes et de hachures : il n'a ni blocs, ni cotes associatives, ni murs paramétriques.

## Contrôles

- `cadcraft-cli roundtrip` en mode strict (`CADCRAFT_CORPUS_STRICT=1`) sur les deux DWG : ouverture, enregistrement en DWG et en DXF, relecture, sans échec ni objet perdu. À chaque enregistrement DWG, CADCraft retire un sommet de fermeture en double dans quelques contours de hachure ; la géométrie reste identique.
- Deux reconstructions complètes depuis le PDF donnent les mêmes aires, à 1e-13 m² près.
- Rendus CADCraft vérifiés zone par zone : contours, étiquettes et tableau.

## Régénérer

```bash
mkdir -p sortie
./construire_plan_cadcraft.sh "Plan_franprix - copie 2.pdf" sortie /chemin/vers/cadcraft-cli
./construire_surfaces_cadcraft.sh sortie/Franprix_Ozoir_8206_plan.dwg sortie /chemin/vers/cadcraft-cli
```

La variable `CADCRAFT_CONFIG_DIR` permet de choisir le dossier de réglages de CADCraft.
