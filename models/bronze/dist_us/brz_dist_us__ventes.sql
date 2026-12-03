-- Squelette (TDD) : remplacé par le modèle dans le commit feat suivant.
with final as (
    select
        txn_date,
        item_number,
        item_description,
        txn_type,
        qty,
        ext_price_usd,
        null::varchar as file_name,
        null::varchar as distributor_id,
        null::varchar as file_month,
        null::varchar as file_version,
        file_row_number,
        file_last_modified,
        loaded_at
    from {{ ref('brz_dist_us__ventes_stage') }}
    where false
)

select
    txn_date,
    item_number,
    item_description,
    txn_type,
    qty,
    ext_price_usd,
    file_name,
    distributor_id,
    file_month,
    file_version,
    file_row_number,
    file_last_modified,
    loaded_at
from final
