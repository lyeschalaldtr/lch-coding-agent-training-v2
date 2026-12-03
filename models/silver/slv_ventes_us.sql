-- Squelette : colonnes de slv_ventes_fr, aucune ligne (tests unitaires d'abord, #9).
with ventes as (
    select
        distributor_id,
        file_name
    from {{ ref('brz_dist_us__ventes') }}
),

distributeurs as (
    select currency
    from {{ ref('brz_reference__distributors') }}
),

final as (
    select
        ventes.distributor_id,
        ventes.file_name,
        distributeurs.currency,
        null::date as sales_month,
        null::number as file_version,
        null::number as file_row_number,
        null::date as sale_date,
        null::varchar as distributor_product_code,
        null::number(18, 0) as bottles,
        null::number(18, 2) as net_amount_local
    from ventes
    cross join distributeurs
    where false
)

select
    distributor_id,
    sales_month,
    file_name,
    file_version,
    file_row_number,
    sale_date,
    distributor_product_code,
    bottles,
    net_amount_local,
    currency
from final
