---
name: board-example-to-unit-test
description: Transformer les exemples « étant donné… alors… » d'un item du board en tests unitaires dbt (unit_tests), AVANT d'écrire le modèle. À utiliser au début de chaque item qui crée ou modifie un modèle.
---

# Exemple du board → test unitaire dbt

## 1. Lire l'item

```bash
"/c/Program Files/GitHub CLI/gh.exe" issue view <n> -R lyeschalaldtr/lch-coding-agent-training-v2
```

Repérez chaque tableau d'exemple. **Si une règle de l'item n'a pas d'exemple, arrêtez-vous** : proposez l'exemple à l'utilisateur et ajoutez-le à l'item avant d'écrire le test.

## 2. Traduire mécaniquement

| Dans l'item | Dans le test |
| :--- | :--- |
| Le modèle concerné | `model:` |
| « Étant donné » : les lignes d'une source ou d'un modèle amont | `given:` → un `input: ref('…')` ou `source('…','…')` par table, `rows:` |
| « Alors » : les lignes attendues | `expect: rows:` |
| Le nom de la règle | `name: ut_<modele>__<regle>` et `description:` qui cite l'item (`#<n>`) |

Règles :
- Recopiez les valeurs **telles qu'écrites dans l'exemple**. Les entrées bronze sont du texte : `'1 234,50'`, `'03/02/2026'`.
- Ne mettez que les colonnes utiles à la règle ; dbt complète les autres par NULL.
- Les sorties attendues ne listent que les colonnes que la règle détermine.
- Un exemple du board = un test. Ne fusionnez pas deux règles dans un même test.

Gabarit :

```yaml
unit_tests:
  - name: ut_slv_ventes__retours_nets
    description: "#12 - 24 bouteilles vendues, 6 retournées : 18 nettes"
    model: slv_ventes
    given:
      - input: ref('brz_dist_fr__ventes')
        rows:
          - {code_produit: 'GIN-01', quantite: '24', type_ligne: 'VENTE'}
          - {code_produit: 'GIN-01', quantite: '6', type_ligne: 'RETOUR'}
    expect:
      rows:
        - {code_produit: 'GIN-01', bouteilles: 18}
```

## 3. Rendre le test rouge, puis commiter seul

1. Si le modèle n'existe pas : créez un **squelette** qui a les bonnes colonnes et ne renvoie rien (`where false`). Sinon dbt ne parse pas.
2. Lancez `.venv/Scripts/dbt.exe test --select "<modele>,test_type:unit"` : le test **doit échouer**. S'il passe, il ne teste rien : corrigez-le.
3. Commit seul : `test(<couche>): ajoute les tests unitaires de <règle> (#<n>)`. Le pre-commit laisse passer un test rouge.
4. Ensuite seulement, écrivez le modèle (commit `feat`).
