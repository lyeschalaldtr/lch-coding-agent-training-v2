-- Lecture brute des instantanés mensuels du référentiel produits : colonnes par position, tout en texte.
-- Le pre_hook envoie les fichiers de data/landing/reference/ sur le stage avant la lecture (ADR 0004).
{{ config(pre_hook = put_landing_files('reference', 'sku_master_*.csv')) }}

with fichiers as (
    select
        $1::varchar as sku,
        $2::varchar as brand,
        $3::varchar as category,
        $4::varchar as bottle_ml,
        $5::varchar as abv,
        $6::varchar as launch_date,
        metadata$filename as file_path,
        metadata$file_row_number as file_row_number,
        metadata$file_last_modified as file_last_modified
    from @{{ source('reference', 'landing') }}/reference/ (
        file_format => '{{ landing_file_format("csv_virgule") }}',
        pattern => '.*sku_master_[0-9]{4}-[0-9]{2}[.]csv'
    )
),

final as (
    select
        sku,
        brand,
        category,
        bottle_ml,
        abv,
        launch_date,
        file_path,
        file_row_number,
        file_last_modified,
        current_timestamp() as loaded_at
    from fichiers
)

select
    sku,
    brand,
    category,
    bottle_ml,
    abv,
    launch_date,
    file_path,
    file_row_number,
    file_last_modified,
    loaded_at
from final
