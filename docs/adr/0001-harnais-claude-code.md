# 0001 — Harnais adapté à Claude Code

- **Statut** : Accepté
- **Date** : 2026-12-03
- **Item** : #5

## Contexte

Le README décrit le harnais pour GitHub Copilot (`.github/instructions`, `.github/skills`, `.github/hooks`, `.github/agents`). L'agent utilisé ici est Claude Code, qui ne lit pas ces emplacements : des hooks au format Copilot ne se déclencheraient jamais.

## Options envisagées

### Option A — Emplacements Copilot du README
- Pour : conforme à la lettre du README.
- Contre : inactif avec Claude Code ; les garanties mécaniques (hooks) seraient fictives.

### Option B — Équivalents Claude Code
- Pour : chaque brique est réellement chargée et exécutée ; l'esprit du README est gardé brique pour brique.
- Contre : un lecteur habitué à Copilot doit connaître la correspondance.

## Décision

Option B. `AGENTS.md` reste la référence, importée par `CLAUDE.md`.

| Brique (README) | Copilot | Ici |
| :--- | :--- | :--- |
| Instructions toujours lues | `AGENTS.md` | `AGENTS.md`, importé par `CLAUDE.md` |
| Instructions ciblées | `.github/instructions/*.instructions.md` + `applyTo` | `.claude/rules/*.md` + `paths:` |
| Skills | `.github/skills/<nom>/SKILL.md` | `.claude/skills/<nom>/SKILL.md` |
| Hooks agent | `.github/hooks/*.json` | `.claude/settings.json` + `.claude/hooks/*.py` |
| Hooks git | hook git | `.githooks/` (`core.hooksPath`) |
| Agent personnalisé | `.github/agents/*.agent.md` | `.claude/agents/*.md` |
| Board | serveur MCP GitHub | CLI `gh` (skill `board-workflow`) |

## Conséquences

- Les hooks ne prennent effet qu'après rechargement de la configuration Claude Code (`/hooks` ou nouvelle session).
- Les scripts de hooks utilisent le Python de `.venv` : le poste doit l'avoir créé.
- À vérifier : chaque hook a été vu se déclencher (item #5).
