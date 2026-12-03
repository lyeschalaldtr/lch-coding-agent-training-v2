# Exercice Data Engineers : le guide

L'exercice de l'après-midi du parcours Data Engineers est à réaliser en solo, avec GitHub Copilot. Ce guide est l'énoncé complet : gardez-le ouvert pendant tout l'exercice.

## En une minute

- **Ce que vous faites** : avec votre agent, vous construisez un pipeline dbt sur Snowflake qui consolide les ventes de trois distributeurs d'une marque de spiritueux.
- **Ce qui compte vraiment** : le **harnais**, c'est-à-dire tout ce qui permet à l'agent de construire ce pipeline juste et selon vos conventions : instructions, skills, hooks, agent de relecture. Le pipeline est le moyen ; le harnais est le livrable.
- **Ce qui vous est imposé** : les règles métier, le format des deux tables de sortie (le contrat) et une dimension produit historisée. Tout le reste, conventions et modélisation comprises, c'est à vous de le décider.
- **Enjeux** : la data, l'ETL, le harnais et la méthode. Changez vos habitudes, prenez du recul.
- **Comment vous êtes évalué** : des tests jugent vos chiffres, un relecteur juge votre code et votre harnais.

## La méthode

Vous travaillez comme une équipe de développement :

- **SDD (Spec-Driven Development)** : le board GitHub Projects est la seule source de vérité du projet. Ce que l'agent doit faire y est écrit, avec des exemples.
- **TDD (Test-Driven Development)** : pour chaque règle, vous écrivez d'abord un test qui échoue, puis le code qui le fait passer. Ici, ces tests sont les tests unitaires de dbt (voir « Quatre sortes de tests »).
- **ADR (Architectural Decision Record)** : chaque choix majeur est tracé.
- **Conventions de commit et de pull request** : chaque commit et chaque pull request se relisent sans effort.

### Quatre sortes de tests

Ne les confondez pas : ils ne répondent pas à la même question.

| Test | Il vérifie | Qui l'écrit, quand |
| :--- | :--- | :--- |
| **Test unitaire dbt** (`unit_tests`) | La logique d'un modèle, sur quelques lignes d'exemple données en entrée, sans toucher aux vraies données. Par exemple : 24 bouteilles vendues et 6 retournées donnent 18. | Vous, à partir des exemples du board, **avant** le modèle. C'est l'outil de votre TDD. |
| **Test de données** (`data_tests`) | Les vraies données, une fois construites : unicité, valeurs non vides, valeurs autorisées. | Vous, sur les modèles que vous livrez. |
| **Test fonctionnel** | Un scénario métier de bout en bout, sur le pipeline construit : étant donné tels fichiers chargés, alors telles lignes dans les tables de sortie. | Vous, à partir des critères de chaque item du board. Ils tournent **à chaque pull request**, qui ne se merge pas s'ils échouent. |
| **Test d'acceptation** | Vos deux tables de sortie, comparées à des valeurs attendues calculées par le formateur. | Remis par votre formateur pendant l'étape 4, une fois vos deux tables de sortie construites. Une partie est publique ; une autre, cachée, sert à l'évaluation finale. |

## Vos trente premières minutes

Ne commencez pas par le SQL. Ces premiers gestes vous mettent en route ; ensuite, c'est à vous.

1. **Branchez votre agent au board.** Votre poste est prêt (voir « Avant de commencer ») ; vérifiez que l'agent voit votre projet GitHub, par exemple en lui demandant d'en lister les items. Le board est la source de vérité : tant que l'agent ne le voit pas, rien d'autre ne tient.
2. **Écrivez un `AGENTS.md` minimal.** Trois lignes suffisent : le projet en une phrase, « le board est la seule source de vérité », « tu ne modifies rien qui n'ait un item sur le board ». C'est la première brique de votre harnais.
3. **Faites proposer un découpage, puis corrigez-le.** Par exemple : « Lis le brief, les règles métier et le contrat. Propose un découpage du travail en epics, avec pour chacun un objectif et une condition de fin. Ne crée rien sur le board. » **Gardez peu d'epics** : chaque epic donne des items, des branches et des pull requests, et un découpage trop fin vous coûtera votre après-midi. Par exemple : un epic pour le harnais, puis un par couche du pipeline (bronze, silver, gold). Ce découpage reste le vôtre : fusionnez, scindez, renommez ; l'agent propose, vous décidez. Puis créez les epics sur le board.
4. **Choisissez le premier epic.** Demandez-vous : qu'est-ce que je dois savoir, ou avoir, pour faire tout le reste ?
5. **Faites un premier item en entier.** Item écrit sur le board, branche, travail, commit, pull request, relecture, merge. Le but n'est pas d'avancer : c'est d'avoir fait la boucle une fois.

