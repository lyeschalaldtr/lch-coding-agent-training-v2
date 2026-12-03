-- Squelette (TDD) : remplacé par le modèle dans le commit feat suivant.
with final as (
    select
        sku,
        brand,
        category,
        bottle_ml,
        abv,
        launch_date,
        null::varchar as file_name,
        null::varchar as snapshot_month,
        file_row_number,
        file_last_modified,
        loaded_at
    from {{ ref('brz_reference__sku_master_stage') }}
    where false
)

select
    sku,
    brand,
    category,
    bottle_ml,
    abv,
    launch_date,
    file_name,
    snapshot_month,
    file_row_number,
    file_last_modified,
    loaded_at
from final
