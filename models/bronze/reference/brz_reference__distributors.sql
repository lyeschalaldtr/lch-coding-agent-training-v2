-- Liste des distributeurs, telle que reçue : colonnes par position, tout en texte.
-- Le pre_hook envoie les fichiers de data/landing/reference/ sur le stage avant la lecture (ADR 0004).
{{ config(pre_hook = put_landing_files('reference', 'distributors.csv')) }}

with fichiers as (
    select
        $1::varchar as distributor_id,
        $2::varchar as distributor_name,
        $3::varchar as country,
        $4::varchar as currency,
        metadata$filename as file_path,
        metadata$file_row_number as file_row_number,
        metadata$file_last_modified as file_last_modified
    from @{{ source('reference', 'landing') }}/reference/ (
        file_format => '{{ landing_file_format("csv_virgule") }}',
        pattern => '.*distributors[.]csv'
    )
),

final as (
    select
        distributor_id,
        distributor_name,
        country,
        currency,
        file_path,
        file_row_number,
        file_last_modified,
        current_timestamp() as loaded_at
    from fichiers
)

select
    distributor_id,
    distributor_name,
    country,
    currency,
    file_path,
    file_row_number,
    file_last_modified,
    loaded_at
from final
