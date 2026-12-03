# 0010 — Tolérance du rapprochement : 0,5 % sur les bouteilles OU sur le montant

- **Statut** : Accepté (par l'utilisateur, 2026-12-03)
- **Date** : 2026-12-03
- **Item** : #13 (la fiabilité est reprise par #12)

## Contexte

Règle métier : « plus de 0,5 % d'écart avec les totaux déclarés (écart rapporté au total déclaré), le mois du distributeur est marqué non fiable mais reste chargé ». Les totaux déclarés portent deux mesures : les bouteilles et le montant en devise locale (ligne `TOTAL` en FR, `.ctl` aux US, modèles `slv_totaux_declares_fr` et `slv_totaux_declares_us`). La règle ne dit pas sur quelle mesure porte l'écart.

L'utilisateur a tranché sur l'item #13 : un écart de **plus de 0,5 %** sur les bouteilles **OU** sur le montant rend le mois non fiable.

Données réelles : tous les mois FR et US tombent juste sur les bouteilles (doublons gardés, ADR 0006). US 2025-05 a un écart de montant de 363,44 USD sur 72 870,23 déclarés, soit 0,4987 % : cas limite réel, sous le seuil.

Restent à fixer : la formule exacte, la borne, et les cas où le rapport n'est pas calculable.

## Options envisagées

### Option A — Bouteilles seulement
- Pour : la mesure la plus stable, sans arrondi ni devise.
- Contre : un fichier dont les montants sont faux passerait pour fiable ; contraire à la décision de l'utilisateur.

### Option B — Montant seulement
- Pour : c'est le chiffre d'affaires que lit la direction commerciale.
- Contre : un fichier qui perd des bouteilles à prix nul, ou dont les quantités sont fausses à montant constant, passerait ; contraire à la décision.

### Option C — Bouteilles OU montant (retenue par l'utilisateur)
- Pour : le mois est non fiable dès qu'une des deux mesures s'écarte ; un seul booléen dans le contrat, sans perte d'information.
- Contre : un écart d'arrondi sur le montant peut, seul, rendre un mois non fiable (à 0,5 %, il faudrait un arrondi très grossier).

## Décision

Option C. Pour chaque mesure, `écart = abs(calculé - déclaré) / déclaré`, calculé sans arrondi intermédiaire. Le mois est **fiable** si l'écart des bouteilles **et** celui du montant sont **inférieurs ou égaux à 0,5 %** (« plus de 0,5 % » rend non fiable : exactement 0,5 % reste fiable). Le seuil (0,5) est une variable du projet (`tolerance_rapprochement_pct`), pas une valeur codée dans le modèle. La macro `dans_la_tolerance` l'écrit sans division, `abs(calculé - déclaré) * 100 <= seuil * abs(déclaré)` : c'est la même règle pour un déclaré positif, et elle donne directement le cas du déclaré nul ci-dessous.

Cas non calculables :
- **total déclaré absent** (pas de ligne `TOTAL`, pas de `.ctl`) : non fiable ; le mois reste dans `file_reconciliation` avec les colonnes déclarées vides ;
- **total déclaré nul** (0) : fiable seulement si le calculé est aussi nul, sinon non fiable.

## Conséquences

- Positives : `file_reconciliation.is_reliable` repose sur une formule unique, testée en unitaire sur chaque cas de l'item #13 (1 004, 1 010, 1 005, 996, montant 1 006, US 2025-05) ; `sell_out_monthly` (#12) reprend ce booléen sans le recalculer.
- Négatives / ce que ça rend plus difficile : on ne sait pas, depuis le contrat, laquelle des deux mesures a rendu le mois non fiable (il faut relire les colonnes déclarées et calculées).
- À vérifier : test fonctionnel #13 : tous les mois réels fiables ; un fichier modifié (une bouteille de plus sur 100) devient non fiable.
