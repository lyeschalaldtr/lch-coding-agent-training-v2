-- squelette (#23) : les tests unitaires doivent échouer
with stage as (
    select
        factura,
        fecha,
        tipo,
        cliente,
        file_row_number,
        file_last_modified,
        loaded_at
    from {{ ref('brz_dist_mx__ventes_stage') }}
)

select
    factura,
    fecha,
    tipo,
    cliente,
    null::varchar as codigo,
    null::varchar as cantidad,
    null::varchar as importe,
    null::varchar as file_name,
    null::varchar as distributor_id,
    null::varchar as file_month,
    null::varchar as file_version,
    file_row_number,
    null::number as line_number,
    file_last_modified,
    loaded_at
from stage
where false
