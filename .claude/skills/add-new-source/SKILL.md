---
name: add-new-source
description: Intégrer un nouveau distributeur (nouvelle source de sell-out) de bout en bout, en suivant la procédure déjà appliquée aux trois premières. À utiliser quand un nouveau dossier apparaît dans data/landing/ ou qu'un changement annonce un nouveau distributeur.
---

# Intégrer une nouvelle source

> Version 1, écrite avec le harnais. **À compléter après l'intégration des deux sources du lab** (FR, US), avec les étapes et les pièges réellement rencontrés.

## Étapes

1. **Item** (skill `board-workflow`) : un item sous l'epic concerné, « Source <XX> : chargement et normalisation ».
2. **Explorer** (skill `explore-source`) : profilez tout le dossier, comparez plusieurs mois, consignez les constats dans l'item.
3. **Spécifier** : chaque particularité devient un exemple « étant donné… alors… » de l'item. Format des dates, des nombres, des retours, des versions, du fichier de contrôle : tout ce qui diffère des sources existantes.
4. **Référentiel** : le distributeur figure-t-il dans `reference/distributors.csv` ? Sa devise a-t-elle un taux dans `fx_monthly_rates.csv` ? Ses codes produits sont-ils dans `distributor_sku_mapping.csv` ? Sinon, signalez-le à l'utilisateur : ne codez rien en dur.
5. **Chargement** : suivez l'ADR de chargement existant. Un écart à cet ADR = un nouvel ADR (skill `write-adr`).
6. **Bronze** : `models/bronze/<source>/`, sources yml, modèle `brz_<source>__<objet>` tout en texte, plus les métadonnées de fichier et de version.
7. **Silver** : tests unitaires d'abord (skill `board-example-to-unit-test`), puis le modèle de normalisation qui produit **les mêmes colonnes** que les autres distributeurs. Ensuite, ajout à l'union des ventes.
8. **Rapprochement** : les totaux déclarés de la source alimentent `file_reconciliation`.
9. **Vérifier** : `dbt build --select <modèles de la source>+`, puis les tests fonctionnels. Les chiffres des autres distributeurs ne doivent pas bouger.
10. **PR** (skill `commit-and-pr`), relecture, merge. Puis mettez à jour ce skill si un piège était nouveau.

## Pièges déjà connus

_(à remplir au fil des sources)_
