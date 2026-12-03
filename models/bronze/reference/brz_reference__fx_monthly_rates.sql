-- Taux de change mensuels (1 EUR = x devise), tels que reçus : colonnes par position, tout en texte.
-- Le pre_hook envoie les fichiers de data/landing/reference/ sur le stage avant la lecture (ADR 0004).
{{ config(pre_hook = put_landing_files('reference', 'fx_monthly_rates.csv')) }}

with fichiers as (
    select
        $1::varchar as month,
        $2::varchar as currency,
        $3::varchar as rate_per_eur,
        metadata$filename as file_path,
        metadata$file_row_number as file_row_number,
        metadata$file_last_modified as file_last_modified
    from @{{ source('reference', 'landing') }}/reference/ (
        file_format => '{{ landing_file_format("csv_virgule") }}',
        pattern => '.*fx_monthly_rates[.]csv'
    )
),

final as (
    select
        month,
        currency,
        rate_per_eur,
        file_path,
        file_row_number,
        file_last_modified,
        current_timestamp() as loaded_at
    from fichiers
)

select
    month,
    currency,
    rate_per_eur,
    file_path,
    file_row_number,
    file_last_modified,
    loaded_at
from final
