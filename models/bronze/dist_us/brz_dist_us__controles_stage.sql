-- Lecture brute des fichiers de contrôle US (.ctl JSON) : totaux déclarés extraits en texte, sans typage.
-- Le pre_hook envoie les fichiers de data/landing/dist_us/ sur le stage avant la lecture (ADR 0004).
{{ config(pre_hook = put_landing_files('dist_us', 'SELLOUT_*.ctl')) }}

with fichiers as (
    select
        $1:bottles::varchar as bottles,
        $1:amount::varchar as amount,
        metadata$filename as file_path,
        metadata$file_row_number as file_row_number,
        metadata$file_last_modified as file_last_modified
    from @{{ source('dist_us', 'landing') }}/dist_us/ (
        file_format => '{{ landing_file_format("json") }}',
        pattern => '.*SELLOUT_[0-9]{2}_[0-9]{4}[.]ctl'
    )
),

final as (
    select
        bottles,
        amount,
        file_path,
        file_row_number,
        file_last_modified,
        current_timestamp() as loaded_at
    from fichiers
)

select
    bottles,
    amount,
    file_path,
    file_row_number,
    file_last_modified,
    loaded_at
from final
