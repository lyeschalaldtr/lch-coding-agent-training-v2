-- squelette (#23) : les tests unitaires doivent échouer
with controles as (
    select
        distributor_id,
        file_name
    from {{ ref('brz_dist_mx__controles') }}
)

select
    distributor_id,
    null::date as sales_month,
    file_name,
    null::number as file_version,
    null::number as declared_bottles,
    null::number(18, 2) as declared_amount_local
from controles
where false
