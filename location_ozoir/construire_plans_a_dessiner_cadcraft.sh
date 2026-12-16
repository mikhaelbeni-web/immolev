#!/usr/bin/env bash
# Fonds de plan pour dessiner la division du local en deux lots, construits avec CADCraft uniquement.
# Part du local brut (Local_brut_Ozoir_RDC.dwg, produit par plans_franprix/construire_local_brut_cadcraft.sh) et :
#  - retire les teintes du plateau, de la réserve et des locaux, et le cartouche ;
#  - ajoute un quadrillage de 5 m repéré (colonnes A à M sans I, lignes 1 à 11) pour relever un tracé à la main ;
#  - repère les entrées E1, E2 et les issues de secours S1 à S3 relevées sur le plan d'origine ;
#  - ajoute un calque vide SEPARATION_LOTS (courant à l'ouverture du DWG) pour dessiner en DAO ;
#  - écrit un cartouche : mode d'emploi, surfaces de référence, cases à remplir, points d'attention ;
#  - exporte Plan_a_dessiner_variante_1.pdf et _2.pdf (A3 paysage, 1:250 exact), un aperçu PNG et Plan_a_dessiner.dwg.
# Usage : ./construire_plans_a_dessiner_cadcraft.sh <Local_brut_Ozoir_RDC.dwg> <dossier_sortie> [chemin/cadcraft-cli]
# Testé avec CADCraft 0.21.0 (cadcraft-cli 0.21.0, build 8c0f7658).
set -euo pipefail
IN="$(realpath "$1")"; mkdir -p "$2"; OUT="$(realpath "$2")"; C="${3:-cadcraft-cli}"
ARGS=(run "$IN")
while IFS= read -r ligne; do
  case "$ligne" in ''|\#*) continue ;; esac
  ligne="${ligne//@SORTIE@/$OUT}"
  ARGS+=(--cmd "$ligne")