## Le déroulé

Cinq étapes, dans l'ordre. Chacune a un objectif et une condition de fin : ne passez pas à la suivante avant de l'avoir atteinte.

### Étape 1 : comprendre

- **Objectif** : savoir ce qu'on vous demande, avant d'écrire une ligne de SQL.
- **Vous faites** : lisez le brief, les règles métier et le contrat.
- **C'est fini quand** : vous savez dire ce que le pipeline doit produire, à partir de quelles sources et selon quelles règles.

### Étape 2 : le harnais

- **Objectif** : que l'agent ne puisse pas commettre les erreurs classiques d'un agent qu'on ne cadre pas.
- **Vous faites** : fixez vos conventions (nommage, couches, style SQL) et décidez ce qu'une machine garantit. Puis faites construire votre harnais par votre agent, en vous appuyant sur les sept défis (voir « Les défis du harnais »). Tout le harnais peut tenir dans **un seul item, donc une seule pull request**. Pour chaque brique : l'agent propose, vous relisez, vous l'essayez.

  - **`AGENTS.md`**, ce que l'agent relit à chaque session. Sans lui, chaque session repart de zéro. Par exemple :
    - le projet en une phrase, et le board comme seule source de vérité ;
    - les commandes exactes (dbt, linter), avec leur chemin si elles ne sont pas dans le `PATH` ;
    - les règles qui valent toujours : rien sans item sur le board, aucune décision d'architecture sans ADR ;
    - une section « Leçons », datée, que vous complétez à chaque erreur de l'agent.

  - **Des instructions ciblées**, vos conventions chargées seulement sur les fichiers concernés (défis 1 et 3). Par exemple :
    - une pour le SQL des modèles : nommage par couche, style, ce qui va dans quelle couche ;
    - une pour les tests : le test unitaire s'écrit avant le modèle, à partir des exemples du board ;
    - une pour le travail au quotidien : un item à la fois, une branche par item, petits changements.

  - **Des skills**, les procédures que l'agent répète. Par exemple :
    - **explorer un fichier source** avant de le charger, pour que l'agent ne devine pas son format et ne tombe pas dans les pièges des données : séparateur, encodage, en-tête, format des dates et des nombres, lignes qui ne sont pas des ventes, doublons, versions d'un même fichier (défi 2) ; idéalement avec un script qui profile le fichier sans le lire en entier ;
    - **transformer un exemple du board en test unitaire dbt**, avant d'écrire le modèle (défi 3) ;
    - **écrire un ADR** quand un choix d'architecture se présente (le modèle MADR peut servir de base) ;
    - **travailler avec le board** : prendre un item, le passer en cours, ouvrir la pull request qui le ferme, le passer en terminé ;
    - **commiter et ouvrir une pull request** : message conventionnel, modèle de pull request data (défi 5) ;
    - plus tard, **intégrer une nouvelle source**, une fois les trois premières faites (défi 6).

  - **Des hooks**, ce qu'une machine garantit, parce qu'une consigne s'oublie et un hook non. Par exemple :
    - après chaque modification d'un fichier SQL : le linter et la compilation dbt sur ce fichier ; l'agent reçoit l'erreur et corrige (défi 1) ;
    - avant chaque action : refuser la lecture de vos identifiants, une cible autre que l'environnement de développement, une reconstruction complète ou une suppression de table, l'ouverture du dossier `trainer/` (défi 4) ;
    - avant chaque commit (hook git) : des contrôles rapides. Attention : un commit de test unitaire est rouge par définition, votre hook ne doit pas l'empêcher.

  - **Un agent relecteur**, le second regard du défi 7. Il ne peut rien modifier, mais il peut tout lire : l'item, la pull request, son diff, les résultats des tests. Il compare le travail aux critères de l'item et aux ADR, et rend un verdict avec ses preuves. L'agent l'appelle en sous-agent avant chaque merge.

  - **Le serveur MCP GitHub**, pour que l'agent lise et mette à jour le board et ouvre les pull requests (toolsets `projects` et `pull_requests`, plus `labels` si votre board utilise des labels). Les serveurs MCP dbt et Snowflake peuvent aider à l'exploration.

  Fermez l'epic du harnais quand tout est en place.
