-- #13 : sur les fichiers réels, les 36 mois (18 × FR, US) sont fiables, avec un total déclaré.
-- US 2025-05 (écart de montant de 0,4987 %) compris. FR 2025-11 : version 2, 1 572 bouteilles des deux côtés.
-- Échec : un mois non fiable ou sans total déclaré, ou FR 2025-11 différent de v2 / 1 572 / 1 572.
with rapprochement as (
    select
        distributor_id,
        sales_month,
        file_version,
        declared_bottles,
        computed_bottles,
        is_reliable
    from {{ ref('file_reconciliation') }}
),

final as (
    select
        distributor_id,
        sales_month,
        file_version,
        declared_bottles,
        computed_bottles,
        is_reliable
    from rapprochement
    where
        not is_reliable
        or declared_bottles is null
        or (
            distributor_id = 'FR'
            and sales_month = '2025-11-01'
            and (file_version != 2 or declared_bottles != 1572 or computed_bottles != 1572)
        )
)

select
    distributor_id,
    sales_month,
    file_version,
    declared_bottles,
    computed_bottles,
    is_reliable
from final
