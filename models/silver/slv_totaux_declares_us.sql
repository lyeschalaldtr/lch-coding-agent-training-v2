-- Squelette : colonnes de slv_totaux_declares_fr, aucune ligne (tests unitaires d'abord, #9).
with controles as (
    select
        distributor_id,
        file_name
    from {{ ref('brz_dist_us__controles') }}
),

final as (
    select
        distributor_id,
        file_name,
        null::date as sales_month,
        null::number as file_version,
        null::number(18, 0) as declared_bottles,
        null::number(18, 2) as declared_amount_local
    from controles
    where false
)

select
    distributor_id,
    sales_month,
    file_name,
    file_version,
    declared_bottles,
    declared_amount_local
from final
