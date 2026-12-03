## Item

Closes #<n> — <titre de l'item> (epic #<e>)

## Ce que fait la PR

<2-3 phrases : ce qui change pour les données, pas pour le code.>

## Règles métier touchées

| Règle | Exemple du board | Test unitaire |
| :--- | :--- | :--- |
| <règle> | <étant donné… alors…> | `ut_<modele>__<regle>` |

## Modèles

| Modèle | Couche | Nouveau / modifié | Grain |
| :--- | :--- | :--- | :--- |
| `<modele>` | bronze / silver / gold | | <une ligne par …> |

## Tests

- [ ] Tests unitaires commités **avant** les modèles (voir l'historique des commits)
- [ ] Tests de données sur chaque modèle livré
- [ ] Tests fonctionnels de l'item, lancés en local
- [ ] `sqlfluff lint` propre

<details><summary>Sortie de <code>dbt build --select …</code> et des tests fonctionnels</summary>

```
<coller la sortie résumée>
```

</details>

## Impact sur les chiffres

<Avant / après sur les tables du contrat, par distributeur et par mois si pertinent. « Sans objet » si aucun impact.>

## ADR

<ADR créés ou appliqués (`docs/adr/NNNN-…`). « Sans objet » sinon.>

## Points d'attention pour le relecteur

<Ce qui mérite un second regard, les hypothèses prises.>
