-- squelette (#23) : les tests unitaires doivent échouer
with stage as (
    select
        botellas,
        importe_mxn,
        file_row_number,
        file_last_modified,
        loaded_at
    from {{ ref('brz_dist_mx__controles_stage') }}
)

select
    botellas,
    importe_mxn,
    null::varchar as file_name,
    null::varchar as distributor_id,
    null::varchar as file_month,
    null::varchar as file_version,
    file_row_number,
    file_last_modified,
    loaded_at
from stage
where false
