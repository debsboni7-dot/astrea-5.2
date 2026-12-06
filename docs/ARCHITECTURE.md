# Architecture — ASTREA REBORN 5.2 (Godot 4.4)

La tranche jouable s’appuie sur des primitives 3D et n’appelle aucun service de génération d’assets. Les singletons `GameState`, `SaveManager`, `QuestManager`, `DataDB` et `EventBus` centralisent l’état sérialisable, les sauvegardes JSON versionnées, la progression, les données et les signaux.

## Flux de jeu
`npcs/npc_dialogue.gd` consomme les dialogues JSON et émet le nom du personnage, le texte et les choix. `world/test_world.gd` affiche le dialogue dans un panneau et gère la sélection au clavier (↑/↓, Entrée ou E). Le dialogue met en pause le déplacement. E interagit, J attaque, WASD déplace, Maj sprinte, Ctrl esquive, Espace saute, I ouvre l’inventaire, F équipe ou retire l’objet sélectionné et Échap ferme le panneau ou ouvre la pause.

`inventory/inventory_system.gd` fusionne les piles, consulte les définitions d’objets et gère les emplacements d’équipement. L’inventaire présente noms, quantités et descriptions; les butins des coffres et les récompenses de quête utilisent le même état `GameState.inventory`. Les armes et armures sont consommées de l’inventaire lors de l’équipement. Leurs bonus `attack` et `defense` dans `data/items/items.json` modifient les dégâts infligés et reçus. L’état `GameState.equipment` est inclus dans les sauvegardes existantes.

Les coffres persistent leur ouverture et distribuent le butin une seule fois. La quête `first_hunt` relie le dialogue, la victoire ennemie, le coffre et la récompense. Les scènes de test composent cette tranche jouable sans ressource vocale : les dialogues sont exclusivement textuels.

## Vérification et limites
`tests/test_runner.tscn` lance `tests/test_pure_systems.gd`, qui couvre les systèmes de données, le combat, les sauvegardes, le dialogue, les coffres et la quête, ainsi que l’équipement et ses statistiques. `tests/test_glb_validator.py` valide les GLB d’ingestion.

Les routines NPC restent consultatives; l’interface est une tranche de validation plutôt qu’un écran final. Les modèles du joueur et de l’environnement sont des placeholders primitifs.

## Politique assets
Respecter la limite documentée de 15 GLB. Aucun GLB généré dans cette tranche. Aucun workflow, registre d’assets ni `tools/` modifié; aucun fichier supprimé.
