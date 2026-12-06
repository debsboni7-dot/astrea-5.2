# Architecture — ASTREA REBORN 5.2 (Godot 4.4)

La tranche jouable s’appuie sur des primitives 3D et n’appelle aucun service de génération d’assets. Les singletons `GameState`, `SaveManager`, `QuestManager`, `DataDB` et `EventBus` centralisent l’état sérialisable, les sauvegardes JSON versionnées, la progression, les données et les signaux.

## Flux de jeu
`npcs/npc_dialogue.gd` consomme les dialogues JSON et émet le nom du personnage, le texte et les choix. `world/test_world.gd` affiche le dialogue dans un panneau et gère la sélection au clavier (↑/↓, Entrée ou E). Le dialogue met en pause le déplacement. E interagit, J attaque, WASD déplace, Maj sprinte, Ctrl esquive, Espace saute, I ouvre l’inventaire, F équipe ou retire l’objet sélectionné et Échap ferme le panneau ou ouvre la pause.

`inventory/inventory_system.gd` fusionne les piles, consulte les définitions d’objets et gère les emplacements d’équipement. L’inventaire présente noms, quantités et descriptions; les butins des coffres et les récompenses de quête utilisent le même état `GameState.inventory`. Les armes et armures sont consommées de l’inventaire lors de l’équipement. Leurs bonus `attack` et `defense` dans `data/items/items.json` modifient les dégâts infligés et reçus. L’état `GameState.equipment` est inclus dans les sauvegardes existantes.

Les coffres persistent leur ouverture et distribuent le butin une seule fois. La quête `first_hunt` relie le dialogue, la victoire ennemie, le coffre et la récompense. Les scènes de test composent cette tranche jouable sans ressource vocale : les dialogues sont exclusivement textuels.

## Vérification et limites
`tests/test_runner.tscn` lance `tests/test_pure_systems.gd`, qui couvre les systèmes de données, le combat, les sauvegardes, le dialogue, les destinations NPC, les coffres et la quête, ainsi que l’équipement et ses statistiques. `tests/test_player_ground.gd` valide que le joueur reste posé sur le terrain. `tests/test_glb_validator.py` valide les GLB d’ingestion.

Les routines NPC ne sont plus consultatives : Astrea choisit une destination selon le créneau horaire et se déplace vers la place le jour ou la maison la nuit. Les positions cibles sont couvertes par les tests système. Le menu pause tactile propose sauvegarder, charger et reprendre avec retour d’état; le chargement restaure aussi les PV et recalcule la destination horaire. Le joueur et les personnages de validation restent des placeholders primitifs, sans voix.

## Politique assets
Respecter la limite documentée de 15 GLB. Aucun GLB généré dans cette tranche. Aucun workflow, registre d’assets ni `tools/` modifié; aucun fichier supprimé.

## Cible mobile
La cible du projet est désormais le mobile (Android visé pour une étape ultérieure; aucun export Android n’est configuré ou livré ici). Le projet utilise l’orientation paysage, `canvas_items` pour l’adaptation d’interface, le rendu Godot Compatibility (y compris sur mobile) et l’émulation tactile à la souris pour les essais sur ordinateur. Le paramètre `astrea/mobile/show_controls_on_desktop` expose les commandes pour la vérification visuelle. Le pavé tactile virtuel à gauche contrôle le déplacement, le glissement dans la zone droite oriente la caméra et des boutons tactiles déclenchent attaque (J), interaction (E), saut, esquive, sprint, inventaire (I) et pause. Les choix de dialogue et les objets de l’inventaire sont également des boutons tactiles. Les commandes tactiles s’affichent automatiquement sur un appareil tactile; `astrea/mobile/show_controls_on_desktop` (ou l’option `show_on_desktop` du script) les active pour des essais desktop. Le sprint mobile est un bouton bascule. La pause bloque les commandes de déplacement jusqu’à reprise; les actions de sauvegarde et chargement affichent leur résultat.

L’environnement `game/world/astrea_environment.tscn` est réutilisable et construit en primitives: clairière et collines avec collision, rivière, trois ponts, maison et porche, chemin, torii, lanternes et arbres à couronnes vertes/roses. Les objets répétitifs sont de faible complexité; les matériaux translucides et l’éclairage restent simples pour le mobile.
