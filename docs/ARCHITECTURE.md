# Architecture proposée — Godot 4.x

Godot 4.x et GDScript sont proposés pour l’itération rapide d’un jeu solo PC, l’éditeur de scènes intégré, le moteur 3D libre et le déploiement léger. Unity offre un vaste écosystème C# et Unreal une haute fidélité/outillage AAA, mais sont ici des coûts de pipeline et de complexité prématurés. Choix soumis à validation du propriétaire.

## Modules et flux
`core` porte événements, état, sauvegarde versionnée et accès aux données JSON. Les scènes sous `world` composent joueurs/NPC/ennemis; combat produit dégâts et réactions; progression/quests/inventory modifient l’état partagé. Signaux découplés vers UI/HUD. Données d’équilibrage résident dans `data/`; ressources visuelles dans `assets/`.

## GLB
Le projet possède déjà une limite de 15 GLB au total : respecter ce plafond strict, y compris variantes/LOD si elles sont des fichiers GLB. Budget proposé pour chaque asset : personnages <50k triangles, environnement <20k, arme <10k; textures jusqu’à 2K personnage et 1K petits accessoires; taille cible <20 Mo par GLB (à affiner selon le registre et le budget mémoire). Prévoir LOD 0/1/2, atlas lorsque pertinent, compression de textures et meshopt après vérification qualité. Ne pas générer d’asset dans cette étape. Le joueur contient un unique point de remplacement du placeholder par GLB.

## Jalons
1. Valider ce choix et stabiliser interfaces/types/sauvegarde.
2. Compléter combat, IA navigation, dialogue branché et inventaire/équipement.
3. Construire la tranche verticale Astrea puis tests automatisés.
4. Streaming de chunks et outils de profilage.
5. Intégration contrôlée d’assets dans le quota GLB et optimisation PC.

Les interfaces intérieurs, montures, bateaux, routines, dialogues, coffre et UI sont à terminer avant contenu de production.
