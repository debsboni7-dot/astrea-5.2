# Architecture proposée — Godot 4.x

Godot 4.x et GDScript sont proposés pour l’itération rapide d’un jeu solo PC, l’éditeur de scènes intégré, le moteur 3D libre et le déploiement léger. Unity offre un vaste écosystème C# et Unreal une haute fidélité/outillage AAA, mais sont ici des coûts de pipeline et de complexité prématurés. Choix soumis à validation du propriétaire.

## Modules et flux
`core` porte événements, état, sauvegarde versionnée et accès aux données JSON. Les scènes sous `world` composent joueurs/NPC/ennemis; combat produit dégâts et réactions; progression/quests/inventory modifient l’état partagé. Signaux découplés vers UI/HUD. Données d’équilibrage résident dans `data/`; ressources visuelles dans `assets/`.

## GLB
Le projet possède déjà une limite de 15 GLB au total : respecter ce plafond strict, y compris variantes/LOD si elles sont des fichiers GLB. Budget proposé pour chaque asset : personnages <50k triangles, environnement <20k, arme <10k; textures jusqu’à 2K personnage et 1K petits accessoires; taille cible <20 Mo par GLB (à affiner selon le registre et le budget mémoire). Prévoir LOD 0/1/2, atlas lorsque pertinent, compression de textures et meshopt après vérification qualité. Ne pas générer d’asset dans cette étape. Le joueur contient un unique point de remplacement du placeholder par GLB.

## État réel au 5 décembre 2026
- Socle exécuté avec Godot 4.4.1 : import headless et scène principale vérifiés après corrections.
- Suite automatisée `tests/test_runner.tscn` : 10 assertions couvrant piles d’inventaire, dégâts, réaction élémentaire, démarrage/progression/achèvement d’une quête et aller-retour JSON de sauvegarde.
- État de partie persistant : progression, inventaire, équipement (données seulement), quêtes, coffres, PV et horloge.
- La scène de test affiche un HUD indicatif (PV/endurance/quête/horloge) et un menu pause avec commandes de sauvegarde/chargement. « E » fait progresser la quête en mode démonstration ; ce n’est pas une interaction spatiale.

## Feuille de route — reste à faire
1. Valider le choix du moteur et stabiliser interfaces/types/sauvegarde.
2. Tranche Astrea jouable : dialogue branché, routines NPC en jeu, ennemi idle/patrouille/poursuite/attaque, coffre persistant réellement interactif et quête de bout en bout.
3. Équipement actif, inventaire et interface d’équipement ; relier PV/endurance aux composants de jeu.
4. Intérieurs, montures/bateaux et streaming : interfaces seulement, chargement/conduite/chunks non implémentés.
5. Intégration contrôlée d’assets dans le quota GLB et profilage PC.

Les interactions HUD et la complétion de quête de cette scène sont une démonstration technique, pas une tranche de gameplay achevée. Dialogue, routines NPC, IA ennemie complète, coffre exploitable et équipement restent à implémenter. Les stubs de streaming, intérieurs et véhicules restent documentés.
