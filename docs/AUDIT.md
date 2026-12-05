# Audit initial (branche main)

## Workflow `meshy-ingest-glb.yml`
Déclenchement manuel uniquement (`workflow_dispatch`), avec `task_id`, `category` (choix) et `filename`. Le job Linux a une limite de 10 minutes, checkout `main` en historique complet, configure Python 3.12, puis lance `python tools/ingest_meshy_glb.py`. Permissions : `contents: write`; concurrence sérialisée sous un groupe fixe, sans annulation du précédent. Secret référencé par nom : `MESHY_API_KEY`. Modèle attendu déclaré : `meshy-6-lite`.

## Risques/faits observables
Le workflow écrit sur `main` et réclame des droits de contenu en écriture; les paramètres manuels `category`/`filename` rendent importants les contrôles du script. Les inputs task_id et filename semblent sans descriptions explicites. L’audit initial ne peut pas confirmer les .glb par les listings de dossiers seuls; le registre racine prétend toutefois un asset `PUBLISHED` de 21 405 044 octets. Le registre `assets/registry.json` consulté est vide : il n’est donc pas cohérent avec `ASSET_REGISTRY.json` malgré la note de synchronisation. `tools/ingest_meshy_glb.py` et `tests/test_glb_validator.py` sont les fichiers non vides listés dans leurs dossiers; docs contient `PIPELINE_MESHY_GITHUB_ACTIONS.md`.

## Sous-dossiers existants observés
`game/`: bosses, characters, combat, core, enemies, inventory, progression, quests, ui, world.
`data/`: items, npcs, quests, regions.
`assets/`: animations, audio, images, materials, models, textures, vfx; `assets/models/`: bosses, characters, enemies, environment, weapons.
