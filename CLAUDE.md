# Règles pour Claude

## Génération d'images et de vidéos

- **Outil prioritaire : Higgsfield** (`mcp.higgsfield.ai`, exposé dans les sessions sous le serveur MCP `benichou`, outils `mcp__benichou__*`).
  - Images : `generate_image` / `generate_image_batch`
  - Vidéos : `generate_video` / `generate_video_batch`
  - Retouches : `upscale_image`, `upscale_video`, `remove_background`, `outpaint_image`, `reframe`
  - Estimer le coût avant de lancer : `estimate_image_cost`, `estimate_video_cost`
- **Magnific / Freepik** (serveur `video_ia_magnetic`, outils `mcp__video_ia_magnetic__*`) est **payant** : ne l'utiliser qu'en dernier recours, c'est-à-dire si :
  1. Higgsfield n'est pas connecté ou renvoie une erreur persistante, ou
  2. la fonctionnalité demandée n'existe pas chez Higgsfield (ex. recherche de stock Freepik, vectorisation SVG, scènes 3D Magnific).
  Dans ces deux cas, prévenir l'utilisateur et obtenir son accord **avant** de lancer une génération Magnific.
- Ne jamais basculer silencieusement de Higgsfield vers Magnific.
