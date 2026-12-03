-- #23 : par mois, bouteilles et montant nets MX (retours devolucion en négatif) = totaux déclarés du fichier
-- control_AAAA-MM.json, et les 6 mois de 2026-01 à 2026-06 présents des deux côtés.
-- Recompté sur les fichiers bruts : aucun écart, ni en bouteilles ni en montant (ex. 2026-01 : 3 460 / 1 548 084,40).
-- Échec : un mois en écart, un mois présent d'un seul côté, ou un nombre de mois différent de 6.
with calcule as (
    select
        sales_month,
        sum(bottles) as computed_bottles,
        sum(net_amount_local) as computed_amount_local
    from {{ ref('slv_ventes_mx') }}
    group by sales_month
),

totaux_declares as (
    select
        sales_month,
        declared_bottles,
        declared_amount_local
    from {{ ref('slv_totaux_declares_mx') }}
),

ecarts as (
    select
        totaux_declares.declared_bottles,
        calcule.computed_bottles,
        totaux_declares.declared_amount_local,
        calcule.computed_amount_local,
        coalesce(calcule.sales_month, totaux_declares.sales_month) as sales_month
    from calcule
    full outer join totaux_declares
        on calcule.sales_month = totaux_declares.sales_month
    where
        calcule.computed_bottles is distinct from totaux_declares.declared_bottles
        or calcule.computed_amount_local is distinct from totaux_declares.declared_amount_local
),

nb_mois as (
    select count(*) as nb
    from totaux_declares
),

final as (
    select
        sales_month,
        declared_bottles,
        computed_bottles,
        declared_amount_local,
        computed_amount_local
    from ecarts
    union all
    select
        null as sales_month,
        null as declared_bottles,
        nb as computed_bottles,
        null as declared_amount_local,
        null as computed_amount_local
    from nb_mois
    where nb != 6
)

select
    sales_month,
    declared_bottles,
    computed_bottles,
    declared_amount_local,
    computed_amount_local
from final
