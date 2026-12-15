#!/usr/bin/env bash
# Local commercial à l'état brut (rez-de-chaussée), construit avec CADCraft uniquement.
# Part du plan produit par construire_plan_cadcraft.sh (Franprix_Ozoir_8206_plan.dwg) et :
#  - ne garde que les murs maçonnés, les poteaux, la façade vitrée et les escaliers ; tout le reste
#    (chambres froides, panneaux isothermes, cloisons légères, portes, mobilier, textes, cartouche) est supprimé ;
#  - réunit la réserve en un seul volume : fermeture provisoire de ses baies, commande BOUNDARY ;
#  - teinte chaque volume, y écrit son repère et sa surface (aires des contours, commande AREA de CADCraft) ;
#  - dessine un cadre A3 avec cartouche neutre, tableau des surfaces, légende et notes ;
#  - exporte le PDF (A3 paysage, 1:250 exact), enregistre le DWG 2018 (polices arial.ttf / arialbd.ttf
#    pour AutoCAD sous Windows) et un aperçu PNG.
# Usage : ./construire_local_brut_cadcraft.sh <Franprix_Ozoir_8206_plan.dwg> <dossier_sortie> [chemin/cadcraft-cli]
# Testé avec CADCraft 0.21.0 (cadcraft-cli 0.21.0, build 8c0f7658).
set -euo pipefail
IN="$(realpath "$1")"; mkdir -p "$2"; OUT="$(realpath "$2")"; C="${3:-cadcraft-cli}"
NOM="Local_brut_Ozoir_RDC"
ARGS=(run "$IN")
while IFS= read -r ligne; do
  case "$ligne" in ''|\#*) continue ;; esac
  ligne="${ligne//@SORTIE@/$OUT}"
  ARGS+=(--cmd "$ligne")
