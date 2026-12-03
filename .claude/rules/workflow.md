# Travail au quotidien

- Un item du board à la fois. Pas d'item, pas de modification : créez ou demandez l'item d'abord (skill `board-workflow`).
- Une branche par item : `<type>/<n°issue>-<slug>`, depuis `main` à jour. Jamais de commit sur `main`.
- Petits commits conventionnels (skill `commit-and-pr`).
- Un choix d'architecture = un ADR dans `docs/adr/` (skill `write-adr`), avant le code qui en dépend.
- Avant de dire « fini » : `dbt build --select <modèles de l'item>+` vert, SQLFluff propre, tests fonctionnels de l'item verts, verdict de l'agent `reviewer` posté sur la PR.
- Une nouvelle session de chat par item.
- Quand l'agent se trompe : ajoutez une leçon datée dans `AGENTS.md`, ou corrigez le skill ou le hook concerné.
