# 0004 — Charger les fichiers de landing dans Snowflake

- **Statut** : Accepté (par l'utilisateur, 2026-12-03)
- **Date** : 2026-12-03
- **Item** : #7

## Contexte

Rien n'est chargé dans Snowflake : les fichiers sont dans `data/landing/` (19 fichiers FR, 18 `.csv` + 18 `.ctl` US, 21 référentiels). Le bronze doit les garder tels quels, en texte (ADR 0002), avec le nom du fichier et les métadonnées qu'on en tire (distributeur, mois, version).

Contraintes :
- formats différents par source : FR en `;` avec BOM et ligne `TOTAL`, US en `,` avec montants entre guillemets, `.ctl` en JSON ;
- le rechargement doit être idempotent : charger deux fois le même fichier ne crée aucun doublon ;
- les identifiants Snowflake restent dans le profil dbt : aucun script ne les lit à part dbt ;
- le harnais refuse `dbt run-operation`, `drop`/`truncate`/`delete` et un build complet sans accord.

## Options envisagées

### Option A — Seeds dbt
- Pour : rien à installer, `dbt seed` charge un CSV en table.
- Contre : une seed par fichier (76 tables) ou une concaténation préalable qui modifie le brut ; pas de nom de fichier dans la table ; les `.ctl` JSON ne passent pas ; seeds conçues pour de petits référentiels, pas pour des flux mensuels.

### Option B — Script Python (connecteur Snowflake) : PUT + COPY INTO dans des tables brutes
- Pour : méthode classique d'ingestion, historique de chargement de COPY.
- Contre : le script doit se connecter à Snowflake, donc lire les identifiants hors de dbt (interdit par le harnais) ; l'idempotence repose sur l'historique de COPY (64 jours) ou sur un `delete`/`truncate` refusé par le garde ; un outil de plus à lancer hors de dbt.

### Option C — Stage interne alimenté par dbt, bronze lu directement sur le stage
- Un stage interne `landing` et un format de fichier par forme de fichier (CSV `;`, CSV `,`, JSON), créés `if not exists`.
- Chaque modèle bronze a un `pre_hook` qui envoie ses fichiers sur le stage (`put file://data/landing/<dossier>/<motif> @landing/<dossier>/ overwrite = true auto_compress = false`), puis lit le stage : `select $1, $2, …, metadata$filename, metadata$file_row_number from @landing/<dossier>/ (file_format => …, pattern => …)`.
- Bronze matérialisé en `table`, reconstruite à chaque exécution à partir des fichiers du stage.
- Pour : tout passe par dbt et son profil (aucun identifiant ailleurs) ; idempotent par construction (`overwrite = true` remplace le fichier, la table est recalculée, jamais ajoutée) ; `metadata$filename` donne le nom du fichier, d'où distributeur, mois et version ; Snowflake retire le BOM (`skip_byte_order_mark`, défaut) et les guillemets CSV (`field_optionally_enclosed_by = '"'`) sans autre transformation ; les `.ctl` se lisent avec un format JSON.
- Contre : chaque exécution du bronze renvoie les fichiers (quelques centaines de Ko : négligeable) ; un fichier retiré de `landing/` reste sur le stage tant qu'on ne le supprime pas (le motif de chaque modèle et le test de rapprochement le rendent visible) ; le chemin `file://` est relatif au dossier depuis lequel on lance dbt (la racine du projet).

### Option D — Tables externes
- Pour : lecture des fichiers sans copie.
- Contre : demandent un stage externe (S3, Azure, GCS) dont le lab ne dispose pas.

## Décision

Option C : stage interne alimenté par les `pre_hook` des modèles bronze, bronze en tables reconstruites à partir du stage. C'est la seule option qui reste entièrement dans dbt, sans identifiant hors du profil, et qui est idempotente sans suppression.

## Conséquences

- Positives : `dbt build --select bronze` suffit à charger ; un nouveau fichier déposé dans `landing/` est pris à l'exécution suivante ; les métadonnées de fichier viennent de `metadata$filename`.
- Négatives / ce que ça rend plus difficile : un fichier supprimé de `landing/` doit être retiré du stage à la main (`remove @landing/…`, avec l'accord de l'utilisateur) ; les tables bronze ne gardent pas d'historique des chargements (le stage est la seule copie du brut).
- Les colonnes JSON des `.ctl` sont extraites en texte (`$1:bottles::varchar`) : c'est une extraction, pas un typage métier (ADR 0002 respecté).
- À vérifier :
  - test de données de rapprochement : pour chaque fichier, nombre de lignes bronze = nombre de lignes du fichier lu ligne à ligne sur le stage, en-tête exclu ;
  - deux exécutions successives de `dbt build --select bronze` donnent les mêmes comptes par fichier.