done <<'COMMANDES'
# 1. Retrait des teintes (sauf hors projet) et du cartouche du local brut
laydel {"names":["TEINTE_PLATEAU","TEINTE_RESERVE","TEINTE_LOCAUX","CARTOUCHE"]}
# pastille « hors projet » de l'ancienne légende (un SOLID dans le cartouche)
qselect {"layer":"TEINTE_HORS_PROJET","type":"Solid"}
erase {}
select {"clear":true}
# 2. Quadrillage de 5 m, repéré, à l'arrière-plan
layer.new {"name":"QUADRILLAGE_5M","color":"185,185,185","lineweight":0.09,"current":true}
line {"points":[[10,19.9],[10,77.7]]}
line {"points":[[15,19.9],[15,77.7]]}
line {"points":[[20,19.9],[20,77.7]]}
line {"points":[[25,19.9],[25,77.7]]}
line {"points":[[30,19.9],[30,77.7]]}
line {"points":[[35,19.9],[35,77.7]]}
line {"points":[[40,19.9],[40,77.7]]}
line {"points":[[45,19.9],[45,77.7]]}
line {"points":[[50,19.9],[50,77.7]]}
line {"points":[[55,19.9],[55,77.7]]}
line {"points":[[60,19.9],[60,77.7]]}
line {"points":[[65,19.9],[65,77.7]]}
line {"points":[[6.8,75],[67.6,75]]}
line {"points":[[6.8,70],[67.6,70]]}
line {"points":[[6.8,65],[67.6,65]]}
line {"points":[[6.8,60],[67.6,60]]}
line {"points":[[6.8,55],[67.6,55]]}
line {"points":[[6.8,50],[67.6,50]]}
line {"points":[[6.8,45],[67.6,45]]}
line {"points":[[6.8,40],[67.6,40]]}
line {"points":[[6.8,35],[67.6,35]]}
line {"points":[[6.8,30],[67.6,30]]}
line {"points":[[6.8,25],[67.6,25]]}
qselect {"layer":"QUADRILLAGE_5M"}
draworder {"order":"back"}
qselect {"layer":"TEINTE_HORS_PROJET","type":"Hatch"}
draworder {"order":"back"}
select {"clear":true}
layer.new {"name":"QUADRILLAGE_REPERES","color":"110,110,110","current":true}
style.current {"name":"LIB_GRAS"}
text {"at":[10,78.55],"text":"A","height":0.85,"justify":"MC"}
text {"at":[10,19.0],"text":"A","height":0.85,"justify":"MC"}
text {"at":[15,78.55],"text":"B","height":0.85,"justify":"MC"}
text {"at":[15,19.0],"text":"B","height":0.85,"justify":"MC"}
text {"at":[20,78.55],"text":"C","height":0.85,"justify":"MC"}
text {"at":[20,19.0],"text":"C","height":0.85,"justify":"MC"}
text {"at":[25,78.55],"text":"D","height":0.85,"justify":"MC"}
text {"at":[25,19.0],"text":"D","height":0.85,"justify":"MC"}
text {"at":[30,78.55],"text":"E","height":0.85,"justify":"MC"}
text {"at":[30,19.0],"text":"E","height":0.85,"justify":"MC"}
text {"at":[35,78.55],"text":"F","height":0.85,"justify":"MC"}
text {"at":[35,19.0],"text":"F","height":0.85,"justify":"MC"}
text {"at":[40,78.55],"text":"G","height":0.85,"justify":"MC"}
text {"at":[40,19.0],"text":"G","height":0.85,"justify":"MC"}
text {"at":[45,78.55],"text":"H","height":0.85,"justify":"MC"}
text {"at":[45,19.0],"text":"H","height":0.85,"justify":"MC"}
text {"at":[50,78.55],"text":"J","height":0.85,"justify":"MC"}
text {"at":[50,19.0],"text":"J","height":0.85,"justify":"MC"}
text {"at":[55,78.55],"text":"K","height":0.85,"justify":"MC"}
text {"at":[55,19.0],"text":"K","height":0.85,"justify":"MC"}
text {"at":[60,78.55],"text":"L","height":0.85,"justify":"MC"}
text {"at":[60,19.0],"text":"L","height":0.85,"justify":"MC"}
text {"at":[65,78.55],"text":"M","height":0.85,"justify":"MC"}
text {"at":[65,19.0],"text":"M","height":0.85,"justify":"MC"}
text {"at":[5.85,75],"text":"1","height":0.85,"justify":"MC"}
text {"at":[68.75,75],"text":"1","height":0.85,"justify":"MC"}
text {"at":[5.85,70],"text":"2","height":0.85,"justify":"MC"}
text {"at":[68.75,70],"text":"2","height":0.85,"justify":"MC"}
text {"at":[5.85,65],"text":"3","height":0.85,"justify":"MC"}
text {"at":[68.75,65],"text":"3","height":0.85,"justify":"MC"}
text {"at":[5.85,60],"text":"4","height":0.85,"justify":"MC"}
text {"at":[68.75,60],"text":"4","height":0.85,"justify":"MC"}
text {"at":[5.85,55],"text":"5","height":0.85,"justify":"MC"}
text {"at":[68.75,55],"text":"5","height":0.85,"justify":"MC"}
text {"at":[5.85,50],"text":"6","height":0.85,"justify":"MC"}
text {"at":[68.75,50],"text":"6","height":0.85,"justify":"MC"}
text {"at":[5.85,45],"text":"7","height":0.85,"justify":"MC"}
text {"at":[68.75,45],"text":"7","height":0.85,"justify":"MC"}
text {"at":[5.85,40],"text":"8","height":0.85,"justify":"MC"}
text {"at":[68.75,40],"text":"8","height":0.85,"justify":"MC"}
text {"at":[5.85,35],"text":"9","height":0.85,"justify":"MC"}
text {"at":[68.75,35],"text":"9","height":0.85,"justify":"MC"}
text {"at":[5.85,30],"text":"10","height":0.85,"justify":"MC"}
text {"at":[68.75,30],"text":"10","height":0.85,"justify":"MC"}
text {"at":[5.85,25],"text":"11","height":0.85,"justify":"MC"}
text {"at":[68.75,25],"text":"11","height":0.85,"justify":"MC"}
# 3. Repères des accès : entrées E1, E2 (façade) et issues de secours S1 à S3 (plan d'origine)
layer.new {"name":"REPERES_ACCES","color":"7","current":true}
style.current {"name":"LIB_GRAS"}
text {"at":[7.6,67.4],"text":"E1","height":0.55,"justify":"TC"}
text {"at":[7.6,51.89],"text":"E2","height":0.55,"justify":"TC"}
pline {"vertices":[{"p":[29.48,26.35],"startWidth":0.06,"endWidth":0.06},{"p":[29.48,23.65],"startWidth":0.55,"endWidth":0.0},{"p":[29.48,22.75]}]}
pline {"vertices":[{"p":[48.55,22.61],"startWidth":0.06,"endWidth":0.06},{"p":[46.15,22.61],"startWidth":0.55,"endWidth":0.0},{"p":[45.25,22.61]}]}
pline {"vertices":[{"p":[43.45,74.47],"startWidth":0.06,"endWidth":0.06},{"p":[46.55,74.47],"startWidth":0.55,"endWidth":0.0},{"p":[47.45,74.47]}]}
text {"at":[30.15,25.62],"text":"S1","height":0.55,"justify":"ML"}
text {"at":[48.85,23.02],"text":"S2","height":0.55,"justify":"ML"}
text {"at":[43.15,74.86],"text":"S3","height":0.55,"justify":"MR"}
style.current {"name":"LIB_REGULIER"}
text {"at":[30.15,24.94],"text":"Issue de secours","height":0.36,"justify":"ML"}
text {"at":[48.85,22.34],"text":"Issue de secours","height":0.36,"justify":"ML"}
text {"at":[43.15,74.18],"text":"Issue de secours","height":0.36,"justify":"MR"}
layer.new {"name":"SEPARATION_LOTS","color":"1","lineweight":0.5,"description":"Tracer ici la limite entre les lots (polyligne), puis renvoyer le DWG"}
# 5. Cartouche du plan de division
layer.new {"name":"CARTOUCHE","color":"7","lineweight":0.18,"current":true}
style.current {"name":"LIB_GRAS"}
text {"at":[71.75,79.69],"text":"LOCAL COMMERCIAL","height":1.5,"justify":"BL"}
style.current {"name":"LIB_GRAS"}
text {"at":[71.75,77.19],"text":"Plan de division – variante 1","height":0.95,"justify":"BL"}
style.current {"name":"LIB_REGULIER"}
text {"at":[71.75,75.44],"text":"Centre commercial Béatrice","height":0.7,"justify":"BL"}
style.current {"name":"LIB_REGULIER"}
text {"at":[71.75,74.315],"text":"Rue Auguste Hudier – 77330 Ozoir-la-Ferrière","height":0.7,"justify":"BL"}
line {"points":[[70.5,73.065],[102.5,73.065]]}
style.current {"name":"LIB_GRAS"}
text {"at":[71.75,71.44],"text":"MODE D'EMPLOI","height":0.75,"justify":"BL"}
style.current {"name":"LIB_REGULIER"}
text {"at":[71.75,69.815],"text":"1. Tracez au feutre la limite entre les deux lots,","height":0.5625,"justify":"ML"}
style.current {"name":"LIB_REGULIER"}
text {"at":[71.75,68.74],"text":"    ou annotez directement ce PDF sur votre téléphone.","height":0.5625,"justify":"ML"}
style.current {"name":"LIB_REGULIER"}
text {"at":[71.75,67.665],"text":"2. Écrivez A et B dans les deux parties.","height":0.5625,"justify":"ML"}
style.current {"name":"LIB_REGULIER"}
text {"at":[71.75,66.59],"text":"3. Renvoyez le plan : PDF annoté, ou photo prise à plat","height":0.5625,"justify":"ML"}
style.current {"name":"LIB_REGULIER"}
text {"at":[71.75,65.515],"text":"    avec les quatre coins du cadre visibles.","height":0.5625,"justify":"ML"}
style.current {"name":"LIB_REGULIER"}
text {"at":[71.75,64.24],"text":"Le tracé est relevé sur le quadrillage de 5 m ; les surfaces","height":0.5,"justify":"ML"}
style.current {"name":"LIB_REGULIER"}
text {"at":[71.75,63.265],"text":"exactes de chaque lot sont ensuite calculées dans CADCraft.","height":0.5,"justify":"ML"}
line {"points":[[70.5,61.99],[102.5,61.99]]}
style.current {"name":"LIB_GRAS"}
text {"at":[71.75,60.29],"text":"SURFACES DE RÉFÉRENCE (LOCAL ENTIER)","height":0.75,"justify":"BL"}
style.current {"name":"LIB_REGULIER"}
text {"at":[71.75,58.665],"text":"Plateau (P)","height":0.575,"justify":"ML"}
style.current {"name":"LIB_REGULIER"}
text {"at":[101.25,58.665],"text":"1 752,4 m²","height":0.575,"justify":"MR"}
style.current {"name":"LIB_REGULIER"}
text {"at":[71.75,57.515],"text":"Réserve (R)","height":0.575,"justify":"ML"}
style.current {"name":"LIB_REGULIER"}
text {"at":[101.25,57.515],"text":"569,0 m²","height":0.575,"justify":"MR"}
style.current {"name":"LIB_REGULIER"}
text {"at":[71.75,56.365],"text":"Locaux L1 à L12","height":0.575,"justify":"ML"}
style.current {"name":"LIB_REGULIER"}
text {"at":[101.25,56.365],"text":"106,1 m²","height":0.575,"justify":"MR"}
line {"points":[[71.5,55.79],[101.5,55.79]]}
style.current {"name":"LIB_GRAS"}
text {"at":[71.75,55.115],"text":"Total","height":0.65,"justify":"ML"}
style.current {"name":"LIB_GRAS"}
text {"at":[101.25,55.115],"text":"2 427,5 m²","height":0.65,"justify":"MR"}
style.current {"name":"LIB_REGULIER"}
text {"at":[71.75,53.965],"text":"Zones grisées « hors projet » non comprises.","height":0.475,"justify":"ML"}
line {"points":[[70.5,53.215],[102.5,53.215]]}
style.current {"name":"LIB_GRAS"}
text {"at":[71.75,51.465],"text":"RÉSULTAT DU DÉCOUPAGE","height":0.75,"justify":"BL"}
style.current {"name":"LIB_GRAS"}
text {"at":[71.75,49.34],"text":"Lot A","height":0.65,"justify":"BL"}
line {"points":[[75.5,49.19],[98.75,49.19]]}
style.current {"name":"LIB_REGULIER"}
text {"at":[101.25,49.34],"text":"m²","height":0.65,"justify":"BR"}
style.current {"name":"LIB_GRAS"}
text {"at":[71.75,47.34],"text":"Lot B","height":0.65,"justify":"BL"}
line {"points":[[75.5,47.19],[98.75,47.19]]}
style.current {"name":"LIB_REGULIER"}
text {"at":[101.25,47.34],"text":"m²","height":0.65,"justify":"BR"}
style.current {"name":"LIB_REGULIER"}
text {"at":[71.75,45.34],"text":"Observations","height":0.575,"justify":"BL"}
line {"points":[[77.5,45.19],[101.25,45.19]]}
line {"points":[[71.75,43.44],[101.25,43.44]]}
line {"points":[[70.5,42.34],[102.5,42.34]]}
style.current {"name":"LIB_GRAS"}
text {"at":[71.75,40.59],"text":"À PRÉVOIR POUR DEUX LOTS","height":0.75,"justify":"BL"}
style.current {"name":"LIB_REGULIER"}
text {"at":[71.75,39.015],"text":"• Une entrée en façade par lot (E1 et E2 existent).","height":0.525,"justify":"ML"}
style.current {"name":"LIB_REGULIER"}
text {"at":[71.75,37.99],"text":"• Une seule baie de livraison (réserve) : à partager","height":0.525,"justify":"ML"}
style.current {"name":"LIB_REGULIER"}
text {"at":[71.75,36.965],"text":"   ou à créer pour le second lot.","height":0.525,"justify":"ML"}
style.current {"name":"LIB_REGULIER"}
text {"at":[71.75,35.94],"text":"• Issues de secours propres à chaque lot (S1 à S3).","height":0.525,"justify":"ML"}
style.current {"name":"LIB_REGULIER"}
text {"at":[71.75,34.915],"text":"• Paroi séparative coupe-feu, compteurs, sanitaires et","height":0.525,"justify":"ML"}
style.current {"name":"LIB_REGULIER"}
text {"at":[71.75,33.89],"text":"   chauffage distincts (à valider par un bureau de contrôle).","height":0.525,"justify":"ML"}
line {"points":[[70.5,32.49],[102.5,32.49]]}
style.current {"name":"LIB_GRAS"}
text {"at":[71.75,30.74],"text":"LÉGENDE","height":0.75,"justify":"BL"}
layer.current {"name":"TEINTE_HORS_PROJET"}
solid {"points":[[71.75,28.54],[74.0,28.54],[71.75,29.54],[74.0,29.54]]}
layer.current {"name":"CARTOUCHE"}
pline {"vertices":[[71.75,28.54],[74.0,28.54],[74.0,29.54],[71.75,29.54]],"closed":true}
style.current {"name":"LIB_REGULIER"}
text {"at":[74.75,29.04],"text":"Hors projet, non compris","height":0.55,"justify":"ML"}
layer.current {"name":"QUADRILLAGE_5M"}
line {"points":[[71.75,27.465],[74.0,27.465]]}
line {"points":[[72.875,26.965],[72.875,27.965]]}
layer.current {"name":"CARTOUCHE"}
style.current {"name":"LIB_REGULIER"}
text {"at":[74.75,27.465],"text":"Quadrillage 5 m : colonnes A à M, lignes 1 à 11","height":0.55,"justify":"ML"}
style.current {"name":"LIB_GRAS"}
text {"at":[71.75,25.89],"text":"E1 E2","height":0.55,"justify":"ML"}
style.current {"name":"LIB_REGULIER"}
text {"at":[74.75,25.89],"text":"Entrées en façade","height":0.55,"justify":"ML"}
style.current {"name":"LIB_GRAS"}
text {"at":[71.75,24.59],"text":"S1 S2 S3","height":0.55,"justify":"ML"}
style.current {"name":"LIB_REGULIER"}
text {"at":[77.0,24.59],"text":"Issues de secours (plan d'origine)","height":0.55,"justify":"ML"}
style.current {"name":"LIB_GRAS"}
text {"at":[71.75,20.94],"text":"Échelle 1:250 – format A3","height":0.6,"justify":"BL"}
solid {"points":[[71.75,18.19],[73.75,18.19],[71.75,18.815],[73.75,18.815]]}
solid {"points":[[75.75,18.19],[77.75,18.19],[75.75,18.815],[77.75,18.815]]}
solid {"points":[[79.75,18.19],[81.75,18.19],[79.75,18.815],[81.75,18.815]]}
pline {"vertices":[[71.75,18.19],[81.75,18.19],[81.75,18.815],[71.75,18.815]],"closed":true}
style.current {"name":"LIB_REGULIER"}
text {"at":[71.75,19.24],"text":"0","height":0.475,"justify":"BC"}
style.current {"name":"LIB_REGULIER"}
text {"at":[73.75,19.24],"text":"2","height":0.475,"justify":"BC"}
style.current {"name":"LIB_REGULIER"}
text {"at":[75.75,19.24],"text":"4","height":0.475,"justify":"BC"}
style.current {"name":"LIB_REGULIER"}
text {"at":[77.75,19.24],"text":"6","height":0.475,"justify":"BC"}
style.current {"name":"LIB_REGULIER"}
text {"at":[79.75,19.24],"text":"8","height":0.475,"justify":"BC"}
style.current {"name":"LIB_REGULIER"}
text {"at":[81.75,19.24],"text":"10 m","height":0.475,"justify":"BC"}
style.current {"name":"LIB_REGULIER"}
text {"at":[101.25,20.94],"text":"Indice A – 16/12/2026","height":0.55,"justify":"BR"}
style.current {"name":"LIB_REGULIER"}
text {"at":[101.25,19.24],"text":"Document indicatif, sans relevé sur site","height":0.45,"justify":"BR"}
# 6. Exports : variante 1, variante 2 (seul le titre change), puis DWG générique
layer.current {"name":"SEPARATION_LOTS"}
purge {"type":"all"}
units {"insunits":6}
zoom {"mode":"extents"}
exportpdf {"path":"@SORTIE@/Plan_a_dessiner_variante_1.pdf","paper":"A3","landscape":true,"fit":false,"scale":4,"center":true,"plotArea":"window","window":[[2.5,13.94],[102.5,83.19]],"lineweights":true}
plot {"path":"@SORTIE@/apercu_plan_a_dessiner.png","device":"CADCraft PNG","paper":"A3","landscape":true,"fit":false,"scale":4,"center":true,"plotArea":"window","window":[[2.5,13.94],[102.5,83.19]],"lineweights":true}
select {"window":[[74.25,77.39],[81.75,77.74]],"crossing":true}
erase {}
layer.current {"name":"CARTOUCHE"}
style.current {"name":"LIB_GRAS"}
text {"at":[71.75,77.19],"text":"Plan de division – variante 2","height":0.95,"justify":"BL"}
layer.current {"name":"SEPARATION_LOTS"}
exportpdf {"path":"@SORTIE@/Plan_a_dessiner_variante_2.pdf","paper":"A3","landscape":true,"fit":false,"scale":4,"center":true,"plotArea":"window","window":[[2.5,13.94],[102.5,83.19]],"lineweights":true}
select {"window":[[74.25,77.39],[81.75,77.74]],"crossing":true}
erase {}
layer.current {"name":"CARTOUCHE"}
style.current {"name":"LIB_GRAS"}
text {"at":[71.75,77.19],"text":"Plan de division – variante …","height":0.95,"justify":"BL"}
layer.current {"name":"SEPARATION_LOTS"}
saveas {"path":"@SORTIE@/Plan_a_dessiner.dwg","version":2018,"portableFonts":true}
COMMANDES
"$C" "${ARGS[@]}"
rm -f "$OUT/Plan_a_dessiner.bak"
