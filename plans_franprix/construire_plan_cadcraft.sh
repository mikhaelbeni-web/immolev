#!/usr/bin/env bash
# Construit le plan DWG/DXF du Franprix Ozoir (magasin 8206) avec CADCraft uniquement.
# Usage : ./construire_plan_cadcraft.sh <plan.pdf> <dossier_sortie> [chemin/cadcraft-cli]
# Testé avec CADCraft 0.21.0 (cadcraft-cli 0.21.0, build 8c0f7658).
set -euo pipefail
PDF="$(realpath "$1")"; OUT="$(realpath "$2")"; C="${3:-cadcraft-cli}"
NOM="Franprix_Ozoir_8206_plan"

# Échelle : CADCraft importe le PDF en millimètres de papier (le « 1/250e » du cartouche ne vaut
# pas pour ce PDF, qui est une impression réduite sur A4).
# 1) La barre d'échelle 0-5 m y mesure 14,859 mm (X 53,3823 -> 68,2413, lu avec SELECT + LIST dans
#    CADCraft), d'où un premier facteur 5 / 14,859 = 0,3364964. Le pilote d'impression a arrondi
#    les coordonnées du PDF au 1/600 de pouce (0,042 mm) : sur une barre de 15 mm, cela laisse
#    ±0,3 % d'incertitude sur les longueurs.
# 2) Les 24 surfaces écrites sur le plan, comparées dans CADCraft (commande AREA) aux polylignes
#    rouges qui délimitent les pièces, donnent un calage bien plus fin : aires × 0,997597 ± 0,00015,
#    soit longueurs × 0,998798 (les 22 petites pièces seules donnent 0,9975 ± 0,0007 sur les aires).
# Facteur retenu : 0,3364964 × 0,998798 = 0,3360919, soit 1 m réel = 2,97537 mm sur le PDF.
ECHELLE=0.3360919

# Calques par couleur d'origine du PDF : nom ; couleur (RVB, ou 7 = noir/blanc, le noir du PDF)
CALQUES=(
  "NOIR;7"                "MAGENTA;255,0,255"      "BLEU;0,0,255"
  "VERT;0,255,0"          "ROUGE;255,0,0"          "GRIS_FONCE;41,41,41"
  "GRIS_CLAIR;193,193,193" "BLEU_PETROLE;0,124,165" "ORANGE_CLAIR;255,191,127"
  "ORANGE_ROUGE;255,63,0" "ORANGE;255,127,0"
)
ARGS=(run --metric
  --cmd "pdfimport {\"path\":\"$PDF\",\"scale\":$ECHELLE}"
  --cmd 'setvar {"name":"INSUNITS","value":6}')
for c in "${CALQUES[@]}"; do
  n="${c%%;*}"; rgb="${c#*;}"
  ARGS+=(--cmd "layer.new {\"name\":\"$n\",\"color\":\"$rgb\"}"
         --cmd "qselect {\"color\":\"$rgb\"}"
         --cmd "laymch {\"layer\":\"$n\"}")
done
ARGS+=(
  --cmd 'rename {"table":"layer","from":"PDF_Geometry","to":"AUTRES_COULEURS_TRAITS"}'
  --cmd 'rename {"table":"layer","from":"PDF_Solid Fills","to":"AUTRES_COULEURS_REMPLISSAGES"}'
  # Cartouche : tout ce qui est entièrement sous Y = 13,88 m (bas de la feuille A4)
  --cmd 'layer.new {"name":"CARTOUCHE","color":"7"}'
  --cmd 'select {"window":[[-1,-1],[72,13.88]]}'
  --cmd 'laymch {"layer":"CARTOUCHE"}'
  --cmd 'select {"clear":true}'
  --cmd 'layer.current {"name":"0"}'
  --cmd 'audit {"fix":true}'
  # ORANGE_ROUGE ne contient que le logo franprix, passé dans le cartouche : le calque vide est purgé
  --cmd 'purge {"type":"layers","names":"ORANGE_ROUGE"}'
  --cmd 'zoom {"mode":"extents"}'
  --cmd "saveas {\"path\":\"$OUT/$NOM.dwg\",\"version\":2018}"
  --cmd "saveas {\"path\":\"$OUT/$NOM.dxf\",\"version\":2018}"
)
"$C" "${ARGS[@]}"
