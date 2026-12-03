# 0002 — Bronze brut, tout en texte ; typage en silver

- **Statut** : Accepté
- **Date** : 2026-12-03
- **Item** : #5

## Contexte

Les trois distributeurs n'ont ni les mêmes formats de date et de nombre, ni les mêmes habitudes. Les conversions sont l'endroit où un pipeline se trompe en silence, et les règles métier doivent être couvertes par des tests unitaires dbt.

## Options envisagées

### Option A — Typer dès le bronze (ou au chargement)
- Pour : silver plus simple.
- Contre : la conversion se fait hors de dbt ou dans une couche sans test unitaire ; une valeur mal convertie est perdue avant toute vérification.

### Option B — Bronze tout en texte, typage en silver
- Pour : la donnée brute est conservée telle quelle ; chaque conversion (date, nombre local, devise) est testable en unitaire avec des entrées écrites comme dans le fichier.
- Contre : un peu plus de code en silver.

## Décision

Option B. Le bronze ne fait que renommer et ajouter les métadonnées de fichier ; aucun typage, filtre ni règle métier.

## Conséquences

- Les tests unitaires silver prennent des entrées texte (`'1 234,50'`).
- Le relecteur refuse un `cast` / `try_to_*` en bronze.
