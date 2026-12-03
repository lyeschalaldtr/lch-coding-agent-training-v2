---
name: explore-source
description: Profiler un fichier ou un dossier de data/landing/ AVANT d'écrire son chargement ou son modèle bronze. À utiliser dès qu'une source est touchée pour la première fois, ou qu'un nouveau fichier arrive.
---

# Explorer une source

Ne devinez jamais le format d'un fichier. Un mauvais séparateur ou un mauvais format de date ne lève aucune erreur : il donne des chiffres faux.

## 1. Profiler sans tout lire

```bash
.venv/Scripts/python.exe .claude/skills/explore-source/profile_source.py data/landing/<dossier>            # vue d'ensemble
.venv/Scripts/python.exe .claude/skills/explore-source/profile_source.py data/landing/<dossier>/<fichier>  # un fichier
```

Le script lit seulement la tête (64 Ko) pour l'encodage et le séparateur. Il parcourt ensuite le fichier en flux pour compter les lignes, les largeurs et les doublons, sans le charger en mémoire ni dans le contexte.

## 2. Vérifier à la main ce que le script ne tranche pas

Lisez seulement quelques lignes ciblées (`Read` avec `offset`/`limit`, `head`, `tail`), jamais un fichier entier.

- **Dates ambiguës** (`DD/MM` ou `MM/DD`) : cherchez une valeur > 12 en première ou en seconde position.
- **Nombres** : virgule ou point décimal ? Séparateur de milliers ? Négatifs entre parenthèses ou avec signe ?
- **Lignes qui ne sont pas des ventes** : totaux, en-têtes répétés, pied de fichier, lignes vides. Comparez à la largeur dominante.
- **Retours** : quantité négative, colonne de type, ou fichier séparé ?
- **Versions** (`_v2`…) et **fichiers compagnons** (`control_*`, `.ctl`) : que contiennent-ils ? Totaux déclarés ?
- **Comparez plusieurs mois** du même distributeur : le format change-t-il en cours d'année (colonnes, encodage, séparateur) ?
- **Comptez avant d'affirmer** : ne concluez jamais sur une sortie tronquée (voir les Leçons de `AGENTS.md`).

## 3. Consigner

- Écrivez les constats dans l'item du board de la source (`gh issue comment <n> --body-file …`) : un tableau par fichier type, plus la liste des pièges.
- Chaque piège devient un exemple « étant donné… alors… » de l'item, donc un futur test unitaire.
- Un choix de chargement (format de fichier Snowflake, gestion des versions) → skill `write-adr`.
