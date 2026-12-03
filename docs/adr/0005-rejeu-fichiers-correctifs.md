# 0005 — Rejouer un fichier correctif

- **Statut** : Accepté (par l'utilisateur, 2026-12-03)
- **Date** : 2026-12-03
- **Item** : #7

## Contexte

Un distributeur peut renvoyer le fichier d'un mois déjà reçu (FR : `ventes_2025-11_v1.csv` puis `ventes_2025-11_v2.csv`). Règle métier : « la dernière version d'un mois remplace la précédente, même après plusieurs exécutions » (mars v1 1 200, mars v2 1 150 : le pipeline affiche 1 150, jamais 2 350). `file_reconciliation` doit aussi exposer `file_version`, la version retenue.

## Options envisagées

### Option A — Ne garder que la dernière version dès le bronze
- Pour : silver plus simple.
- Contre : le bronze n'est plus le reflet fidèle de `landing/` ; une version disparaît sans trace ; c'est un filtre en bronze, contraire à l'ADR 0002 ; impossible de comparer v1 et v2.

### Option B — Toutes les versions en bronze, la plus haute retenue en silver
- Le bronze garde chaque fichier avec `file_version` (texte, tiré du nom ; `1` pour un fichier sans suffixe de version, comme les fichiers US).
- Le silver retient, par distributeur et par mois de fichier, les lignes de la version la plus haute (`file_version` comparée en entier).
- Pour : bronze fidèle et complet ; règle testable en unitaire en silver (deux versions en entrée, une seule en sortie) ; idempotent, car la sélection est recalculée à chaque exécution et ne dépend pas de l'ordre d'arrivée.
- Contre : chaque modèle silver de ventes applique la sélection (à factoriser si elle se répète).

### Option C — Fusion incrémentale (`merge`) par mois
- Pour : ne retraite que les mois reçus.
- Contre : l'état dépend de l'ordre des exécutions ; un rechargement complet demande `--full-refresh`, refusé par le harnais ; volumes trop faibles pour justifier l'incrémental.

## Décision

Option B : toutes les versions en bronze, la version la plus haute par distributeur et par mois retenue en silver. Elle respecte l'ADR 0002 et rend la règle testable.

## Conséquences

- Positives : `file_reconciliation.file_version` vient directement de la version retenue ; v1 reste consultable en bronze.
- Négatives / ce que ça rend plus difficile : la version se compare en entier, pas en texte (`'10'` > `'9'`) : le cast se fait en silver.
- À vérifier : test unitaire silver (S1) « mois avec v1 et v2 → seules les lignes v2 » ; test fonctionnel : deux exécutions donnent les mêmes chiffres pour 2025-11.