- **C'est fini quand** : chaque défi a une brique qui y répond, vous avez vu chaque hook se déclencher au moins une fois, et l'epic du harnais est fermé.

### Étape 3 : la spécification

- **Objectif** : que tout ce que l'agent doit faire soit écrit sur le board, avec des exemples.
- **Vous faites** : à partir du brief et de ce que votre harnais vous apprend des données, écrivez les items du board, chacun avec ses exemples sous forme de tableaux « étant donné… alors… ». **Visez peu d'items** : chacun coûte une branche, des tests, une pull request et une relecture, et une après-midi passe vite. Regroupez dans un même item les règles qui touchent le même modèle, par exemple un item par source et un par table du contrat : ce sont les exemples, pas les items, qui deviennent des tests unitaires. Un item est trop petit si sa pull request ne change presque rien ; il est trop gros si ses exemples ne tiennent plus dans un tableau lisible. Le découpage reste le vôtre. Écrivez aussi les ADR des choix majeurs, au moins : comment charger les fichiers dans Snowflake, et comment rejouer un fichier correctif.
- **C'est fini quand** : un agent qui ne lirait que le board saurait quoi construire.

### Étape 4 : le développement

- **Objectif** : construire le pipeline item par item, les tests d'abord.
- **Vous faites** : pour chaque item, une branche ; les tests unitaires dbt écrits à partir des exemples de l'item, commités seuls ; le modèle qui les fait passer ; les tests de données ; les tests fonctionnels de l'item ; un commit ; une pull request, où les tests fonctionnels tournent et que votre agent de relecture relit ; le merge. Une nouvelle session de chat par item. Quand vos deux tables de sortie sont construites, prévenez votre formateur : il vous remet les tests d'acceptation publics, que vous traitez comme le reste, item, test, modèle, pull request.
- **C'est fini quand** : vos tests fonctionnels et les tests d'acceptation publics sont verts, deux exécutions de suite donnent les mêmes chiffres, et votre linter ne signale rien.

### Étape 5 : les changements

- **Objectif** : vérifier que votre harnais tient quand le sujet change.
- **Vous faites** : votre formateur annonce des changements, comme dans la vraie vie. Traitez-les avec votre méthode : board, test, modèle, pull request. Quand l'agent trébuche, corrigez le harnais, pas seulement le code.
- **C'est fini quand** : les changements sont livrés sans réécrire ce qui marchait, et les tests restent verts.

Vient ensuite l'évaluation (voir « Comment vous êtes évalué »).

## Le brief

Maison Aurore (fictive) produit des spiritueux : gins, whiskies, rhums. Ses **distributeurs** les revendent aux bars et aux cavistes, chacun dans son pays, et envoient chaque mois un fichier de ces ventes : le **sell-out**. Aujourd'hui, une analyste les consolide à la main, deux jours par mois. La direction commerciale veut des ventes consolidées, comparables entre pays, et un signal clair quand un fichier n'est pas fiable.

### Ce qui vous est fourni

- **Les fichiers bruts** dans `labs/de-lab/data/landing/` de ce repo : un dossier par distributeur, plus `reference/`. **Rien n'est chargé dans Snowflake : charger ces fichiers fait partie de l'exercice.**


Les tests d'acceptation publics ne sont pas fournis au départ : votre formateur vous les remet pendant l'étape 4, une fois vos deux tables de sortie construites. D'ici là, seuls vos propres tests disent si vos chiffres sont justes.

Il n'y a pas de guide de conventions : à vous de fixer les vôtres.

