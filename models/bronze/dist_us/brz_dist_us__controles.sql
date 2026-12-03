-- Squelette (TDD) : remplacé par le modèle dans le commit feat suivant.
with final as (
    select
        bottles,
        amount,
        null::varchar as file_name,
        null::varchar as distributor_id,
        null::varchar as file_month,
        null::varchar as file_version,
        file_row_number,
        file_last_modified,
        loaded_at
    from {{ ref('brz_dist_us__controles_stage') }}
    where false
)

select
    bottles,
    amount,
    file_name,
    distributor_id,
    file_month,
    file_version,
    file_row_number,
    file_last_modified,
    loaded_at
from final
