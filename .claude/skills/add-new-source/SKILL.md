---
name: add-new-source
description: Intégrer un nouveau distributeur (nouvelle source de sell-out) de bout en bout, en suivant la procédure déjà appliquée aux premières sources. À utiliser quand un nouveau dossier apparaît dans data/landing/ ou qu'un changement annonce un nouveau distributeur.
---

# Intégrer une nouvelle source

> Version 2 : complétée après l'intégration du Mexique (#23), troisième source après FR et US.

## Étapes

1. **Item** (skill `board-workflow`) : un item sous l'epic concerné, « Source <XX> : chargement et normalisation ».
2. **Explorer** (skill `explore-source`) : profilez tout le dossier, comparez plusieurs mois, consignez les constats dans l'item. Recalculez vous-même, sur les fichiers bruts, les totaux par mois et comparez-les au fichier de contrôle : c'est la référence des tests fonctionnels.
3. **Spécifier** : chaque particularité devient un exemple « étant donné… alors… » de l'item. Format des dates, des nombres, des retours, des versions, du fichier de contrôle : tout ce qui diffère des sources existantes.
4. **Référentiel** : le distributeur figure-t-il dans `reference/distributors.csv` ? Sa devise a-t-elle un taux dans `fx_monthly_rates.csv` ? Ses codes produits sont-ils dans `distributor_sku_mapping.csv` ? Sinon, signalez-le à l'utilisateur : ne codez rien en dur.
5. **Chargement** : suivez l'ADR de chargement existant (0004). Un écart à cet ADR = un nouvel ADR (skill `write-adr`).
6. **Bronze** : `models/bronze/<source>/`, sources yml, modèle `brz_<source>__<objet>` tout en texte, plus les métadonnées de fichier et de version. Test `rapprochement_lignes_fichiers` sur chaque modèle `_stage`.
7. **Silver** : tests unitaires d'abord (skill `board-example-to-unit-test`), puis le modèle de normalisation qui produit **les mêmes colonnes** que les autres distributeurs. Ensuite, ajout à l'union des ventes.
8. **Rapprochement** : les totaux déclarés de la source alimentent `file_reconciliation`.
9. **Vérifier** : `dbt build --select <modèles de la source>+`, puis les tests fonctionnels. Les chiffres des autres distributeurs ne doivent pas bouger.
10. **PR** (skill `commit-and-pr`), relecture, merge. Puis mettez à jour ce skill si un piège était nouveau.

## Ce qu'il faut toucher en dehors des modèles de la source

Une nouvelle source fait échouer, à juste titre, tout ce qui énumère les distributeurs. Cherchez-les (`grep "'FR', 'US'"`, `grep 36`) :

- `accepted_values` de `distributor_id` : `_slv_ventes.yml`, `_file_reconciliation.yml`, `_sell_out_monthly.yml` ;
- `memes_totaux_que` (`modeles: [...]`) dans `_slv_ventes.yml` ;
- `nombre_de_lignes` de `file_reconciliation` (mois × distributeurs) et le compte du test fonctionnel `gold__rapprochement_mois_reels_fiables` ;
- `tests/functional/bronze__tous_les_fichiers_du_stage_charges.sql` : y ajouter les modèles `_stage` de la source ;
- les **tests unitaires existants** de `slv_ventes` et `file_reconciliation` : chacun reçoit la nouvelle entrée vide (`- input: ref('<nouveau modèle>')` / `rows: []`).

## Pièges déjà connus

- **Fichier imbriqué (MX : une ligne JSON = une facture à plusieurs produits)** : aplati en bronze, une ligne par produit, tout en texte (`lateral flatten`, `outer => true`) ; le modèle `_stage` garde une ligne par ligne du fichier pour `rapprochement_lignes_fichiers` (ADR 0012). En silver, `file_row_number` devient le rang de la ligne de vente dans le fichier, pour garder le grain de `slv_ventes`.
- **JSON Lines** : le format de fichier `json` existant lit un objet par ligne ; aucun nouveau format n'est nécessaire.
- **Nombres JSON lus en texte** : Snowflake les lit en `DECIMAL` exact mais retire les zéros finaux (`5070.00` → `'5070'`, `1134.30` → `'1134.3'`). Vérifiez avec `dbt show --inline` avant d'écrire la valeur attendue d'un test bronze, et alignez l'exemple de l'item.
- **Retours** : chaque source a sa convention (FR : déjà négatifs dans le fichier ; US : `Type = RET` et MX : `tipo = devolucion`, avec des valeurs positives à passer en négatif). Le rapprochement aux totaux de contrôle tranche : il ne tombe juste qu'avec la bonne convention.
- **Tests unitaires et modèles amont** : dbt lit les colonnes des entrées dans l'entrepôt ; un squelette amont jamais construit fait **planter** le test au lieu de le faire échouer. `dbt run --select <squelettes amont>` avant de vérifier que le test est rouge.
- **Référentiel modifié** : reconstruisez `models/bronze/reference` avant le silver, sinon la devise de la nouvelle source sort vide (`not_null` sur `currency` échoue).
- **Build sélectif interrompu** : un test en échec saute toute la descendance (`sell_out_monthly` reste à l'état d'avant). Reconstruisez la descendance avant de lire un résultat en gold.
- **Codes inconnus** : comptez leur part par mois pendant l'exploration ; au-delà de `seuil_sku_inconnu_pct` le pipeline échoue, et ce n'est pas à corriger en dur.
