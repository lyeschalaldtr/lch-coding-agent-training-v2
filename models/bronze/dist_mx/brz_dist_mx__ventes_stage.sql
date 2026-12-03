-- Lecture brute des ventes MX sur le stage : une ligne par facture (une ligne du fichier JSON Lines), tout en texte.
-- Le tableau lineas reste en texte JSON : il est déplié dans brz_dist_mx__ventes (ADR 0012).
-- Le pre_hook envoie les fichiers de data/landing/dist_mx/ sur le stage avant la lecture (ADR 0004).
{{ config(pre_hook = put_landing_files('dist_mx', 'ventas_*.jsonl')) }}

with fichiers as (
    select
        $1:factura::varchar as factura,
        $1:fecha::varchar as fecha,
        $1:tipo::varchar as tipo,
        $1:cliente::varchar as cliente,
        metadata$filename as file_path,
        metadata$file_row_number as file_row_number,
        metadata$file_last_modified as file_last_modified,
        to_json($1:lineas) as lineas
    from @{{ source('dist_mx', 'landing') }}/dist_mx/ (
        file_format => '{{ landing_file_format("json") }}',
        pattern => '.*ventas_[0-9]{4}-[0-9]{2}[.]jsonl'
    )
),

final as (
    select
        factura,
        fecha,
        tipo,
        cliente,
        lineas,
        file_path,
        file_row_number,
        file_last_modified,
        current_timestamp() as loaded_at
    from fichiers
)

select
    factura,
    fecha,
    tipo,
    cliente,
    lineas,
    file_path,
    file_row_number,
    file_last_modified,
    loaded_at
from final
