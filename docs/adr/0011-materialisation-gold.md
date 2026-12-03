# 0011 — Matérialiser le gold en tables

- **Statut** : Accepté (par l'utilisateur, 2026-12-03)
- **Date** : 2026-12-03
- **Item** : #13 (vaut aussi pour #12)

## Contexte

`dbt_project.yml` laisse la matérialisation du gold à un ADR. Le gold porte les deux tables du contrat, `file_reconciliation` et `sell_out_monthly`, lues telles quelles par l'outil de la direction commerciale et par les tests d'acceptation. Le silver est en tables reconstruites à chaque exécution (ADR 0007). Le harnais refuse `--full-refresh`. Règle métier : deux exécutions de suite donnent les mêmes chiffres. Volumes faibles (quelques milliers de lignes).

## Options envisagées

### Option A — Vues
- Pour : toujours alignées sur le silver ; aucun stockage.
- Contre : les types du contrat (décimaux à 2 et 3 décimales, entiers) se vérifient sur une requête recalculée à chaque lecture ; l'outil de la direction et les tests d'acceptation relancent toute la chaîne ; ce que lisent les tests d'acceptation n'est pas forcément ce que les tests de données ont vérifié.

### Option B — Tables reconstruites à chaque exécution
- Pour : les tests de données portent exactement sur ce que lit la direction ; les types du contrat sont figés dans la table ; idempotent (recalcul complet sans état) ; même règle que le bronze et le silver.
- Contre : une table n'est à jour qu'après un `dbt build` qui la sélectionne.

### Option C — Incrémental
- Pour : ne retraite que les mois nouveaux.
- Contre : un fichier correctif modifie un mois déjà chargé (ADR 0005) ; l'état dépend de l'ordre des exécutions ; un rechargement demande `--full-refresh`, refusé ; injustifié à ces volumes.

## Décision

Option B : le gold est matérialisé en tables reconstruites à chaque exécution, pour que les tests vérifient exactement ce que lisent la direction et les tests d'acceptation.

## Conséquences

- Positives : `+materialized: table` sur `models/gold/` dans `dbt_project.yml`, une seule ligne ; toutes les couches suivent la même règle.
- Négatives / ce que ça rend plus difficile : un changement en amont n'est visible qu'après reconstruction (`dbt build --select <modèle>+`).
- À vérifier : deux exécutions de suite donnent les mêmes chiffres (critère et test fonctionnel de #12, condition de fin de l'epic Gold #4).
