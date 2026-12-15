#!/usr/bin/env bash
# Relevé des surfaces du Franprix Ozoir (magasin 8206) avec CADCraft uniquement.
# Part du plan produit par construire_plan_cadcraft.sh et y ajoute, sur des calques SURFACES_* :
#  - le contour fermé de chaque pièce (copie des polylignes rouges qui délimitent les pièces sur le plan,
#    plus le local plonge et le local four relevés sur les faces de leurs murs) ;
#  - un remplissage par catégorie et une étiquette « CADCraft : surface », posée à la suite de la
#    surface écrite sur le plan (nom + surface pour les zones que le plan ne chiffre pas) ;
#  - un tableau des surfaces dont les sommes et les écarts sont calculés par les formules du tableau CADCraft,
#    exporté aussi en CSV par CADCraft (commande TABLEEXPORT).
# Les surfaces du tableau sont celles que la commande AREA de CADCraft renvoie pour chaque contour
# (elles s'affichent aussi dans la sortie de ce script, une ligne JSON par pièce).
# Usage : ./construire_surfaces_cadcraft.sh <Franprix_Ozoir_8206_plan.dwg> <dossier_sortie> [chemin/cadcraft-cli]
# Testé avec CADCraft 0.21.0 (cadcraft-cli 0.21.0, build 8c0f7658).
set -euo pipefail
IN="$(realpath "$1")"; OUT="$(realpath "$2")"; C="${3:-cadcraft-cli}"
NOM="Franprix_Ozoir_8206_surfaces"
ARGS=(run "$IN")
while IFS= read -r ligne; do
  case "$ligne" in ''|\#*) continue ;; esac
  ARGS+=(--cmd "$ligne")
