---
name: write-adr
description: Écrire un ADR (Architectural Decision Record, format MADR allégé) dès qu'un choix d'architecture se présente — chargement des fichiers, rejeu des correctifs, matérialisation, modélisation, outil de test. À faire avant le code qui dépend du choix.
---

# Écrire un ADR

1. **Est-ce un ADR ?** Oui si le choix est durable, coûteux à défaire, ou si un relecteur se demanderait « pourquoi comme ça ? ». Non pour un détail de style (c'est une convention).
2. **Numéro** : le suivant dans `docs/adr/` (`0004-…`). Fichier `docs/adr/NNNN-<slug-court>.md`.
3. **Remplir** `template.md` (même dossier que ce skill) :
   - au moins **deux options** réellement envisagées, avec leurs pour et contre ;
   - la décision, en une phrase ;
   - les conséquences, y compris ce que le choix rend plus difficile.
4. **Statut** : `Proposé` tant que l'utilisateur n'a pas tranché. **Vous ne passez jamais un ADR à `Accepté` vous-même** : présentez les options et attendez la décision.
5. **Lier** : l'ADR cite l'item du board (`#<n>`), et l'item ou la PR cite l'ADR.
6. Un ADR accepté ne se réécrit pas : un changement de décision = un nouvel ADR qui le remplace (`Remplacé par NNNN`).
