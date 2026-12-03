---
paths:
  - "models/**/*.sql"
  - "models/**/*.yml"
  - "macros/**/*.sql"
  - "snapshots/**"
---

# Conventions des modèles dbt

Le lint (SQLFluff) et la compilation sont vérifiés par la machine (hook post-modification, pre-commit).
Ce qui suit relève du jugement : appliquez-le, le relecteur le vérifie.

## Couches

| Couche | Dossier | Préfixe | Contenu | Interdit |
| :--- | :--- | :--- | :--- | :--- |
| Bronze | `models/bronze/<source>/` | `brz_<distributeur\|reference>__<objet>` | Les colonnes brutes, **toutes en texte**, renommées en snake_case, plus les métadonnées de chargement (fichier, version, date de chargement) | Typage, filtre, règle métier, jointure |
| Silver | `models/silver/` | `slv_<objet>`, `dim_<objet>`, `fct_<objet>` | Typage (dates, nombres, formats locaux), nettoyage, règles métier, dimension produit SCD2 | Colonnes du contrat calculées en double |
| Gold | `models/gold/` | **noms exacts du contrat** : `sell_out_monthly`, `file_reconciliation` | Les deux tables du contrat, colonnes en minuscules, exactement celles du README | Toute colonne hors contrat |

- Le typage se fait en silver, jamais en bronze : les conversions (dates, nombres, devises) doivent être testables en unitaire.
- Une source = un fichier `_<source>__sources.yml` dans son dossier bronze.
- Chaque modèle a son `.yml` (`_<modele>.yml` ou un yml par dossier) avec description et tests de données.

## Style SQL

- Une CTE par étape, nommée par ce qu'elle produit (`ventes_typees`, `retours_nets`), et une CTE finale `final`.
- Colonnes listées explicitement, pas de `select *` (y compris dans les CTE d'import).
- Une règle métier appliquée = un commentaire d'une ligne qui la nomme (ex. `-- règle : retours nets`).
- Montants : `number(18, 2)` ; volumes : `number(18, 3)` ; arrondi seulement en gold.
- Pas de valeur codée en dur qui viendrait d'un référentiel (taux, contenances, codes) : on joint le référentiel.