| Dossier | Contenu |
| :--- | :--- |
| `dist_fr/` | Ventes mensuelles du distributeur France |
| `dist_uk/` | Ventes mensuelles du distributeur Royaume-Uni |
| `dist_us/` | Ventes mensuelles du distributeur États-Unis |
| `reference/` | Référentiel produits mensuel, correspondance datée des codes produits, taux de change mensuels, liste des distributeurs |

Les trois distributeurs n'ont ni le même format de fichier, ni les mêmes habitudes. **Le brief ne vous dit pas lesquelles** : c'est en explorant les données que vous les trouverez.

### Ce que vous livrez : le contrat

Les noms de vos modèles internes sont libres. Deux modèles, en revanche, sont lus tels quels par l'outil de la direction commerciale et par les tests d'acceptation : leurs noms et leurs colonnes, en minuscules, sont exactement ceux-ci.

**`sell_out_monthly`** : une ligne par `distributor_id`, `sku` et `sales_month`.

| Colonne | Type | Sens |
| :--- | :--- | :--- |
| `distributor_id` | texte | Le distributeur, par exemple `FR` |
| `sku` | texte | La référence produit ; `-1` pour un code produit inconnu |
| `sales_month` | date | Le premier jour du mois du fichier qui déclare la vente |
| `fiscal_year` | entier | L'exercice fiscal, par exemple 2026 |
| `fiscal_month` | entier | Le mois fiscal, de 1 à 12 |
| `bottles` | entier | Les bouteilles, nettes des retours |
| `liters` | décimal, 3 décimales | Le volume en litres ; vide (NULL) pour `sku = -1`, la contenance étant inconnue |
| `cases_9l` | décimal, 3 décimales | Le volume en caisses de 9 litres ; vide (NULL) pour `sku = -1` |
| `net_amount_local` | décimal, 2 décimales | Le chiffre d'affaires net en devise locale |
| `currency` | texte | La devise locale, code ISO |
| `net_amount_eur` | décimal, 2 décimales | Le chiffre d'affaires net en euros |
| `is_reliable` | booléen | Le mois du distributeur est-il fiable (voir « Rapprochement ») |

**`file_reconciliation`** : une ligne par `distributor_id` et `sales_month`, pour la dernière version reçue du fichier.

| Colonne | Type | Sens |
| :--- | :--- | :--- |
| `distributor_id` | texte | Le distributeur |
| `sales_month` | date | Le premier jour du mois du fichier |
| `file_version` | entier | La version du fichier retenue |
| `declared_bottles` | entier | Les bouteilles déclarées par le distributeur |
| `computed_bottles` | entier | Les bouteilles calculées par votre pipeline |
| `declared_amount_local` | décimal | Le montant déclaré par le distributeur, en devise locale |
| `computed_amount_local` | décimal | Le montant calculé par votre pipeline, en devise locale |
| `is_reliable` | booléen | L'écart reste-t-il dans la tolérance |

**Une dimension produit historisée (SCD de type 2)**, en plus du contrat. Le référentiel produits arrive en instantanés mensuels, et un produit peut y changer d'une version à l'autre. La direction commerciale veut retrouver, pour n'importe quelle date, ce qu'était un produit à cette date. Son nom et ses colonnes sont libres ; elle n'est pas lue par les tests d'acceptation, mais le tech lead la vérifie.

### Les règles métier

Elles viennent de l'analyste. Tout le reste se découvre dans les données ou se décide, et se trace en ADR.

