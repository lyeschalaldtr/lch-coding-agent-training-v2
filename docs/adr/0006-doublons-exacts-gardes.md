# 0006 — Garder les lignes de vente strictement identiques

- **Statut** : Accepté (par l'utilisateur, 2026-12-03)
- **Date** : 2026-12-03
- **Item** : #8 (vaut aussi pour #9)

## Contexte

L'exploration (#7) a trouvé des lignes strictement identiques (mêmes date, code produit, quantité, montant, client) dans 7 fichiers FR et 14 fichiers US. Ces lignes sont **comptées dans les totaux déclarés** par les distributeurs (ligne `TOTAL` en FR, `.ctl` aux US) : avec elles, chaque mois FR et US tombe juste sur les bouteilles.

Le fichier ne porte aucun identifiant de transaction : rien ne permet de distinguer un doublon technique de deux ventes réelles identiques (deux commandes du même produit par le même client le même jour). La règle de rapprochement (0,5 % d'écart, item #13) dépend directement de ce choix.

L'utilisateur a tranché sur l'item #8 : les doublons exacts sont gardés. Cet ADR le trace.

## Options envisagées

### Option A — Garder toutes les lignes
- Pour : le pipeline compte ce que le distributeur déclare et facture ; le rapprochement tombe juste sur les 18 mois FR et US ; aucune vente réelle ne disparaît ; pas de règle inventée sans l'analyste.
- Contre : si certaines lignes sont de vrais doublons techniques, les volumes sont surestimés, sans signal.

### Option B — Dédoublonner en silver (une ligne par combinaison de colonnes)
- Pour : protège d'un éventuel envoi en double d'une même ligne.
- Contre : retire des bouteilles que le distributeur a déclarées ; les mois concernés s'écartent de leurs totaux déclarés et risquent d'être marqués non fiables à tort ; décision métier prise sans l'analyste.

### Option C — Garder les lignes et les signaler (indicateur `is_duplicate`)
- Pour : garde les chiffres de l'option A et rend les doublons visibles.
- Contre : colonne hors contrat qui ne sert à aucune sortie aujourd'hui ; à ajouter si l'analyste le demande.

## Décision

Option A : toutes les lignes sont gardées, doublons exacts compris, parce que les totaux déclarés les incluent et qu'aucun identifiant ne permet de les distinguer de ventes réelles.

## Conséquences

- Positives : `computed_bottles` = `declared_bottles` sur tous les mois réels ; le silver garde une ligne par ligne de fichier (`file_name`, `file_row_number`), donc chaque doublon reste traçable jusqu'à sa ligne d'origine.
- Négatives / ce que ça rend plus difficile : aucun test d'unicité ne peut porter sur les colonnes métier d'une vente ; le grain des ventes silver est (`file_name`, `file_row_number`).
- À vérifier : test unitaire « deux lignes strictement identiques → deux lignes » (S1, S2) ; rapprochement par mois, somme des bouteilles = total déclaré (0 écart sur les 18 mois FR et US).
