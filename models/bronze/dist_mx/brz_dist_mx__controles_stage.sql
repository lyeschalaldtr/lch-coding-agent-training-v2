-- Lecture brute des fichiers de contrôle MX (JSON) : totaux déclarés extraits en texte, sans typage.
-- Le pre_hook envoie les fichiers de data/landing/dist_mx/ sur le stage avant la lecture (ADR 0004).
{{ config(pre_hook = put_landing_files('dist_mx', 'control_*.json')) }}

with fichiers as (
    select
        $1:botellas::varchar as botellas,
        $1:importe_mxn::varchar as importe_mxn,
        metadata$filename as file_path,
        metadata$file_row_number as file_row_number,
        metadata$file_last_modified as file_last_modified
    from @{{ source('dist_mx', 'landing') }}/dist_mx/ (
        file_format => '{{ landing_file_format("json") }}',
        pattern => '.*control_[0-9]{4}-[0-9]{2}[.]json'
    )
),

final as (
    select
        botellas,
        importe_mxn,
        file_path,
        file_row_number,
        file_last_modified,
        current_timestamp() as loaded_at
    from fichiers
)

select
    botellas,
    importe_mxn,
    file_path,
    file_row_number,
    file_last_modified,
    loaded_at
from final