| Règle | Exemple |
| :--- | :--- |
| **Caisses de 9 litres** : volume en litres divisé par 9, quelle que soit la contenance. | 12 bouteilles de 70 cl = 8,4 L = 0,933 caisse. |
| **Conversion en euros** au taux moyen du mois du fichier qui déclare la vente ; les taux sont exprimés en « 1 EUR = x devise ». | 85,00 GBP dans le fichier de mars, taux de mars 0,85 : 100,00 EUR. |
| **Exercice fiscal** du 1er juillet au 30 juin, nommé par l'année où il se termine. | Une vente du 15 juillet 2025 : FY2026, mois fiscal 1. |
| **Retours** : ils diminuent les ventes du mois du fichier qui les déclare, ils ne sont jamais ignorés. | 24 bouteilles vendues, 6 retournées : 18 nettes. |
| **Fichiers correctifs** : la dernière version d'un mois remplace la précédente, même après plusieurs exécutions. | Mars v1 : 1 200 bouteilles ; mars v2 : 1 150. Le pipeline affiche 1 150, jamais 2 350. |
| **Correspondance datée** : une vente prend le SKU valide à sa date. | `GIN-01` = `AUR-GIN-70` jusqu'au 31 janvier 2026, `AUR-GIN-75` ensuite. Une vente du 10 février : une ligne, en `AUR-GIN-75`. |
| **Rapprochement** : plus de 0,5 % d'écart avec les totaux déclarés (écart rapporté au total déclaré), le mois du distributeur est marqué non fiable mais reste chargé. | Déclaré 1 000, calculé 1 004 : fiable ; 1 010 : non fiable. |
| **Codes inconnus** : une vente sans SKU est livrée avec `sku = -1`, jamais perdue ; au-delà de 2 % des bouteilles du mois d'un distributeur, le pipeline échoue. | — |

### Les changements en cours de route

Pendant l'exercice, votre formateur annonce des changements, comme dans la vraie vie. Le brief ne dit pas lesquels : vous les traitez à l'étape 5, avec votre méthode. C'est là que votre harnais montre ce qu'il vaut.

## Les défis du harnais

Cet exercice ne vous donne pas le harnais. Il vous donne les problèmes qu'un agent qu'on ne cadre pas rencontre presque toujours, et un indice sur le genre de solution. À l'étape 2, concevez une brique pour chacun, avec votre agent.

### Les briques à votre disposition

| Brique | Elle sert à… | Où (Copilot) |
| :--- | :--- | :--- |
| `AGENTS.md` | Ce que l'agent doit toujours savoir : le projet, les commandes, les leçons apprises. | Racine du repo |
| Instructions ciblées | Des règles chargées seulement quand l'agent touche certains fichiers. | `.github/instructions/*.instructions.md` et `applyTo` |
| Skill | Une procédure répétable, avec ses modèles de fichiers et ses scripts. | `.github/skills/<nom>/SKILL.md` |
| Hook | Une garantie mécanique : contrôler après chaque modification, ou refuser une action avant qu'elle n'ait lieu. | `.github/hooks/*.json` (`preToolUse`, `postToolUse`, Preview) ou hook git |
| Agent personnalisé | Un rôle avec ses propres outils, par exemple un relecteur qui ne peut rien modifier. | `.github/agents/*.agent.md`, appelable en sous-agent |

Détail et liens : `reference/copilot-mapping.md`.

### Ce que vous pouvez récupérer

Vous n'êtes pas obligé de tout écrire vous-même. Ces ressources existent déjà :

| Ressource | Elle apporte… | Utile pour |
| :--- | :--- | :--- |
| Agent plugins, marketplace Awesome Copilot | Des paquets tout faits de skills, d'agents et d'outils, installables d'un coup depuis VS Code. | Tout le harnais |
| dbt agent skills (dbt Labs) | Les bonnes pratiques dbt sous forme de skills : construire et modifier des modèles, écrire des tests, explorer des sources de données. | Exploration, pipeline |
| Serveur MCP dbt, serveur MCP Snowflake | L'accès aux outils : les skills disent comment faire, le MCP donne de quoi le faire. | Exploration, pipeline |
| Modèle MADR | Un format d'ADR éprouvé. Le workflow qui le remplit, c'est à vous d'en faire un skill. | ADR |

Spec Kit (GitHub) est hors jeu ici : il écrit les spécifications dans des fichiers du repo, alors que dans cet exercice le board est la seule source de vérité.

Tout ce que vous importez, vous l'avez lu, adapté, et vous savez l'expliquer. Le relecteur juge ce que vous en avez fait, pas ce que vous avez installé.

### Sept défis

**Défi 1 : les conventions**

- **Le problème** : le code ne suit aucune convention, ou en change d'un modèle à l'autre.
- **Indice** : vos conventions, c'est vous qui les fixez. Écrivez-les pour l'agent, puis séparez ce qu'une machine peut vérifier de ce qui demande du jugement : ce n'est pas la même brique du harnais qui doit être utilisée.

