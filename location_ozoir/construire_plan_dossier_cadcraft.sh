#!/usr/bin/env bash
# Plan A3 du dossier de location, construit avec CADCraft uniquement, à partir du local brut de plans_franprix :
#  - couleurs des calques de teinte selon la charte du dossier (plateau vert, réserve bronze, locaux annexes bleu) ;
#  - textes du cartouche rédigés pour la commercialisation : désignations des locaux, emprises non comprises, notes
#    (sans référence au logiciel ; sous-sol, mezzanine et étage compris dans la location), indice C ;
#  - surfaces extérieures : cour de livraison (EXT1) et passage d'accès (EXT2), avec limite de propriété, clôture,
#    portails et ouvrages, dessinés par exterieurs_cadcraft.py ; le dessin descend de 5 m dans le cadre pour les loger.
#    Les surfaces sont d'abord mesurées par la commande AREA de CADCraft, puis écrites sur le plan et dans
#    <dossier_sortie>/surfaces_exterieures.json (repris par generer_dossier_location.py).
# Exporte le PDF A3 paysage à l'échelle 1:250 exacte et un aperçu PNG ; le DWG source n'est pas modifié (le script
# travaille sur une copie). S'arrête si un remplacement ne trouve pas son texte ou s'il reste une mention à retirer.
# Usage : ./construire_plan_dossier_cadcraft.sh <Local_brut_Ozoir_RDC.dwg> <dossier_sortie> [chemin/cadcraft-cli]
# Testé avec CADCraft 0.21.0 (cadcraft-cli 0.21.0, build 8c0f7658).
set -euo pipefail
IN="$(realpath "$1")"; mkdir -p "$2"; OUT="$(realpath "$2")"; C="${3:-cadcraft-cli}"
TMP="$(mktemp -d)"; trap 'rm -rf "$TMP"' EXIT
cp "$IN" "$TMP/plan.dwg"; cp "$IN" "$TMP/mesure.dwg"
EXT="$(dirname "$(realpath "$0")")/exterieurs_cadcraft.py"
FENETRE='"paper":"A3","landscape":true,"fit":false,"scale":4,"center":true,"plotArea":"window","window":[[2.5,13.94],[102.5,83.19]],"lineweights":true'

ARGS=(--cmd 'layer.set {"name":"TEINTE_PLATEAU","color":"215,232,226"}'
      --cmd 'layer.set {"name":"TEINTE_RESERVE","color":"239,226,206"}'
      --cmd 'layer.set {"name":"TEINTE_LOCAUX","color":"217,229,239"}')
remplace() {   # remplace un texte exact du plan (casse respectée) ; commande FIND de CADCraft
  case "$1$2" in *'"'*|*'\'*) echo "guillemet ou antislash interdit : $1" >&2; exit 1;; esac
  ARGS+=(--cmd "find {\"find\":\"$1\",\"replace\":\"$2\",\"matchCase\":true${3:+,\"wholeWord\":true}}")
}
# cartouche : désignations (tableau des surfaces et légende)
remplace "Plateau" "Plateau de vente" mot
remplace "Local + escalier vers R+1 (ex-bureau)" "Bureau et escalier vers l'étage"
remplace "Local à accès extérieur (ex-réserve)" "Réserve annexe, accès extérieur"
remplace "Local (ex-vestiaire)" "Local social (ancien vestiaire)"
remplace "Local (ex-sanitaire)" "Local sanitaire"
remplace "Local (ex-local déchets)" "Local déchets"
remplace "Sous-total des locaux L1 à L12" "Sous-total des locaux annexes"
remplace "Locaux L1 à L12" "Locaux annexes L1 à L12"
remplace "SURFACE TOTALE DU LOCAL" "TOTAL REZ-DE-CHAUSSÉE"
# emprises exclues des surfaces
remplace "Hors projet, non compris" "Emprise non comprise"
remplace "Hors projet (non compris)" "Emprises non comprises"
remplace "HORS PROJET" "NON COMPRIS"
# étiquettes des emprises un peu réduites (0,30 m au lieu de 0,357) : « NON COMPRIS » est plus large que l'ancien texte
ARGS+=(--cmd 'qselect {"type":"Text","layer":"TEXTES_HORS_PROJET"}' --cmd 'properties.set {"height":0.3}' --cmd 'ai_deselect {}')
# notes
remplace "1. Surfaces au nu intérieur des murs, calculées sous CADCraft sur les contours" \
         "1. Surfaces indicatives au nu intérieur des murs, établies d'après plan ;"
remplace "du plan d'aménagement existant ; poteaux non déduits, baies non comptées." \
         "poteaux non déduits, baies non comptées."
remplace "2. Retirés : cloisons légères, chambres froides et panneaux isothermes, portes," \
         "2. Plan à l'état brut : aménagements et équipements de l'ancien exploitant"
remplace "mobilier et équipements. Conservés : murs maçonnés, poteaux, façade, escaliers." \
         "non représentés (cloisons légères, chambres froides, mobilier)."
remplace "3. Rez-de-chaussée seul : sous-sol, mezzanine (niv. +2,29) et R+1 non représentés" \
         "3. Sous-sol, mezzanine (niv. +2,29) et étage : compris dans la location,"
remplace "et non comptés. Passage extérieur bas et cour de livraison non comptés." \
         "non représentés, non comptés. Cour et passage : relevé de géomètre, sans bornage."
remplace "4. Document indicatif établi sans relevé sur site : surfaces et cotes à vérifier." \
         "4. Document non contractuel : surfaces et cotes à confirmer par un relevé."
remplace "Indice A – 15/12/2026" "Indice C – 17/12/2026"
# surfaces extérieures : mesures sur une copie (AREA des deux zones, entités du cartouche), puis dessin, étiquettes
# et lignes du cartouche
mapfile -t MESURES < <(python3 "$EXT" mesures)
MES=(); for l in "${MESURES[@]}"; do MES+=(--cmd "$l"); done
"$C" run "$TMP/mesure.dwg" "${MES[@]}" > "$TMP/mesures.jsonl"
DESSIN_TXT="$(python3 "$EXT" dessin "$TMP/mesures.jsonl")"
mapfile -t DESSIN <<<"$DESSIN_TXT"
[ "${#DESSIN[@]}" -gt 100 ] || { echo "dessin des surfaces extérieures non généré" >&2; exit 1; }
for l in "${DESSIN[@]}"; do ARGS+=(--cmd "$l"); done
# contrôles : plus aucune mention du logiciel ni de « hors projet »
ARGS+=(--cmd 'texts {"contains":"cadcraft"}' --cmd 'texts {"contains":"hors projet"}')

RES="$("$C" run "$TMP/plan.dwg" "${ARGS[@]}" \
  --cmd "exportpdf {\"path\":\"$OUT/Plan_local_dossier.pdf\",$FENETRE}" \
  --cmd "plot {\"path\":\"$OUT/apercu_plan_dossier.png\",\"device\":\"CADCraft PNG\",$FENETRE}")"
if grep -q '"total":0' <<<"$RES"; then echo "un texte à remplacer est introuvable dans le plan" >&2; exit 1; fi
if [ "$(grep -c '^{"count":0,' <<<"$RES")" -ne 2 ]; then echo "mention à retirer encore présente dans le plan" >&2; exit 1; fi
python3 "$EXT" json "$TMP/mesures.jsonl" > "$OUT/surfaces_exterieures.json"
echo "plan du dossier : $OUT/Plan_local_dossier.pdf"
