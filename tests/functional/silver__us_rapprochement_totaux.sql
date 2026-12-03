-- #9 : par mois, somme des bouteilles US = total déclaré dans le .ctl (0 écart attendu,
-- doublons exacts gardés, ADR 0006), et les 18 mois de 2025-01 à 2026-06 présents des deux côtés.
-- Les montants ne sont pas comparés ici : le .ctl de 2025-05 déclare 72 870,23 USD quand les lignes
-- du fichier somment 72 506,79 (recompté sur le CSV brut). Cet écart est dans les données ; il relève
-- du rapprochement avec tolérance (G2, #13).
-- Échec : un mois en écart de bouteilles, présent d'un seul côté, ou un nombre de mois différent de 18.
with calcule as (
    select
        sales_month,
        sum(bottles) as computed_bottles
    from {{ ref('slv_ventes_us') }}
    group by sales_month
),

totaux_declares as (
    select
        sales_month,
        declared_bottles
    from {{ ref('slv_totaux_declares_us') }}
),

ecarts as (
    select
        totaux_declares.declared_bottles,
        calcule.computed_bottles,
        coalesce(calcule.sales_month, totaux_declares.sales_month) as sales_month
    from calcule
    full outer join totaux_declares
        on calcule.sales_month = totaux_declares.sales_month
    where calcule.computed_bottles is distinct from totaux_declares.declared_bottles
),

nb_mois as (
    select count(*) as nb
    from totaux_declares
),

final as (
    select
        sales_month,
        declared_bottles,
        computed_bottles
    from ecarts
    union all
    select
        null as sales_month,
        null as declared_bottles,
        nb as computed_bottles
    from nb_mois
    where nb != 18
)

select
    sales_month,
    declared_bottles,
    computed_bottles
from final