done <<'COMMANDES'
# 1. Calques de destination, puis reclassement des seuls objets conservés
layer.new {"name":"MURS","color":"7","lineweight":0.35}
layer.new {"name":"POTEAUX","color":"7","lineweight":0.35}
layer.new {"name":"MURS_HACHURES","color":"8","lineweight":0.09}
layer.new {"name":"FACADE_VITREE","color":"5","lineweight":0.25}
layer.new {"name":"ESCALIERS","color":"8","lineweight":0.13}
layer.new {"name":"CONTOURS_SURFACES","color":"1","lineweight":0.13}
select {"handles":["1CE0","1D25","1D2D","1D67","1DCB","1DDB","1DDE","1DE2","1DE5","1DE7","1DE9","1DEC","1DFA","1DFC","1E01","1E17","1E85","1E86","1F8F","1F9C","1F9F","1FC2","47B2","4911","49E2","49E5"]}
laymch {"layer":"MURS"}
properties.set {"color":"ByLayer","lineweight":"ByLayer"}
select {"handles":["1DCE","1DD0","1DD2","1DD4","1DD7","1DD9","1E89","1E8C","1E8F","1E92","1EA5","1EA8","1EAA","1EAD","1EAF","1F91"]}
laymch {"layer":"POTEAUX"}
properties.set {"color":"ByLayer","lineweight":"ByLayer"}
select {"handles":["1C81","1C82","1C83","1C84","1C85","1C86","1C87","1C88","1C89","1C8A","1C8B","1C8C","1C8D","1C8E","1C8F","1C90","1C91","1C92","1C93","1C94","1C95","1C96","1C97","1C98","1C99","1C9A","1C9B","1C9C","1C9D","1C9E","1C9F","1CA0","1CA1","1CA2","1CA3","1CA4","1CA5","1CA6","1CA7","1CA8","1CA9","1CAA","1CAB","1CAC","1CAD","1CAE","1CAF","1CB0","1CB1","1CB2","1CB3","1CB4","1CB5","1CB6","1CB7","1CB8","1CB9","1CBA","1CBB","1CBC","1CBD","1CBE","1CBF","1CC0","1CC1","1CC2","1CC3","1CC4","1CC5","1CC6","1CC7","1CC8","1CC9","1CCA","1CCB","1CCC","1CCD","1CCE","1CCF","1CD0","1CD1","1CD2","1CD3","1CD4","1CD5","1CD6","1CD7","1CD8","1CD9","1CDA","1CDB","1CDC","1CDD","1CDE","1CDF","1CE1","1CE2","1CE3","1CE4","1CE5","1CE6","1CE7","1CE8","1CE9","1CEA","1CEB","1CEC","1CED","1CEE","1CEF","1CF0","1CF1","1CF2","1CF3","1CF4","1CF5","1CF6","1CF7","1CF8","1CF9","1CFA","1CFB","1CFC","1CFD","1CFE","1CFF","1D00","1D01","1D02","1D03","1D04","1D05","1D06","1D07","1D08","1D09","1D0A","1D0B","1D0C","1D0D","1D0E","1D0F","1D10","1D11","1D12","1D13","1D15","1D16","1D17","1D18","1D19","1D1A","1D1B","1D1C","1D1D","1D1E","1D1F","1D20","1D21","1D22","1D23","1D24","1D26","1D27","1D28","1D29","1D2A","1D2B","1D2C","1D2E","1D2F","1D30","1D31","1D32","1D33","1D34","1D35","1D36","1D37","1D38","1D39","1D3A","1D3B","1D3C","1D3D","1D3E","1D3F","1D40","1D41","1D42","1D43","1D44","1D45","1D46","1D47","1D48","1D49","1D4A","1D4B","1D4C","1D4D","1D4E","1D4F","1D50","1D51","1D52","1D53","1D54","1D55","1D56","1D57","1D58","1D59","1D5A","1D5B","1D5C","1D5D","1D5E","1D5F","1D60","1D61","1D62","1D63","1D64","1D65","1D66","1D68","1D69","1D6A","1D6B","1D6C","1D6D","1D6E","1D6F","1D70","1D71","1D72","1D73","1D74","1D75","1D76","1D77","1D78","1D79","1D7A","1D7B","1D7C","1D7D","1D7E","1D7F","1D80","1D81","1D82","1D83","1D84","1D85","1D86","1D87","1D88","1D89","1D8A","1D8B","1D8C","1D8D","1D8E","1D8F","1D90","1D91","1D92","1D93","1D94","1D95","1D96","1D97","1D98","1D99","1D9A","1D9B","1D9C","1D9D","1D9E","1D9F","1DA0","1DA1","1DA2","1DA3","1DA4","1DA5","1DA6","1DA7","1DA8","1DA9","1DAA","1DAB","1DAC","1DAD","1DAE","1DAF","1DB0","1DB1","1DB2","1DB3","1DB4","1DB5","1DB6","1DB7","1DB8","1DB9","1DBA","1DBB","1DBC","1DBD","1DBE","1DBF","1DC0","1DC1","1DC2","1DC3","1DC4","1DC5","1DC6","1DC7","1DC8","1DC9","1DCA","1DCC","1DCD","1DCF","1DD1","1DD3","1DD5","1DD6","1DD8","1DDA","1DDC","1DE0","1DE1","1DE3","1DE4","1DE6","1DE8","1DEA","1DED","1DEE","1DEF","1DF0","1DF1","1DF2","1DF3","1DF4","1DF5","1DF6","1DF7","1DF8","1DFB","1DFD","1DFE","1DFF","1E00","1E02","1E03","1E04","1E05","1E06","1E07","1E08","1E09","1E0A","1E0B","1E0C","1E0D","1E0E","1E0F","1E10","1E11","1E12","1E13","1E14","1E15","1E16","1E18","1E19","1E1A","1E1B","1E1C","1E1D","1E1E","1E1F","1E20","1E21","1E22","1E23","1E24","1E25","1E26","1E27","1E28","1E29","1E2A","1E2B","1E2C","1E2D","1E2E","1E2F","1E30","1E31","1E32","1E33","1E34","1E35","1E36","1E37","1E38","1E39","1E3A","1E3B","1E3C","1E3D","1E3E","1E3F","1E40","1E41","1E42","1E43","1E44","1E45","1E46","1E47","1E48","1E49","1E4A","1E4B","1E4C","1E4D","1E4E","1E4F","1E50","1E51","1E52","1E53","1E54","1E55","1E56","1E57","1E58","1E59","1E5A","1E5B","1E5C","1E5D","1E5E","1E5F","1E60","1E61","1E62","1E63","1E64","1E65","1E66","1E67","1E68","1E69","1E6A","1E6B","1E6C","1E6D","1E6E","1E6F","1E70","1E71","1E72","1E73","1E74","1E75","1E76","1E77","1E78","1E79","1E7A","1E7B","1E7C","1E7D","1E7E","1E7F","1E80","1E81","1E82","1E83","1E84","1E87","1E88","1E8A","1E8B","1E8E","1E90","1E91","1EA4","1EA6","1EA7","1EA9","1EAB","1EAC","1EAE","1EB0","1EB1","1EB2","1EB3","1EB4","1EB5","1EB6","1EB7","1EB8","1EB9","1EBA","1EBB","1EBC","1EBD","1EBE","1EBF","1EC0","1EC1","1EC2","1EC3","1EC4","1EC5","1EC6","1EC7","1EC8","1EC9","1ECA","1ECB","1ECC","1ECD","1ECE","1ECF","1ED0","1ED1","1ED2","1ED3","1ED4","1ED5","1ED6","1ED7","1ED8","1ED9","1EDA","1EDB","1EDC","1EDD","1EDE","1EDF","1EE0","1EE1","1EE2","1EE3","1EE4","1EE5","1EE6","1EE7","1EE8","1EE9","1EEA","1EEB","1EEC","1EED","1EEE","1EEF","1EF0","1EF1","1EF2","1EF3","1EF4","1EF5","1EF6","1EF7","1EF8","1EF9","1EFA","1EFB","1EFC","1EFD","1EFE","1EFF","1F00","1F01","1F02","1F03","1F04","1F05","1F06","1F07","1F08","1F09","1F0A","1F0B","1F0C","1F0D","1F0E","1F0F","1F10","1F12","1F13","1F14","1F15","1F16","1F17","1F18","1F19","1F1A","1F1B","1F1C","1F1D","1F1E","1F1F","1F20","1F21","1F22","1F23","1F24","1F25","1F26","1F27","1F28","1F29","1F2A","1F2B","1F2C","1F2D","1F2E","1F2F","1F30","1F31","1F32","1F33","1F34","1F35","1F36","1F37","1F38","1F39","1F3A","1F3B","1F3C","1F3D","1F3E","1F3F","1F40","1F41","1F42","1F43","1F44","1F45","1F46","1F47","1F48","1F49","1F4A","1F4B","1F4C","1F4D","1F4E","1F4F","1F50","1F51","1F52","1F53","1F54","1F55","1F56","1F57","1F58","1F59","1F5A","1F5B","1F5C","1F5D","1F5E","1F5F","1F60","1F61","1F62","1F63","1F64","1F66","1F67","1F68","1F69","1F6A","1F6B","1F6C","1F6D","1F6E","1F6F","1F70","1F71","1F72","1F73","1F74","1F75","1F76","1F77","1F78","1F79","1F7A","1F7B","1F7C","1F7D","1F7E","1F7F","1F80","1F81","1F82","1F83","1F84","1F85","1F86","1F87","1F88","1F89","1F8A","1F8B","1F8D","1F8E","1F90","1F92","1F93","1F94","1F95","1F96","1F97","1F98","1F99","1F9A","1F9B","1F9D","1F9E","1FA0","1FA1","1FA2","1FA3","1FA4","1FA5","1FA6","1FA7","1FA8","1FA9","1FAA","1FAB","1FAC","1FAD","1FAE","1FAF","1FB0","1FB1","1FB2","1FB3","1FB4","1FB5","1FB6","1FB7","1FB8","1FB9","1FBA","1FBB","1FBC","1FBD","1FBE","1FBF","1FC0","1FC1","490E","490F","4910","49DE","49DF","49E0","49E1","49E3"]}
laymch {"layer":"MURS_HACHURES"}
properties.set {"color":"ByLayer","lineweight":"ByLayer"}
select {"handles":["2111","2115","2331","2335","25EA","25EE","280A","280E","2975","2976","2977","2978","2979","297A","297B","297C","297D","297E","297F","2980","2981","2982","2983","2984","2985","2986","2987","2988","2989","298A","298B","298C","298D","298E","298F","2990"]}
laymch {"layer":"FACADE_VITREE"}
properties.set {"color":"ByLayer","lineweight":"ByLayer"}
select {"handles":["923","924","925","926","927","928","929","92A","92B","92C","92D","92E","92F","930","931","932","933","934","935","936","937","938","939","93A","93B","93C","93D","93E","93F","940","941","942","943","944","945","946","947","948","949","94A","94B","94C","94D","94E","94F","950","951","952","953","954","955","956","957","958","959","95A","95B","95C","95D","95E","95F","960","961","962","963","964","965","966","967","968","969","96A","96B","96C","96D","96E","96F","970","971","972","973","974","975","976","977","978","979","97A","97B","97C","97D","97E","97F","980","981","982","983","984","985","986","987","988","989","98A","98B","98C","98D","98E","98F","990","991","992","993","994","995","996","997","998","999","99A","99B","99C","99D","99E","99F","9A0","9A1","9A2"]}
laymch {"layer":"ESCALIERS"}
properties.set {"color":"ByLayer","lineweight":"ByLayer"}
select {"handles":["5DD","5E4","5EC","5ED","5EE","5EF","5F6","5FA","5FB","5FC","5FD","5FE","5FF","600","602"]}
laymch {"layer":"CONTOURS_SURFACES"}
properties.set {"color":"ByLayer","lineweight":"ByLayer"}
select {"clear":true}
# Tout le reste (aménagement, chambres froides, cloisons, portes, mobilier, textes, cartouche) est supprimé
laydel {"names":["NOIR","AUTRES_COULEURS_TRAITS","BLEU","MAGENTA","AUTRES_COULEURS_REMPLISSAGES","VERT","GRIS_FONCE","ORANGE_CLAIR","ROUGE","CARTOUCHE","GRIS_CLAIR","BLEU_PETROLE","ORANGE"]}
# 2. Contour de la réserve réunie : fermetures provisoires des baies, puis BOUNDARY
layer.new {"name":"TMP_FERMETURES","color":"6","current":true}
line {"points":[[60.89764,35.62458],[61.00764,34.79128]]}
line {"points":[[61.02594,34.71383],[61.13534,33.83803]]}
line {"points":[[61.45006,31.38425],[61.56006,30.55105]]}
line {"points":[[61.56654,30.45915],[61.67614,29.59865]]}
line {"points":[[61.8456,28.3939],[60.1159,28.3939]]}
line {"points":[[60.7012,23.7719],[60.7012,21.7858]]}
line {"points":[[46.2214,21.6755],[46.2214,23.5442]]}
line {"points":[[48.2294,40.0892],[46.4572,40.0892]]}
line {"points":[[51.878,54.5405],[54.5751,54.5405]]}
line {"points":[[46.3348,61.2964],[46.3348,62.7565]]}
line {"points":[[46.3064,64.9536],[46.3064,66.4267]]}
layer.set {"name":"MURS_HACHURES","frozen":true}
layer.set {"name":"FACADE_VITREE","frozen":true}
layer.set {"name":"ESCALIERS","frozen":true}
layer.set {"name":"CONTOURS_SURFACES","frozen":true}
layer.set {"name":"POTEAUX","frozen":true}
layer.new {"name":"TMP_RESERVE","color":"1","current":true}
boundary {"points":[[55.0,41.0]]}
hatch {"handles":["{last}"],"pattern":"SOLID"}
layer.new {"name":"TEINTE_RESERVE","color":"253,235,204","lineweight":0.0}
qselect {"layer":"TMP_RESERVE","type":"Hatch"}
laymch {"layer":"TEINTE_RESERVE"}
qselect {"layer":"TMP_RESERVE"}
laymch {"layer":"CONTOURS_SURFACES"}
select {"clear":true}
layer.current {"name":"0"}
laydel {"names":["TMP_FERMETURES","TMP_RESERVE"]}
layer.set {"name":"MURS_HACHURES","frozen":false}
layer.set {"name":"FACADE_VITREE","frozen":false}
layer.set {"name":"ESCALIERS","frozen":false}
layer.set {"name":"CONTOURS_SURFACES","frozen":false}
layer.set {"name":"POTEAUX","frozen":false}
layer.set {"name":"CONTOURS_SURFACES","plot":false}
# 3. Teintes des volumes (remplissages pleins, renvoyés à l'arrière-plan)
layer.new {"name":"TEINTE_PLATEAU","color":"220,234,247","lineweight":0.0,"current":true}
hatch {"handles":["602"],"pattern":"SOLID"}
layer.new {"name":"TEINTE_LOCAUX","color":"223,240,216","lineweight":0.0,"current":true}
hatch {"handles":["5ED"],"pattern":"SOLID"}
hatch {"handles":["5EE"],"pattern":"SOLID"}
hatch {"handles":["5DD"],"pattern":"SOLID"}
hatch {"handles":["5EF"],"pattern":"SOLID"}
hatch {"handles":["5F6"],"pattern":"SOLID"}
hatch {"handles":["600"],"pattern":"SOLID"}
hatch {"handles":["5FA"],"pattern":"SOLID"}
hatch {"handles":["5FB"],"pattern":"SOLID"}
hatch {"handles":["5FC"],"pattern":"SOLID"}
hatch {"handles":["5FD"],"pattern":"SOLID"}
hatch {"handles":["5FE"],"pattern":"SOLID"}
hatch {"handles":["5FF"],"pattern":"SOLID"}
layer.new {"name":"TEINTE_HORS_PROJET","color":"232,232,232","lineweight":0.0,"current":true}
hatch {"handles":["5E4"],"pattern":"SOLID"}
hatch {"handles":["5EC"],"pattern":"SOLID"}
qselect {"type":"Hatch"}
draworder {"order":"back"}
select {"clear":true}
# 4. Étiquettes de surface
style {"name":"LIB_REGULIER","font":"LiberationSans-Regular.ttf"}
style {"name":"LIB_GRAS","font":"LiberationSans-Bold.ttf"}
layer.new {"name":"TEXTES_SURFACES","color":"7"}
layer.new {"name":"TEXTES_HORS_PROJET","color":"8"}
style.current {"name":"LIB_GRAS"}
layer.current {"name":"TEXTES_SURFACES"}
text {"at":[28.15,54.837],"text":"PLATEAU","height":1.0,"justify":"MC"}
text {"at":[54.85,48.24],"text":"RÉSERVE","height":0.8,"justify":"MC"}
text {"at":[62.422,31.845],"text":"L9","height":0.45,"justify":"BC"}
text {"at":[62.622,29.725],"text":"L10","height":0.45,"justify":"BC"}
text {"at":[13.379,45.061],"text":"L2","height":0.5,"justify":"MC"}
text {"at":[56.799,57.51],"text":"L5","height":0.5,"justify":"MC"}
text {"at":[47.313,38.311],"text":"L6","height":0.5,"justify":"MC"}
text {"at":[62.724,36.241],"text":"L7","height":0.5,"justify":"MC"}
text {"at":[63.158,34.092],"text":"L8","height":0.5,"justify":"MC"}
text {"at":[62.756,27.37],"text":"L11","height":0.5,"justify":"MC"}
text {"at":[63.495,23.916],"text":"L12","height":0.5,"justify":"MC"}
text {"at":[5.912,45.95],"text":"L1","height":0.5,"justify":"BC"}
text {"at":[11.044,22.3],"text":"L3","height":0.5,"justify":"BC"}
text {"at":[50.156,69.62],"text":"L4","height":0.5,"justify":"BC"}
layer.current {"name":"TEXTES_HORS_PROJET"}
text {"at":[12.429,39.508],"text":"HORS PROJET","height":0.357,"justify":"MC"}
text {"at":[12.429,30.114],"text":"HORS PROJET","height":0.357,"justify":"MC"}
style.current {"name":"LIB_REGULIER"}
layer.current {"name":"TEXTES_SURFACES"}
text {"at":[28.15,52.675],"text":"1 752,4 m²","height":1.75,"justify":"MC"}
text {"at":[54.85,46.51],"text":"569,0 m²","height":1.4,"justify":"MC"}
text {"at":[63.694,31.845],"text":"6,9 m²","height":0.38,"justify":"BC"}
text {"at":[64.068,29.725],"text":"6,9 m²","height":0.38,"justify":"BC"}
text {"at":[13.379,44.376],"text":"8,3 m²","height":0.42,"justify":"MC"}
text {"at":[56.799,56.825],"text":"19,9 m²","height":0.42,"justify":"MC"}
text {"at":[47.313,37.626],"text":"8,3 m²","height":0.42,"justify":"MC"}
text {"at":[62.724,35.556],"text":"7,2 m²","height":0.42,"justify":"MC"}
text {"at":[63.158,33.407],"text":"7,3 m²","height":0.42,"justify":"MC"}
text {"at":[62.756,26.685],"text":"12,8 m²","height":0.42,"justify":"MC"}
text {"at":[63.495,23.231],"text":"19,7 m²","height":0.42,"justify":"MC"}
text {"at":[7.322,45.95],"text":"3,5 m²","height":0.42,"justify":"BC"}
text {"at":[12.454,22.3],"text":"2,3 m²","height":0.42,"justify":"BC"}
text {"at":[51.565,69.62],"text":"3,0 m²","height":0.42,"justify":"BC"}
text {"at":[52.186,69.0],"text":"Escalier vers sous-sol","height":0.36,"justify":"BC"}
layer.current {"name":"TEXTES_HORS_PROJET"}
text {"at":[12.429,38.99],"text":"37,8 m²","height":0.357,"justify":"MC"}
text {"at":[12.429,29.596],"text":"36,9 m²","height":0.357,"justify":"MC"}
# 5. Annotations : entrées, livraison, escaliers, façade, traits de rappel
layer.new {"name":"ANNOTATIONS","color":"7","current":true}
line {"points":[[8.3,46.2],[9.85,46.12]]}
line {"points":[[11.96,22.98],[11.96,24.45]]}
line {"points":[[49.6,69.87],[46.7,69.45]]}
style.current {"name":"LIB_REGULIER"}
pline {"vertices":[{"p":[6.3,52.38],"startWidth":0.06,"endWidth":0.06},{"p":[8.95,52.38],"startWidth":0.55,"endWidth":0.0},{"p":[9.85,52.38]}]}
text {"at":[7.6,53.13],"text":"Entrée","height":0.45,"justify":"BC"}
pline {"vertices":[{"p":[6.3,67.89],"startWidth":0.06,"endWidth":0.06},{"p":[8.95,67.89],"startWidth":0.55,"endWidth":0.0},{"p":[9.85,67.89]}]}
text {"at":[7.6,68.64],"text":"Entrée","height":0.45,"justify":"BC"}
pline {"vertices":[{"p":[53.3,57.55],"startWidth":0.06,"endWidth":0.06},{"p":[53.3,55.85],"startWidth":0.55,"endWidth":0.0},{"p":[53.3,54.95]}]}
text {"at":[53.3,57.85],"text":"Livraison","height":0.36,"justify":"BC"}
text {"at":[9.1,60.0],"text":"Façade vitrée","height":0.42,"justify":"MC","rotation":90}
line {"points":[[9.75,44.45],[10.95,44.55]]}
text {"at":[9.6,44.45],"text":"Escalier vers R+1","height":0.36,"justify":"MR"}
line {"points":[[49.2,26.15],[48.15,26.15]]}
text {"at":[49.35,26.15],"text":"Escalier vers mezzanine (niv. +2,29)","height":0.36,"justify":"ML"}
# 6. Cadre A3 (400 x 277 mm à 1:250) et cartouche neutre
layer.new {"name":"CADRE","color":"7","lineweight":0.5,"current":true}
pline {"vertices":[[2.5,13.94],[102.5,13.94],[102.5,83.19],[2.5,83.19]],"closed":true}
line {"points":[[70.5,13.94],[70.5,83.19]]}
layer.new {"name":"CARTOUCHE","color":"7","lineweight":0.18,"current":true}
style.current {"name":"LIB_GRAS"}
text {"at":[71.75,79.69],"text":"LOCAL COMMERCIAL","height":1.5,"justify":"BL"}
style.current {"name":"LIB_REGULIER"}
text {"at":[71.75,77.44],"text":"État brut – plan du rez-de-chaussée","height":0.85,"justify":"BL"}
style.current {"name":"LIB_REGULIER"}
text {"at":[71.75,75.44],"text":"12, rue Auguste Hudier","height":0.7,"justify":"BL"}
style.current {"name":"LIB_REGULIER"}
text {"at":[71.75,74.19],"text":"77330 Ozoir-la-Ferrière","height":0.7,"justify":"BL"}
line {"points":[[70.5,72.69],[102.5,72.69]]}
style.current {"name":"LIB_GRAS"}
text {"at":[71.75,70.94],"text":"TABLEAU DES SURFACES","height":0.75,"justify":"BL"}
style.current {"name":"LIB_GRAS"}
text {"at":[71.75,69.19],"text":"Repère","height":0.55,"justify":"ML"}
style.current {"name":"LIB_GRAS"}
text {"at":[75.0,69.19],"text":"Désignation","height":0.55,"justify":"ML"}
style.current {"name":"LIB_GRAS"}
text {"at":[101.25,69.19],"text":"Surface","height":0.55,"justify":"MR"}
line {"points":[[71.5,68.565],[101.5,68.565]]}
style.current {"name":"LIB_GRAS"}
text {"at":[71.75,67.94],"text":"P","height":0.6,"justify":"ML"}
style.current {"name":"LIB_GRAS"}
text {"at":[75.0,67.94],"text":"Plateau","height":0.6,"justify":"ML"}
style.current {"name":"LIB_GRAS"}
text {"at":[101.25,67.94],"text":"1 752,4 m²","height":0.6,"justify":"MR"}
style.current {"name":"LIB_GRAS"}
text {"at":[71.75,66.69],"text":"R","height":0.6,"justify":"ML"}
style.current {"name":"LIB_GRAS"}
text {"at":[75.0,66.69],"text":"Réserve","height":0.6,"justify":"ML"}
style.current {"name":"LIB_GRAS"}
text {"at":[101.25,66.69],"text":"569,0 m²","height":0.6,"justify":"MR"}
style.current {"name":"LIB_REGULIER"}
text {"at":[71.75,65.44],"text":"L1","height":0.6,"justify":"ML"}
style.current {"name":"LIB_REGULIER"}
text {"at":[75.0,65.44],"text":"Sas d'entrée","height":0.6,"justify":"ML"}
style.current {"name":"LIB_REGULIER"}
text {"at":[101.25,65.44],"text":"3,5 m²","height":0.6,"justify":"MR"}
style.current {"name":"LIB_REGULIER"}
text {"at":[71.75,64.19],"text":"L2","height":0.6,"justify":"ML"}
style.current {"name":"LIB_REGULIER"}
text {"at":[75.0,64.19],"text":"Local + escalier vers R+1 (ex-bureau)","height":0.6,"justify":"ML"}
style.current {"name":"LIB_REGULIER"}
text {"at":[101.25,64.19],"text":"8,3 m²","height":0.6,"justify":"MR"}
style.current {"name":"LIB_REGULIER"}
text {"at":[71.75,62.94],"text":"L3","height":0.6,"justify":"ML"}
style.current {"name":"LIB_REGULIER"}
text {"at":[75.0,62.94],"text":"Local technique (TGBT)","height":0.6,"justify":"ML"}
style.current {"name":"LIB_REGULIER"}
text {"at":[101.25,62.94],"text":"2,3 m²","height":0.6,"justify":"MR"}
style.current {"name":"LIB_REGULIER"}
text {"at":[71.75,61.69],"text":"L4","height":0.6,"justify":"ML"}
style.current {"name":"LIB_REGULIER"}
text {"at":[75.0,61.69],"text":"Escalier vers sous-sol (accès extérieur)","height":0.6,"justify":"ML"}
style.current {"name":"LIB_REGULIER"}
text {"at":[101.25,61.69],"text":"3,0 m²","height":0.6,"justify":"MR"}
style.current {"name":"LIB_REGULIER"}
text {"at":[71.75,60.44],"text":"L5","height":0.6,"justify":"ML"}
style.current {"name":"LIB_REGULIER"}
text {"at":[75.0,60.44],"text":"Local à accès extérieur (ex-réserve)","height":0.6,"justify":"ML"}
style.current {"name":"LIB_REGULIER"}
text {"at":[101.25,60.44],"text":"19,9 m²","height":0.6,"justify":"MR"}
style.current {"name":"LIB_REGULIER"}
text {"at":[71.75,59.19],"text":"L6","height":0.6,"justify":"ML"}
style.current {"name":"LIB_REGULIER"}
text {"at":[75.0,59.19],"text":"Dégagement plateau / réserve","height":0.6,"justify":"ML"}
style.current {"name":"LIB_REGULIER"}
text {"at":[101.25,59.19],"text":"8,3 m²","height":0.6,"justify":"MR"}
style.current {"name":"LIB_REGULIER"}
text {"at":[71.75,57.94],"text":"L7","height":0.6,"justify":"ML"}
style.current {"name":"LIB_REGULIER"}
text {"at":[75.0,57.94],"text":"Local (ex-vestiaire)","height":0.6,"justify":"ML"}
style.current {"name":"LIB_REGULIER"}
text {"at":[101.25,57.94],"text":"7,2 m²","height":0.6,"justify":"MR"}
style.current {"name":"LIB_REGULIER"}
text {"at":[71.75,56.69],"text":"L8","height":0.6,"justify":"ML"}
style.current {"name":"LIB_REGULIER"}
text {"at":[75.0,56.69],"text":"Local (ex-vestiaire)","height":0.6,"justify":"ML"}
style.current {"name":"LIB_REGULIER"}
text {"at":[101.25,56.69],"text":"7,3 m²","height":0.6,"justify":"MR"}
style.current {"name":"LIB_REGULIER"}
text {"at":[71.75,55.44],"text":"L9","height":0.6,"justify":"ML"}
style.current {"name":"LIB_REGULIER"}
text {"at":[75.0,55.44],"text":"Local (ex-sanitaire)","height":0.6,"justify":"ML"}
style.current {"name":"LIB_REGULIER"}
text {"at":[101.25,55.44],"text":"6,9 m²","height":0.6,"justify":"MR"}
style.current {"name":"LIB_REGULIER"}
text {"at":[71.75,54.19],"text":"L10","height":0.6,"justify":"ML"}
style.current {"name":"LIB_REGULIER"}
text {"at":[75.0,54.19],"text":"Local (ex-sanitaire)","height":0.6,"justify":"ML"}
style.current {"name":"LIB_REGULIER"}
text {"at":[101.25,54.19],"text":"6,9 m²","height":0.6,"justify":"MR"}
style.current {"name":"LIB_REGULIER"}
text {"at":[71.75,52.94],"text":"L11","height":0.6,"justify":"ML"}
style.current {"name":"LIB_REGULIER"}
text {"at":[75.0,52.94],"text":"Local (ex-local déchets)","height":0.6,"justify":"ML"}
style.current {"name":"LIB_REGULIER"}
text {"at":[101.25,52.94],"text":"12,8 m²","height":0.6,"justify":"MR"}
style.current {"name":"LIB_REGULIER"}
text {"at":[71.75,51.69],"text":"L12","height":0.6,"justify":"ML"}
style.current {"name":"LIB_REGULIER"}
text {"at":[75.0,51.69],"text":"Chaufferie","height":0.6,"justify":"ML"}
style.current {"name":"LIB_REGULIER"}
text {"at":[101.25,51.69],"text":"19,7 m²","height":0.6,"justify":"MR"}
line {"points":[[71.5,51.065],[101.5,51.065]]}
style.current {"name":"LIB_REGULIER"}
text {"at":[71.75,50.44],"text":"","height":0.6,"justify":"ML"}
style.current {"name":"LIB_REGULIER"}
text {"at":[75.0,50.44],"text":"Sous-total des locaux L1 à L12","height":0.6,"justify":"ML"}
style.current {"name":"LIB_REGULIER"}
text {"at":[101.25,50.44],"text":"106,1 m²","height":0.6,"justify":"MR"}
line {"points":[[71.5,49.815],[101.5,49.815]]}
style.current {"name":"LIB_GRAS"}
text {"at":[71.75,49.19],"text":"","height":0.7,"justify":"ML"}
style.current {"name":"LIB_GRAS"}
text {"at":[75.0,49.19],"text":"SURFACE TOTALE DU LOCAL","height":0.7,"justify":"ML"}
style.current {"name":"LIB_GRAS"}
text {"at":[101.25,49.19],"text":"2 427,5 m²","height":0.7,"justify":"MR"}
line {"points":[[71.5,48.49],[101.5,48.49]]}
style.current {"name":"LIB_REGULIER"}
text {"at":[71.75,47.69],"text":"H1","height":0.55,"justify":"ML"}
style.current {"name":"LIB_REGULIER"}
text {"at":[75.0,47.69],"text":"Hors projet, non compris","height":0.55,"justify":"ML"}
style.current {"name":"LIB_REGULIER"}
text {"at":[101.25,47.69],"text":"37,8 m²","height":0.55,"justify":"MR"}
style.current {"name":"LIB_REGULIER"}
text {"at":[71.75,46.44],"text":"H2","height":0.55,"justify":"ML"}
style.current {"name":"LIB_REGULIER"}
text {"at":[75.0,46.44],"text":"Hors projet, non compris","height":0.55,"justify":"ML"}
style.current {"name":"LIB_REGULIER"}
text {"at":[101.25,46.44],"text":"36,9 m²","height":0.55,"justify":"MR"}
line {"points":[[70.5,45.315],[102.5,45.315]]}
style.current {"name":"LIB_GRAS"}
text {"at":[71.75,43.565],"text":"LÉGENDE","height":0.75,"justify":"BL"}
layer.current {"name":"TEINTE_PLATEAU"}
solid {"points":[[71.75,41.315],[74.0,41.315],[71.75,42.315],[74.0,42.315]]}
layer.current {"name":"CARTOUCHE"}
pline {"vertices":[[71.75,41.315],[74.0,41.315],[74.0,42.315],[71.75,42.315]],"closed":true}
style.current {"name":"LIB_REGULIER"}
text {"at":[74.75,41.815],"text":"Plateau","height":0.6,"justify":"ML"}
layer.current {"name":"TEINTE_RESERVE"}
solid {"points":[[86.5,41.315],[88.75,41.315],[86.5,42.315],[88.75,42.315]]}
layer.current {"name":"CARTOUCHE"}
pline {"vertices":[[86.5,41.315],[88.75,41.315],[88.75,42.315],[86.5,42.315]],"closed":true}
style.current {"name":"LIB_REGULIER"}
text {"at":[89.5,41.815],"text":"Réserve","height":0.6,"justify":"ML"}
layer.current {"name":"TEINTE_LOCAUX"}
solid {"points":[[71.75,39.565],[74.0,39.565],[71.75,40.565],[74.0,40.565]]}
layer.current {"name":"CARTOUCHE"}
pline {"vertices":[[71.75,39.565],[74.0,39.565],[74.0,40.565],[71.75,40.565]],"closed":true}
style.current {"name":"LIB_REGULIER"}
text {"at":[74.75,40.065],"text":"Locaux L1 à L12","height":0.6,"justify":"ML"}
layer.current {"name":"TEINTE_HORS_PROJET"}
solid {"points":[[86.5,39.565],[88.75,39.565],[86.5,40.565],[88.75,40.565]]}
layer.current {"name":"CARTOUCHE"}
pline {"vertices":[[86.5,39.565],[88.75,39.565],[88.75,40.565],[86.5,40.565]],"closed":true}
style.current {"name":"LIB_REGULIER"}
text {"at":[89.5,40.065],"text":"Hors projet (non compris)","height":0.6,"justify":"ML"}
line {"points":[[70.5,38.315],[102.5,38.315]]}
style.current {"name":"LIB_GRAS"}
text {"at":[71.75,36.565],"text":"NOTES","height":0.75,"justify":"BL"}
style.current {"name":"LIB_REGULIER"}
text {"at":[71.75,35.065],"text":"1. Surfaces au nu intérieur des murs, calculées sous CADCraft sur les contours","height":0.5,"justify":"ML"}
style.current {"name":"LIB_REGULIER"}
text {"at":[71.75,34.065],"text":"    du plan d'aménagement existant ; poteaux non déduits, baies non comptées.","height":0.5,"justify":"ML"}
style.current {"name":"LIB_REGULIER"}
text {"at":[71.75,33.065],"text":"2. Retirés : cloisons légères, chambres froides et panneaux isothermes, portes,","height":0.5,"justify":"ML"}
style.current {"name":"LIB_REGULIER"}
text {"at":[71.75,32.065],"text":"    mobilier et équipements. Conservés : murs maçonnés, poteaux, façade, escaliers.","height":0.5,"justify":"ML"}
style.current {"name":"LIB_REGULIER"}
text {"at":[71.75,31.065],"text":"3. Rez-de-chaussée seul : sous-sol, mezzanine (niv. +2,29) et R+1 non représentés","height":0.5,"justify":"ML"}
style.current {"name":"LIB_REGULIER"}
text {"at":[71.75,30.065],"text":"    et non comptés. Passage extérieur bas et cour de livraison non comptés.","height":0.5,"justify":"ML"}
style.current {"name":"LIB_REGULIER"}
text {"at":[71.75,29.065],"text":"4. Document indicatif établi sans relevé sur site : surfaces et cotes à vérifier.","height":0.5,"justify":"ML"}
line {"points":[[70.5,27.815],[102.5,27.815]]}
style.current {"name":"LIB_GRAS"}
text {"at":[71.75,20.94],"text":"Échelle 1:250 – format A3","height":0.6,"justify":"BL"}
layer.current {"name":"CARTOUCHE"}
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
text {"at":[101.25,20.94],"text":"Indice A – 15/12/2026","height":0.55,"justify":"BR"}
# 7. Purge, exports et enregistrement
layer.current {"name":"0"}
purge {"type":"all"}
units {"insunits":6}
zoom {"mode":"extents"}
exportpdf {"path":"@SORTIE@/Local_brut_Ozoir_RDC.pdf","paper":"A3","landscape":true,"fit":false,"scale":4,"center":true,"plotArea":"window","window":[[2.5,13.94],[102.5,83.19]],"lineweights":true}
saveas {"path":"@SORTIE@/Local_brut_Ozoir_RDC.dwg","version":2018,"portableFonts":true}
plot {"path":"@SORTIE@/apercu_local_brut.png","device":"CADCraft PNG","paper":"A3","landscape":true,"fit":false,"scale":4,"center":true,"plotArea":"window","window":[[2.5,13.94],[102.5,83.19]],"lineweights":true}
COMMANDES
"$C" "${ARGS[@]}"
rm -f "$OUT/$NOM.bak"
