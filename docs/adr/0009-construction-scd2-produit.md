# 0009 — Construire la dimension produit SCD2 à partir des instantanés

- **Statut** : Accepté (par l'utilisateur, 2026-12-03)
- **Date** : 2026-12-03
- **Item** : #11

## Contexte

La dimension produit historisée (README, « en plus du contrat ») doit dire, pour toute date, ce qu'était un produit. Les 18 instantanés mensuels sont tous présents dès le premier chargement, dans `brz_reference__sku_master` (une ligne par SKU et par instantané, avec `snapshot_month`). Le bronze et le silver sont reconstruits à chaque exécution (ADR 0004, 0007). Le harnais refuse `--full-refresh` et les `drop`. Règle : deux exécutions de suite donnent le même résultat.

## Options envisagées

### Option A — Snapshot dbt (`dbt snapshot`, stratégie `check`)
- Pour : mécanisme standard de dbt ; capte les changements qui arriveront après la mise en service.
- Contre : un snapshot enregistre l'état **au moment de l'exécution**, pas au mois de l'instantané : les 18 mois déjà reçus donneraient une seule version par SKU, datée du jour du run (`dbt_valid_from`), et le passage `whisky` → `gin` de 2025-10 serait perdu, sauf à rejouer les instantanés un par un dans l'ordre ; l'état dépend de l'historique des exécutions (comme l'incrémental écarté par l'ADR 0007) ; le corriger demanderait de supprimer la table, ce que le harnais refuse.

### Option B — Modèle silver `dim_product` recalculé à partir de tous les instantanés
- Pour : les dates de validité viennent des données (mois de l'instantané), pas de la date d'exécution ; tout l'historique reçu est reconstruit ; recalcul complet, sans état, donc idempotent ; même matérialisation que le reste du silver (table) ; testable en unitaire à partir des exemples du board.
- Contre : il faut garder tous les instantanés dans le bronze (c'est déjà le cas) ; le calcul (îlots de lignes identiques consécutives) est à écrire et à tester.

## Décision

Option B (choix de l'utilisateur), parce que seul un calcul à partir des mois des instantanés reconstruit l'historique déjà reçu (exemple `AUR-CASKGIN-70`).

Règles de construction de l'option B :
- une version = une suite d'instantanés consécutifs où les attributs (`brand`, `category`, `bottle_ml`, `abv`, `launch_date`) sont identiques ;
- `valid_from` = premier jour du premier mois de la version ; `valid_to` = veille du `valid_from` de la version suivante (bornes incluses), vide (NULL) pour la dernière version ; `is_current` = `valid_to` vide ;
- un SKU qui disparaît des instantanés garde sa dernière version ouverte (aucun cas dans les données actuelles).

## Conséquences

- Positives : historique complet dès le premier run ; recharger les mêmes instantanés ne crée aucune version.
- Négatives / ce que ça rend plus difficile : un instantané corrigé après coup réécrit l'historique (c'est voulu : le référentiel fait foi) ; à revoir si les instantanés cessaient d'être conservés (nouvel ADR, snapshot dbt).
- À vérifier : tests unitaires des exemples de #11 ; tests de données (unicité `sku`/`valid_from`, aucun chevauchement, `bottle_ml` non nul) ; deux exécutions, même nombre de versions.
