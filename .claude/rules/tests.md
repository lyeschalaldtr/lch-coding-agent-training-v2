---
paths:
  - "models/**/*.yml"
  - "tests/**"
---

# Tests

## Quatre sortes de tests (ne pas les confondre)

| Test | Où | Quand |
| :--- | :--- | :--- |
| Unitaire dbt (`unit_tests`) | yml du modèle | **Avant** le modèle, depuis les exemples du board (skill `board-example-to-unit-test`) |
| Données (`data_tests`) | yml du modèle | Sur chaque modèle livré : unicité du grain, non-nullité, valeurs autorisées |
| Fonctionnel | `tests/functional/` | Depuis les critères de l'item ; lancés en local avant chaque PR (pas de CI) |
| Acceptation | remis par le formateur | Après construction des deux tables du contrat |

## TDD

1. Le test unitaire vient des exemples « étant donné… alors… » de l'item, **jamais du code**. Si un exemple manque, on l'ajoute d'abord sur le board.
2. Commit `test(<couche>): …` : le test unitaire, plus au besoin un **squelette** du modèle (bonnes colonnes, `where false`) pour que dbt parse. Ce commit est rouge.
3. Commit `feat(<couche>): …` : le modèle qui fait passer le test.
4. Interdit : modifier un test pour le faire passer sans que l'item du board ait changé.

## Données de test

- Les entrées bronze sont en texte : écrivez-les telles qu'elles arrivent dans le fichier (`'1 234,50'`, `'03/02/2026'`).
- Ne mettez que les colonnes utiles à la règle testée.
- Un test par règle, nommé `ut_<modele>__<regle>`.
