# Meshy -> GitHub Actions -> ASTREA 5.2

## État
Ce pipeline publie une tâche Meshy déjà terminée. Il ne crée pas de tâche Meshy et ne consomme donc aucun crédit Meshy à lui seul. Aucun workflow n'a été lancé pendant son installation.

## Pré-requis GitHub
Dans Settings > Secrets and variables > Actions du dépôt :

1. Ajouter le secret `MESHY_API_KEY` avec une clé API Meshy.
2. Ajouter la variable `MESHY_DOWNLOAD_HOSTS` avec les noms d'hôtes exacts réellement observés dans les réponses `model_urls.glb`, séparés par des virgules. Ne pas deviner ces domaines. Le pipeline refuse le téléchargement tant que cette liste n'est pas configurée.
3. Garder le dépôt public pour le régime gratuit des runners standards annoncé pour les dépôts publics. Les limites GitHub peuvent évoluer.

Ne jamais placer une clé API, une URL signée ou un jeton dans les entrées du workflow, le registre, les fichiers du dépôt ou les logs.

## Utilisation Android
Ouvrir Actions dans le dépôt, choisir Meshy GLB ingest, puis Run workflow. Saisir l'identifiant d'une tâche Image-to-3D Meshy déjà terminée, la catégorie et le nom sans extension. Le workflow récupère la tâche via l'API Meshy et télécharge le GLB sans transfert manuel.

## Garde-fous
- Seul `ai_model == meshy-6-lite` est accepté.
- Seul l'état `SUCCEEDED` est accepté.
- URL HTTPS et hôte correspondant exactement à `MESHY_DOWNLOAD_HOSTS`; redirections refusées; aucun Authorization envoyé à l'hôte de téléchargement.
- Taille maximale : 40 MiB.
- GLB 2.0 : magic, version, longueur, chunks, JSON initial, version glTF 2.0 et cohérence du buffer binaire contrôlés.
- Un seul workflow d'ingestion à la fois ; push non-force sur main. Un conflit Git interrompt le push.
- Maximum 15 chemins GLB uniques comptés dans les fichiers présents et le registre.
- Relance identique idempotente. Destination existante avec contenu différent refusée.
- Après push, le contenu distant est relu et le SHA-256 comparé. En cas d'échec, aucune suppression automatique : examiner le dépôt avant relance.

## Limites connues
- Les domaines Meshy ne sont pas préconfigurés : domaine exact et redirections ne sont pas vérifiés par une tâche réelle. Le pipeline est volontairement fermé tant que la variable n'est pas renseignée.
- L'API doit renvoyer `ai_model: meshy-6-lite`, sinon publication refusée.
- Le pipeline publie uniquement des tâches déjà générées. La création de références et les générations payantes restent hors workflow et nécessitent une autorisation préalable.
- Le plafond est fiable pour les écritures passant par ce workflow sérialisé. Les écritures manuelles ou autres workflows dans `assets/models/` doivent être évités. Le push non-force empêche l'écrasement concurrent, mais n'est pas un verrou global.
- Validation structurelle GLB, pas remplacement d'un validateur glTF complet ni d'un scan de sécurité.
