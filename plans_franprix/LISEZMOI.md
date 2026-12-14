# Plan Franprix Ozoir-la-Ferrière (magasin 8206) : DWG / DXF

Source : `Plan_franprix - copie 2.pdf` (plan d'implantation, version 01/08/2019, « PROJET 1 »).

| Fichier | Format | Usage |
|---|---|---|
| `Franprix_Ozoir_8206_plan.dwg` | DWG AutoCAD 2000 (AC1015) | à ouvrir dans tout logiciel de CAO (AutoCAD, BricsCAD, DraftSight, ZWCAD, LibreCAD…) |
| `Franprix_Ozoir_8206_plan.dxf` | DXF AutoCAD 2018 | même contenu, couleurs RVB exactes ; version de référence |
| `apercu_controle_dwg.png` | image | rendu du DWG relu, pour contrôle visuel |

## Caractéristiques
- **Unités : mètres, échelle 1:1.** Calibré sur la barre d'échelle 0–5 m du plan (1 m = 8,424 pt dans le PDF) et recoupé avec la largeur des places de parking (≈ 2,50 m).
- Géométrie extraite directement des vecteurs du PDF : aucun redessin manuel, donc fidélité exacte au PDF.
- Calques par famille de couleur : `PLAN_NOIR_MURS_TRAITS`, `PLAN_MAGENTA_GONDOLES`, `PLAN_BLEU_MEUBLES`, `PLAN_BLEU_DEGRADES_FROID`, `PLAN_ROUGE_ISSUES_ANNOT`, `PLAN_VERT`, … et `CARTOUCHE`.
- DWG : 27 498 polylignes et 23 945 hachures pleines. Les segments contigus de même calque et même couleur ont été fusionnés en polylignes.

## Limites (à connaître avant de modifier)
- Les **textes sont des contours vectorisés** (le PDF ne contient aucun texte sélectionnable) : on ne peut pas les éditer comme du texte, il faut les supprimer et les réécrire.
- Les objets sont des **polylignes et des hachures** : il n'y a ni blocs, ni cotes, ni murs « intelligents ». Une gondole est un ensemble de traits, pas un bloc.
- Les cotes affichées sur le plan sont fiables à ± 5 cm environ (précision du PDF de départ).
- DWG en couleurs indexées AutoCAD (ACI) : teintes très proches mais pas identiques. Le DXF garde les couleurs exactes.
- Le logo franprix du cartouche était une image : il est absent. Le reste du cartouche est vectoriel.

## Régénérer
```
python3 outils/pdf2dxf.py plan.pdf plan.dxf                  # PDF -> DXF R2018 (mètres)
python3 outils/dxf2geom.py plan.dxf geom.txt                  # DXF -> géométrie texte (couleurs ACI)
python3 outils/merge_geom.py geom.txt geom_m.txt              # fusion des segments contigus
gcc -O2 outils/geom2dwg.c -lredwg -o geom2dwg && ./geom2dwg geom_m.txt plan.dwg
```
Dépendances : `pymupdf`, `ezdxf`, LibreDWG 0.13.3. `dxf2dwg` de LibreDWG n'est pas utilisable ici : son aller-retour perd les entités, et sa lecture DXF est quadratique (`memBEGINc` dans `in_dxf.c`). `geom2dwg.c` écrit donc le DWG directement via l'API. Le fichier reste volontairement sous 65 535 objets : au-delà, les DWG produits par LibreDWG 0.13.3 sont corrompus.
