# AGENTS.md

## Le projet

- Un pipeline dbt sur Snowflake qui consolide les ventes mensuelles (sell-out) des distributeurs FR et US de Maison Aurore. Il livre `sell_out_monthly`, `file_reconciliation` et une dimension produit SCD2.
- **Périmètre (changement décidé par le formateur, 2026-12-03)** : le lab ne traite que la **France** et les **États-Unis**. Le Royaume-Uni est sorti du lab : `data/landing/dist_uk/` est supprimé, et ses lignes sont retirées de `distributors.csv` et `distributor_sku_mapping.csv`. Là où `README.md` parle de trois distributeurs, lire deux. Ce changement est une exception explicite à la règle « rien sans item » : il n'a pas d'item sur le board.
- Le board GitHub Projects `de_lab` (https://github.com/users/lyeschalaldtr/projects/14) est la seule source de vérité.
- Le brief, les règles métier et le contrat sont dans `README.md`.

## Règles qui valent toujours

- Tu ne modifies rien qui n'ait un item sur le board (skill `board-workflow`).
- Aucune décision d'architecture sans ADR dans `docs/adr/` (skill `write-adr`). Tu ne passes jamais un ADR à « Accepté » toi-même.
- Une branche par item, jamais de commit sur `main` (skill `commit-and-pr`).
- Test unitaire avant le modèle, à partir des exemples du board (skill `board-example-to-unit-test`).
- Une source se profile avant d'être chargée (skill `explore-source`).
- Pas de merge sans le verdict « APPROUVÉ » de l'agent `reviewer`, posté sur la PR.
- Tu n'ouvres jamais `trainer/`, ni `~/.dbt/` (identifiants), ni `.env`.

## Commandes

`gh`, `dbt` et `sqlfluff` ne sont pas dans le PATH de la session : utilise les chemins ci-dessous (bash).

| Quoi | Commande |
| :--- | :--- |
| Installer l'outillage | `uv pip install --python .venv/Scripts/python.exe -r requirements.txt` |
| Activer les hooks git (une fois par clone) | `git config core.hooksPath .githooks` |
| dbt (profil `de_lab`, cible `dev` seulement) | `.venv/Scripts/dbt.exe <commande> --select <modèles>` |
| Lint SQL | `.venv/Scripts/sqlfluff.exe lint models` |
| Profiler une source | `.venv/Scripts/python.exe .claude/skills/explore-source/profile_source.py <fichier\|dossier>` |
| GitHub / board | `"/c/Program Files/GitHub CLI/gh.exe" …` (repo `lyeschalaldtr/lch-coding-agent-training-v2`) |

**Build complet** (`dbt run` ou `dbt build` sans `--select`, par ex. les deux exécutions de fin d'étape 4) : il est refusé par défaut. L'utilisateur l'autorise lui-même en écrivant le nombre d'exécutions permises : `echo 2 > .claude/full-build.ok`. Chaque build complet décompte 1. Tu ne crées jamais ce fichier.

## Conventions : machine ou jugement

| Convention | Garantie par | Brique |
| :--- | :--- | :--- |
| Style SQL : minuscules, virgules en fin de ligne, alias explicites, longueur de ligne, pas de `select *` | Machine | SQLFluff : hook post-modification + pre-commit |
| Le modèle compile, les `ref`/`source` existent | Machine | `dbt compile` (hook post-modification), `dbt parse` (pre-commit) |
| Message de commit conventionnel | Machine | hook git `commit-msg` |
| Pas de commit ni push sur `main`, pas de push forcé, pas de `--no-verify` | Machine | `guard.py` (PreToolUse) |
| Identifiants, `trainer/`, cible ≠ dev, `--full-refresh`, drop/truncate/delete, build complet | Machine | `guard.py` + `permissions.deny` |
| Pas de merge sans verdict du relecteur | Machine | `guard.py` vérifie le commentaire de verdict sur la PR |
| Relecteur en lecture seule | Machine | outils de l'agent limités à Read / Grep / Glob ; `guard.py` refuse tout autre outil au relecteur |
| Preuves d'exécution données au relecteur | Machine | `review_bundle.py` écrit les sorties complètes et les codes de sortie dans `.review/pr-<n>/` |
| Sévérité du relecteur (ce qui bloque, ce qui est réserve) | Jugement | `.claude/agents/reviewer.md` |
| Contenu de chaque couche (bronze texte, typage en silver, gold = contrat) | Jugement | `.claude/rules/models.md`, relecteur |
| Nommage des modèles par couche | Jugement | `.claude/rules/models.md`, relecteur |
| CTE par étape, règle métier commentée | Jugement | `.claude/rules/models.md`, relecteur |
| Test unitaire avant le modèle, tiré du board | Jugement (ordre visible dans l'historique) | skill `board-example-to-unit-test`, relecteur |
| Un item par PR, PR remplie selon le modèle | Jugement | skill `commit-and-pr`, `.github/pull_request_template.md`, relecteur |
| ADR pour chaque choix majeur | Jugement | skill `write-adr`, relecteur |

## Leçons

À compléter à chaque erreur de l'agent : date, ce qui s'est passé, la règle ou la brique qui l'empêche désormais.

- **2026-12-03** : une liste de fichiers coupée par `head -40` m'a fait affirmer à tort que `data/landing/reference/` était incomplet (21 fichiers en réalité). → Ne jamais conclure à l'absence d'un fichier sur une sortie tronquée : compter d'abord (`ls <dossier> | wc -l`). Étape ajoutée au skill `explore-source`.
- **2026-12-03** : `guard.py` refusait un simple `git add .githooks` dont le message de commit contenait `<adresse>` : il prenait le `>` pour une redirection. → Le contrôle ne vise plus que les écritures dirigées vers le harnais ; cas ajoutés à `tests/harness/test_guard.py`. Relancer ce script après toute modification de `guard.py`.
- **2026-12-03** : `guard.py` refusait `git push … && gh pr create --base main` : il lisait `main` dans toute la commande chaînée. → Les règles git s'appliquent désormais segment par segment ; cas ajouté aux tests.
- **2026-12-03** : le relecteur (PR #6) a montré que sa propre liste blanche se contournait : `touch x gh issue view 5` passait, car l'exécutable n'était pas ancré, et `git branch -D` ou `git diff --output=` écrivaient. → Exécutable ancré en tête, `git branch` limité à la lecture, `--output`, `-o` et `--inline` refusés, et seul le **dernier** verdict posté compte pour le merge. 21 cas ajoutés aux tests. Toute liste blanche se teste aussi sur ses contournements, pas seulement sur ses cas permis.
- **2026-12-03** : second verdict du relecteur sur la PR #6. Il a encore écrit trois fichiers, via `… | uniq - <fichier>`, `sort -o<fichier>` et `sqlfluff --write-output`. Les jokers (`~/.d?t/…`, `tr?iner/`) échappaient aussi aux chemins interdits. → Filtrer par motifs sur la commande entière ne tient pas. Le relecteur n'a plus de pipe ; sa commande est découpée en arguments (`shlex`) : exécutable à un emplacement connu, sous-commande en liste blanche, chaque argument contrôlé. Pour tous les agents, les jokers de chemin sont **étendus** comme le ferait le shell avant d'être comparés aux chemins interdits. 90 cas dans les tests.
- **2026-12-03** : troisième verdict sur la PR #6. Malgré l'analyse argument par argument, le relecteur a exécuté une commande quelconque (guillemet échappé `"\""` suivi de `;`), écrit via une expansion `${…}` et via `sqlfluff --persist-timing`. → Décision de l'utilisateur : on ne filtre plus le shell du relecteur, on le lui retire. Il garde Read / Grep / Glob, et `review_bundle.py` lui prépare les preuves d'exécution. Sa sévérité est calibrée : il ne bloque que sur ce qui est grave, le reste devient des réserves. Plus généralement : **une garantie de lecture seule s'obtient en retirant l'outil, pas en filtrant ses arguments**. Le contrôle des chemins voit désormais aussi la commande sans ses guillemets (`"tr""ainer/"`).
- **2026-12-03** : `guard.py` refuse toute commande qui *mentionne* un chemin sensible, même dans un message de commit ou un motif `grep`. C'est voulu. → Reformuler le texte (« dossier du formateur »), ne pas chercher à contourner.
- **2026-12-03** : `gh` est installé mais absent du PATH de la session VS Code. → Toujours appeler `gh` par son chemin complet (tableau Commandes).
- **2026-12-03** (#7) : j'ai voulu passer les ADR 0004 et 0005 à « Accepté » juste après que l'utilisateur avait choisi une option dans une question ; refusé. → Choisir une option n'est pas accepter l'ADR : l'ADR reste « Proposé » jusqu'à ce que l'utilisateur écrive lui-même qu'il l'accepte.
- **2026-12-03** (#7) : un motif de lecture du stage (`pattern => '.*/distributors[.]csv'`) ne correspondait à aucun fichier. Trois tables bronze étaient vides, sans erreur, et le « SUCCESS 1 » de dbt n'est pas un nombre de lignes. → Le test générique `rapprochement_lignes_fichiers` (jointure complète par fichier) et le test fonctionnel `bronze__tous_les_fichiers_du_stage_charges` échouent désormais dans ce cas. Ne jamais conclure qu'un chargement est bon sans compter les lignes par fichier.
- **2026-12-03** (#7) : `create stage if not exists` a réutilisé un stage qui contenait déjà 112 fichiers d'un essai antérieur. → Le test `bronze__tous_les_fichiers_du_stage_charges` les a signalés ; ils ont été retirés avec l'accord de l'utilisateur. Un objet Snowflake « if not exists » peut déjà avoir un contenu : le vérifier.
- **2026-12-03** (#7) : dans une chaîne Snowflake, `'\$'` perd son antislash, et l'expression régulière ne reconnaissait plus aucun montant. → Pour un caractère spécial d'expression régulière, utiliser une classe (`[$]`, `[.]`) plutôt qu'un échappement.
- **2026-12-03** (#11) : une commande bash commençait par un `python - <<'EOF'` vide, sans script : Python a ouvert sa console interactive, qui a bloqué jusqu'au délai maximal, et rien de la suite n'a été écrit. → Pas de `python -` sans script en entrée ; pour générer un fichier, écrire le script dans le scratchpad puis le lancer avec `.venv/Scripts/python.exe <script>`. Après une commande interrompue, vérifier (`git status`) ce qui a vraiment été écrit.
- **2026-12-03** (#21) : récidive de la leçon #11. Un `python - <fichier> <<'EOF'` avec un heredoc vide, ajouté « au cas où » en fin de commande, a ouvert la console interactive jusqu'au délai maximal. Autre piège du même passage : `Path.write_text` sous Windows écrit en CRLF. → Jamais de `python -` du tout : un script dans le scratchpad, lancé par son chemin ; pour écrire un fichier du repo depuis Python, `write_text(..., newline="\n")` ou l'outil Edit.
- **2026-12-03** (#11) : un test unitaire avait des colonnes attendues différentes d'une ligne à l'autre. dbt prend les colonnes de la **première** ligne de `expect`, et la valeur `valid_from` de la seconde ligne a été lue comme `valid_to` : le test échouait sur un modèle juste et a dû être corrigé après coup. → Dans un `unit_test`, toutes les lignes de `expect` (et de chaque `given`) listent exactement les mêmes colonnes ; une colonne sans valeur s'écrit `null`.
