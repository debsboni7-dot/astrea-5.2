# Architecture — ASTREA REBORN 5.2 (Godot 4.4)

La tranche jouable s’appuie sur des primitives 3D et n’appelle aucun service de génération d’assets. Les singletons `GameState`, `SaveManager`, `QuestManager`, `DataDB` et `EventBus` centralisent l’état sérialisable, les sauvegardes JSON versionnées, la progression, les données et les signaux.

## Flux de jeu
`npcs/npc_dialogue.gd` consomme les dialogues JSON et émet le nom du personnage, le texte et les choix. `world/test_world.gd` affiche le dialogue dans un panneau et gère la sélection au clavier (↑/↓, Entrée ou E). Le dialogue met en pause le déplacement. E interagit, J attaque, WASD déplace, Maj sprinte, Ctrl esquive, Espace saute, I ouvre l’inventaire, F équipe ou retire l’objet sélectionné et Échap ferme le panneau ou ouvre la pause.

`inventory/inventory_system.gd` fusionne les piles, consulte les définitions d’objets et gère les emplacements d’équipement. L’inventaire présente noms, quantités et descriptions; les butins des coffres et les récompenses de quête utilisent le même état `GameState.inventory`. Les armes et armures sont consommées de l’inventaire lors de l’équipement. Leurs bonus `attack` et `defense` dans `data/items/items.json` modifient les dégâts infligés et reçus. L’état `GameState.equipment` est inclus dans les sauvegardes existantes.

Les coffres persistent leur ouverture et distribuent le butin une seule fois. La quête `first_hunt` relie le dialogue, la victoire ennemie, le coffre et la récompense. Les scènes de test composent cette tranche jouable sans ressource vocale : les dialogues sont exclusivement textuels.

## Vérification et limites
`tests/test_runner.tscn` lance `tests/test_pure_systems.gd`, qui couvre les systèmes de données, le combat, les sauvegardes, le dialogue, les destinations NPC, les coffres et la quête, ainsi que l’équipement et ses statistiques. `tests/test_player_ground.gd` valide que le joueur reste posé sur le terrain. `tests/test_glb_validator.py` valide les GLB d’ingestion.

Les routines NPC ne sont plus consultatives : Astrea choisit une destination selon le créneau horaire et se déplace vers la place le jour ou la maison la nuit. Les positions cibles sont couvertes par les tests système. Le menu pause tactile propose sauvegarder, charger et reprendre avec retour d’état; le chargement restaure aussi les PV et recalcule la destination horaire. Le joueur et les personnages de validation restent des placeholders primitifs, sans voix. Le bouton tactile Interaction déclenche la même action E que le clavier; les dialogues JSON restent pilotables au toucher et au clavier, avec une boîte et des cibles dimensionnées pour le tactile. Les choix de dialogue et les objets de l’inventaire sont également des boutons tactiles. Le menu pause tactile propose sauvegarder, charger et reprendre avec retour d’état.

## Politique assets
Respecter la limite documentée de 15 GLB. Aucun GLB généré dans cette tranche. Aucun workflow, registre d’assets ni `tools/` modifié; aucun fichier supprimé.

## Cible mobile
La cible du projet est désormais le mobile (Android visé pour une étape ultérieure; un preset Android est présent sans clés, certificats ni keystores; aucun APK n’est livré ici). Le projet utilise l’orientation paysage, `canvas_items` pour l’adaptation d’interface, le rendu Godot Compatibility (y compris sur mobile) et l’émulation tactile à la souris pour les essais sur ordinateur. Le paramètre `astrea/mobile/show_controls_on_desktop` expose les commandes pour la vérification visuelle. Le pavé tactile virtuel à gauche contrôle le déplacement (vecteur analogique normalisé et plafonné), le glissement dans la zone droite oriente la caméra et des boutons tactiles déclenchent attaque (J), interaction (E), saut, esquive, sprint, inventaire (I) et pause. Le sprint mobile est un bouton bascule. La pause bloque les commandes de déplacement jusqu’à reprise; les actions de sauvegarde et chargement affichent leur résultat.

L’environnement `game/world/astrea_environment.tscn` est réutilisable et construit en primitives: clairière et collines avec collision, rivière, trois ponts, maison et porche, chemin, torii, lanternes et arbres à couronnes vertes/roses. Les objets répétitifs sont de faible complexité; les matériaux translucides et l’éclairage restent simples pour le mobile.

## Village et modèles CC0

Le décor conserve la place d’Astrea à `(0, 0, -3)` et sa maison de routine à `(12, 0, -15)`, conformément à `data/npcs/routine.json` et `game/npcs/npc_dialogue.gd`. Le pont oriental à `z=0` donne sur une voie de pierres vers la place; les barrières et façades modulaires restent à l’est de la voie et la zone de départ `(0, 1, 0)` est préservée. Les arbres existants demeurent en périphérie; les rochers sont réservés aux abords. Les composants de façade sont placés aux `(20,0,-7)` et `(20,0,8)`, entrées tournées vers l’ouest.

Onze modèles GLB CC0 Kenney figurent au registre: six composants du Building Kit (plancher, murs, mur de porte, fenêtre, toit et porte) et cinq éléments du Nature Kit (pont, arbre, rocher, clôture, buisson). Les modèles du Nature Kit ont été convertis d’OBJ en GLB; les primitives de décor et leurs collisions restent en place comme solution de secours. Taille combinée maîtrisée pour le mobile; le nombre respecte le plafond de 15 fichiers. Les licences sources sont archivées sous `licenses/`. La texture `assets/models/village/Textures/colormap.png` est conservée au chemin relatif attendu par les GLB du Building Kit.

## Textures terrain

Le sol de la clairière utilise `grass_main.png` en projection triplanaire répétée; les reliefs emploient `grass_varied.png`. `dirt_path.png` habille les pierres du chemin reliant les franchissements du pont et la place. Le plan d’eau utilise `water_river.png` avec transparence légère et rugosité basse; `pebbles_bank.png` est appliqué aux deux berges. Les cinq PNG 512×512 disposent de mipmaps à l’import et de filtrage mipmap linéaire. Les sources sont consignées au registre; la texture de terre brun clair du chemin provient de `sheet03_21.png`. Ces textures ne sont pas des modèles GLB et ne consomment pas le plafond de 15 GLB.
