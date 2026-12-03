# 0008 — Attributs produit pris à la date de vente

- **Statut** : Accepté (par l'utilisateur, 2026-12-03)
- **Date** : 2026-12-03
- **Item** : #11

## Contexte

Le référentiel produits arrive en 18 instantanés mensuels (`sku_master_AAAA-MM.csv`). Un produit peut changer d'un instantané à l'autre : `AUR-CASKGIN-70` passe de `whisky` à `gin` en 2025-10. Le gold (G1) calcule les litres à partir de la contenance (`bottle_ml`) et doit choisir quelle version du produit appliquer à une vente. L'utilisateur a tranché dans l'item #11 : la version valide à la date de vente.

## Options envisagées

### Option A — Version valide à la date de vente
- Pour : une vente garde les attributs qu'avait le produit quand elle a eu lieu ; les chiffres d'un mois passé ne bougent pas quand le référentiel change ; même logique que la correspondance datée (README, #10).
- Contre : jointure par intervalle (`sale_date between valid_from and coalesce(valid_to, …)`) au lieu d'une égalité ; demande une dimension sans chevauchement de périodes.

### Option B — Version courante (dernier instantané)
- Pour : jointure simple sur `sku` ; une seule version par produit.
- Contre : un changement de référentiel réécrit l'historique (litres, catégorie des mois passés) ; contraire au besoin « ce qu'était un produit à cette date ».

## Décision

Option A : toute vente prend les attributs produit (contenance, catégorie, marque, degré) de la version valide à sa date de vente, décision de l'utilisateur (#11).

## Conséquences

- Positives : historique stable ; la dimension SCD2 (ADR 0009) sert directement au calcul des litres en G1.
- Négatives / ce que ça rend plus difficile : la jointure en G1 est une jointure par intervalle ; une vente antérieure à la première version d'un SKU ne trouve aucun attribut (à traiter en G1).
- À vérifier : tests de données de `dim_product` (unicité `sku`/`valid_from`, aucun chevauchement) ; test unitaire « au plus une version valide par date et SKU ».
