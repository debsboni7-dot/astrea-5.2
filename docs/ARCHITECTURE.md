# Architecture proposée — ASTREA REBORN 5.2 (Godot 4.4)

Le choix de Godot/GDScript vise l’itération rapide d’un RPG solo. La scène de validation utilise seulement des primitives et n’appelle aucun service de génération d’assets.

## Modules et flux
`core` conserve état partagé, accès paresseux aux JSON, événements et sauvegarde versionnée. `npcs/npc_dialogue.gd` consomme dialogue et routine depuis `data/`; choix sans voix émettent un signal UI. `enemies/enemy_brain.gd` implémente repos/patrouille/poursuite/attaque, et passe par `CombatSystem` pour les dégâts. `world/persistent_chest.gd` consomme les données objets et persiste l’ouverture/le butin via `GameState.chests` et `SaveManager`. `test_world.gd` compose la tranche jouable : NPC -> ennemi -> coffre -> retour/récompense d’inventaire. Les actions sont E interagir, J attaquer, WASD déplacement, Maj sprint, Ctrl esquive, Espace saut.

## Tranche jouable et tests
La quête `first_hunt` enregistre les étapes dans l’état sauvegardable. Les tests GDScript couvrent dialogue/routines JSON, dégâts d’ennemi, sauvegarde du coffre et flux complet. HUD PV/endurance lit le contrôleur joueur ; points de vie sauvegardés et endurance émise via EventBus.

## Limites
Les routines sont consultables depuis le NPC mais ne déplacent pas encore l’acteur vers des lieux du monde. Les interactions de la scène de test sont une tranche verticale sans interface graphique dédiée de dialogue/inventaire; le texte est rendu dans le HUD. Les états de coffre sont sauvés par le système existant. Équipement, intérieurs, véhicules, streaming et profilage ne sont pas implémentés.

## Politique assets
Respecter la limite de 15 GLB documentée dans le registre; aucun GLB généré dans cette tranche. Aucun workflow, registre ou `tools/` modifié. Aucun fichier supprimé.
