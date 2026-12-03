-- #12, ADR 0005 : dans sell_out_monthly, FR 2025-11 = 1 572 bouteilles au total (v2), jamais 1 595 (v1)
-- ni 3 167 (v1 + v2). À lancer après deux exécutions successives : le résultat ne doit pas changer.
-- Échec : une ligne avec le total trouvé.
with mois as (
    select sum(bottles) as bottles
    from {{ ref('sell_out_monthly') }}
    where
        distributor_id = 'FR'
        and sales_month = '2025-11-01'
),

final as (
    select bottles
    from mois
    where bottles is distinct from 1572
)

select bottles
from final
