# 0003 — Tests lancés en local avant chaque PR, sans CI

- **Statut** : Accepté
- **Date** : 2026-12-03
- **Item** : #5

## Contexte

Le README demande que les tests fonctionnels tournent à chaque pull request. Une CI GitHub Actions devrait se connecter à Snowflake avec des identifiants stockés dans GitHub.

## Options envisagées

### Option A — CI GitHub Actions
- Pour : exécution garantie à chaque PR, indépendante du poste.
- Contre : secrets Snowflake à confier à GitHub, temps de mise en place, sur un repo public.

### Option B — Tests en local avant chaque PR
- Pour : pas de secret hors du poste ; le relecteur peut relancer les tests lui-même.
- Contre : repose sur la discipline : à compenser par le harnais.

## Décision

Option B.

## Conséquences

- Le modèle de PR exige la sortie de `dbt build` et des tests fonctionnels.
- Le skill `commit-and-pr` impose les tests avant l'ouverture de la PR.
- L'agent `reviewer` relance les tests et refuse une PR sans preuve.