done <<'COMMANDES'
layer.new {"name":"SURFACES_CONTOURS","color":"2","lineweight":0.35}
layer.new {"name":"SURFACES_REMPLISSAGES","color":"4"}
layer.set {"name":"SURFACES_REMPLISSAGES","transparency":75}
layer.new {"name":"SURFACES_TEXTES","color":"2"}
layer.new {"name":"SURFACES_TABLEAU","color":"2"}
# Surface de vente : copie fermée de la polyligne rouge 602 (plan : 1752 m²)
layer.current {"name":"SURFACES_CONTOURS"}
copy {"handles":["602"],"delta":[0,0]}
laymch {"handles":["{last}"],"layer":"SURFACES_CONTOURS"}
pedit {"handle":"{last}","option":"close"}
area {"handle":"{last}"}
layer.current {"name":"SURFACES_REMPLISSAGES"}
hatch {"handles":["{last}"],"pattern":"SOLID"}
properties.set {"handles":["{last}"],"color":"3"}
draworder {"handles":["{last}"],"order":"back"}
# RESERVE 02 : copie fermée de la polyligne rouge 601 (plan : 426.7 m²)
layer.current {"name":"SURFACES_CONTOURS"}
copy {"handles":["601"],"delta":[0,0]}
laymch {"handles":["{last}"],"layer":"SURFACES_CONTOURS"}
pedit {"handle":"{last}","option":"close"}
area {"handle":"{last}"}
layer.current {"name":"SURFACES_REMPLISSAGES"}
hatch {"handles":["{last}"],"pattern":"SOLID"}
properties.set {"handles":["{last}"],"color":"4"}
draworder {"handles":["{last}"],"order":"back"}
# RESERVE 03 : copie fermée de la polyligne rouge 603 (plan : 22.1 m²)
layer.current {"name":"SURFACES_CONTOURS"}
copy {"handles":["603"],"delta":[0,0]}
laymch {"handles":["{last}"],"layer":"SURFACES_CONTOURS"}
pedit {"handle":"{last}","option":"close"}
area {"handle":"{last}"}
layer.current {"name":"SURFACES_REMPLISSAGES"}
hatch {"handles":["{last}"],"pattern":"SOLID"}
properties.set {"handles":["{last}"],"color":"4"}
draworder {"handles":["{last}"],"order":"back"}
# Chambre froide 03 : copie fermée de la polyligne rouge 5F9 (plan : 21.4 m²)
layer.current {"name":"SURFACES_CONTOURS"}
copy {"handles":["5F9"],"delta":[0,0]}
laymch {"handles":["{last}"],"layer":"SURFACES_CONTOURS"}
pedit {"handle":"{last}","option":"close"}
area {"handle":"{last}"}
layer.current {"name":"SURFACES_REMPLISSAGES"}
hatch {"handles":["{last}"],"pattern":"SOLID"}
properties.set {"handles":["{last}"],"color":"4"}
draworder {"handles":["{last}"],"order":"back"}
# Laboratoire : copie fermée de la polyligne rouge 5F2 (plan : 20.6 m²)
layer.current {"name":"SURFACES_CONTOURS"}
copy {"handles":["5F2"],"delta":[0,0]}
laymch {"handles":["{last}"],"layer":"SURFACES_CONTOURS"}
pedit {"handle":"{last}","option":"close"}
area {"handle":"{last}"}
layer.current {"name":"SURFACES_REMPLISSAGES"}
hatch {"handles":["{last}"],"pattern":"SOLID"}
properties.set {"handles":["{last}"],"color":"4"}
draworder {"handles":["{last}"],"order":"back"}
# RESERVE 01 : copie fermée de la polyligne rouge 5F6 (plan : 19.9 m²)
layer.current {"name":"SURFACES_CONTOURS"}
copy {"handles":["5F6"],"delta":[0,0]}
laymch {"handles":["{last}"],"layer":"SURFACES_CONTOURS"}
pedit {"handle":"{last}","option":"close"}
area {"handle":"{last}"}
layer.current {"name":"SURFACES_REMPLISSAGES"}
hatch {"handles":["{last}"],"pattern":"SOLID"}
properties.set {"handles":["{last}"],"color":"4"}
draworder {"handles":["{last}"],"order":"back"}
# Chaufferie : copie fermée de la polyligne rouge 5FF (plan : 19.7 m²)
layer.current {"name":"SURFACES_CONTOURS"}
copy {"handles":["5FF"],"delta":[0,0]}
laymch {"handles":["{last}"],"layer":"SURFACES_CONTOURS"}
pedit {"handle":"{last}","option":"close"}
area {"handle":"{last}"}
layer.current {"name":"SURFACES_REMPLISSAGES"}
hatch {"handles":["{last}"],"pattern":"SOLID"}
properties.set {"handles":["{last}"],"color":"4"}
draworder {"handles":["{last}"],"order":"back"}
# Chambre froide Matières premières : copie fermée de la polyligne rouge 5F5 (plan : 16.9 m²)
layer.current {"name":"SURFACES_CONTOURS"}
copy {"handles":["5F5"],"delta":[0,0]}
laymch {"handles":["{last}"],"layer":"SURFACES_CONTOURS"}
pedit {"handle":"{last}","option":"close"}
area {"handle":"{last}"}
layer.current {"name":"SURFACES_REMPLISSAGES"}
hatch {"handles":["{last}"],"pattern":"SOLID"}
properties.set {"handles":["{last}"],"color":"4"}
draworder {"handles":["{last}"],"order":"back"}
# Chambre froide Produit fini : copie fermée de la polyligne rouge 5F0 (plan : 16.6 m²)
layer.current {"name":"SURFACES_CONTOURS"}
copy {"handles":["5F0"],"delta":[0,0]}
laymch {"handles":["{last}"],"layer":"SURFACES_CONTOURS"}
pedit {"handle":"{last}","option":"close"}
area {"handle":"{last}"}
layer.current {"name":"SURFACES_REMPLISSAGES"}
hatch {"handles":["{last}"],"pattern":"SOLID"}
properties.set {"handles":["{last}"],"color":"4"}
draworder {"handles":["{last}"],"order":"back"}
# Local compactage : copie fermée de la polyligne rouge 5FE (plan : 12.8 m²)
layer.current {"name":"SURFACES_CONTOURS"}
copy {"handles":["5FE"],"delta":[0,0]}
laymch {"handles":["{last}"],"layer":"SURFACES_CONTOURS"}
pedit {"handle":"{last}","option":"close"}
area {"handle":"{last}"}
layer.current {"name":"SURFACES_REMPLISSAGES"}
hatch {"handles":["{last}"],"pattern":"SOLID"}
properties.set {"handles":["{last}"],"color":"4"}
draworder {"handles":["{last}"],"order":"back"}
# Chambre froide 01 : copie fermée de la polyligne rouge 5F7 (plan : 11.8 m²)
layer.current {"name":"SURFACES_CONTOURS"}
copy {"handles":["5F7"],"delta":[0,0]}
laymch {"handles":["{last}"],"layer":"SURFACES_CONTOURS"}
pedit {"handle":"{last}","option":"close"}
area {"handle":"{last}"}
layer.current {"name":"SURFACES_REMPLISSAGES"}
hatch {"handles":["{last}"],"pattern":"SOLID"}
properties.set {"handles":["{last}"],"color":"4"}
draworder {"handles":["{last}"],"order":"back"}
# Chambre froide 02 : copie fermée de la polyligne rouge 5F8 (plan : 8.7 m²)
layer.current {"name":"SURFACES_CONTOURS"}
copy {"handles":["5F8"],"delta":[0,0]}
laymch {"handles":["{last}"],"layer":"SURFACES_CONTOURS"}
pedit {"handle":"{last}","option":"close"}
area {"handle":"{last}"}
layer.current {"name":"SURFACES_REMPLISSAGES"}
hatch {"handles":["{last}"],"pattern":"SOLID"}
properties.set {"handles":["{last}"],"color":"4"}
draworder {"handles":["{last}"],"order":"back"}
# DGT (bas) : copie fermée de la polyligne rouge 600 (plan : 8.4 m²)
layer.current {"name":"SURFACES_CONTOURS"}
copy {"handles":["600"],"delta":[0,0]}
laymch {"handles":["{last}"],"layer":"SURFACES_CONTOURS"}
pedit {"handle":"{last}","option":"close"}
area {"handle":"{last}"}
layer.current {"name":"SURFACES_REMPLISSAGES"}
hatch {"handles":["{last}"],"pattern":"SOLID"}
properties.set {"handles":["{last}"],"color":"4"}
draworder {"handles":["{last}"],"order":"back"}
# Bureau RDC : copie fermée de la polyligne rouge 5EE (plan : 8.3 m²)
layer.current {"name":"SURFACES_CONTOURS"}
copy {"handles":["5EE"],"delta":[0,0]}
laymch {"handles":["{last}"],"layer":"SURFACES_CONTOURS"}
pedit {"handle":"{last}","option":"close"}
area {"handle":"{last}"}
layer.current {"name":"SURFACES_REMPLISSAGES"}
hatch {"handles":["{last}"],"pattern":"SOLID"}
properties.set {"handles":["{last}"],"color":"4"}
draworder {"handles":["{last}"],"order":"back"}
# DGT (haut) : copie fermée de la polyligne rouge 5F4 (plan : 7.6 m²)
layer.current {"name":"SURFACES_CONTOURS"}
copy {"handles":["5F4"],"delta":[0,0]}
laymch {"handles":["{last}"],"layer":"SURFACES_CONTOURS"}
pedit {"handle":"{last}","option":"close"}
area {"handle":"{last}"}
layer.current {"name":"SURFACES_REMPLISSAGES"}
hatch {"handles":["{last}"],"pattern":"SOLID"}
properties.set {"handles":["{last}"],"color":"4"}
draworder {"handles":["{last}"],"order":"back"}
# Vestiaires femmes : copie fermée de la polyligne rouge 5FB (plan : 7.3 m²)
layer.current {"name":"SURFACES_CONTOURS"}
copy {"handles":["5FB"],"delta":[0,0]}
laymch {"handles":["{last}"],"layer":"SURFACES_CONTOURS"}
pedit {"handle":"{last}","option":"close"}
area {"handle":"{last}"}
layer.current {"name":"SURFACES_REMPLISSAGES"}
hatch {"handles":["{last}"],"pattern":"SOLID"}
properties.set {"handles":["{last}"],"color":"4"}
draworder {"handles":["{last}"],"order":"back"}
# Vestiaires hommes : copie fermée de la polyligne rouge 5FA (plan : 7.2 m²)
layer.current {"name":"SURFACES_CONTOURS"}
copy {"handles":["5FA"],"delta":[0,0]}
laymch {"handles":["{last}"],"layer":"SURFACES_CONTOURS"}
pedit {"handle":"{last}","option":"close"}
area {"handle":"{last}"}
layer.current {"name":"SURFACES_REMPLISSAGES"}
hatch {"handles":["{last}"],"pattern":"SOLID"}
properties.set {"handles":["{last}"],"color":"4"}
draworder {"handles":["{last}"],"order":"back"}
# Sanitaires 01 : copie fermée de la polyligne rouge 5FC (plan : 6.9 m²)
layer.current {"name":"SURFACES_CONTOURS"}
copy {"handles":["5FC"],"delta":[0,0]}
laymch {"handles":["{last}"],"layer":"SURFACES_CONTOURS"}
pedit {"handle":"{last}","option":"close"}
area {"handle":"{last}"}
layer.current {"name":"SURFACES_REMPLISSAGES"}
hatch {"handles":["{last}"],"pattern":"SOLID"}
properties.set {"handles":["{last}"],"color":"4"}
draworder {"handles":["{last}"],"order":"back"}
# Sanitaires 02 : copie fermée de la polyligne rouge 5FD (plan : 6.9 m²)
layer.current {"name":"SURFACES_CONTOURS"}
copy {"handles":["5FD"],"delta":[0,0]}
laymch {"handles":["{last}"],"layer":"SURFACES_CONTOURS"}
pedit {"handle":"{last}","option":"close"}
area {"handle":"{last}"}
layer.current {"name":"SURFACES_REMPLISSAGES"}
hatch {"handles":["{last}"],"pattern":"SOLID"}
properties.set {"handles":["{last}"],"color":"4"}
draworder {"handles":["{last}"],"order":"back"}
# SAS transfert de fonds : copie fermée de la polyligne rouge 5ED (plan : 3.5 m²)
layer.current {"name":"SURFACES_CONTOURS"}
copy {"handles":["5ED"],"delta":[0,0]}
laymch {"handles":["{last}"],"layer":"SURFACES_CONTOURS"}
pedit {"handle":"{last}","option":"close"}
area {"handle":"{last}"}
layer.current {"name":"SURFACES_REMPLISSAGES"}
hatch {"handles":["{last}"],"pattern":"SOLID"}
properties.set {"handles":["{last}"],"color":"4"}
draworder {"handles":["{last}"],"order":"back"}
# Local TGBT (non visité) : copie fermée de la polyligne rouge 5DD (plan : 2.3 m²)
layer.current {"name":"SURFACES_CONTOURS"}
copy {"handles":["5DD"],"delta":[0,0]}
laymch {"handles":["{last}"],"layer":"SURFACES_CONTOURS"}
pedit {"handle":"{last}","option":"close"}
area {"handle":"{last}"}
layer.current {"name":"SURFACES_REMPLISSAGES"}
hatch {"handles":["{last}"],"pattern":"SOLID"}
properties.set {"handles":["{last}"],"color":"4"}
draworder {"handles":["{last}"],"order":"back"}
# SUIF : copie fermée de la polyligne rouge 5F3 (plan : 2.3 m²)
layer.current {"name":"SURFACES_CONTOURS"}
copy {"handles":["5F3"],"delta":[0,0]}
laymch {"handles":["{last}"],"layer":"SURFACES_CONTOURS"}
pedit {"handle":"{last}","option":"close"}
area {"handle":"{last}"}
layer.current {"name":"SURFACES_REMPLISSAGES"}
hatch {"handles":["{last}"],"pattern":"SOLID"}
properties.set {"handles":["{last}"],"color":"4"}
draworder {"handles":["{last}"],"order":"back"}
# Local : copie fermée de la polyligne rouge 5F1 (plan : 1.9 m²)
layer.current {"name":"SURFACES_CONTOURS"}
copy {"handles":["5F1"],"delta":[0,0]}
laymch {"handles":["{last}"],"layer":"SURFACES_CONTOURS"}
pedit {"handle":"{last}","option":"close"}
area {"handle":"{last}"}
layer.current {"name":"SURFACES_REMPLISSAGES"}
hatch {"handles":["{last}"],"pattern":"SOLID"}
properties.set {"handles":["{last}"],"color":"4"}
draworder {"handles":["{last}"],"order":"back"}
# Tableau divisionnaire : copie fermée de la polyligne rouge 604 (plan : 0.3 m²)
layer.current {"name":"SURFACES_CONTOURS"}
copy {"handles":["604"],"delta":[0,0]}
laymch {"handles":["{last}"],"layer":"SURFACES_CONTOURS"}
pedit {"handle":"{last}","option":"close"}
area {"handle":"{last}"}
layer.current {"name":"SURFACES_REMPLISSAGES"}
hatch {"handles":["{last}"],"pattern":"SOLID"}
properties.set {"handles":["{last}"],"color":"4"}
draworder {"handles":["{last}"],"order":"back"}
# Accès salle machine sous-sol : copie fermée de la polyligne rouge 5EF
layer.current {"name":"SURFACES_CONTOURS"}
copy {"handles":["5EF"],"delta":[0,0]}
laymch {"handles":["{last}"],"layer":"SURFACES_CONTOURS"}
pedit {"handle":"{last}","option":"close"}
area {"handle":"{last}"}
layer.current {"name":"SURFACES_REMPLISSAGES"}
hatch {"handles":["{last}"],"pattern":"SOLID"}
properties.set {"handles":["{last}"],"color":"30"}
draworder {"handles":["{last}"],"order":"back"}
# Surface hors projet (haut) : copie fermée de la polyligne rouge 5BD
layer.current {"name":"SURFACES_CONTOURS"}
copy {"handles":["5BD"],"delta":[0,0]}
laymch {"handles":["{last}"],"layer":"SURFACES_CONTOURS"}
pedit {"handle":"{last}","option":"close"}
area {"handle":"{last}"}
layer.current {"name":"SURFACES_REMPLISSAGES"}
hatch {"handles":["{last}"],"pattern":"SOLID"}
properties.set {"handles":["{last}"],"color":"8"}
draworder {"handles":["{last}"],"order":"back"}
# Surface hors projet (gauche, haut) : copie fermée de la polyligne rouge 5E4
layer.current {"name":"SURFACES_CONTOURS"}
copy {"handles":["5E4"],"delta":[0,0]}
laymch {"handles":["{last}"],"layer":"SURFACES_CONTOURS"}
pedit {"handle":"{last}","option":"close"}
area {"handle":"{last}"}
layer.current {"name":"SURFACES_REMPLISSAGES"}
hatch {"handles":["{last}"],"pattern":"SOLID"}
properties.set {"handles":["{last}"],"color":"8"}
draworder {"handles":["{last}"],"order":"back"}
# Surface hors projet (gauche, bas) : copie fermée de la polyligne rouge 5EC
layer.current {"name":"SURFACES_CONTOURS"}
copy {"handles":["5EC"],"delta":[0,0]}
laymch {"handles":["{last}"],"layer":"SURFACES_CONTOURS"}
pedit {"handle":"{last}","option":"close"}
area {"handle":"{last}"}
layer.current {"name":"SURFACES_REMPLISSAGES"}
hatch {"handles":["{last}"],"pattern":"SOLID"}
properties.set {"handles":["{last}"],"color":"8"}
draworder {"handles":["{last}"],"order":"back"}
# Local plonge (dans RESERVE 02) : contour relevé sur les faces intérieures des murs
layer.current {"name":"SURFACES_CONTOURS"}
pline {"vertices":[[46.0984,35.5128],[48.8159,35.5128],[48.8159,36.6226],[46.0984,36.6226]],"closed":true}
area {"handle":"{last}"}
layer.current {"name":"SURFACES_REMPLISSAGES"}
hatch {"handles":["{last}"],"pattern":"SOLID"}
properties.set {"handles":["{last}"],"color":"6"}
draworder {"handles":["{last}"],"order":"back"}
# Local four (dans RESERVE 02) : contour relevé sur les faces intérieures des murs
layer.current {"name":"SURFACES_CONTOURS"}
pline {"vertices":[[46.2549,33.6632],[48.8159,33.6632],[48.8159,35.4417],[46.0984,35.4417],[46.0984,33.9335],[46.2549,33.9335]],"closed":true}
area {"handle":"{last}"}
layer.current {"name":"SURFACES_REMPLISSAGES"}
hatch {"handles":["{last}"],"pattern":"SOLID"}
properties.set {"handles":["{last}"],"color":"6"}
draworder {"handles":["{last}"],"order":"back"}
# Étiquettes : surface mesurée par CADCraft, à la suite de la surface écrite sur le plan
layer.current {"name":"SURFACES_TEXTES"}
mtext {"at":[28.328,56.786],"text":"Surface de vente\\PCADCraft : 1752.37 m²","height":1.0,"width":20.00,"attach":5,"rotation":0}
mtext {"at":[53.067,42.100],"text":"CADCraft : 426.55 m²","height":0.2,"width":5.00,"attach":1,"rotation":270}
mtext {"at":[47.362,31.529],"text":"CADCraft : 22.16 m²","height":0.2,"width":5.00,"attach":1,"rotation":270}
mtext {"at":[60.963,42.584],"text":"CADCraft : 21.37 m²","height":0.2,"width":5.00,"attach":1,"rotation":270}
mtext {"at":[48.799,64.196],"text":"CADCraft : 20.56 m²","height":0.2,"width":5.00,"attach":1,"rotation":270}
mtext {"at":[56.766,58.548],"text":"CADCraft : 19.95 m²","height":0.2,"width":5.00,"attach":1,"rotation":270}
mtext {"at":[63.667,24.614],"text":"CADCraft : 19.68 m²","height":0.2,"width":5.00,"attach":1,"rotation":270}
mtext {"at":[48.969,59.501],"text":"CADCraft : 16.97 m²","height":0.2,"width":5.00,"attach":1,"rotation":270}
mtext {"at":[49.382,67.497],"text":"CADCraft :\\P16.67 m²","height":0.2,"width":3.00,"attach":1,"rotation":270}
mtext {"at":[63.041,27.915],"text":"CADCraft :\\P12.78 m²","height":0.2,"width":3.00,"attach":1,"rotation":270}
mtext {"at":[58.317,52.942],"text":"CADCraft :\\P11.78 m²","height":0.2,"width":3.00,"attach":1,"rotation":270}
mtext {"at":[59.270,48.019],"text":"CADCraft : 8.68 m²","height":0.2,"width":5.00,"attach":1,"rotation":270}
mtext {"at":[46.849,38.572],"text":"CADCraft :\\P8.35 m²","height":0.19,"width":3.00,"attach":1,"rotation":270}
mtext {"at":[13.129,45.800],"text":"CADCraft :\\P8.26 m²","height":0.2,"width":3.00,"attach":1,"rotation":270}
mtext {"at":[46.622,59.003],"text":"CADCraft : 7.66 m²","height":0.2,"width":5.00,"attach":1,"rotation":270}
mtext {"at":[62.287,34.332],"text":"CADCraft :\\P7.26 m²","height":0.18,"width":3.00,"attach":1,"rotation":270}
mtext {"at":[62.287,36.480],"text":"CADCraft :\\P7.18 m²","height":0.18,"width":3.00,"attach":1,"rotation":270}
mtext {"at":[62.329,32.497],"text":"CADCraft :\\P6.94 m²","height":0.2,"width":3.00,"attach":1,"rotation":270}
mtext {"at":[62.329,30.391],"text":"CADCraft :\\P6.86 m²","height":0.2,"width":3.00,"attach":1,"rotation":270}
mtext {"at":[8.875,45.359],"text":"CADCraft : 3.49 m²","height":0.15,"width":4.00,"attach":1,"rotation":270}
mtext {"at":[11.408,25.568],"text":"CADCraft :\\P2.34 m²","height":0.19,"width":3.00,"attach":1,"rotation":270}
mtext {"at":[48.343,56.172],"text":"CADCraft :\\P2.34 m²","height":0.15,"width":3.00,"attach":1,"rotation":270}
mtext {"at":[50.805,62.304],"text":"CADCraft :\\P1.90 m²","height":0.2,"width":3.00,"attach":1,"rotation":270}
mtext {"at":[48.200,42.371],"text":"CADCraft : 0.25 m²","height":0.12,"width":4.00,"attach":1,"rotation":270}
mtext {"at":[46.682,68.430],"text":"CADCraft\\P3.04 m²","height":0.12,"width":1.00,"attach":5,"rotation":0}
mtext {"at":[50.854,81.476],"text":"Surface hors projet\\PCADCraft : 392.32 m²","height":0.5,"width":15.00,"attach":5,"rotation":0}
mtext {"at":[11.480,43.140],"text":"Surface hors projet\\PCADCraft : 37.77 m²","height":0.3,"width":6.00,"attach":1,"rotation":270}
mtext {"at":[11.480,31.600],"text":"Surface hors projet\\PCADCraft : 36.86 m²","height":0.3,"width":6.00,"attach":1,"rotation":270}
mtext {"at":[47.800,35.690],"text":"CADCraft : 3.02 m²","height":0.12,"width":3.00,"attach":5,"rotation":0}
mtext {"at":[47.950,34.150],"text":"CADCraft : 4.79 m²","height":0.12,"width":3.00,"attach":5,"rotation":0}
# Tableau des surfaces : sommes et écarts calculés par les formules du tableau CADCraft
layer.current {"name":"SURFACES_TABLEAU"}
tablestyle {"name":"SURFACES","textHeight":0.3,"margin":0.1,"current":true}
tablestyle.cellstyle {"style":"SURFACES","name":"Title","textHeight":0.35,"align":"MC"}
tablestyle.cellstyle {"style":"SURFACES","name":"Header","align":"ML"}
tablestyle.cellstyle {"style":"SURFACES","name":"Data","align":"MR"}
table {"at": [72, 96.7], "rows": 33, "cols": 3, "rowHeight": 0.6, "colWidth": 3.9, "title": "Surfaces des pièces - Franprix Ozoir 8206 (mesures CADCraft)", "header": ["Plan (m²)", "CADCraft (m²)", "Écart (m²)"], "cells": [["1752", "1752.37", ""], ["426.7", "426.55", ""], ["22.1", "22.16", ""], ["21.4", "21.37", ""], ["20.6", "20.56", ""], ["19.9", "19.95", ""], ["19.7", "19.68", ""], ["16.9", "16.97", ""], ["16.6", "16.67", ""], ["12.8", "12.78", ""], ["11.8", "11.78", ""], ["8.7", "8.68", ""], ["8.4", "8.35", ""], ["8.3", "8.26", ""], ["7.6", "7.66", ""], ["7.3", "7.26", ""], ["7.2", "7.18", ""], ["6.9", "6.94", ""], ["6.9", "6.86", ""], ["3.5", "3.49", ""], ["2.3", "2.34", ""], ["2.3", "2.34", ""], ["1.9", "1.90", ""], ["0.3", "0.25", ""], ["", "", ""], ["", "", ""], ["-", "3.04", ""], ["-", "3.02", ""], ["-", "4.79", ""], ["-", "392.32", ""], ["-", "37.77", ""], ["-", "36.86", ""], ["-", "", ""]]}
table.insertcol {"handle":"{last}","col":0,"width":12.5}
table.unmerge {"handle":"{last}","row":0,"col":1}
table.merge {"handle":"{last}","row":0,"col":0,"rows":1,"cols":4}
table.set {"handle":"{last}","row":0,"col":0,"text":"Surfaces des pièces - Franprix Ozoir 8206 (mesures CADCraft)"}
table.set {"handle":"{last}","row":1,"col":0,"text":"Pièce"}
table.set {"handle":"{last}","row":2,"col":0,"text":"Surface de vente"}
table.set {"handle":"{last}","row":3,"col":0,"text":"RESERVE 02"}
table.set {"handle":"{last}","row":4,"col":0,"text":"RESERVE 03"}
table.set {"handle":"{last}","row":5,"col":0,"text":"Chambre froide 03"}
table.set {"handle":"{last}","row":6,"col":0,"text":"Laboratoire"}
table.set {"handle":"{last}","row":7,"col":0,"text":"RESERVE 01"}
table.set {"handle":"{last}","row":8,"col":0,"text":"Chaufferie"}
table.set {"handle":"{last}","row":9,"col":0,"text":"Chambre froide Matières premières"}
table.set {"handle":"{last}","row":10,"col":0,"text":"Chambre froide Produit fini"}
table.set {"handle":"{last}","row":11,"col":0,"text":"Local compactage"}
table.set {"handle":"{last}","row":12,"col":0,"text":"Chambre froide 01"}
table.set {"handle":"{last}","row":13,"col":0,"text":"Chambre froide 02"}
table.set {"handle":"{last}","row":14,"col":0,"text":"DGT (bas)"}
table.set {"handle":"{last}","row":15,"col":0,"text":"Bureau RDC"}
table.set {"handle":"{last}","row":16,"col":0,"text":"DGT (haut)"}
table.set {"handle":"{last}","row":17,"col":0,"text":"Vestiaires femmes"}
table.set {"handle":"{last}","row":18,"col":0,"text":"Vestiaires hommes"}
table.set {"handle":"{last}","row":19,"col":0,"text":"Sanitaires 01"}
table.set {"handle":"{last}","row":20,"col":0,"text":"Sanitaires 02"}
table.set {"handle":"{last}","row":21,"col":0,"text":"SAS transfert de fonds"}
table.set {"handle":"{last}","row":22,"col":0,"text":"Local TGBT (non visité)"}
table.set {"handle":"{last}","row":23,"col":0,"text":"SUIF"}
table.set {"handle":"{last}","row":24,"col":0,"text":"Local"}
table.set {"handle":"{last}","row":25,"col":0,"text":"Tableau divisionnaire"}
table.set {"handle":"{last}","row":26,"col":0,"text":"Sous-total locaux annexes (23)"}
table.set {"handle":"{last}","row":27,"col":0,"text":"TOTAL magasin (vente + annexes)"}
table.set {"handle":"{last}","row":28,"col":0,"text":"Accès salle machine sous-sol (non chiffré)"}
table.set {"handle":"{last}","row":29,"col":0,"text":"Local plonge (déjà compté dans RESERVE 02)"}
table.set {"handle":"{last}","row":30,"col":0,"text":"Local four (déjà compté dans RESERVE 02)"}
table.set {"handle":"{last}","row":31,"col":0,"text":"Surface hors projet (haut)"}
table.set {"handle":"{last}","row":32,"col":0,"text":"Surface hors projet (gauche, haut)"}
table.set {"handle":"{last}","row":33,"col":0,"text":"Surface hors projet (gauche, bas)"}
table.set {"handle":"{last}","row":34,"col":0,"text":"Total surfaces hors projet (3)"}
table.cellstyle {"handle":"{last}","style":"Title","row":1,"col":0}
table.cellstyle {"handle":"{last}","style":"Title","row":1,"col":1}
table.cellstyle {"handle":"{last}","style":"Title","row":1,"col":2}
table.cellstyle {"handle":"{last}","style":"Title","row":1,"col":3}
table.cellstyle {"handle":"{last}","style":"Header","row":2,"col":0}
table.cellstyle {"handle":"{last}","style":"Header","row":3,"col":0}
table.cellstyle {"handle":"{last}","style":"Header","row":4,"col":0}
table.cellstyle {"handle":"{last}","style":"Header","row":5,"col":0}
table.cellstyle {"handle":"{last}","style":"Header","row":6,"col":0}
table.cellstyle {"handle":"{last}","style":"Header","row":7,"col":0}
table.cellstyle {"handle":"{last}","style":"Header","row":8,"col":0}
table.cellstyle {"handle":"{last}","style":"Header","row":9,"col":0}
table.cellstyle {"handle":"{last}","style":"Header","row":10,"col":0}
table.cellstyle {"handle":"{last}","style":"Header","row":11,"col":0}
table.cellstyle {"handle":"{last}","style":"Header","row":12,"col":0}
table.cellstyle {"handle":"{last}","style":"Header","row":13,"col":0}
table.cellstyle {"handle":"{last}","style":"Header","row":14,"col":0}
table.cellstyle {"handle":"{last}","style":"Header","row":15,"col":0}
table.cellstyle {"handle":"{last}","style":"Header","row":16,"col":0}
table.cellstyle {"handle":"{last}","style":"Header","row":17,"col":0}
table.cellstyle {"handle":"{last}","style":"Header","row":18,"col":0}
table.cellstyle {"handle":"{last}","style":"Header","row":19,"col":0}
table.cellstyle {"handle":"{last}","style":"Header","row":20,"col":0}
table.cellstyle {"handle":"{last}","style":"Header","row":21,"col":0}
table.cellstyle {"handle":"{last}","style":"Header","row":22,"col":0}
table.cellstyle {"handle":"{last}","style":"Header","row":23,"col":0}
table.cellstyle {"handle":"{last}","style":"Header","row":24,"col":0}
table.cellstyle {"handle":"{last}","style":"Header","row":25,"col":0}
table.cellstyle {"handle":"{last}","style":"Header","row":26,"col":0}
table.cellstyle {"handle":"{last}","style":"Header","row":27,"col":0}
table.cellstyle {"handle":"{last}","style":"Header","row":28,"col":0}
table.cellstyle {"handle":"{last}","style":"Header","row":29,"col":0}
table.cellstyle {"handle":"{last}","style":"Header","row":30,"col":0}
table.cellstyle {"handle":"{last}","style":"Header","row":31,"col":0}
table.cellstyle {"handle":"{last}","style":"Header","row":32,"col":0}
table.cellstyle {"handle":"{last}","style":"Header","row":33,"col":0}
table.cellstyle {"handle":"{last}","style":"Header","row":34,"col":0}
table.formula {"handle":"{last}","row":26,"col":1,"function":"sum","range":"B4:B26"}
table.formula {"handle":"{last}","row":26,"col":2,"function":"sum","range":"C4:C26"}
table.formula {"handle":"{last}","row":27,"col":1,"function":"sum","range":"B3:B26"}
table.formula {"handle":"{last}","row":27,"col":2,"function":"sum","range":"C3:C26"}
table.formula {"handle":"{last}","row":34,"col":2,"function":"sum","range":"C32:C34"}
table.formula {"handle":"{last}","row":2,"col":3,"function":"equation","expression":"C3-B3"}
table.formula {"handle":"{last}","row":3,"col":3,"function":"equation","expression":"C4-B4"}
table.formula {"handle":"{last}","row":4,"col":3,"function":"equation","expression":"C5-B5"}
table.formula {"handle":"{last}","row":5,"col":3,"function":"equation","expression":"C6-B6"}
table.formula {"handle":"{last}","row":6,"col":3,"function":"equation","expression":"C7-B7"}
table.formula {"handle":"{last}","row":7,"col":3,"function":"equation","expression":"C8-B8"}
table.formula {"handle":"{last}","row":8,"col":3,"function":"equation","expression":"C9-B9"}
table.formula {"handle":"{last}","row":9,"col":3,"function":"equation","expression":"C10-B10"}
table.formula {"handle":"{last}","row":10,"col":3,"function":"equation","expression":"C11-B11"}
table.formula {"handle":"{last}","row":11,"col":3,"function":"equation","expression":"C12-B12"}
table.formula {"handle":"{last}","row":12,"col":3,"function":"equation","expression":"C13-B13"}
table.formula {"handle":"{last}","row":13,"col":3,"function":"equation","expression":"C14-B14"}
table.formula {"handle":"{last}","row":14,"col":3,"function":"equation","expression":"C15-B15"}
table.formula {"handle":"{last}","row":15,"col":3,"function":"equation","expression":"C16-B16"}
table.formula {"handle":"{last}","row":16,"col":3,"function":"equation","expression":"C17-B17"}
table.formula {"handle":"{last}","row":17,"col":3,"function":"equation","expression":"C18-B18"}
table.formula {"handle":"{last}","row":18,"col":3,"function":"equation","expression":"C19-B19"}
table.formula {"handle":"{last}","row":19,"col":3,"function":"equation","expression":"C20-B20"}
table.formula {"handle":"{last}","row":20,"col":3,"function":"equation","expression":"C21-B21"}
table.formula {"handle":"{last}","row":21,"col":3,"function":"equation","expression":"C22-B22"}
table.formula {"handle":"{last}","row":22,"col":3,"function":"equation","expression":"C23-B23"}
table.formula {"handle":"{last}","row":23,"col":3,"function":"equation","expression":"C24-B24"}
table.formula {"handle":"{last}","row":24,"col":3,"function":"equation","expression":"C25-B25"}
table.formula {"handle":"{last}","row":25,"col":3,"function":"equation","expression":"C26-B26"}
table.formula {"handle":"{last}","row":26,"col":3,"function":"equation","expression":"C27-B27"}
table.formula {"handle":"{last}","row":27,"col":3,"function":"equation","expression":"C28-B28"}
table.recalc {}
COMMANDES
ARGS+=(
  --cmd "tableexport {\"handle\":\"{last}\",\"path\":\"$OUT/$NOM.csv\"}"
  --cmd 'layer.current {"name":"0"}'
  --cmd 'zoom {"mode":"extents"}'
  --cmd "saveas {\"path\":\"$OUT/$NOM.dwg\",\"version\":2018}"
)
"$C" "${ARGS[@]}"
