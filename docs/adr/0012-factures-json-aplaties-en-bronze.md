# 0012 — Factures JSON imbriquées (MX) : aplaties en bronze, une ligne par produit

- **Statut** : Accepté (par l'utilisateur, 2026-12-03)
- **Date** : 2026-12-03
- **Item** : #23

## Contexte

Le distributeur Mexique envoie ses ventes en JSON Lines (`ventas_AAAA-MM.jsonl`) : une ligne du fichier est une **facture** `{factura, fecha, tipo, cliente, lineas: [{codigo, cantidad, importe}, …]}`, avec 1 à 4 produits par facture (666 factures, 1 654 lignes produit sur 6 mois). FR et US livrent déjà une ligne par produit, et le silver attend une ligne par ligne de vente (`slv_ventes`).

Contraintes :
- ADR 0002 : le bronze garde le brut en texte, sans typage, filtre, règle métier ni jointure ;
- ADR 0004 : bronze lu directement sur le stage ; le test `rapprochement_lignes_fichiers` compare, par fichier, les lignes du modèle aux lignes physiques du fichier ;
- les conversions doivent rester testables en unitaire en silver.

Il faut décider dans quelle couche une facture devient des lignes de vente.

## Options envisagées

### Option A — Aplatir en bronze
- `brz_dist_mx__ventes_stage` lit le fichier avec le format JSON existant : une ligne par facture, champs de la facture extraits en texte, `lineas` gardé en texte JSON. Le test `rapprochement_lignes_fichiers` s'y applique tel quel (une facture = une ligne physique).
- `brz_dist_mx__ventes` déplie `lineas` (`lateral flatten`, `outer => true`) : une ligne par produit, les champs de la facture répétés, `codigo`, `cantidad`, `importe` extraits en texte, plus `line_number` (position dans la facture, à partir de 1).
- Pour : le silver MX a la même forme que FR et US (une ligne bronze = une ligne de vente) ; le dépliage est une restructuration sans typage ni filtre, testable en unitaire en bronze ; les métadonnées de fichier et de ligne (`file_row_number`, `line_number`) identifient chaque ligne de vente.
- Contre : le bronze `brz_dist_mx__ventes` n'a plus le grain du fichier (le stage le garde) ; `lateral flatten` est une jointure avec une fonction de table, à distinguer des jointures interdites par l'ADR 0002.

### Option B — Bronze à la facture, aplatir en silver
- Le bronze garde une ligne par facture, `lineas` en texte JSON brut ; `slv_ventes_mx` parse, déplie et type.
- Pour : bronze exactement au grain du fichier.
- Contre : le silver MX mêle restructuration et typage dans le même modèle ; ses tests unitaires prennent des tableaux JSON en entrée ; le silver MX diffère des autres sources dès sa première étape.

## Décision

Option A (choisie par l'utilisateur) : les factures sont aplaties en bronze, une ligne par produit, tout en texte ; le stage garde le grain du fichier pour le contrôle des lignes.

## Conséquences

- Positives : `slv_ventes_mx` suit le modèle de `slv_ventes_us` (date, type de ligne, signe, devise) ; l'ajout à `slv_ventes` et à `file_reconciliation` est une union de plus.
- Négatives / ce que ça rend plus difficile : la clé d'une ligne bronze MX est `file_name || file_row_number || line_number` ; une facture sans `lineas` donne une ligne aux colonnes produit vides (`outer => true`), que les tests `not_null` du silver font échouer plutôt que de la perdre.
- En silver, `slv_ventes_mx.file_row_number` est le rang de la ligne de vente dans le fichier (par facture, puis par produit) : `slv_ventes` garde son grain `distributor_id || file_name || file_row_number` et les mêmes colonnes pour les trois distributeurs ; la facture d'origine se retrouve en bronze par ce même ordre.
- Règle d'interprétation de l'ADR 0002 : `lateral flatten` sur une colonne de la même ligne n'est pas une jointure entre sources ; il est permis en bronze pour une source imbriquée.
- À vérifier : test `rapprochement_lignes_fichiers` sur `brz_dist_mx__ventes_stage` (factures = lignes physiques) ; 1 654 lignes dans `brz_dist_mx__ventes` ; test fonctionnel : bouteilles nettes MX = `control` sur les 6 mois.
