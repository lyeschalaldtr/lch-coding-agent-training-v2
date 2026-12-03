-- #12 : par distributeur et par mois, les bouteilles et le montant local de sell_out_monthly sont ceux
-- que file_reconciliation a calculés (même version du fichier, aucune vente perdue ni comptée deux fois),
-- et is_reliable est celui du rapprochement. Les 42 mois (18 × FR, US, 6 × MX) sont présents des deux côtés.
-- Échec : un mois dont un total ou la fiabilité diffère, ou présent d'un seul côté.
with ventes as (
    select
        distributor_id,
        sales_month,
        sum(bottles) as bottles,
        sum(net_amount_local) as net_amount_local,
        min(is_reliable) as is_reliable_min,
        max(is_reliable) as is_reliable_max
    from {{ ref('sell_out_monthly') }}
    group by distributor_id, sales_month
),

rapprochement as (
    select
        distributor_id,
        sales_month,
        computed_bottles,
        computed_amount_local,
        is_reliable
    from {{ ref('file_reconciliation') }}
),

final as (
    select
        ventes.bottles,
        ventes.net_amount_local,
        rapprochement.computed_bottles,
        rapprochement.computed_amount_local,
        rapprochement.is_reliable,
        ventes.is_reliable_min,
        ventes.is_reliable_max,
        coalesce(ventes.distributor_id, rapprochement.distributor_id) as distributor_id,
        coalesce(ventes.sales_month, rapprochement.sales_month) as sales_month
    from ventes
    full outer join rapprochement
        on
            ventes.distributor_id = rapprochement.distributor_id
            and ventes.sales_month = rapprochement.sales_month
    where
        ventes.bottles is distinct from rapprochement.computed_bottles
        or ventes.net_amount_local is distinct from rapprochement.computed_amount_local
        or ventes.is_reliable_min is distinct from rapprochement.is_reliable
        or ventes.is_reliable_max is distinct from rapprochement.is_reliable
)

select
    distributor_id,
    sales_month,
    bottles,
    computed_bottles,
    net_amount_local,
    computed_amount_local,
    is_reliable,
    is_reliable_min,
    is_reliable_max
from final
