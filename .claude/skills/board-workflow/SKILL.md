---
name: board-workflow
description: Lire et mettre à jour le board GitHub Projects de_lab avec le CLI gh — créer un item sous un epic, le prendre (In Progress), le lier à sa PR, le terminer (Done). À utiliser avant toute modification du repo et à chaque changement d'état d'un item.
---

# Travailler avec le board

Le board est la seule source de vérité. `gh` n'est pas dans le PATH de la session : utilisez le chemin complet.

```bash
GH="/c/Program Files/GitHub CLI/gh.exe"; R=lyeschalaldtr/lch-coding-agent-training-v2
```

## Identifiants (projet n°14, propriétaire lyeschalaldtr)

| Objet | ID |
| :--- | :--- |
| Projet | `PVT_kwHOFX-Mb84BuXIT` |
| Champ Status | `PVTSSF_lAHOFX-Mb84BuXITzhscAsA` |
| Todo / In Progress / Done | `f75ad846` / `47fc9ee4` / `98236657` |
| Epics | #1 Harnais · #2 Bronze · #3 Silver · #4 Gold (label `epic`) |

## Lire

```bash
"$GH" project item-list 14 --owner lyeschalaldtr --format json --jq '.items[]|"\(.content.number) [\(.status)] \(.title)"'
"$GH" issue view <n> -R $R
```

## Créer un item (avec l'accord de l'utilisateur)

Un item est une issue, sous-issue de son epic. Son corps contient :
- **Contexte** : ce qu'on construit et pourquoi (règle métier, contrat) ;
- **Exemples** : des tableaux « Étant donné… | Alors… », un par règle. Ils deviendront les tests unitaires ;
- **Critères d'acceptation** : cases à cocher, y compris les tests de données et les tests fonctionnels ;
- **Hors périmètre** : ce que l'item ne fait pas.

```bash
url=$("$GH" issue create -R $R --title "<titre>" --body-file <fichier.md>); n=${url##*/}
P=$("$GH" issue view <epic> -R $R --json id --jq .id); C=$("$GH" issue view $n -R $R --json id --jq .id)
"$GH" api graphql -f query='mutation($p:ID!,$c:ID!){addSubIssue(input:{issueId:$p,subIssueId:$c}){issue{number}}}' -f p=$P -f c=$C
"$GH" project item-add 14 --owner lyeschalaldtr --url $url   # « already exists » = ajout automatique déjà fait, c'est normal
```

## Changer le statut

```bash
IID=$("$GH" project item-list 14 --owner lyeschalaldtr --format json --jq '.items[]|select(.content.number==<n>)|.id')
"$GH" project item-edit --project-id PVT_kwHOFX-Mb84BuXIT --id $IID --field-id PVTSSF_lAHOFX-Mb84BuXITzhscAsA --single-select-option-id <option>
```

Un nouvel item peut arriver sans statut : mettez-le en Todo.

## Cycle d'un item

1. **Prendre** : statut `In Progress`, puis branche `<type>/<n>-<slug>` depuis `main` à jour.
2. **Livrer** : la PR contient `Closes #<n>` (skill `commit-and-pr`).
3. **Terminer** : après le merge, vérifiez que l'issue est fermée et que le statut est `Done` (sinon, mettez-le).
4. **Epic** : quand toutes ses sous-issues sont fermées et ses conditions de fin cochées, fermez l'epic.
