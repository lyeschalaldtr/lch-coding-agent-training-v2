---
name: commit-and-pr
description: Commiter et ouvrir une pull request selon les conventions du projet — branche par item, Conventional Commits, modèle de PR data, vérifications locales, relecture par l'agent reviewer, merge. À utiliser à chaque commit et pour chaque PR.
---

# Commiter et ouvrir une pull request

## Branche

- Une branche par item, depuis `main` à jour : `git switch main && git pull --ff-only && git switch -c <type>/<n>-<slug>`.
- Jamais de commit sur `main`, jamais de push forcé, jamais de `--no-verify` (le hook `guard.py` les refuse).

## Commits

- Format Conventional Commits, vérifié par le hook `commit-msg` : `<type>(<scope>): <résumé ≤ 72 car.>`
  - types : `feat` (modèle), `test` (tests seuls), `fix`, `docs` (ADR, docs), `chore` (outillage, harnais), `refactor`, `style`, `perf`, `build`, `revert` ;
  - scopes : `bronze`, `silver`, `gold`, `harnais`, `adr`, ou le nom de la source (`dist-fr`).
- Corps : le pourquoi, et la référence de l'item (`Refs #<n>`).
- Petits commits : un commit = une intention. L'ordre TDD se voit dans l'historique : `test(...)` avant `feat(...)`.
- Ne commitez que des fichiers que vous avez relus (`git add <fichiers>`, pas `git add -A`).

## Avant d'ouvrir la PR (en local, pas de CI)

```bash
.venv/Scripts/sqlfluff.exe lint models
.venv/Scripts/dbt.exe build --select <modèles de l'item>+
# + les tests fonctionnels de l'item (tests/functional/)
```

Tout doit être vert. Collez la sortie résumée dans la PR.

## Ouvrir la PR

```bash
git push -u origin <branche>
"/c/Program Files/GitHub CLI/gh.exe" pr create -R lyeschalaldtr/lch-coding-agent-training-v2 --base main --title "<type>(<scope>): <résumé>" --body-file <corps.md>
```

Le corps suit `.github/pull_request_template.md` en entier : aucune section supprimée ; « sans objet » si elle ne s'applique pas.

## Relecture puis merge

Le relecteur n'a que Read, Grep et Glob : il ne peut rien exécuter. Tout ce qu'il doit voir d'exécuté passe par le dossier de preuves.

1. Working tree sur la branche de la PR, au commit poussé. Puis :
   ```bash
   .venv/Scripts/python.exe .claude/skills/commit-and-pr/review_bundle.py <n° PR> [--dbt-select "<modèles de l'item>+"]
   ```
   Le script écrit `.review/pr-<n>/` (ignoré par git) : item, PR, diff, commits, sorties complètes des contrôles avec leur code de sortie. Ne modifiez jamais ce dossier à la main.
2. Lancez l'agent `reviewer` en sous-agent, avec le chemin `.review/pr-<n>/`.
3. Postez son verdict tel quel en commentaire de PR. Son titre est `## Verdict reviewer : APPROUVÉ`, `… : APPROUVÉ AVEC RÉSERVES` ou `… : À CORRIGER`.
4. `À CORRIGER` : corrigez, poussez, régénérez le dossier de preuves, relancez le relecteur.
5. `APPROUVÉ` ou `APPROUVÉ AVEC RÉSERVES` : `gh pr merge <n> --squash --delete-branch` (le hook `guard.py` refuse le merge si le **dernier** verdict posté n'est pas une approbation). Les réserves deviennent des items du board si elles méritent d'être traitées. Puis le skill `board-workflow` pour passer l'item en Done.
