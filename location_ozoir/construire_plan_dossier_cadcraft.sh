#!/usr/bin/env bash
# Plan A3 du dossier de location, construit avec CADCraft uniquement : le local brut de plans_franprix, dont seules
# les couleurs des calques de teinte changent pour suivre la charte du dossier (plateau vert, réserve bronze,
# locaux annexes bleu). Exporte le PDF A3 paysage à l'échelle 1:250 exacte et un aperçu PNG ; le DWG source
# n'est pas modifié (le script travaille sur une copie).
# Usage : ./construire_plan_dossier_cadcraft.sh <Local_brut_Ozoir_RDC.dwg> <dossier_sortie> [chemin/cadcraft-cli]
# Testé avec CADCraft 0.21.0 (cadcraft-cli 0.21.0, build 8c0f7658).
set -euo pipefail
IN="$(realpath "$1")"; mkdir -p "$2"; OUT="$(realpath "$2")"; C="${3:-cadcraft-cli}"
TMP="$(mktemp -d)"; trap 'rm -rf "$TMP"' EXIT
cp "$IN" "$TMP/plan.dwg"
FENETRE='"paper":"A3","landscape":true,"fit":false,"scale":4,"center":true,"plotArea":"window","window":[[2.5,13.94],[102.5,83.19]],"lineweights":true'
"$C" run "$TMP/plan.dwg" \
  --cmd 'layer.set {"name":"TEINTE_PLATEAU","color":"215,232,226"}' \
  --cmd 'layer.set {"name":"TEINTE_RESERVE","color":"239,226,206"}' \
  --cmd 'layer.set {"name":"TEINTE_LOCAUX","color":"217,229,239"}' \
  --cmd "exportpdf {\"path\":\"$OUT/Plan_local_dossier.pdf\",$FENETRE}" \
  --cmd "plot {\"path\":\"$OUT/apercu_plan_dossier.png\",\"device\":\"CADCraft PNG\",$FENETRE}"
