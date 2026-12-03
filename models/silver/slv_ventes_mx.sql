-- squelette (#23) : les tests unitaires doivent échouer
with ventes as (
    select
        distributor_id,
        file_name
    from {{ ref('brz_dist_mx__ventes') }}
),

distributeurs as (
    select distributor_id
    from {{ ref('brz_reference__distributors') }}
)

select
    ventes.distributor_id,
    null::date as sales_month,
    ventes.file_name,
    null::number as file_version,
    null::number as file_row_number,
    null::date as sale_date,
    null::varchar as distributor_product_code,
    null::number as bottles,
    null::number(18, 2) as net_amount_local,
    null::varchar as currency
from ventes
inner join distributeurs on ventes.distributor_id = distributeurs.distributor_id
where false