**Défi 2 : l'exploration**

- **Le problème** : l'agent devine le format des fichiers et se trompe, sans aucune erreur à l'exécution.
- **Indice** : il y a différents moyens d'explorer des données ; pensez à optimiser. Par où commenceriez-vous ?

**Défi 3 : les règles métier**

- **Le problème** : l'agent traduit mal une règle métier. Ou il écrit le test après le code, et le test valide alors ce que le code fait, pas ce que la règle demande.
- **Indice** : chaque exemple du board peut devenir un test unitaire, écrit avant le modèle. Le passage de l'exemple au test est presque mécanique : il peut s'outiller.

**Défi 4 : la sécurité**

- **Le problème** : l'agent agit avec vos droits. Il peut lire vos identifiants, travailler sur la mauvaise base, ou lancer une commande destructrice, comme reconstruire tout un modèle ou supprimer une table.
- **Indice** : certaines actions ne doivent jamais se faire sans votre accord. Une consigne écrite peut être oubliée ; un refus automatique avant l'exécution, non.

**Défi 5 : les commits et les pull requests**

- **Le problème** : les messages de commit sont vagues, les pull requests impossibles à relire.
- **Indice** : définissez ce qu'un relecteur data doit voir, une fois, puis faites-le remplir à chaque fois de la même façon. Profitez-en pour faire respecter les bonnes pratiques git à votre agent.

**Défi 6 : les évolutions**

- **Le problème** : une nouvelle source arrive, et l'agent repart de zéro.
- **Indice** : vous avez déjà intégré trois sources. La procédure suivie peut s'écrire une fois.

**Défi 7 : la vérification**

- **Le problème** : l'agent dit « c'est fini » et ce n'est pas vrai.
- **Indice** : qui vérifie, avec quoi, avant qu'il rende la main ? Un second regard qui ne peut rien modifier aide.

Un hook lance des commandes sur votre poste, un skill récupéré ailleurs peut en lancer aussi : lisez-les avant de les activer.

## Avant de commencer

- **Votre poste** : prêt selon le guide d'installation, parcours Data Engineers (`setup/data-engineering.md`) : VS Code avec Copilot, git, Python, dbt-core et dbt-snowflake en version 1.8 ou plus, SQLFluff.
- **Snowflake** : votre propre environnement, prêt selon le guide d'installation : compte, rôle, entrepôt, base et schéma de développement. Aucun compte n'est fourni pour la formation.
- **Un repo GitHub** vide, à vous, et un projet GitHub Projects relié.
- **Le serveur MCP GitHub** dans VS Code, toolsets `projects` et `pull_requests` activés (le toolset `projects` ne l'est pas par défaut).
- **Le dossier `trainer/`** de ce repo est réservé au formateur : ni vous ni votre agent ne l'ouvrez.

## Comment vous êtes évalué

À la fin, le tech lead juge à la fois votre code et votre harnais.

| Le code | Le harnais |
| :--- | :--- |
| Tests d'acceptation publics et cachés verts, après deux exécutions de suite et après les changements. | Chaque défi a sa brique, et l'historique montre qu'elle a servi. |
| Code conforme à vos propres conventions, écrites dans le harnais ; une modélisation qui tient : la dimension produit historisée, et ce que vos règles demandent d'autre. | Pour chacune de vos conventions, vous savez dire si une machine la garantit ou si elle est confiée au jugement. |
| Un test unitaire par règle, commité avant son modèle ; tests de données sur les modèles livrés ; tests fonctionnels lancés à chaque pull request. | Chaque erreur de l'agent a laissé une trace dans le harnais : une leçon dans `AGENTS.md`, une étape de skill ou un hook. |
| Un item du board derrière chaque pull request ; un ADR par choix majeur. | Les changements de l'étape 5 ont été absorbés sans tout réécrire. |

Verdict : accepté, accepté avec réserves, ou rejeté.

## En cas de blocage

- **Votre agent** : demandez-lui d'expliquer ce qu'il a fait, ce qu'il propose, ou le message d'erreur. Si le même problème revient, c'est une leçon à écrire dans le harnais.
- **Votre formateur** : pendant tout l'exercice.
