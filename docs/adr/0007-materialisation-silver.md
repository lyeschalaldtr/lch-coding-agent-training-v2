# 0007 — Matérialiser le silver en tables

- **Statut** : Accepté (par l'utilisateur, 2026-12-03)
- **Date** : 2026-12-03
- **Item** : #8

## Contexte

`dbt_project.yml` laisse la matérialisation du silver à un ADR. Le silver type et normalise les ventes (S1, S2), les consolide (S3) et porte la dimension produit SCD2 (S4) ; le gold en lit plusieurs modèles. Les volumes sont faibles (quelques milliers de lignes par mois et par distributeur). Le bronze est en tables reconstruites à chaque exécution (ADR 0004). Le harnais refuse `--full-refresh`. Règle métier : deux exécutions de suite donnent les mêmes chiffres.

## Options envisagées

### Option A — Vues
- Pour : aucun stockage ; toujours alignées sur le bronze, même sans reconstruction du silver.
- Contre : chaque test de données et chaque modèle gold recalcule toute la chaîne de conversions ; une erreur de conversion n'apparaît qu'à la lecture ; ce qu'on consulte n'est pas forcément ce que la dernière exécution a testé.

### Option B — Tables reconstruites à chaque exécution
- Pour : ce que les tests ont vérifié est exactement ce que lit le gold ; même comportement que le bronze ; idempotent (recalcul complet, sans état) ; volumes trop faibles pour que le coût compte.
- Contre : le silver n'est à jour qu'après un `dbt build` qui le sélectionne (`--select <modèle>+` depuis le bronze).

### Option C — Incrémental
- Pour : ne retraite que les nouveaux fichiers.
- Contre : l'état dépend de l'ordre des exécutions, ce qui va contre l'ADR 0005 (sélection de version recalculée) ; un rechargement demande `--full-refresh`, refusé ; injustifié à ces volumes.

## Décision

Option B : le silver est matérialisé en tables, reconstruites à chaque exécution, pour que les tests portent sur ce que lit le gold et que deux exécutions donnent les mêmes chiffres.

## Conséquences

- Positives : `+materialized: table` sur `models/silver/` dans `dbt_project.yml`, une seule ligne ; mêmes règles que le bronze.
- Négatives / ce que ça rend plus difficile : un changement en bronze n'est visible en silver qu'après reconstruction ; à revoir si les volumes deviennent importants (nouvel ADR).
- À vérifier : test fonctionnel FR 2025-11 = 1 572 bouteilles après deux exécutions successives (#8).
