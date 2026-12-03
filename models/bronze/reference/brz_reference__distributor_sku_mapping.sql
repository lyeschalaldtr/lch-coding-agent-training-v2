-- Correspondance datée code distributeur -> SKU, telle que reçue : colonnes par position, tout en texte.
-- Le pre_hook envoie les fichiers de data/landing/reference/ sur le stage avant la lecture (ADR 0004).
{{ config(pre_hook = put_landing_files('reference', 'distributor_sku_mapping.csv')) }}

with fichiers as (
    select
        $1::varchar as distributor_id,
        $2::varchar as distributor_product_code,
        $3::varchar as sku,
        $4::varchar as valid_from,
        $5::varchar as valid_to,
        metadata$filename as file_path,
        metadata$file_row_number as file_row_number,
        metadata$file_last_modified as file_last_modified
    from @{{ source('reference', 'landing') }}/reference/ (
        file_format => '{{ landing_file_format("csv_virgule") }}',
        pattern => '.*distributor_sku_mapping[.]csv'
    )
),

final as (
    select
        distributor_id,
        distributor_product_code,
        sku,
        valid_from,
        valid_to,
        file_path,
        file_row_number,
        file_last_modified,
        current_timestamp() as loaded_at
    from fichiers
)

select
    distributor_id,
    distributor_product_code,
    sku,
    valid_from,
    valid_to,
    file_path,
    file_row_number,
    file_last_modified,
    loaded_at
from final
